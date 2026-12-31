import 'dart:convert';

import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

typedef _Json = Map<String, dynamic>;

/// A ledger that deletes with an account what Firefly III 6.6.6 deletes, and
/// numbers what is written from 900 on.
class _Ledger {
  _Ledger() {
    accounts['1'] = {
      'name': 'Savings',
      'type': 'asset',
      'account_role': 'savingAsset',
      'currency_code': 'EUR',
      'iban': 'NL00TEST',
      'opening_balance': '50.00',
      'opening_balance_date': '2026-01-01T00:00:00+00:00',
      'active': true,
    };
    accounts['2'] = {'name': 'Shop', 'type': 'expense'};
    accounts['3'] = {'name': 'Bakery', 'type': 'expense'};
    groups['10'] = [
      _line('100', '1', '2', 'Food', '5.00'),
      _line('101', '1', '3', 'Bread', '7.00'),
    ];
    groups['11'] = [_line('110', '1', '2', 'Soap', '3.00')];
    groups['12'] = [
      _line('120', '9', '1', 'Opening', '50.00', type: 'opening balance'),
    ];
    groups['13'] = [
      _line('130', '1', '8', 'Correction', '1.00', type: 'reconciliation'),
    ];
    recurrences['20'] = {
      'title': 'Weekly shop',
      'type': 'withdrawal',
      'first_date': '2026-01-01',
      'repetitions': [
        {'type': 'weekly', 'moment': '1'},
      ],
      'transactions': [
        {
          'id': '1',
          'description': 'Shop',
          'amount': '9.00',
          'currency_code': 'EUR',
          'source_id': '1',
          'destination_id': '2',
        },
      ],
    };
    piggies['30'] = {
      'name': 'Bike',
      'target_amount': '100.00',
      'current_amount': '40.00',
      'currency_code': 'EUR',
      'start_date': '2026-01-01',
      'accounts': [
        {'account_id': '1', 'name': 'Savings', 'current_amount': '40.00'},
        {'account_id': '4', 'name': 'Other', 'current_amount': '5.00'},
      ],
    };
    files['40'] = ('TransactionJournal', '101', 'bread.pdf');
    files['41'] = ('Account', '1', 'contract.pdf');
    files['42'] = ('Bill', '7', 'other.pdf');
  }

  final accounts = <String, _Json>{};
  final groups = <String, List<_Json>>{};
  final recurrences = <String, _Json>{};
  final piggies = <String, _Json>{};
  final files = <String, (String, String, String)>{};
  final refuse = <String>{};
  var _next = 900;

  static _Json _line(
    String journal,
    String from,
    String to,
    String text,
    String amount, {
    String type = 'withdrawal',
  }) => {
    'transaction_journal_id': journal,
    'type': type,
    'date': '2026-03-01T00:00:00+00:00',
    'amount': amount,
    'description': text,
    'source_id': from,
    'destination_id': to,
    'currency_code': 'EUR',
  };

  _Json _group(String id, {String? onlyFor}) => {
    'id': id,
    'attributes': {
      'group_title': id == '10' ? 'Groceries' : null,
      'transactions': [
        for (final line in groups[id]!)
          if (onlyFor == null || _touches(line, onlyFor)) line,
      ],
    },
  };

  bool _touches(_Json line, String account) =>
      line['source_id'] == account || line['destination_id'] == account;

  void _deleteAccount(String id) {
    accounts.remove(id);
    for (final lines in groups.values) {
      lines.removeWhere((line) => _touches(line, id));
    }
    groups.removeWhere((_, lines) => lines.isEmpty);
    recurrences.removeWhere(
      (_, rule) => (rule['transactions'] as List).any(
        (line) => _touches(line as _Json, id),
      ),
    );
    for (final piggy in piggies.values) {
      (piggy['accounts'] as List).removeWhere(
        (link) => (link as Map)['account_id'] == id,
      );
    }
  }

