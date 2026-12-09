import '../models/budget.dart';
import 'budget_period.dart';

/// One budget's spending against its reference for one calendar month.
class BudgetMonthFigures {
  const BudgetMonthFigures({required this.spent, required this.limit});

  final double spent;

  /// The month's share of the budget's limit, not the limit of its period.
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

/// The share of one period's limit that falls to a single calendar month.
///
/// A monthly budget's limit is its month's limit already. A quarterly, half
/// year or yearly one is spread evenly over the months it covers, so a
/// 300,000 yearly budget reads as 25,000 a month rather than 300,000 against
/// every month of the year.
double budgetMonthShare({
  required double amount,
  required AutoBudgetPeriod? budgetPeriod,
}) => switch (budgetPeriod) {
  null || AutoBudgetPeriod.monthly => amount,
  AutoBudgetPeriod.quarterly => amount / 3,
  AutoBudgetPeriod.halfYear => amount / 6,
  AutoBudgetPeriod.yearly => amount / 12,
  // A week or a day spans no whole number of months, so the average month
  // holds 52 weeks or 365 days spread over twelve.
  AutoBudgetPeriod.weekly => amount * 52 / 12,
  AutoBudgetPeriod.daily => amount * 365 / 12,
};

/// A budget's figures for each month of a year, index 0 is January.
///
/// [readsByMonth] holds the budget as Firefly returned it for each month's own
/// window, keyed 1 to 12. Spend is taken from that window, so a yearly budget's
/// January is January's spend and not the year's. A month with no read has no
/// figures, which is what a month before the budget existed looks like.
List<BudgetMonthFigures?> budgetMonthSeries(Map<int, Budget> readsByMonth) => [
  for (var month = 1; month <= 12; month++)
    if (readsByMonth[month] case final read?)
      BudgetMonthFigures(
        spent: read.spent,
        limit: budgetMonthShare(
          amount: read.autoBudgetAmount,
          budgetPeriod: read.autoBudgetPeriod,
        ),
      )
    else
      null,
];

/// The figures a month review judges, from budgets read over that one month.
/// Each budget's limit is its share of the period it is kept on, so a yearly
/// budget is not measured against its whole year in every month.
List<BudgetPeriodMetrics> budgetMonthMetrics(Iterable<Budget> reads) => [
  for (final read in reads)
    BudgetPeriodMetrics(
      spent: read.spent,
      periodLimit: budgetMonthShare(
        amount: read.autoBudgetAmount,
        budgetPeriod: read.autoBudgetPeriod,
      ),
    ),
];

/// How the finished months of a year averaged out, and how many of them ran
/// above that average.
class BudgetMonthlyAverage {
  const BudgetMonthlyAverage({
    required this.spent,
    required this.months,
    required this.above,
  });

  /// Average spend a month across [months].
  final double spent;

  /// Months with figures that the average was taken over.
  final int months;

  /// How many of those months spent more than [spent].
  final int above;
}

/// Null when no month has figures to average.
BudgetMonthlyAverage? budgetMonthlyAverage(
  Iterable<BudgetMonthFigures?> months,
) {
  final counted = [
    for (final figures in months)
      if (figures != null) figures.spent,
  ];
  if (counted.isEmpty) return null;
  final average = counted.reduce((a, b) => a + b) / counted.length;
  return BudgetMonthlyAverage(
    spent: average,
    months: counted.length,
    above: counted.where((spent) => spent > average).length,
  );
}

/// Whether a budget has spent more than its limit over the months given,
/// judged on the year as a whole rather than month by month.
bool budgetOverAsWhole(Iterable<BudgetMonthFigures?> months) {
  var spent = 0.0;
  var limit = 0.0;
  for (final figures in months) {
    if (figures == null) continue;
    spent += figures.spent;
    limit += figures.limit;
  }
  return limit > 0 && spent > limit;
}
