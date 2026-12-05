/// One budget's spending against its limit for one calendar month.
class BudgetMonthFigures {
  const BudgetMonthFigures({required this.spent, required this.limit});

  final double spent;
  final double limit;
}

/// Where a month landed against its limit. Under 90% and 90 to 100% both count
/// as inside the limit; only [over] does not.
enum BudgetMonthBand { under, near, over }

/// Null when there is no limit to measure against.
BudgetMonthBand? classifyBudgetMonth({
  required double spent,
  required double limit,
}) {
  if (limit <= 0) return null;
  if (spent > limit) return BudgetMonthBand.over;
  // Multiplied out rather than comparing against 0.9 * limit, so a spend of
  // exactly 90% lands in the near band whatever the float rounding.
  if (spent * 10 >= limit * 9) return BudgetMonthBand.near;
  return BudgetMonthBand.under;
}

/// Spent as a whole percentage of the limit, for labels.
int budgetUsedPercent(BudgetMonthFigures figures) =>
    (figures.spent / figures.limit * 100).round();

class BudgetYearTally {
  const BudgetYearTally({required this.within, required this.over});

  final int within;
  final int over;

  int get total => within + over;
}

BudgetYearTally tallyBudgetMonths(Iterable<BudgetMonthFigures?> months) {
  var within = 0;
  var over = 0;
  for (final figures in months) {
    if (figures == null) continue;
    switch (classifyBudgetMonth(spent: figures.spent, limit: figures.limit)) {
      case BudgetMonthBand.over:
        over++;
      case BudgetMonthBand.under || BudgetMonthBand.near:
        within++;
      case null:
        break;
    }
  }
  return BudgetYearTally(within: within, over: over);
}

/// The current year's figures for every budget. Index 0 is January. The month
/// at [currentMonth] is still running and is left out of every count, so a
/// month that has barely started cannot mark a budget over or inside.
class BudgetYear {
  const BudgetYear({
    required this.year,
    required this.currentMonth,
    required this.byBudget,
  });

  final int year;

  /// 1 to 12.
  final int currentMonth;

  /// Twelve entries per budget. A null entry has no figures: the month has not
  /// come yet, or the budget did not exist in it.
  final Map<String, List<BudgetMonthFigures?>> byBudget;

  int get finishedMonths => currentMonth - 1;

  List<BudgetMonthFigures?> monthsOf(String budgetId) =>
      byBudget[budgetId] ?? const [];

  BudgetYearTally tallyFor(String budgetId) =>
      tallyBudgetMonths(monthsOf(budgetId).take(finishedMonths));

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
}
