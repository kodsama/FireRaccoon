import 'package:fireraccoon_mcp/fireraccoon_mcp.dart';
import 'package:http/testing.dart';
import 'package:test/test.dart';

import 'helpers/firefly_mock.dart';

const _target = FireflyTarget(baseUrl: fireflyBaseUrl, bearer: fireflyToken);

McpTool _tool(String name, {MockClient? client}) => buildTools(
  target: _target,
  httpClient: client,
).firstWhere((tool) => tool.name == name);

String _ymd(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';

/// A row Firefly holds with no category on its only leg. The mock writes one
/// in every row, so the category is taken off here.
Map<String, Object?> _uncategorised(
  String id, {
  String type = 'withdrawal',
  String? date,
}) {
  final item = transactionItem(
    id: id,
    type: type,
    date: date ?? _ymd(DateTime.now().subtract(const Duration(days: 10))),
  );
  final leg =
      ((item['attributes']! as Map)['transactions']! as List).first
          as Map<String, Object?>;
  leg['category_id'] = null;
  leg['category_name'] = null;
  return item;
}

void main() {
  group('find_incomplete_transactions types and period', () {
    test('checks withdrawals and deposits by default, not transfers', () async {
      final result =
          await _tool(
            'find_incomplete_transactions',
            client: fireflyMockClient(
              transactionOverrides: {
                '7': _uncategorised('7'),
                '8': _uncategorised('8', type: 'transfer'),
              },
            ),
          ).run({
            'fields': ['category'],
          });

      expect(result['types'], ['withdrawal', 'deposit']);
      final ids = [
        for (final t in result['transactions'] as List)
          (t as Map<String, Object?>)['id'],
      ];
      expect(ids, contains('7'));
      expect(ids, isNot(contains('8')));
    });

    test('a types filter checks transfers when asked', () async {
      final result =
          await _tool(
            'find_incomplete_transactions',
            client: fireflyMockClient(
              transactionOverrides: {
                '7': _uncategorised('7'),
                '8': _uncategorised('8', type: 'transfer'),
              },
            ),
          ).run({
            'fields': ['category'],
            'types': ['transfer'],
          });

      final ids = [
        for (final t in result['transactions'] as List)
          (t as Map<String, Object?>)['id'],
      ];
      expect(ids, ['8']);
    });

    test('refuses an empty types list', () async {
      final result =
          await _tool(
            'find_incomplete_transactions',
            client: fireflyMockClient(),
          ).run({
            'fields': ['category'],
            'types': <String>[],
          });

      expect(result['code'], 'bad_input');
    });

    test('an account read checks only that account', () async {
      final result =
          await _tool(
            'find_incomplete_transactions',
            client: fireflyMockClient(
              transactionOverrides: {'7': _uncategorised('7')},
            ),
          ).run({
            'fields': ['category'],
            'account_id': '5',
          });

      expect(result['ok'], isTrue);
      expect((result['period']! as Map)['start'], isNull);
    });

    test('refuses a type it does not know', () async {
      final result =
          await _tool(
            'find_incomplete_transactions',
            client: fireflyMockClient(),
          ).run({
            'fields': ['category'],
            'types': ['gift'],
          });

      expect(result['code'], 'bad_input');
      expect(result['error'], contains('gift'));
    });

    test('states the period it covered when given dates', () async {
      final result =
          await _tool(
            'find_incomplete_transactions',
            client: fireflyMockClient(),
          ).run({
            'fields': ['category'],
            'start_date': '2026-01-01',
            'end_date': '2026-01-31',
          });

      expect(result['period'], {'start': '2026-01-01', 'end': '2026-01-31'});
    });

    test('states the default lookback when no start is given', () async {
      final result =
          await _tool(
            'find_incomplete_transactions',
            client: fireflyMockClient(),
          ).run({
            'fields': ['category'],
          });

      final period = result['period']! as Map<String, Object?>;
      final expected = _ymd(DateTime.now().subtract(const Duration(days: 365)));
      expect(period['start'], expected);
      expect(period['end'], isNull);
    });
  });

  group('get_attention_items', () {
    test('lists the uncategorised rows the banner counts, by id', () async {
      final result = await _tool(
        'get_attention_items',
        client: fireflyMockClient(
          transactionOverrides: {
            '7': _uncategorised('7'),
            '8': _uncategorised('8', type: 'transfer'),
          },
        ),
      ).run({});

      expect(result['ok'], isTrue);
      final uncategorised = result['uncategorised']! as Map<String, Object?>;
      expect(uncategorised['count'], 1);
      expect(uncategorised['transaction_ids'], ['7']);
    });

    test('the uncategorised note carries the same count', () async {
      final result = await _tool(
        'get_attention_items',
        client: fireflyMockClient(
          transactionOverrides: {'7': _uncategorised('7')},
        ),
      ).run({});

      final notes = [
        for (final n in result['notes'] as List) n as Map<String, Object?>,
      ];
      final uncategorisedNote = notes.singleWhere(
        (n) => n['kind'] == 'uncategorised',
      );
      expect(uncategorisedNote['count'], 1);
    });

    test('a jar close to its target is a note', () async {
      final result = await _tool(
        'get_attention_items',
        client: fireflyMockClient(piggyCurrentAmount: '2300.00'),
      ).run({});

      final jar = (result['notes'] as List)
          .cast<Map<String, Object?>>()
          .singleWhere((n) => n['kind'] == 'jar_near_target');
      expect(jar['piggy_bank_id'], '4');
      expect(jar['percent'], 92);
    });

    test('no uncategorised note when every row has a category', () async {
      final result = await _tool(
        'get_attention_items',
        client: fireflyMockClient(),
      ).run({});

      expect((result['uncategorised']! as Map)['count'], 0);
      final notes = [
        for (final n in result['notes'] as List) n as Map<String, Object?>,
      ];
      expect(notes.map((n) => n['kind']), isNot(contains('uncategorised')));
    });
  });

  group('get_attention_items across the ledger', () {
    test('counts uncategorised rows older than the lookback', () async {
      final requested = <Uri>[];
      final result = await _tool(
        'get_attention_items',
        client: fireflyMockClient(
          record: requested,
          transactionOverrides: {'7': _uncategorised('7', date: '2019-03-01')},
        ),
      ).run({});

      final uncategorised = result['uncategorised']! as Map<String, Object?>;
      expect(uncategorised['count'], 1);
      expect(uncategorised['transaction_ids'], ['7']);
      final ledgerRead = requested.singleWhere(
        (uri) => uri.path == '/api/v1/transactions',
      );
      expect(ledgerRead.queryParameters['start'], '1970-01-03');
    });

    test(
      'in_period counts the uncategorised rows dated in the period',
      () async {
        final result = await _tool(
          'get_attention_items',
          client: fireflyMockClient(
            transactionOverrides: {
              '7': _uncategorised('7', date: '2026-01-10'),
              '8': _uncategorised('8', date: '2025-06-01'),
            },
          ),
        ).run({'start_date': '2026-01-01', 'end_date': '2026-01-31'});

        final uncategorised = result['uncategorised']! as Map<String, Object?>;
        expect(uncategorised['count'], 2);
        expect(uncategorised['in_period'], 1);
      },
    );

    test('an open-ended period counts from its start onwards', () async {
      final result = await _tool(
        'get_attention_items',
        client: fireflyMockClient(
          transactionOverrides: {
            '7': _uncategorised('7', date: '2026-01-10'),
            '8': _uncategorised('8', date: '2025-06-01'),
          },
        ),
      ).run({'start_date': '2026-01-01'});

      final uncategorised = result['uncategorised']! as Map<String, Object?>;
      expect(uncategorised['in_period'], 1);
    });

    test('no in_period without a period', () async {
      final result = await _tool(
        'get_attention_items',
        client: fireflyMockClient(
          transactionOverrides: {'7': _uncategorised('7')},
        ),
      ).run({});

      final uncategorised = result['uncategorised']! as Map<String, Object?>;
      expect(uncategorised.containsKey('in_period'), isFalse);
    });

    test('refuses an end date before the start date', () async {
      final result = await _tool(
        'get_attention_items',
        client: fireflyMockClient(),
      ).run({'start_date': '2026-02-01', 'end_date': '2026-01-01'});

      expect(result['code'], 'bad_input');
    });

    test('refuses a start date that is not a date', () async {
      final result = await _tool(
        'get_attention_items',
        client: fireflyMockClient(),
      ).run({'start_date': 'January'});

      expect(result['code'], 'bad_input');
      expect(result['error'], contains('start_date'));
    });
  });

  group('get_liabilities', () {
    test('reports owed, the payoff plan and the debt-free plan', () async {
      final result = await _tool(
        'get_liabilities',
        client: fireflyMockClient(
          liabilityAccounts: liabilityAccountsBody(interest: '12'),
        ),
      ).run({});

      expect(result['ok'], isTrue);
      final rows = (result['liabilities'] as List).cast<Map<String, Object?>>();
      expect(rows, hasLength(1));
      final card = rows.single;
      expect(card['owed'], 120.5);
      expect(card.containsKey('borrowed'), isTrue);
      expect(card.containsKey('paid_back'), isTrue);
      expect(card.containsKey('progress'), isTrue);
      expect((card['interest']! as Map)['monthly_rate'], closeTo(0.01, 1e-9));
      final payoff = card['steady_payoff']! as Map<String, Object?>;
      expect(payoff['months'], isA<int>());
      expect(payoff['months'] as int, greaterThan(0));

      final plan = result['debt_free']! as Map<String, Object?>;
      expect(plan['budget'], plan['suggested_budget']);
      expect(plan['avalanche'], isA<Map<String, Object?>>());
      expect(plan['snowball'], isA<Map<String, Object?>>());
      // One rated debt: both strategies tie, so there is nothing to recommend.
      expect(plan['compares'], isFalse);
      expect(plan['recommended'], isNull);
      expect(plan['unrated_ids'], isEmpty);
    });

    test('a debt without a rate is named and nothing is recommended', () async {
      final result = await _tool(
        'get_liabilities',
        client: fireflyMockClient(liabilityAccounts: liabilityAccountsBody()),
      ).run({});

      final plan = result['debt_free']! as Map<String, Object?>;
      expect(plan['unrated_ids'], isNotEmpty);
      expect(plan['recommended'], isNull);
    });

    test('debts in two currencies share a plan in the primary one', () async {
      Map<String, Object?> loan(
        String id,
        String balance,
        String code,
        String? inPrimary,
      ) => {
        'id': id,
        'type': 'accounts',
        'attributes': {
          'name': 'Loan $id',
          'type': 'liabilities',
          'current_balance': balance,
          'pc_current_balance': inPrimary,
          'currency_symbol': code,
          'currency_code': code,
          'liability_type': 'loan',
          'liability_direction': 'credit',
          'interest': '12',
          'interest_period': 'yearly',
        },
      };
      Future<Map<String, Object?>> planFor(List<Object?> loans) async {
        final result = await _tool(
          'get_liabilities',
          client: fireflyMockClient(
            liabilityAccounts: {
              'data': loans,
              'meta': {
                'pagination': {'total_pages': 1},
              },
            },
          ),
        ).run({});
        return result['debt_free']! as Map<String, Object?>;
      }

      final mixed = await planFor([
        loan('6', '-1000.00', 'EUR', '-1000.00'),
        loan('7', '-10000.00', 'SEK', '-900.00'),
        loan('8', '-5000.00', 'TWD', null),
      ]);
      final inEuro = await planFor([
        loan('6', '-1000.00', 'EUR', null),
        loan('7', '-900.00', 'EUR', null),
      ]);

      expect(mixed['currency'], 'EUR');
      expect(mixed['currencies_left_out'], ['TWD']);
      expect(mixed['budget'], inEuro['budget']);
      expect(mixed['avalanche'], inEuro['avalanche']);
      expect(inEuro.containsKey('currencies_left_out'), isFalse);
    });

    test('a budget given runs the debt-free plan on it', () async {
      final result = await _tool(
        'get_liabilities',
        client: fireflyMockClient(
          liabilityAccounts: liabilityAccountsBody(interest: '12'),
        ),
      ).run({'budget': 500});

      expect((result['debt_free']! as Map)['budget'], 500);
    });

    test('a loan with no rate has no payoff to plan', () async {
      final result = await _tool(
        'get_liabilities',
        client: fireflyMockClient(),
      ).run({});

      final card = (result['liabilities'] as List).single as Map;
      expect(card['interest'], isNull);
      expect(card['steady_payoff'], isNull);
    });

    test('refuses a negative budget', () async {
      final result = await _tool(
        'get_liabilities',
        client: fireflyMockClient(),
      ).run({'budget': -1});

      expect(result['code'], 'bad_input');
    });
  });

  group('get_month_review', () {
    test('a statement balance that matches the ledger is a match', () async {
      final result =
          await _tool('get_month_review', client: fireflyMockClient()).run({
            'month': '2026-01',
            'statement_balances': {'5': '2500.00'},
          });

      expect(result['ok'], isTrue);
      expect(result['month'], '2026-01');
      final bank = result['bank']! as Map<String, Object?>;
      final checking = (bank['accounts'] as List)
          .cast<Map<String, Object?>>()
          .singleWhere((a) => a['id'] == '5');
      expect(checking['result'], 'match');
      expect(checking['expected'], 2500);
    });

    test('a statement balance that differs is attention', () async {
      final result =
          await _tool('get_month_review', client: fireflyMockClient()).run({
            'month': '2026-01',
            'statement_balances': {'5': '1.00'},
          });

      expect((result['bank']! as Map)['state'], 'attention');
    });

    test('a statement balance that is not a number is unread', () async {
      final result =
          await _tool('get_month_review', client: fireflyMockClient()).run({
            'month': '2026-01',
            'statement_balances': {'5': 'abc'},
          });

      final checking = ((result['bank']! as Map)['accounts'] as List)
          .cast<Map<String, Object?>>()
          .singleWhere((a) => a['id'] == '5');
      expect(checking['result'], 'invalid_input');
    });

    test('lists spending far above the usual by transaction', () async {
      final result = await _tool(
        'get_month_review',
        client: fireflyMockClient(
          transactionOverrides: {
            for (final m in [9, 10, 11])
              'gym-$m': transactionItem(
                id: 'gym-$m',
                date: '2025-${m.toString().padLeft(2, '0')}-05',
                amount: '30.00',
                destinationName: 'Gym',
              ),
            'gym-big': transactionItem(
              id: 'gym-big',
              date: '2026-01-05',
              amount: '400.00',
              destinationName: 'Gym',
            ),
          },
        ),
      ).run({'month': '2026-01'});

      final unusual = result['unusual']! as Map<String, Object?>;
      final items = (unusual['items'] as List).cast<Map<String, Object?>>();
      final gym = items.singleWhere((i) => i['transaction_id'] == 'gym-big');
      expect(gym['payee'], 'Gym');
      expect(gym['usual'], 30);
    });

    test('a bank check with no statement balance is pending', () async {
      final result = await _tool(
        'get_month_review',
        client: fireflyMockClient(),
      ).run({'month': '2026-01'});

      expect((result['bank']! as Map)['state'], 'pending');
    });

    test('lists the uncategorised rows of the month by id', () async {
      final result = await _tool(
        'get_month_review',
        client: fireflyMockClient(
          transactionOverrides: {
            '7': _uncategorised('7', date: '2026-01-10'),
            '8': _uncategorised('8', date: '2026-02-10'),
          },
        ),
      ).run({'month': '2026-01'});

      final uncategorised = result['uncategorised']! as Map<String, Object?>;
      expect(uncategorised['state'], 'attention');
      expect(uncategorised['transaction_ids'], ['7']);
    });

    test('reports the budget outcome for the month', () async {
      final result = await _tool(
        'get_month_review',
        client: fireflyMockClient(),
      ).run({'month': '2026-01'});

      final budgets = result['budgets']! as Map<String, Object?>;
      expect(budgets['state'], isNot('pending'));
      expect(budgets['counted'], isA<int>());
    });

    test('refuses a month that is not YYYY-MM', () async {
      final result = await _tool(
        'get_month_review',
        client: fireflyMockClient(),
      ).run({'month': 'January'});

      expect(result['code'], 'bad_input');
    });
  });

  group('get_cash_forecast', () {
    String inDays(int days) {
      final day = DateTime.now().add(Duration(days: days));
      return '${day.year.toString().padLeft(4, '0')}-'
          '${day.month.toString().padLeft(2, '0')}-'
          '${day.day.toString().padLeft(2, '0')}';
    }

    // Checking holds 2500. A rent written five days ahead takes more than that.
    MockClient shortAhead() => fireflyMockClient(
      transactionOverrides: {
        '90': transactionItem(
          id: '90',
          date: inDays(5),
          amount: '9000.00',
          description: 'Rent ahead',
          sourceId: '5',
          sourceName: 'Checking',
          destinationName: 'Landlord',
        ),
      },
    );

    test('names the top-up an account needs and the day it is due', () async {
      final result = await _tool(
        'get_cash_forecast',
        client: shortAhead(),
      ).run({'account_id': '5'});

      expect(result['ok'], isTrue);
      final account = (result['accounts'] as List).single as Map;
      final rent = (account['movements'] as List).cast<Map>().firstWhere(
        (m) => m['description'] == 'Rent ahead',
      );
      expect(rent['amount'], -9000);
      final topUp = account['top_up'] as Map;
      expect(topUp['amount'], closeTo(-(account['low_balance'] as num), 1e-9));
      expect(topUp['amount'] as num, greaterThan(0));
      expect(
        (topUp['before'] as String).compareTo(inDays(5)),
        lessThanOrEqualTo(0),
      );
      expect([
        for (final c in topUp['causes'] as List) (c as Map)['description'],
      ], contains('Rent ahead'));
    });

    test('a floor no account reaches leaves nothing to top up', () async {
      final result = await _tool(
        'get_cash_forecast',
        client: fireflyMockClient(),
      ).run({'floor': -1000000});

      for (final account in result['accounts'] as List) {
        expect((account as Map)['top_up'], isNull);
      }
    });

    test(
      'a card or unknown account is refused, as are days out of range',
      () async {
        final tool = _tool('get_cash_forecast', client: fireflyMockClient());

        expect((await tool.run({'account_id': '6'}))['code'], 'bad_input');
        expect((await tool.run({'days': 0}))['code'], 'bad_input');
      },
    );

    test('the attention items carry the same top-up as a note', () async {
      final result = await _tool(
        'get_attention_items',
        client: shortAhead(),
      ).run({});

      final note = (result['notes'] as List).cast<Map>().firstWhere(
        (n) => n['kind'] == 'top_up',
      );
      expect(note['account_id'], '5');
      expect(note['amount'] as num, greaterThan(0));
    });
  });
}
