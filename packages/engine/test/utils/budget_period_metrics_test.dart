import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

Budget _budget(String id, AutoBudgetPeriod period) => Budget(
  id: id,
  name: id,
  active: true,
  spent: 100,
  autoBudgetAmount: 1200,
  autoBudgetPeriod: period,
);

void main() {
  test('a window-less read asks Firefly for the whole ledger', () async {
    final asked = <DateRangeBounds?>[];
    await budgetPeriodMetricsFor(
      range: const DateRangeBounds(),
      now: DateTime(2026, 12, 8),
      loadBudgets: (window) async {
        asked.add(window);
        return [_budget('food', AutoBudgetPeriod.monthly)];
      },
    );

    expect(asked, [null]);
  });

  test('a yearly budget is also asked about its own year', () async {
    final asked = <DateRangeBounds?>[];
    final metrics = await budgetPeriodMetricsFor(
      range: DateRangeBounds(
        start: DateTime(2026, 11),
        end: DateTime(2026, 11, 30),
      ),
      now: DateTime(2026, 12, 8),
      loadBudgets: (window) async {
        asked.add(window);
        return [_budget('rent', AutoBudgetPeriod.yearly)];
      },
    );

    expect(asked, hasLength(2));
    expect(asked.first?.start, DateTime(2026, 11));
    expect(asked.last?.start, isNot(DateTime(2026, 11)));
    expect(metrics.keys, ['rent']);
  });
}
