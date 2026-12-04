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
}