  _Json _row(String id, _Json attributes) => {
    'data': {'id': id, 'attributes': attributes},
  };

  late final api = FireflyApiService(
    serverUrl: 'https://firefly.test',
    apiToken: 't',
    readRetryBaseDelayMs: 0,
    client: MockClient((request) async {
      final [kind, ...rest] = request.url.pathSegments.skip(2).toList();
      final id = rest.firstOrNull;
      http.Response json(Object body, [int status = 200]) => http.Response(
        jsonEncode(body),
        status,
        headers: {'content-type': 'application/json'},
      );
      http.Response all(Map<String, _Json> rows) => json({
        'data': [
          for (final MapEntry(:key, :value) in rows.entries)
            {'id': key, 'attributes': value},
        ],
      });
      final body =
          (request.headers['content-type'] ?? '').contains('octet') ||
              request.body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(request.body) as _Json;
      final lines = [
        for (final line in body['transactions'] as List? ?? const [])
          (line as _Json),
      ];
      if (refuse.contains('${request.method} $kind')) {
        return json({'message': 'refused $kind'}, 422);
      }
      switch ((request.method, kind, id, rest.length)) {
        case ('GET', 'accounts', final id?, 1):
          return json(_row(id, accounts[id]!));
        case ('GET', 'accounts', final id?, 2):
          final wanted = request.url.queryParameters['type'];
          return json({
            'data': [
              for (final MapEntry(:key, :value) in groups.entries)
                if (value.any((line) => _touches(line, id)) &&
                    (value.first['type'] == 'reconciliation') ==
                        (wanted == 'reconciliation'))
                  _group(key, onlyFor: id),
            ],
          });
        case ('POST', 'accounts', _, _):
          final id = '${_next++}';
          accounts[id] = body;
          return json(_row(id, body));
        case ('PUT', 'accounts', final id?, _):
          return json(_row(id, accounts[id]!..addAll(body)));
        case ('DELETE', 'accounts', final id?, _):
          _deleteAccount(id);
          return http.Response('', 204);
        case ('GET', 'transactions', final id?, _):
          return groups.containsKey(id)
              ? json({'data': _group(id)})
              : json({'message': 'gone'}, 404);
        case ('POST', 'transactions', _, _):
          final id = '${_next++}';
          groups[id] = [
            for (final line in lines)
              {...line, 'transaction_journal_id': '${_next++}'},
          ];
          return json({'data': _group(id)});
        case ('PUT', 'transactions', final id?, _):
          final before = {
            for (final line in groups[id]!)
              line['transaction_journal_id']: line,
          };
          groups[id] = [
            for (final line in lines)
              {
                ...?before[line['transaction_journal_id']],
                ...line,
                'transaction_journal_id':
                    line['transaction_journal_id'] ?? '${_next++}',
              },
          ];
          return json({'data': _group(id)});
        case ('GET', 'recurrences', null, _):
          return all(recurrences);
        case ('POST', 'recurrences', _, _):
          final id = '${_next++}';
          for (final line in lines) {
            line['id'] = '${_next++}';
          }
          recurrences[id] = body;
          return json(_row(id, body));
        case ('GET', 'piggy-banks', null, _):
          return all(piggies);
        case ('POST', 'piggy-banks', _, _):
          final id = '${_next++}';
          piggies[id] = body;
          return json(_row(id, body));
        case ('PUT', 'piggy-banks', final id?, _):
          return json(_row(id, piggies[id]!..addAll(body)));
        case ('GET', 'attachments', null, _):
          return json({
            'data': [
              for (final MapEntry(:key, value: (type, owner, name))
                  in files.entries)
                {
                  'id': key,
                  'attributes': {
                    'attachable_type': type,
                    'attachable_id': owner,
                    'filename': name,
                  },
                },
            ],
          });
        case ('POST', 'attachments', null, _):
          final id = '${_next++}';
          files[id] = (
            body['attachable_type'] as String,
            body['attachable_id'] as String,
            body['filename'] as String,
          );
          return json(_row(id, body));
        case ('POST', 'attachments', _, 2):
          return http.Response('', 204);
        case ('GET', 'currencies', _, _):
          return all({
            '1': {'code': 'EUR', 'name': 'Euro', 'symbol': '€'},
          });
      }
      return json({'message': 'unexpected ${request.method} $kind'}, 500);
    }),
  );

