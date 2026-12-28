import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

Transaction _tx(String type, double amount, String category, [int month = 11]) {
  return Transaction(
    id: '$type-$category-$amount-$month',
    type: type,
    date: DateTime(2026, month, 5),
    amount: amount,
    description: 'Test',
    sourceName: 'A',
    destinationName: 'B',
    categoryName: category,
    currencySymbol: 'kr',
    currencyCode: 'SEK',
  );
}

Transaction _on(
  DateTime date,
  String type,
  double amount,
  String category, {
  String payee = 'Shop',
}) {
  return Transaction(
    id: '$date-$type-$category-$amount-$payee',
    type: type,
    date: date,
    amount: amount,
    description: 'Test',
    sourceName: type == 'deposit' ? payee : 'Checking',
    destinationName: type == 'withdrawal' ? payee : 'Checking',
    categoryName: category,
    currencySymbol: 'kr',
    currencyCode: 'SEK',
  );
}

final _november = DateRangeBounds(
  start: DateTime(2026, 11, 1),
  end: DateTime(2026, 12, 1),
);

void main() {
  test('both sides balance, with what was kept as a use', () {
    final flow = computeMoneyFlow([
      _tx('deposit', 38400, 'Salary'),
      _tx('deposit', 6200, 'Freelance'),
      _tx('withdrawal', 14900, 'Housing'),
      _tx('withdrawal', 5830, 'Groceries'),
      _tx('transfer', 5000, 'Savings'),
    ], _november);

    expect(flow.totalIn, 44600);
    expect(flow.totalOut, 20730);
    expect(flow.sources.map((s) => s.name), ['Salary', 'Freelance']);
    expect(flow.uses.first.kind, MoneyFlowKind.kept);
    expect(flow.uses.first.amount, 23870);
    double sum(List<MoneyFlowStream> s) => s.fold(0.0, (a, b) => a + b.amount);
    expect(sum(flow.sources), sum(flow.uses));
  });

  test('spending beyond income is drawn from reserves, not left out', () {
    final flow = computeMoneyFlow([
      _tx('deposit', 1000, 'Salary'),
      _tx('withdrawal', 1500, 'Travel'),
    ], _november);

    expect(flow.sources.last.kind, MoneyFlowKind.fromReserves);
    expect(flow.sources.last.amount, 500);
    expect(flow.uses.any((u) => u.kind == MoneyFlowKind.kept), isFalse);
    expect(flow.total, 1500);
  });

  test('small categories fold into one, uncategorized joins them', () {
    final flow = computeMoneyFlow(
      [
        _tx('deposit', 10000, 'Salary'),
        for (var i = 0; i < 9; i++) _tx('withdrawal', 900 - i * 50.0, 'C$i'),
        _tx('withdrawal', 40, ''),
      ],
      _november,
      maxUses: 4,
    );

    final spent = flow.uses.where((u) => u.kind != MoneyFlowKind.kept);
    expect(spent.map((u) => u.kind), [
      MoneyFlowKind.category,
      MoneyFlowKind.category,
      MoneyFlowKind.category,
      MoneyFlowKind.other,
    ]);
    expect(spent.last.amount, closeTo(flow.totalOut - 900 - 850 - 800, 1e-6));
  });

  test('a single leftover keeps its own name', () {
    final flow = computeMoneyFlow(
      [_tx('withdrawal', 300, 'A'), _tx('withdrawal', 200, 'B')],
      _november,
      maxUses: 2,
    );
    expect(flow.uses.map((u) => u.name), ['A', 'B']);
  });

  test('nothing in the period gives an empty flow', () {
    final flow = computeMoneyFlow([_tx('withdrawal', 300, 'A', 10)], _november);
    expect(flow.isEmpty, isTrue);
    expect(flow.sources, isEmpty);
  });

  group('history and comparison', () {
    test('a single month is compared with the five months before it', () {
      final flow = computeMoneyFlow(
        [
          for (var m = 6; m <= 10; m++)
            _on(DateTime(2026, m, 5), 'withdrawal', 1000, 'Groceries'),
          _on(DateTime(2026, 11, 5), 'withdrawal', 1500, 'Groceries'),
          _on(DateTime(2026, 11, 6), 'deposit', 3000, 'Salary'),
        ],
        _november,
        now: DateTime(2026, 12, 5),
      );

      expect(flow.singleMonth, isTrue);
      expect(flow.trendMonths.first, DateTime(2026, 6));
      expect(flow.trendMonths.last, DateTime(2026, 11));
      final groceries = flow.uses.singleWhere((s) => s.name == 'Groceries');
      expect(groceries.trend, [1000, 1000, 1000, 1000, 1000, 1500]);
      expect(groceries.usual, 1000);
      final change = changeAgainst(groceries.amount, groceries.usual)!;
      expect(change.direction, MoneyFlowDirection.up);
      expect(change.percent, 50);
    });

    test('a longer period is compared with the period before it', () {
      final quarter = DateRangeBounds(
        start: DateTime(2026, 9, 1),
        end: DateTime(2026, 12, 1),
      );
      final before = DateRangeBounds(
        start: DateTime(2026, 6, 1),
        end: DateTime(2026, 9, 1),
      );
      final flow = computeMoneyFlow(
        [
          _on(DateTime(2026, 6, 5), 'withdrawal', 1000, 'Rent'),
          _on(DateTime(2026, 10, 5), 'withdrawal', 2000, 'Rent'),
        ],
        quarter,
        comparison: before,
        now: DateTime(2026, 12, 5),
      );

      expect(flow.singleMonth, isFalse);
      final rent = flow.uses.singleWhere((s) => s.name == 'Rent');
      expect(rent.previous, 1000);
      expect(rent.amount, 2000);
      expect(flow.trendMonths.last, DateTime(2026, 12));
    });

    test('kept is net of what came in and went out, month by month', () {
      final flow = computeMoneyFlow(
        [
          _on(DateTime(2026, 11, 1), 'deposit', 1000, 'Salary'),
          _on(DateTime(2026, 11, 5), 'withdrawal', 400, 'Groceries'),
          _on(DateTime(2026, 10, 5), 'withdrawal', 900, 'Groceries'),
        ],
        _november,
        now: DateTime(2026, 12, 5),
      );

      final kept = flow.uses.firstWhere((s) => s.kind == MoneyFlowKind.kept);
      expect(kept.amount, 600);
      expect(kept.trend.last, 600);
      expect(kept.trend[4], -900);
      expect(kept.payees, isEmpty);
      expect(kept.count, 0);
    });

    test('what is inside names the counterparties, largest first', () {
      final flow = computeMoneyFlow([
        _on(
          DateTime(2026, 11, 2),
          'withdrawal',
          300,
          'Groceries',
          payee: 'ICA',
        ),
        _on(
          DateTime(2026, 11, 3),
          'withdrawal',
          500,
          'Groceries',
          payee: 'Willys',
        ),
        _on(
          DateTime(2026, 11, 4),
          'withdrawal',
          400,
          'Groceries',
          payee: 'ICA',
        ),
        _on(DateTime(2026, 11, 4), 'withdrawal', 90, 'Eating', payee: 'Cafe'),
      ], _november);

      final groceries = flow.uses.singleWhere((s) => s.name == 'Groceries');
      expect(groceries.payees.map((p) => p.key), ['ICA', 'Willys']);
      expect(groceries.payees.first.value, 700);
      expect(groceries.count, 3);
      expect(groceries.categories, ['Groceries']);
    });

    test('a folded stream keeps the categories it adds up', () {
      final flow = computeMoneyFlow(
        [
          _tx('withdrawal', 300, 'A'),
          _tx('withdrawal', 200, 'B'),
          _tx('withdrawal', 100, 'C'),
        ],
        _november,
        maxUses: 2,
      );

      final other = flow.uses.singleWhere((s) => s.kind == MoneyFlowKind.other);
      expect(other.categories, ['B', 'C']);
      expect(other.amount, 300);
    });
  });

  group('changeAgainst', () {
    test('no change is named against a base of nothing', () {
      expect(changeAgainst(500, 0), isNull);
    });

    test('within three percent counts as the same', () {
      final change = changeAgainst(102, 100)!;
      expect(change.direction, MoneyFlowDirection.same);
      expect(change.percent, 0);
    });

    test('a rise and a fall are named by their size', () {
      final up = changeAgainst(130, 100)!;
      expect(up.direction, MoneyFlowDirection.up);
      expect(up.percent, 30);

      final down = changeAgainst(80, 100)!;
      expect(down.direction, MoneyFlowDirection.down);
      expect(down.percent, 20);
    });
  });

  test('a journal with two legs in one stream counts once and sums both', () {
    final journal = Transaction(
      id: 'journal',
      type: 'withdrawal',
      date: DateTime(2026, 11, 6),
      amount: 100,
      description: 'Split',
      sourceName: 'Checking',
      destinationName: 'ICA',
      categoryName: '',
      currencySymbol: 'kr',
      currencyCode: 'SEK',
      splits: [
        _on(DateTime(2026, 11, 6), 'withdrawal', 60, 'Groceries', payee: 'ICA'),
        _on(
          DateTime(2026, 11, 6),
          'withdrawal',
          40,
          'Groceries',
          payee: 'Willys',
        ),
      ],
    );

    final flow = computeMoneyFlow([
      journal,
      _on(DateTime(2026, 11, 9), 'withdrawal', 50, 'Groceries', payee: 'ICA'),
    ], _november);

    final groceries = flow.uses.singleWhere((s) => s.name == 'Groceries');
    expect(groceries.amount, 150);
    expect(groceries.count, 2);
    expect(groceries.payees.map((p) => p.key), ['ICA', 'Willys']);
    expect(groceries.payees.map((p) => p.value), [110, 40]);
  });
}
