import 'package:fireraccoon/models/people_models.dart';
import 'package:fireraccoon/utils/household_split.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fireraccoon_engine/models/account.dart';
import 'package:fireraccoon_engine/models/transaction.dart';

Person _person(String id) => Person(
  id: id,
  name: id,
  colorValue: 0xFF000000,
  createdAtIso: '2026-01-01T00:00:00.000Z',
);

AccountOwnershipConfig _config({
  required List<String> people,
  Map<String, Map<String, double>> owners = const {},
  HouseholdSplitConfig household = const HouseholdSplitConfig(),
}) {
  return AccountOwnershipConfig(
    people: [for (final id in people) _person(id)],
    accountOwnerships: {
      for (final entry in owners.entries)
        entry.key: AccountOwnership(
          accountId: entry.key,
          personShares: entry.value,
        ),
    },
    household: household,
  );
}

Transaction _tx({
  required String id,
  String type = 'withdrawal',
  required double amount,
  String? sourceId,
  String? destinationId,
  List<String> tags = const [],
  DateTime? date,
  String description = 'Groceries',
}) {
  return Transaction(
    id: id,
    type: type,
    date: date ?? DateTime(2026, 3, 10),
    amount: amount,
    description: description,
    sourceName: sourceId ?? '',
    destinationName: destinationId ?? '',
    categoryName: '',
    currencySymbol: 'kr',
    currencyCode: 'SEK',
    sourceId: sourceId,
    destinationId: destinationId,
    tags: tags,
  );
}

Account _account(String id, {String type = 'asset'}) => Account(
  id: id,
  name: id,
  type: type,
  role: 'defaultAsset',
  currentBalance: 0,
  currencySymbol: 'kr',
  currencyCode: 'SEK',
);

