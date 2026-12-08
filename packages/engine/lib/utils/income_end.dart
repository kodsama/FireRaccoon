import '../models/recurrence.dart';
import '../models/transaction.dart';

/// A recurring income that stops inside the forecast window.
class IncomeEnd {
  final String name;
  final DateTime date;

  const IncomeEnd({required this.name, required this.date});
}

/// Active recurring deposits whose Firefly `repeat_until` falls between
/// [from] and [to], inclusive, soonest first.
///
/// Ends already past are left out: the forecast no longer holds that income,
/// so there is nothing to warn about.
List<IncomeEnd> incomeEnds({
  required List<Recurrence> recurrences,
  required DateTime from,
  required DateTime to,
}) {
  final start = DateTime(from.year, from.month, from.day);
  final end = DateTime(to.year, to.month, to.day);
  final ends = <IncomeEnd>[];
  for (final recurrence in recurrences) {
    final until = recurrence.repeatUntil;
    if (!recurrence.active ||
        recurrence.type != RecurrenceTransactionType.deposit ||
        until == null) {
      continue;
    }
    final day = DateTime(until.year, until.month, until.day);
    if (day.isBefore(start) || day.isAfter(end)) continue;
    ends.add(IncomeEnd(name: recurrence.title, date: day));
  }
  ends.sort((a, b) => a.date.compareTo(b.date));
  return ends;
}

/// Average monthly withdrawals over the [months] full calendar months before
/// [reference]'s month. Transfers are not spending. Null when there is no
/// spending in that window to average.
double? usualMonthlySpending({
  required List<Transaction> transactions,
  required DateTime reference,
  int months = 3,
}) {
  final start = DateTime(reference.year, reference.month - months);
  final end = DateTime(reference.year, reference.month);
  var total = 0.0;
  for (final transaction in transactions) {
    if (transaction.type != 'withdrawal') continue;
    if (transaction.date.isBefore(start) || !transaction.date.isBefore(end)) {
      continue;
    }
    total += transaction.amount.abs();
  }
  return total > 0 ? total / months : null;
}

/// How many months [liquidBalance] lasts at [monthlySpending]. Null when
/// there is no spending to measure against; zero when nothing is left.
double? runwayMonths({
  required double liquidBalance,
  required double? monthlySpending,
}) {
  if (monthlySpending == null || monthlySpending <= 0) return null;
  return liquidBalance <= 0 ? 0 : liquidBalance / monthlySpending;
}

/// What Ahead says about incomes ending inside its window.
class IncomeEndOutlook {
  /// Every end in the window, soonest first. Never empty.
  final List<IncomeEnd> ends;

  /// Months the liquid balance lasts at the usual spending once the first
  /// income has ended. Null when there is no spending to measure against.
  final double? runwayMonths;

  const IncomeEndOutlook({required this.ends, required this.runwayMonths});
}

IncomeEndOutlook? incomeEndOutlook({
  required List<Recurrence> recurrences,
  required List<Transaction> transactions,
  required double liquidBalance,
  required DateTime reference,
  required DateTime horizonEnd,
}) {
  final ends = incomeEnds(
    recurrences: recurrences,
    from: reference,
    to: horizonEnd,
  );
  if (ends.isEmpty) return null;
  return IncomeEndOutlook(
    ends: ends,
    runwayMonths: runwayMonths(
      liquidBalance: liquidBalance,
      monthlySpending: usualMonthlySpending(
        transactions: transactions,
        reference: reference,
      ),
    ),
  );
}