  /// The lines of [group] as `source destination text amount`.
  List<String> lines(String group) => [
    for (final line in groups[group]!)
      '${line['source_id']} ${line['destination_id']} '
          '${line['description']} ${line['amount']}',
  ];
}

Future<_Json> _rows(_Ledger ledger, String account) async =>
    jsonDecode(jsonEncode((await captureAccount(ledger.api, account)).toJson()))
        as _Json;

void main() {
  test('an account comes back with everything that went with it', () async {
    final ledger = _Ledger();
    final rows = await _rows(ledger, '1');
    // Firefly writes the opening balance again by itself.
    expect(rows['counts'], containsPair('transactions', 3));
    expect(rows['counts'], containsPair('attachments', 2));
    ledger._deleteAccount('1');
    expect(ledger.groups, isEmpty);

    final back = await bringAccountBack(
      ledger.api,
      rows,
      readFile: (_) async => [1],
    );

    expect(back.errors, isEmpty);
    expect(back.left, isEmpty);
    final account = back.remapped['accounts']!['1']!;
    expect(ledger.accounts[account], containsPair('iban', 'NL00TEST'));
    expect(ledger.accounts[account], containsPair('opening_balance', '50.00'));
    final groceries = back.remapped['transactions']!['10']!;
    expect(ledger.lines(groceries), [
      '$account 2 Food 5.00',
      '$account 3 Bread 7.00',
    ]);
    expect(ledger.groups[groceries], hasLength(2));
    expect(ledger.groups[back.remapped['transactions']!['13']], isNotNull);
    expect(
      (ledger.recurrences.values.single['transactions'] as List)
          .single['source_id'],
      account,
    );
    expect(ledger.piggies['30']!['accounts'], [
      {'account_id': '4', 'current_amount': '5.00'},
      {'account_id': account, 'current_amount': '40.00'},
    ]);
    final journal = back.remapped['journals']!['101']!;
    expect(
      ledger.files.values,
      containsAll([
        ('TransactionJournal', journal, 'bread.pdf'),
        ('Account', account, 'contract.pdf'),
      ]),
    );
  });

  test('the lines Firefly kept of a split are joined, not doubled', () async {
    final ledger = _Ledger();
    final rows = await _rows(ledger, '3');
    ledger._deleteAccount('3');
    expect(ledger.lines('10'), ['1 2 Food 5.00']);

    final back = await bringAccountBack(
      ledger.api,
      rows,
      readFile: (_) async => [1],
    );

    expect(back.errors, isEmpty);
    final account = back.remapped['accounts']!['3'];
    expect(ledger.lines('10'), ['1 2 Food 5.00', '1 $account Bread 7.00']);
    expect(ledger.groups['10']!.first['transaction_journal_id'], '100');
    final journal = ledger.groups['10']!.last['transaction_journal_id'];
    expect(back.remapped['journals'], {'101': journal});
    expect(
      ledger.files.values,
      contains(('TransactionJournal', journal, 'bread.pdf')),
    );
  });

  test(
    'what is refused can be tried again without doubling the rest',
    () async {
      final ledger = _Ledger();
      final rows = await _rows(ledger, '1');
      ledger._deleteAccount('1');
      ledger.refuse.addAll({'POST recurrences', 'PUT piggy-banks'});

      final first = await bringAccountBack(
        ledger.api,
        rows,
        readFile: (_) async => [1],
      );
      expect(first.left, {'recurrences/20', 'piggy_banks/30'});
      expect(first.errors, hasLength(2));
      final groups = {...ledger.groups.keys};

      ledger.refuse.clear();
      final second = await bringAccountBack(
        ledger.api,
        rows,
        remapped: first.remapped,
        only: first.left,
      );
      expect(second.left, isEmpty);
      expect(ledger.groups.keys.toSet(), groups);
      expect(
        (ledger.recurrences.values.single['transactions'] as List)
            .single['source_id'],
        first.remapped['accounts']!['1'],
      );
    },
  );

  test('nothing is written when the account itself is refused', () async {
    final ledger = _Ledger();
    final rows = await _rows(ledger, '1');
    ledger._deleteAccount('1');
    ledger.refuse.add('POST accounts');

    await expectLater(
      bringAccountBack(ledger.api, rows),
      throwsA(isA<StateError>()),
    );
    expect(ledger.groups, isEmpty);
    expect(ledger.recurrences, isEmpty);
  });

  test('a piggy bank that went as well is written again', () async {
    final ledger = _Ledger();
    final rows = await _rows(ledger, '1');
    ledger
      .._deleteAccount('1')
      ..piggies.clear();

    final back = await bringAccountBack(
      ledger.api,
      rows,
      readFile: (_) async => [1],
      remapped: {
        'accounts': {'4': '44'},
      },
    );

    expect(back.errors, isEmpty);
    expect(
      [
        for (final link in ledger.piggies.values.single['accounts'] as List)
          link['account_id'],
      ],
      [back.remapped['accounts']!['1'], '44'],
    );
  });

  test('a ledger that stops answering leaves the rest to try again', () async {
    final ledger = _Ledger();
    final rows = await _rows(ledger, '3');
    ledger
      .._deleteAccount('3')
      ..refuse.addAll({'GET transactions', 'GET piggy-banks'});
    rows['piggy_banks'] = [
      {'id': '30', 'name': 'Bike'},
    ];

    final back = await bringAccountBack(ledger.api, rows);

    expect(back.left, containsAll(['transactions/10', 'piggy_banks/30']));
    expect(ledger.lines('10'), ['1 2 Food 5.00']);
  });

  test('a line written before the try failed is not written twice', () async {
    final ledger = _Ledger();
    ledger.groups['10']!.last['reconciled'] = true;
    final rows = await _rows(ledger, '3');
    ledger._deleteAccount('3');

    final first = await bringAccountBack(
      ledger.api,
      rows,
      readFile: (_) async => [1],
    );
    final second = await bringAccountBack(
      ledger.api,
      rows,
      remapped: first.remapped,
      only: {'transactions/10'},
    );

    expect(second.errors, isEmpty);
    final account = first.remapped['accounts']!['3'];
    expect(ledger.lines('10'), ['1 2 Food 5.00', '1 $account Bread 7.00']);
    expect(ledger.groups['10']!.last['reconciled'], isTrue);
  });

  test('an account Firefly takes only half of is not left behind', () async {
    final ledger = _Ledger();
    final rows = await _rows(ledger, '1');
    ledger._deleteAccount('1');
    final before = {...ledger.accounts};
    ledger.refuse.add('PUT accounts');

    await expectLater(
      bringAccountBack(ledger.api, rows),
      throwsA(isA<StateError>()),
    );
    expect(ledger.accounts, before);
  });

  test('the lines of a repeating transaction are followed', () async {
    final ledger = _Ledger();
    final rows = await _rows(ledger, '1');
    final rule = (rows['recurrences'] as List).single as _Json;
    ((rule['transactions'] as List).single as _Json)['id'] = '1';
    ledger._deleteAccount('1');

    final back = await bringAccountBack(
      ledger.api,
      rows,
      readFile: (_) async => [1],
    );
    final line =
        (ledger.recurrences.values.single['transactions'] as List).single
            as _Json;
    expect(back.remapped['recurrence_lines'], {'1': line['id']});
  });
}
