import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

Transaction _tx({
  required String type,
  required DateTime date,
  double amount = 100,
  String payee = 'Shop',
  String category = 'Food',
  String source = 'Checking',
  String destination = 'Shop',
}) {
  return Transaction(
    id: '$type-$payee-$amount-${date.toIso8601String()}',
    type: type,
    date: date,
    amount: amount,
    description: 'Test',
    sourceName: source,
    destinationName: destination,
    categoryName: category,
    currencySymbol: 'kr',
    currencyCode: 'SEK',
    sourceId: source,
    destinationId: destination,
  );
}

Account _account(String name, double balance, {String type = 'asset'}) {
  return Account(
    id: name,
    name: name,
    type: type,
    role: 'defaultAsset',
    currentBalance: balance,
    currencySymbol: 'kr',
    currencyCode: 'SEK',
  );
}

Transaction _withdrawal(
  DateTime date,
  double amount, {
  String payee = 'Shop',
}) => _tx(
  type: 'withdrawal',
  date: date,
  amount: amount,
  payee: payee,
  destination: payee,
);

void main() {
  final november = DateTime(2026, 11);

  group('unusualSpending', () {
    // Three earlier payments to Shop with a median of 100.
    final priorShop = [
      _withdrawal(DateTime(2026, 8, 3), 90),
      _withdrawal(DateTime(2026, 9, 3), 100),
      _withdrawal(DateTime(2026, 10, 3), 110),
    ];

    test('flags a spend at twice its payee usual and beyond the floor', () {
      final flagged = unusualSpending([
        ...priorShop,
        _withdrawal(DateTime(2026, 11, 12), 260),
      ], november);

      expect(flagged, hasLength(1));
      expect(flagged.single.transaction.amount, 260);
      expect(flagged.single.usual, 100);
    });

    test('does not flag a spend under twice the usual', () {
      final flagged = unusualSpending([
        ...priorShop,
        _withdrawal(DateTime(2026, 11, 12), 199),
      ], november);

      expect(flagged, isEmpty);
    });

    test('does not flag a double that is under the absolute floor', () {
      final cheap = [
        _withdrawal(DateTime(2026, 8, 3), 8),
        _withdrawal(DateTime(2026, 9, 3), 8),
        _withdrawal(DateTime(2026, 10, 3), 8),
        _withdrawal(DateTime(2026, 11, 3), 20),
      ];

      expect(unusualSpending(cheap, november), isEmpty);
    });

    test('a payee with fewer than three earlier payments has no usual', () {
      final flagged = unusualSpending([
        _withdrawal(DateTime(2026, 9, 3), 100),
        _withdrawal(DateTime(2026, 10, 3), 100),
        _withdrawal(DateTime(2026, 11, 12), 900),
      ], november);

      expect(flagged, isEmpty);
    });

    test('the usual reads only the twelve months before the month', () {
      final flagged = unusualSpending([
        _withdrawal(DateTime(2025, 10, 3), 10),
        _withdrawal(DateTime(2025, 11, 3), 10),
        _withdrawal(DateTime(2025, 12, 3), 10),
        _withdrawal(DateTime(2026, 11, 12), 900),
      ], november);

      expect(flagged, isEmpty);
    });

    test('earlier payments in the same month do not set the usual', () {
      final flagged = unusualSpending([
        _withdrawal(DateTime(2026, 11, 1), 100),
        _withdrawal(DateTime(2026, 11, 2), 100),
        _withdrawal(DateTime(2026, 11, 3), 100),
        _withdrawal(DateTime(2026, 11, 12), 900),
      ], november);

      expect(flagged, isEmpty);
    });

    test('only withdrawals to the same payee are compared', () {
      final flagged = unusualSpending([
        ...priorShop,
        _withdrawal(DateTime(2026, 11, 12), 260, payee: 'Other'),
        _tx(
          type: 'deposit',
          date: DateTime(2026, 11, 12),
          amount: 900,
          destination: 'Shop',
        ),
      ], november);

      expect(flagged, isEmpty);
    });

    test('lists the biggest flagged spend first', () {
      final flagged = unusualSpending([
        ...priorShop,
        _withdrawal(DateTime(2026, 11, 12), 300),
        _withdrawal(DateTime(2026, 11, 20), 500),
      ], november);

      expect(flagged.map((f) => f.transaction.amount), [500, 300]);
    });
  });

  group('uncategorisedInMonth', () {
    test('counts withdrawals and deposits in the month without a category', () {
      final found = uncategorisedInMonth([
        _tx(type: 'withdrawal', date: DateTime(2026, 11, 2), category: ''),
        _tx(type: 'deposit', date: DateTime(2026, 11, 3), category: ''),
        _tx(type: 'withdrawal', date: DateTime(2026, 11, 4)),
        _tx(type: 'transfer', date: DateTime(2026, 11, 5), category: ''),
        _tx(type: 'withdrawal', date: DateTime(2026, 10, 31), category: ''),
        _tx(type: 'withdrawal', date: DateTime(2026, 12, 1), category: ''),
      ], november);

      expect(found, hasLength(2));
      expect(found.map((t) => t.date.day), [2, 3]);
    });
  });

  group('budgetOutcome', () {
    test('splits budgets with a limit into on track and over', () {
      final outcome = budgetOutcome(const [
        BudgetPeriodMetrics(spent: 40, periodLimit: 100),
        BudgetPeriodMetrics(spent: 100, periodLimit: 100),
        BudgetPeriodMetrics(spent: 130, periodLimit: 100),
        BudgetPeriodMetrics(spent: 25, periodLimit: 0),
      ]);

      expect(outcome.onTrack, 2);
      expect(outcome.over, 1);
      expect(outcome.counted, 3);
    });
  });

  group('net worth over the month', () {
    // Checking holds 1000 today; the month's deposit and transfer and the
    // following month's withdrawal are all taken back to reach its figures.
    final accounts = [_account('Checking', 1000), _account('Savings', 500)];
    final transactions = [
      _tx(
        type: 'deposit',
        date: DateTime(2026, 11, 15),
        amount: 200,
        source: 'Salary',
        destination: 'Checking',
      ),
      _tx(
        type: 'transfer',
        date: DateTime(2026, 11, 20),
        amount: 50,
        source: 'Checking',
        destination: 'Savings',
      ),
      _tx(
        type: 'withdrawal',
        date: DateTime(2026, 12, 2),
        amount: 100,
        source: 'Checking',
        destination: 'Groceries',
      ),
    ];

    test(
      'the change is the figure at month end less the figure at its start',
      () {
        expect(netWorthChangeInMonth(accounts, transactions, november), 200);
      },
    );

    test('a transfer between own accounts leaves net worth where it was', () {
      final onlyTransfer = [
        _tx(
          type: 'transfer',
          date: DateTime(2026, 11, 20),
          amount: 50,
          source: 'Checking',
          destination: 'Savings',
        ),
      ];

      expect(netWorthChangeInMonth(accounts, onlyTransfer, november), 0);
    });

    test('balances at month end leave out what came after it', () {
      expect(balancesAtMonthEnd(accounts, transactions, november), {
        'Checking': 1100,
        'Savings': 500,
      });
    });

    test('accounts as of a day rewind every later transaction', () {
      final asOf = accountsAsOf(accounts, transactions, DateTime(2026, 11, 16));
      final checking = asOf.singleWhere((a) => a.name == 'Checking');

      expect(checking.currentBalance, 1150);
    });
  });

  group('bankMatchStatus', () {
    test('clear when every account agrees', () {
      expect(
        bankMatchStatus(const [
          BalanceCheckMatch(expected: 10, entered: 10),
          BalanceCheckMatch(expected: 20, entered: 20),
        ]),
        ReviewStatus.clear,
      );
    });

    test('clear when there are no accounts to check', () {
      expect(bankMatchStatus(const []), ReviewStatus.clear);
    });

    test('pending while an account is still blank', () {
      expect(
        bankMatchStatus(const [
          BalanceCheckMatch(expected: 10, entered: 10),
          BalanceCheckNoInput(20),
        ]),
        ReviewStatus.pending,
      );
    });

    test('pending while an entry cannot be read as an amount', () {
      expect(
        bankMatchStatus(const [BalanceCheckInvalidInput(20)]),
        ReviewStatus.pending,
      );
    });

    test('attention as soon as one account differs, even beside blanks', () {
      expect(
        bankMatchStatus(const [
          BalanceCheckNoInput(20),
          BalanceCheckMismatch(expected: 10, entered: 12, difference: 2),
        ]),
        ReviewStatus.attention,
      );
    });
  });

  group('row states', () {
    test('a flag count is attention only when there is something flagged', () {
      expect(flagStatus(0), ReviewStatus.clear);
      expect(flagStatus(3), ReviewStatus.attention);
    });

    test('budgets are attention when any ran over', () {
      expect(
        budgetStatus(const BudgetOutcome(onTrack: 4, over: 0)),
        ReviewStatus.clear,
      );
      expect(
        budgetStatus(const BudgetOutcome(onTrack: 4, over: 1)),
        ReviewStatus.attention,
      );
    });

    test('net worth is attention only when it fell', () {
      expect(netWorthStatus(-1), ReviewStatus.attention);
      expect(netWorthStatus(0), ReviewStatus.clear);
      expect(netWorthStatus(10), ReviewStatus.clear);
    });
  });

  test('a month key is year and two-digit month', () {
    expect(monthReviewKey(DateTime(2026, 3, 31)), '2026-03');
    expect(monthReviewKey(DateTime(2026, 11)), '2026-11');
  });

  test('a split purchase counts whole when judging what is unusual', () {
    final line = _withdrawal(DateTime(2026, 11, 3), 100);
    final whole = line.copyWith(splits: [line, line.copyWith(amount: 900)]);

    final flagged = unusualSpending([
      _withdrawal(DateTime(2026, 8, 3), 90),
      _withdrawal(DateTime(2026, 9, 3), 100),
      _withdrawal(DateTime(2026, 10, 3), 110),
      whole,
    ], november);

    expect(flagged.single.transaction, whole);
  });

  test('a row dated ahead is not taken off a balance it is not in', () {
    final accounts = [_account('Checking', 500)];
    final rows = [
      _withdrawal(DateTime(2026, 11, 10), 50),
      _withdrawal(DateTime(2026, 11, 25), 200),
    ];

    final before = accountsAsOf(
      accounts,
      rows,
      DateTime(2026, 11),
      today: DateTime(2026, 11, 15),
    );

    expect(before.single.currentBalance, 550);
  });
}
