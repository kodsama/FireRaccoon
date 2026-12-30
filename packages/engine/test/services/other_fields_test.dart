import 'dart:convert';

import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:http/testing.dart';
import 'package:test/test.dart';

import 'firefly_api_service_fetch_test.dart' show jsonHttpResponse;

/// A row written again, after a delete or from a backup, used to come back
/// without its bank reference, its SEPA fields and its other dates.
void main() {
  const other = {
    'recurrence_id': '7',
    'internal_reference': 'INV-9',
    'external_id': 'bank-123',
    'external_url': 'https://bank.test/123',
    'sepa_ct_id': 'NOTPROVIDED',
    'book_date': '2026-07-08',
    'due_date': '2026-07-20',
  };

  Map<String, Object?> leg(String journal, {bool bare = false}) => {
    'transaction_journal_id': journal,
    'type': 'withdrawal',
    'date': '2026-07-07T00:00:00+02:00',
    'amount': '10',
    'description': 'Line $journal',
    'source_name': 'Checking',
    'destination_name': 'Shop',
    'currency_code': 'EUR',
    'sepa_cc': null,
    if (!bare) ...{
      ...other,
      'recurrence_id': 7,
      'book_date': '2026-07-08T00:00:00+02:00',
      'due_date': '2026-07-20T00:00:00+02:00',
      'interest_date': '2026-07-09T00:00:00+02:00',
    },
  };

  Map<String, Object?> group(List<Object?> legs) => {
    'id': '42',
    'attributes': {
      'group_title': legs.length > 1 ? 'Shop' : null,
      'transactions': legs,
    },
  };

  Map<String, Object?> snapshot(List<Transaction> rows) => jsonDecode(
    jsonEncode(
      FireflyDataExport(
        takenAt: DateTime(2026),
        accounts: const [],
        transactions: rows,
        budgets: const [],
        categories: const [],
        tags: const [],
        bills: const [],
        piggyBanks: const [],
        recurrences: const [],
        currencies: const [],
      ).toJson(),
    ),
  ) as Map<String, Object?>;

  final whole = Transaction.fromJson(group([leg('1')]));
  final split = Transaction.fromJson(group([leg('1'), leg('2', bare: true)]));

  List<Map<String, Object?>> legsOf(Map<String, dynamic> payload) =>
      (payload['transactions'] as List).cast<Map<String, Object?>>();

  /// Applies the difference between [backup] and [live], and gives back the
  /// legs of the last write.
  Future<List<Map<String, Object?>>> restored(
    Map<String, Object?> backup,
    List<Object?>? live,
  ) async {
    late String body;
    final api = FireflyApiService(
      serverUrl: 'https://firefly.test',
      apiToken: 'token',
      client: MockClient((request) async {
        if (request.method != 'GET') body = request.body;
        return jsonHttpResponse({
          'data': group(live ?? [leg('1')]),
        }, status: request.method == 'POST' ? 201 : 200);
      }),
    );
    final plan = planRestore(
      backup: backup,
      current: snapshot([if (live != null) Transaction.fromJson(group(live))]),
    );
    final outcomes = await RestoreRunner(api).apply(plan);
    expect(outcomes.single.applied, isTrue);
    return legsOf(jsonDecode(body) as Map<String, dynamic>);
  }

  test('a row written again takes them along, leg by leg', () {
    expect(
      legsOf(whole.toApiPayload()).single,
      containsPair('sepa_ct_id', 'NOTPROVIDED'),
    );
    final legs = legsOf(split.toApiPayload());
    for (final MapEntry(:key, :value) in other.entries) {
      expect(legs.first[key], value, reason: key);
      expect(legs.last, isNot(contains(key)));
    }
    expect(legs.first, isNot(contains('sepa_cc')));
  });

  test('an edit leaves them as Firefly has them', () {
    final sent = legsOf(whole.toApiPayload(isUpdate: true)).single;
    expect(sent.keys.toSet().intersection(other.keys.toSet()), isEmpty);
  });

  test('a copy is a new row and has none', () {
    for (final row in [whole, split]) {
      for (final sent in legsOf(row.withoutOtherFields().toApiPayload())) {
        expect(sent.keys.toSet().intersection(other.keys.toSet()), isEmpty);
      }
    }
  });

  test('an interest date taken off is sent as empty', () {
    final edit = whole.copyWith(clearInterestDate: true).asEditOf(whole);
    expect(
      legsOf(edit.toApiPayload(isUpdate: true)).single['interest_date'],
      '',
    );
  });

  test('a backup puts them back on a deleted row', () async {
    final sent = (await restored(snapshot([whole]), null)).single;
    expect(sent, containsPair('interest_date', '2026-07-09'));
    for (final MapEntry(:key, :value) in other.entries) {
      expect(sent[key], value, reason: key);
    }
  });

  test(
    'a restore keeps the interest date a backup says nothing about',
    () async {
      final backup = snapshot([whole.copyWith(amount: 12)]);
      final row = (backup['transactions']! as List).single as Map;
      ((row['splits'] as List).single as Map)
        ..remove('interest_date')
        ..remove('other_fields');

      final sent = (await restored(backup, [leg('1')])).single;
      expect(sent['amount'], '12.00');
      expect(sent, isNot(contains('interest_date')));
    },
  );

  test('a restore takes off an interest date set since', () async {
    final backup = snapshot([
      Transaction.fromJson(group([leg('1', bare: true)])),
    ]);
    expect(
      (await restored(backup, [leg('1')])).single,
      containsPair('interest_date', ''),
    );
  });

  test('a backup from before they were kept shows no difference', () {
    final backup = snapshot([split]);
    final row = (backup['transactions']! as List).single as Map;
    for (final old in row['splits'] as List) {
      (old as Map)
        ..remove('interest_date')
        ..remove('other_fields');
    }
    expect(
      planRestore(backup: backup, current: snapshot([split])).isEmpty,
      isTrue,
    );
  });
}
