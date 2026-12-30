import 'dart:convert';

import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

/// Firefly deletes every leg of a split that an update leaves out, and it pages
/// and searches by leg, so a row in a list may hold only part of its group.
void main() {
  Map<String, Object?> leg(String journal, {double amount = 10}) => {
    'transaction_journal_id': journal,
    'type': 'withdrawal',
    'date': '2026-07-07T00:00:00+00:00',
    'amount': '$amount',
    'description': 'Line $journal',
    'source_name': 'Checking',
    'destination_name': 'Shop',
    'category_name': 'Food',
    'notes': 'a note',
    'tags': ['shared'],
    'currency_code': 'EUR',
  };

  Map<String, Object?> group(List<String> journals) => {
    'data': {
      'id': '42',
      'attributes': {
        'group_title': 'Weekly shop',
        'transactions': [for (final id in journals) leg(id)],
      },
    },
  };

  Transaction row(List<String> journals) =>
      Transaction.fromJson(group(journals)['data']! as Map<String, Object?>);

  late List<String> calls;
  late Map<String, Object?> sent;

  FireflyApiService holding(List<String> journals) => FireflyApiService(
    serverUrl: 'https://firefly.test',
    apiToken: 'token',
    client: MockClient((request) async {
      calls.add(request.method);
      if (request.method == 'PUT') {
        sent = jsonDecode(request.body) as Map<String, Object?>;
      }
      return http.Response(
        jsonEncode(group(journals)),
        200,
        headers: {'content-type': 'application/json'},
      );
    }),
  );

  List<Map<String, Object?>> sentLegs() =>
      (sent['transactions']! as List).cast<Map<String, Object?>>();

  setUp(() {
    calls = [];
    sent = {};
  });

  test('a row holding one leg of a split leaves the others alone', () async {
    await holding(['1', '2', '3'])
        .updateTransaction(row(['2']).withReconciled(true));

    final legs = sentLegs();
    expect(legs.map((l) => l['transaction_journal_id']), ['2', '1', '3']);
    // An id on its own is what Firefly reads as no change.
    expect(legs[1], {'transaction_journal_id': '1'});
    expect(legs[2], {'transaction_journal_id': '3'});
    // Firefly refuses more than one leg without a title.
    expect(sent['group_title'], 'Weekly shop');
  });

  test('a leg taken out on purpose does go', () async {
    final before = row(['1', '2', '3']);
    final after = before.copyWith(splits: before.splits.sublist(0, 2));

    await holding(['1', '2', '3']).updateTransaction(after.asEditOf(before));

    expect(sentLegs().map((l) => l['transaction_journal_id']), ['1', '2']);
  });

  test('a leg that is gone is written as a new one', () async {
    await holding(['1']).updateTransaction(row(['1', '2']));

    final legs = sentLegs();
    expect(legs, hasLength(2));
    expect(legs[1].containsKey('transaction_journal_id'), isFalse);
    expect(legs[1]['description'], 'Line 2');
  });

  test('an update naming none of the legs is refused', () async {
    final nameless = Transaction(
      id: '42',
      type: 'withdrawal',
      date: DateTime(2026, 7, 7),
      amount: 20,
      description: 'Weekly shop',
      sourceName: 'Checking',
      destinationName: 'Shop',
      categoryName: '',
      currencySymbol: '€',
      currencyCode: 'EUR',
      groupTitle: 'Weekly shop',
    );

    await expectLater(
      holding(['1', '2']).updateTransaction(nameless),
      throwsA(isA<FireflyApiException>()),
    );
    expect(calls, isNot(contains('PUT')));
  });

  test('the last line of a split that was cut down can be written', () async {
    // Firefly leaves the title on a group of one, so this still reads as a
    // split. A backup names no journal, and it was refused for good.
    final backedUp = Transaction(
      id: '42',
      type: 'withdrawal',
      date: DateTime(2026, 7, 7),
      amount: 20,
      description: 'Weekly shop',
      sourceName: 'Checking',
      destinationName: 'Shop',
      categoryName: '',
      currencySymbol: '€',
      currencyCode: 'EUR',
      groupTitle: 'Weekly shop',
    );

    await holding(['1']).updateTransaction(backedUp);

    expect(sentLegs().single['amount'], '20.00');
  });

  test('an ordinary transaction costs no extra read', () async {
    final single = Transaction(
      id: '42',
      journalId: '1',
      type: 'withdrawal',
      date: DateTime(2026, 7, 7),
      amount: 20,
      description: 'Bread',
      sourceName: 'Checking',
      destinationName: 'Shop',
      categoryName: '',
      currencySymbol: '€',
      currencyCode: 'EUR',
    );

    await holding(['1']).updateTransaction(single);

    expect(calls, ['PUT']);
  });

  test('what an edit empties is sent empty, per leg', () {
    final before = row(['1', '2']);
    Transaction emptied(Transaction leg) => Transaction(
      id: leg.id,
      journalId: leg.journalId,
      type: leg.type,
      date: leg.date,
      amount: leg.amount,
      description: leg.description,
      sourceName: leg.sourceName,
      destinationName: leg.destinationName,
      categoryName: '',
      currencySymbol: leg.currencySymbol,
      currencyCode: leg.currencyCode,
      notes: '',
    );
    final after = before.copyWith(
      splits: [before.splits.first, emptied(before.splits.last)],
    );

    final legs =
        (after.asEditOf(before).toApiPayload(isUpdate: true)['transactions']
                as List)
            .cast<Map<String, Object?>>();

    expect(legs.first['category_name'], 'Food');
    expect(legs.first['notes'], 'a note');
    expect(legs.last['category_name'], '');
    expect(legs.last['category_id'], '');
    expect(legs.last['notes'], '');
    expect(legs.last['tags'], isEmpty);
  });

  test('a dropped foreign amount is sent as the zero Firefly drops it on', () {
    final before = row(['1'])
        .copyWith(foreignAmount: 12, foreignCurrencyCode: 'USD');

    final payload = before
        .copyWith(clearForeignAmount: true)
        .asEditOf(before)
        .toSplitJson(isUpdate: true);

    expect(payload['foreign_amount'], '0');
  });

  test('a leg the edit never held keeps its own reconciled flag', () {
    final saved = row(['1', '2']);
    final restored = saved
        .copyWith(
          splits: [saved.splits.first, saved.splits.last.withReconciled(true)],
        )
        .withReconciledFrom(row(['1']));

    expect(restored.splits.map((l) => l.reconciled), [false, true]);
  });

  test('an id that would point somewhere else is refused', () async {
    for (final id in ['5/../../budgets/3', '5#x']) {
      await expectLater(
        holding(['1']).deleteTransaction(id),
        throwsA(anything),
        reason: id,
      );
    }
    expect(calls, isEmpty);
  });

  test('a subscription and a piggy bank taken off a row are cleared', () {
    Transaction row({String? billId, String? piggyBankId}) => Transaction(
      id: '1',
      type: 'withdrawal',
      date: DateTime(2026),
      amount: 10,
      description: 'x',
      sourceName: 'a',
      destinationName: 'b',
      categoryName: '',
      currencySymbol: '',
      currencyCode: 'EUR',
      billId: billId,
      piggyBankId: piggyBankId,
    );

    final edit = row().asEditOf(row(billId: '4', piggyBankId: '6'));

    expect(edit.clearedFields, containsAll(['bill_id', 'piggy_bank_id']));
  });
}
