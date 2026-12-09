import 'package:fireraccoon_engine/fireraccoon_engine.dart';

/// The current year's figures for every budget. Index 0 is January. The month
/// at [currentMonth] is still running and is left out of every count, so a
/// month that has barely started cannot mark a budget over or inside.
class BudgetYear {
  const BudgetYear({
    required this.year,
    required this.currentMonth,
    required this.byBudget,
    this.periods = const {},
  });

  final int year;

  /// 1 to 12.
  final int currentMonth;

  /// Twelve entries per budget. A null entry has no figures: the month has not
  /// come yet, or the budget did not exist in it.
  final Map<String, List<BudgetMonthFigures?>> byBudget;

  /// Each budget's cadence, so a yearly budget is judged as a whole.
  final Map<String, AutoBudgetPeriod?> periods;

  int get finishedMonths => currentMonth - 1;

  List<BudgetMonthFigures?> monthsOf(String budgetId) =>
      byBudget[budgetId] ?? const [];

  BudgetYearTally tallyFor(String budgetId) =>
      tallyBudgetMonths(monthsOf(budgetId).take(finishedMonths));

  /// Whether the budget is kept over a period longer than a month, in which
  /// case it is judged over the year rather than month by month.
  bool isPeriodic(String budgetId) => switch (periods[budgetId]) {
    AutoBudgetPeriod.quarterly ||
    AutoBudgetPeriod.halfYear ||
    AutoBudgetPeriod.yearly => true,
    _ => false,
  };

  /// Spent and limit summed over every month that has figures, the running
  /// one included, so the year column shows what the year has cost so far.
  ({double spent, double limit}) yearTotalsFor(String budgetId) {
    var spent = 0.0;
    var limit = 0.0;
    for (final figures in monthsOf(budgetId)) {
      if (figures == null) continue;
      spent += figures.spent;
      limit += figures.limit;
    }
    return (spent: spent, limit: limit);
  }

  BudgetMonthlyAverage? averageFor(String budgetId) =>
      budgetMonthlyAverage(monthsOf(budgetId).take(finishedMonths));
}

/// A budget's header figures when the view is the current year: the months the
/// bars and the year total add up, so the header cannot disagree with them.
/// Null for any other view, or for a budget with no month read.
BudgetPeriodMetrics? yearViewMetrics({
  required BudgetYear? year,
  required String budgetId,
  required DateRangeBounds range,
  required DateTime now,
}) {
  if (year == null) return null;
  final isThisYear =
      range.start == DateTime(now.year) && range.end == DateTime(now.year + 1);
  if (!isThisYear || !year.monthsOf(budgetId).any((m) => m != null)) {
    return null;
  }
  final totals = year.yearTotalsFor(budgetId);
  return BudgetPeriodMetrics(spent: totals.spent, periodLimit: totals.limit);
}
