import 'package:fireraccoon_engine/fireraccoon_engine.dart';

class BudgetSummary {
  final double spent;
  final double limit;

  /// What is left per day across every budget, today included; null once
  /// the period is over or before it has started.
  final double? perDayLeft;

  /// Share of the period gone, 0 to 1; null while the period is not under way.
  final double? elapsed;

  const BudgetSummary({
    required this.spent,
    required this.limit,
    required this.perDayLeft,
    required this.elapsed,
  });
}

/// Sums the budgets of one period, each with what its currency is worth in the
/// primary one; a budget in a currency with no known rate is left out. Per-day is spread over the days the
/// engine's pace counts as left, so it agrees with the bars below.
BudgetSummary summarizeBudgets({
  required Iterable<(BudgetPeriodMetrics, double?)> metrics,
  required DateRangeBounds range,
  required DateTime now,
}) {
  var spent = 0.0;
  var limit = 0.0;
  for (final (m, rate) in metrics) {
    if (rate == null) continue;
    spent += m.spent * rate;
    limit += m.periodLimit * rate;
  }
  final pace = budgetPace(spent: spent, limit: limit, range: range, now: now);
  final daysLeft = pace.daysLeft;
  final perDayLeft = daysLeft > 0
      ? ((limit - spent) / daysLeft).clamp(0.0, double.infinity)
      : null;
  return BudgetSummary(
    spent: spent,
    limit: limit,
    perDayLeft: perDayLeft,
    elapsed: pace.elapsed,
  );
}
