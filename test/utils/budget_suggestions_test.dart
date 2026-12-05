import 'package:flutter_test/flutter_test.dart';
import 'package:fireraccoon/utils/budget_suggestions.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

Budget _monthly({
  String id = 'b1',
  double limit = 2500,
  bool active = true,
  AutoBudgetType type = AutoBudgetType.reset,
  AutoBudgetPeriod? period = AutoBudgetPeriod.monthly,
}) {
  return Budget(
    id: id,
    name: 'Eating out',
    active: active,
    spent: 0,
    autoBudgetAmount: limit,
    autoBudgetType: type,
    autoBudgetPeriod: period,
  );
}

List<BudgetSuggestion> _derive(Budget budget, List<double> spend) {
  return deriveBudgetSuggestions(
    budgets: [budget],
    spendByBudget: {budget.id: spend},
  );
}

void main() {
  test('suggests raising to the average, rounded up to 50, when over in '
      'enough recent months', () {
    final result = _derive(_monthly(), [2700, 2750, 2730, 2740, 2000, 2800]);

    expect(result, hasLength(1));
    expect(result.single.kind, BudgetSuggestionKind.raiseLimit);
    expect(result.single.suggestedLimit, 2650);
    expect(result.single.monthsOver, 5);
    expect(result.single.id, 'b1:raiseLimit:2650.0');
  });

  test('does not raise when only three of the six months are over', () {
    final result = _derive(_monthly(), [2800, 2800, 2800, 2000, 2000, 2000]);

    expect(result, isEmpty);
  });

  test('suggests lowering when every month stays well under the limit', () {
    final result = _derive(_monthly(limit: 800), [
      300,
      250,
      400,
      200,
      350,
      300,
    ]);

    expect(result, hasLength(1));
    expect(result.single.kind, BudgetSuggestionKind.lowerLimit);
    expect(result.single.suggestedLimit, 500);
    expect(result.single.peakSpend, 400);
    expect(result.single.id, 'b1:lowerLimit:500.0');
  });

  test('does not lower when one month reaches 60 percent of the limit', () {
    final result = _derive(_monthly(limit: 800), [
      300,
      250,
      480,
      200,
      350,
      300,
    ]);

    expect(result, isEmpty);
  });

  test('does not lower a budget with no spend at all', () {
    final result = _derive(_monthly(limit: 800), [0, 0, 0, 0, 0, 0]);

    expect(result, isEmpty);
  });

  test('needs the full window of figures before judging a budget', () {
    final result = _derive(_monthly(limit: 800), [100, 100, 100, 100, 100]);

    expect(result, isEmpty);
  });

  test('skips budgets that are not active monthly limits', () {
    final overEveryMonth = <double>[2800, 2800, 2800, 2800, 2800, 2800];
    final candidates = [
      _monthly(active: false),
      _monthly(type: AutoBudgetType.none),
      _monthly(period: AutoBudgetPeriod.yearly),
      _monthly(period: null),
      _monthly(limit: 0),
    ];

    for (final budget in candidates) {
      expect(_derive(budget, overEveryMonth), isEmpty, reason: budget.name);
    }
  });

  test('a budget that has no spend figures gets no suggestion', () {
    final result = deriveBudgetSuggestions(
      budgets: [_monthly()],
      spendByBudget: const {},
    );

    expect(result, isEmpty);
  });
}
