import '../models/transaction.dart';

/// Average spend per month in [categories] over the last [months] complete
/// months before [now].
///
/// The current month is left out because it is unfinished. A ledger that
/// starts partway into the window is averaged over the months it covers, so a
/// young ledger is not made to look thrifty by empty months it never had.
double essentialMonthlySpend({
  required List<Transaction> transactions,
  required Set<String> categories,
  required DateTime now,
  int months = 6,
}) {
  if (categories.isEmpty || transactions.isEmpty) return 0;
  final windowEnd = DateTime(now.year, now.month);
  final windowStart = DateTime(now.year, now.month - months);
  var firstSeen = transactions.first.date;
  for (final journal in transactions) {
    if (journal.date.isBefore(firstSeen)) firstSeen = journal.date;
  }
  final from = firstSeen.isAfter(windowStart)
      ? DateTime(firstSeen.year, firstSeen.month)
      : windowStart;
  final covered =
      (windowEnd.year - from.year) * 12 + windowEnd.month - from.month;
  if (covered <= 0) return 0;

  var total = 0.0;
  for (final journal in transactions) {
    for (final leg in journal.resolvedSplits()) {
      if (leg.type != 'withdrawal') continue;
      if (!categories.contains(leg.categoryName)) continue;
      if (leg.date.isBefore(from) || !leg.date.isBefore(windowEnd)) continue;
      total += leg.amount;
    }
  }
  return total / covered;
}

/// How far [reachable] money stretches over essential spending, against a
/// target number of months.
class EmergencyFund {
  final double reachable;
  final double essentialMonthly;
  final int targetMonths;

  /// Months the saving plan spreads the gap over.
  final int horizonMonths;

  const EmergencyFund({
    required this.reachable,
    required this.essentialMonthly,
    required this.targetMonths,
    this.horizonMonths = 12,
  });

  /// Null while there is no essential spending to measure against.
  double? get months =>
      essentialMonthly > 0 ? reachable / essentialMonthly : null;

  double get targetAmount => essentialMonthly * targetMonths;

  double get shortfall {
    final gap = targetAmount - reachable;
    return gap > 0 ? gap : 0;
  }

  /// What to set aside each month to close the gap within the horizon.
  double get monthlyToSave => shortfall / horizonMonths;

  /// Month the target is reached when [monthlyToSave] is kept up.
  DateTime reachedBy(DateTime now) =>
      DateTime(now.year, now.month + horizonMonths);
}