void main() {
  group('splitWholeKr', () {
    test('divides evenly when the weights are equal', () {
      expect(splitWholeKr(1000, {'a': 1, 'b': 1}), {'a': 500, 'b': 500});
    });

    test(
      'hands the leftover kr to the largest fraction, ties to the smaller key',
      () {
        expect(splitWholeKr(100, {'b': 1, 'a': 1, 'c': 1}), {
          'a': 34,
          'b': 33,
          'c': 33,
        });
      },
    );

    test('follows uneven weights, 60/40 of 1000 kr', () {
      expect(splitWholeKr(1000, {'a': 60, 'b': 40}), {'a': 600, 'b': 400});
    });

    test('shares add to the total whatever the weights', () {
      final shares = splitWholeKr(10, {'a': 0.37, 'b': 0.41, 'c': 0.22});
      expect(shares.values.reduce((a, b) => a + b), 10);
      expect(shares, {'a': 4, 'b': 4, 'c': 2});
    });

    test('gives nothing to a zero or negative weight', () {
      expect(splitWholeKr(90, {'a': 1, 'b': 0, 'c': -2, 'd': 2}), {
        'a': 30,
        'b': 0,
        'c': 0,
        'd': 60,
      });
    });

    test('returns zeros when the total or every weight is zero', () {
      expect(splitWholeKr(0, {'a': 1, 'b': 1}), {'a': 0, 'b': 0});
      expect(splitWholeKr(50, {'a': 0, 'b': 0}), {'a': 0, 'b': 0});
      expect(splitWholeKr(-50, {'a': 1}), {'a': 0});
    });
  });

  group('householdWeights and normalizeHouseholdWeights', () {
    test('everyone weighs the same without a configured ratio', () {
      final config = _config(people: ['a', 'b']);
      expect(householdWeights(config), {'a': 1.0, 'b': 1.0});
    });

    test('a person without a configured weight carries no share', () {
      final config = _config(
        people: ['a', 'b', 'c'],
        household: const HouseholdSplitConfig(weights: {'a': 60, 'b': 40}),
      );
      expect(householdWeights(config), {'a': 60.0, 'b': 40.0, 'c': 0.0});
    });

    test('weights that all agree are stored as no ratio', () {
      expect(normalizeHouseholdWeights({'a': 2, 'b': 2}), isEmpty);
      expect(normalizeHouseholdWeights({}), isEmpty);
    });

    test('uneven or zero weights are kept', () {
      expect(normalizeHouseholdWeights({'a': 60, 'b': 40}), {'a': 60, 'b': 40});
      expect(normalizeHouseholdWeights({'a': 0, 'b': 0}), {'a': 0, 'b': 0});
    });
  });

  group('Transfer', () {
    test('compares by value', () {
      const transfer = Transfer(fromId: 'a', toId: 'b', amountKr: 5);
      const same = Transfer(fromId: 'a', toId: 'b', amountKr: 5);
      const other = Transfer(fromId: 'b', toId: 'a', amountKr: 5);
      expect(transfer == same, isTrue);
      expect(transfer.hashCode, same.hashCode);
      expect(transfer == other, isFalse);
    });
  });

  group('settlementPlan ordering', () {
    test('the largest debtor and creditor are matched first', () {
      expect(settlementPlan({'a': 300, 'b': 100, 'c': -150, 'd': -250}), [
        const Transfer(fromId: 'd', toId: 'a', amountKr: 250),
        const Transfer(fromId: 'c', toId: 'a', amountKr: 50),
        const Transfer(fromId: 'c', toId: 'b', amountKr: 100),
      ]);
    });

    test('equal amounts are ordered by person id', () {
      expect(settlementPlan({'z': -40, 'y': -40, 'x': 80}), [
        const Transfer(fromId: 'y', toId: 'x', amountKr: 40),
        const Transfer(fromId: 'z', toId: 'x', amountKr: 40),
      ]);
    });
  });

  group('wholeKr', () {
    test('rounds to the nearest whole kr', () {
      expect(wholeKr(123.4), 123);
      expect(wholeKr(123.5), 124);
    });
  });

  group('sharedExpenses', () {
    test('a withdrawal tagged shared is an expense, split equally', () {
      final config = _config(
        people: ['a', 'b'],
        owners: {
          'joint': {'a': 0.5, 'b': 0.5},
        },
      );
      final expenses = sharedExpenses(
        transactions: [
          _tx(id: '1', amount: 300, sourceId: 'mine', tags: ['Shared']),
        ],
        config: config,
      );
      expect(expenses, hasLength(1));
      expect(expenses.single.amountKr, 300);
      expect(expenses.single.shareOf, {'a': 150, 'b': 150});
      expect(expenses.single.hasPayer, isFalse);
    });

    test('a withdrawal from a shared account counts without a tag', () {
      final config = _config(
        people: ['a', 'b'],
        owners: {
          'joint': {'a': 0.5, 'b': 0.5},
        },
      );
      final expenses = sharedExpenses(
        transactions: [_tx(id: '1', amount: 200, sourceId: 'joint')],
        config: config,
      );
      expect(expenses.single.paidBy, {'a': 100, 'b': 100});
    });

    test('a withdrawal from a single-owner account needs the tag', () {
      final config = _config(
        people: ['a', 'b'],
        owners: {
          'solo': {'a': 1.0},
        },
      );
      final transactions = [_tx(id: '1', amount: 50, sourceId: 'solo')];
      expect(
        sharedExpenses(transactions: transactions, config: config),
        isEmpty,
      );
    });

    test('the tag is matched without regard to case or spacing', () {
      final config = _config(people: ['a', 'b']);
      final expenses = sharedExpenses(
        transactions: [
          _tx(id: '1', amount: 10, tags: [' SHARED ']),
          _tx(id: '2', amount: 10, tags: ['other']),
        ],
        config: config,
      );
      expect(expenses.map((e) => e.id), ['1']);
    });

    test('a custom shared tag replaces the default', () {
      final config = _config(
        people: ['a', 'b'],
        household: const HouseholdSplitConfig(sharedTag: 'household'),
      );
      final expenses = sharedExpenses(
        transactions: [
          _tx(id: '1', amount: 10, tags: ['shared']),
          _tx(id: '2', amount: 10, tags: ['household']),
        ],
        config: config,
      );
      expect(expenses.map((e) => e.id), ['2']);
    });

    test('transfers and deposits are never expenses', () {
      final config = _config(
        people: ['a', 'b'],
        owners: {
          'joint': {'a': 0.5, 'b': 0.5},
        },
      );
      final expenses = sharedExpenses(
        transactions: [
          _tx(
            id: '1',
            type: 'transfer',
            amount: 10,
            sourceId: 'joint',
            tags: ['shared'],
          ),
          _tx(id: '2', type: 'deposit', amount: 10, sourceId: 'joint'),
        ],
        config: config,
      );
      expect(expenses, isEmpty);
    });

    test('multiple payers pay by their share of the account', () {
      final config = _config(
        people: ['a', 'b', 'c'],
        owners: {
          'joint': {'a': 60, 'b': 40},
        },
      );
      final expenses = sharedExpenses(
        transactions: [_tx(id: '1', amount: 1000, sourceId: 'joint')],
        config: config,
      );
      expect(expenses.single.paidBy, {'a': 600, 'b': 400});
      expect(expenses.single.shareOf, {'a': 334, 'b': 333, 'c': 333});
      expect(expenses.single.shareOf.values.reduce((x, y) => x + y), 1000);
    });

    test('owners outside the household do not pay', () {
      final config = _config(
        people: ['a', 'b'],
        owners: {
          'joint': {'a': 0.5, 'stranger': 0.5},
        },
      );
      final expenses = sharedExpenses(
        transactions: [
          _tx(id: '1', amount: 100, sourceId: 'joint', tags: ['shared']),
        ],
        config: config,
      );
      expect(expenses.single.paidBy, {'a': 100});
    });

    test('a tagged expense with no owner is listed without a payer', () {
      final config = _config(people: ['a', 'b']);
      final expenses = sharedExpenses(
        transactions: [
          _tx(id: '1', amount: 100, tags: ['shared']),
        ],
        config: config,
      );
      expect(expenses.single.hasPayer, isFalse);
    });

    test('amounts are cut to whole kr', () {
      final config = _config(people: ['a', 'b']);
      final expenses = sharedExpenses(
        transactions: [
          _tx(id: '1', amount: 99.6, tags: ['shared']),
        ],
        config: config,
      );
      expect(expenses.single.amountKr, 100);
      expect(expenses.single.shareOf.values.reduce((x, y) => x + y), 100);
    });
  });

  group('settlements', () {
    test('a settlement transfer between two members is recorded', () {
      final config = _config(
        people: ['a', 'b'],
        owners: {
          'acc-a': {'a': 1.0},
          'acc-b': {'b': 1.0},
        },
      );
      final result = settlements(
        transactions: [
          _tx(
            id: 's1',
            type: 'transfer',
            amount: 500,
            sourceId: 'acc-a',
            destinationId: 'acc-b',
            tags: [kSettlementTag],
          ),
        ],
        config: config,
      );
      expect(result.single.fromId, 'a');
      expect(result.single.toId, 'b');
      expect(result.single.amountKr, 500);
    });

    test(
      'untagged transfers, self transfers and unknown accounts are ignored',
      () {
        final config = _config(
          people: ['a', 'b'],
          owners: {
            'acc-a': {'a': 1.0},
            'acc-a2': {'a': 1.0},
          },
        );
        final result = settlements(
          transactions: [
            _tx(
              id: '1',
              type: 'transfer',
              amount: 5,
              sourceId: 'acc-a',
              destinationId: 'acc-b',
            ),
            _tx(
              id: '2',
              type: 'transfer',
              amount: 5,
              sourceId: 'acc-a',
              destinationId: 'acc-a2',
              tags: [kSettlementTag],
            ),
            _tx(
              id: '3',
              type: 'transfer',
              amount: 5,
              sourceId: 'nowhere',
              destinationId: 'acc-a',
              tags: [kSettlementTag],
            ),
          ],
          config: config,
        );
        expect(result, isEmpty);
      },
    );
  });

  group('netPositions and settlementPlan', () {
    test('two people, one paid: the other owes half', () {
      final config = _config(
        people: ['a', 'b'],
        owners: {
          'acc-a': {'a': 1.0},
        },
      );
      final expenses = sharedExpenses(
        transactions: [
          _tx(id: '1', amount: 1000, sourceId: 'acc-a', tags: ['shared']),
        ],
        config: config,
      );
      final net = netPositions(
        expenses: expenses,
        settled: const [],
        personIds: ['a', 'b'],
      );
      expect(net, {'a': 500, 'b': -500});
      expect(settlementPlan(net), [
        const Transfer(fromId: 'b', toId: 'a', amountKr: 500),
      ]);
    });

    test('uneven 60/40 ratio decides what each person owes', () {
      final config = _config(
        people: ['a', 'b'],
        owners: {
          'acc-a': {'a': 1.0},
        },
        household: const HouseholdSplitConfig(weights: {'a': 60, 'b': 40}),
      );
      final expenses = sharedExpenses(
        transactions: [
          _tx(id: '1', amount: 1000, sourceId: 'acc-a', tags: ['shared']),
        ],
        config: config,
      );
      final net = netPositions(
        expenses: expenses,
        settled: const [],
        personIds: ['a', 'b'],
      );
      expect(net, {'a': 400, 'b': -400});
    });

    test('settlements reduce what is owed until the plan is empty', () {
      final config = _config(
        people: ['a', 'b'],
        owners: {
          'acc-a': {'a': 1.0},
          'acc-b': {'b': 1.0},
        },
      );
      final expenses = sharedExpenses(
        transactions: [
          _tx(id: '1', amount: 1000, sourceId: 'acc-a', tags: ['shared']),
        ],
        config: config,
      );
      final partial = [
        Settlement(
          id: 's1',
          date: DateTime(2026, 3, 9),
          fromId: 'b',
          toId: 'a',
          amountKr: 200,
        ),
      ];
      final afterPartial = netPositions(
        expenses: expenses,
        settled: partial,
        personIds: ['a', 'b'],
      );
      expect(settlementPlan(afterPartial), [
        const Transfer(fromId: 'b', toId: 'a', amountKr: 300),
      ]);

      final full = [
        ...partial,
        Settlement(
          id: 's2',
          date: DateTime(2026, 3, 9),
          fromId: 'b',
          toId: 'a',
          amountKr: 300,
        ),
      ];
      final afterFull = netPositions(
        expenses: expenses,
        settled: full,
        personIds: ['a', 'b'],
      );
      expect(afterFull, {'a': 0, 'b': 0});
      expect(settlementPlan(afterFull), isEmpty);
    });

    test('three people with several payers settle in few payments', () {
      final config = _config(
        people: ['a', 'b', 'c'],
        owners: {
          'acc-a': {'a': 1.0},
          'acc-b': {'b': 1.0},
        },
      );
      final expenses = sharedExpenses(
        transactions: [
          _tx(id: '1', amount: 300, sourceId: 'acc-a', tags: ['shared']),
          _tx(id: '2', amount: 600, sourceId: 'acc-b', tags: ['shared']),
        ],
        config: config,
      );
      final net = netPositions(
        expenses: expenses,
        settled: const [],
        personIds: ['a', 'b', 'c'],
      );
      expect(net, {'a': 0, 'b': 300, 'c': -300});
      expect(settlementPlan(net), [
        const Transfer(fromId: 'c', toId: 'b', amountKr: 300),
      ]);
      expect(net.values.reduce((x, y) => x + y), 0);
    });

    test('expenses without a payer do not move the positions', () {
      final config = _config(people: ['a', 'b']);
      final expenses = sharedExpenses(
        transactions: [
          _tx(id: '1', amount: 100, tags: ['shared']),
        ],
        config: config,
      );
      expect(
        netPositions(
          expenses: expenses,
          settled: const [],
          personIds: ['a', 'b'],
        ),
        {'a': 0, 'b': 0},
      );
    });

    test('a settlement with a person outside the household is dropped', () {
      final net = netPositions(
        expenses: const [],
        settled: [
          Settlement(
            id: 's',
            date: DateTime(2026, 3, 9),
            fromId: 'a',
            toId: 'x',
            amountKr: 90,
          ),
        ],
        personIds: ['a', 'b'],
      );
      expect(net, {'a': 0, 'b': 0});
    });
  });

  group('canViewExpense', () {
    final config = _config(
      people: ['a', 'b'],
      owners: {
        'acc-a': {'a': 1.0},
      },
    );
    final expense = SharedExpense(
      id: '1',
      date: DateTime(2026, 3, 1),
      description: 'x',
      amountKr: 10,
      sourceAccountId: 'acc-a',
      paidBy: const {'a': 10},
      shareOf: const {'a': 5, 'b': 5},
    );

    test('the owner of the paying account sees it', () {
      expect(
        canViewExpense(expense: expense, config: config, viewerId: 'a'),
        isTrue,
      );
    });

    test('someone with no share in the paying account does not', () {
      expect(
        canViewExpense(expense: expense, config: config, viewerId: 'b'),
        isFalse,
      );
    });

    test('an unowned account is visible to everyone', () {
      final unowned = SharedExpense(
        id: '2',
        date: DateTime(2026, 3, 1),
        description: 'x',
        amountKr: 10,
        sourceAccountId: 'open',
        paidBy: const {},
        shareOf: const {'a': 5, 'b': 5},
      );
      expect(
        canViewExpense(expense: unowned, config: config, viewerId: 'b'),
        isTrue,
      );
    });

    test('with no viewer everything is visible', () {
      expect(
        canViewExpense(expense: expense, config: config, viewerId: null),
        isTrue,
      );
    });
  });

  group('householdSplitFor', () {
    final config = _config(
      people: ['a', 'b'],
      owners: {
        'acc-a': {'a': 1.0},
        'acc-b': {'b': 1.0},
        'joint': {'a': 0.5, 'b': 0.5},
      },
    );

    test('lists only the month and only what the viewer may see', () {
      final split = householdSplitFor(
        transactions: [
          _tx(
            id: 'march-a',
            amount: 100,
            sourceId: 'acc-a',
            tags: ['shared'],
            date: DateTime(2026, 3, 2),
          ),
          _tx(
            id: 'march-b',
            amount: 200,
            sourceId: 'acc-b',
            tags: ['shared'],
            date: DateTime(2026, 3, 20),
          ),
          _tx(
            id: 'feb',
            amount: 300,
            sourceId: 'acc-a',
            tags: ['shared'],
            date: DateTime(2026, 2, 28),
          ),
        ],
        config: config,
        year: 2026,
        month: 3,
        viewerId: 'a',
      );
      expect(split.monthExpenses.map((e) => e.id), ['march-a']);
      expect(split.monthExpenses.map((e) => e.id), isNot(contains('march-b')));
    });

    test('monthly totals and outstanding balance ignore the viewer', () {
      final split = householdSplitFor(
        transactions: [
          _tx(
            id: 'x',
            amount: 100,
            sourceId: 'acc-a',
            tags: ['shared'],
            date: DateTime(2026, 3, 2),
          ),
          _tx(
            id: 'y',
            amount: 200,
            sourceId: 'acc-b',
            tags: ['shared'],
            date: DateTime(2026, 3, 20),
          ),
        ],
        config: config,
        year: 2026,
        month: 3,
        viewerId: 'b',
      );
      expect(split.monthPaidKr, {'a': 100, 'b': 200});
      expect(split.monthShareKr, {'a': 150, 'b': 150});
      expect(split.outstanding, [
        const Transfer(fromId: 'a', toId: 'b', amountKr: 50),
      ]);
    });

    test('a null viewer sees every expense of the month', () {
      final split = householdSplitFor(
        transactions: [
          _tx(
            id: 'x',
            amount: 100,
            sourceId: 'acc-a',
            tags: ['shared'],
            date: DateTime(2026, 3, 2),
          ),
        ],
        config: config,
        year: 2026,
        month: 3,
        viewerId: null,
      );
      expect(split.monthExpenses, hasLength(1));
    });

    test('settlements clear the outstanding balance', () {
      final split = householdSplitFor(
        transactions: [
          _tx(
            id: 'x',
            amount: 100,
            sourceId: 'acc-a',
            tags: ['shared'],
            date: DateTime(2026, 3, 2),
          ),
          _tx(
            id: 's',
            type: 'transfer',
            amount: 50,
            sourceId: 'acc-b',
            destinationId: 'acc-a',
            tags: [kSettlementTag],
            date: DateTime(2026, 3, 9),
          ),
        ],
        config: config,
        year: 2026,
        month: 3,
        viewerId: 'a',
      );
      expect(split.outstanding, isEmpty);
    });
  });

  group('settlementAccountFor', () {
    test('picks the asset account the person holds the largest share of', () {
      final config = _config(
        people: ['a', 'b'],
        owners: {
          'small': {'a': 0.2, 'b': 0.8},
          'big': {'a': 0.8, 'b': 0.2},
          'card': {'a': 1.0},
        },
      );
      final accounts = [
        _account('small'),
        _account('big'),
        _account('card', type: 'liability'),
        _account('unowned'),
      ];
      expect(
        settlementAccountFor(
          personId: 'a',
          config: config,
          accounts: accounts,
        )?.id,
        'big',
      );
    });

    test('is null when the person owns no asset account', () {
      final config = _config(people: ['a', 'b']);
      expect(
        settlementAccountFor(
          personId: 'a',
          config: config,
          accounts: [_account('open')],
        ),
        isNull,
      );
    });
  });

  group('settlementTransaction', () {
    test('books a tagged transfer between the two accounts', () {
      final transaction = settlementTransaction(
        transfer: const Transfer(fromId: 'a', toId: 'b', amountKr: 1240),
        from: _account('acc-a'),
        to: _account('acc-b'),
        date: DateTime(2026, 4, 1),
        description: 'Settle up',
      );
      expect(transaction.type, 'transfer');
      expect(transaction.amount, 1240);
      expect(transaction.sourceId, 'acc-a');
      expect(transaction.destinationId, 'acc-b');
      expect(transaction.tags, [kSettlementTag]);
      expect(transaction.currencyCode, 'SEK');
    });
  });

  test('a shared cost abroad counts at what it cost at home', () {
    Transaction abroad({double? foreign}) => Transaction(
      id: '1',
      type: 'withdrawal',
      date: DateTime(2026, 3, 4),
      amount: 90,
      description: 'Hotel',
      sourceName: 'Card',
      destinationName: 'Hotel',
      categoryName: '',
      currencySymbol: '€',
      currencyCode: 'EUR',
      foreignAmount: foreign,
      foreignCurrencyCode: foreign == null ? null : 'SEK',
      tags: const ['shared'],
    );
    final left = <String>[];
    final counted = sharedExpenses(
      transactions: [abroad(foreign: 1000), abroad()],
      config: const AccountOwnershipConfig(),
      currencyCode: 'SEK',
      onOther: (row) => left.add(row.id),
    );
    expect([for (final expense in counted) expense.amountKr], [1000]);
    expect(left, ['1']);
  });
}
