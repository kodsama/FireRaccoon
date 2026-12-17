import 'dart:math' as math;

import '../models/account.dart';
import '../models/piggy_bank.dart';
import '../models/transaction.dart';
import 'dashboard_stats.dart';
import 'date_range.dart';
import 'transaction_filters.dart';

/// A month is 365.25 / 12 days on average, so a year of daily spending splits
/// into twelve months without drift.
const double kDaysPerMonth = 365.25 / 12;

/// Which of the two limits the per-day figure came from.
enum SafeToSpendLimit {
  /// The money on hand, spread to the next dated income.
  untilIncome,

  /// What recent income leaves for day-to-day spending after the fixed
  /// costs ahead.
  incomeSupports,
}

class SafeToSpend {
  /// The lower of the two limits, never negative.
  final double perDay;

  /// Whole days from today up to, not including, [until].
  final int days;

  /// When money next comes in; null when nothing is dated inside the horizon.
  final DateTime? until;

  /// The dated money leaving before [until], as a positive amount.
  final double committed;

  final SafeToSpendLimit limit;

  /// Average monthly amount by which outgoings exceed income; zero when they
  /// do not, or when there is no history to average.
  final double monthlyShortfall;

  const SafeToSpend({
    required this.perDay,
    required this.days,
    required this.until,
    required this.committed,
    required this.limit,
    required this.monthlyShortfall,
  });
}

/// Average monthly income and outgoings over recent full calendar months.
class SpendingPace {
  final double monthlyIncome;
  final double monthlyOutgoings;

  const SpendingPace({
    required this.monthlyIncome,
    required this.monthlyOutgoings,
  });

  /// How far actual outgoings run past income; zero when they do not.
  double get monthlyShortfall =>
      math.max(0, monthlyOutgoings - monthlyIncome).toDouble();
}

/// What one unit of an account's own money counts for in a figure added up
/// across accounts: the person's share of the account, in the primary
/// currency. Null leaves the account out, for a currency with no known rate.
typedef AccountWeight = double? Function(String accountId);

/// Units of [primaryCode] per unit of each currency [accounts] are held in:
/// 1 for [primaryCode] itself, else the rate Firefly valued a balance in that
/// currency at. A currency no balance was valued in is missing.
Map<String, double> ratesToPrimary(
  Iterable<Account> accounts,
  String primaryCode,
) {
  final rates = <String, double>{primaryCode: 1};
  for (final account in accounts) {
    final rate = account.primaryCurrencyRate;
    if (rate != null) rates.putIfAbsent(account.currencyCode, () => rate);
  }
  return rates;
}

/// [AccountWeight] over [accounts], counting [shareOf] each one, or all of it
/// when [shareOf] is left out.
AccountWeight accountWeight(
  List<Account> accounts, {
  required String primaryCode,
  double Function(String accountId)? shareOf,
}) {
  final rates = ratesToPrimary(accounts, primaryCode);
  final currencies = {
    for (final account in accounts) account.id: account.currencyCode,
  };
  return (accountId) {
    final rate = rates[currencies[accountId]];
    if (rate == null) return null;
    return rate * (shareOf?.call(accountId) ?? 1);
  };
}

/// Money the everyday accounts hold for spending: their balances less what
/// the jars keep in them, each as [weigh] counts it. Jars sit on an account,
/// so their money is still in its balance and has to come out here.
double spendableBalance({
  required List<Account> everyday,
  required List<PiggyBank> jars,
  required AccountWeight weigh,
}) {
  final held = {
    for (final account in everyday) account.id: account.currentBalance,
  };
  for (final jar in jars) {
    for (final link in jar.accounts) {
      final balance = held[link.accountId];
      if (balance != null) held[link.accountId] = balance - link.currentAmount;
    }
  }
  var balance = 0.0;
  for (final MapEntry(key: accountId, value: own) in held.entries) {
    final weight = weigh(accountId);
    if (weight != null) balance += own * weight;
  }
  return balance;
}

/// [movements] as [weigh] counts them, those on an account it cannot value
/// left out. They have to be weighed as the balance is: a bill on a joint
/// account at full against half its balance would read as a shortfall.
List<UpcomingMovement> weighedMovements(
  List<UpcomingMovement> movements,
  AccountWeight weigh,
) => [
  for (final movement in movements)
    if (weigh(movement.accountId) case final weight?)
      UpcomingMovement(
        date: movement.date,
        description: movement.description,
        accountId: movement.accountId,
        accountName: movement.accountName,
        currencySymbol: movement.currencySymbol,
        amount: movement.amount * weight,
        source: movement.source,
        counted: movement.counted,
      ),
];

/// Income and outgoings averaged over the [months] full calendar months before
/// [reference], counted the way the dashboard KPIs count them: deposits and
/// withdrawals only, so moves between own accounts and revaluations drop out.
///
/// Null with fewer than two full months of history, since one month is too
/// little to tell a trend from a single bill.
SpendingPace? spendingPaceFrom(
  List<Transaction> transactions, {
  required DateTime reference,
  int months = 6,
}) {
  final flows = withoutRevaluations(transactions);
  if (flows.isEmpty) return null;
  var earliest = flows.first.date;
  for (final transaction in flows) {
    if (transaction.date.isBefore(earliest)) earliest = transaction.date;
  }

  final thisMonth = DateTime(reference.year, reference.month);
  final windows = [
    for (var back = months; back >= 1; back--)
      DateRangeBounds(
        start: DateTime(thisMonth.year, thisMonth.month - back),
        end: DateTime(thisMonth.year, thisMonth.month - back + 1),
      ),
  ];
  // A month only averages fairly when the history reaches back to its first day.
  final covered = [
    for (final window in windows)
      if (!earliest.isAfter(window.start!)) window,
  ];
  if (covered.length < 2) return null;

  var income = 0.0;
  var outgoings = 0.0;
  for (final window in covered) {
    final inMonth = filterByDateRange(flows, window, (t) => t.date);
    for (final transaction in inMonth) {
      if (transaction.type == 'deposit') income += transaction.totalAmount;
      if (transaction.type == 'withdrawal') {
        outgoings += transaction.totalAmount;
      }
    }
  }
  return SpendingPace(
    monthlyIncome: income / covered.length,
    monthlyOutgoings: outgoings / covered.length,
  );
}

/// [balance] is what the everyday accounts hold after jars (see
/// [spendableBalance]). [movements] are every dated asset movement, so moves
/// between own accounts net out before they can pass for income or bills.
/// [pace] gives the second limit: monthly income less the fixed costs
/// dated in the horizon, spread over the days of a month. It caps the result
/// when that leaves less per day than the balance does.
SafeToSpend computeSafeToSpend({
  required double balance,
  required List<UpcomingMovement> movements,
  required DateTime reference,
  int horizonDays = 31,
  SpendingPace? pace,
}) {
  final today = DateTime(reference.year, reference.month, reference.day);
  // A move between two of the user's own accounts is dated twice, once out
  // and once in, under the same description. Netting by day and description
  // keeps it from passing for income or for a bill.
  final net = <(DateTime, String), double>{};
  for (final m in movements) {
    final day = DateTime(m.date.year, m.date.month, m.date.day);
    if (day.isBefore(today) || !m.counted) continue;
    final key = (day, m.description);
    net[key] = (net[key] ?? 0) + m.amount;
  }
  final dated = net.entries.where((e) => e.value.abs() > 0.005).toList()
    ..sort((a, b) => a.key.$1.compareTo(b.key.$1));

  DateTime? until;
  for (final e in dated) {
    if (e.value > 0 && e.key.$1.isAfter(today)) {
      until = e.key.$1;
      break;
    }
  }
  final end = until ?? today.add(Duration(days: horizonDays));
  final committed = -dated
      .where((e) => e.value < 0 && e.key.$1.isBefore(end))
      .fold(0.0, (sum, e) => sum + e.value);
  final days = end.difference(today).inDays;
  final free = balance - committed;
  final untilIncome = days > 0 && free > 0 ? free / days : 0.0;
  // Fixed costs are what the forecast dates over the month ahead, whether or
  // not income lands first: they are the commitments that come with income.
  final horizonEnd = today.add(Duration(days: horizonDays));
  final fixedOutflows = -dated
      .where((e) => e.value < 0 && e.key.$1.isBefore(horizonEnd))
      .fold(0.0, (sum, e) => sum + e.value);
  final monthlyFixed = fixedOutflows * kDaysPerMonth / horizonDays;
  final supported = pace == null
      ? null
      : math.max(0, pace.monthlyIncome - monthlyFixed) / kDaysPerMonth;
  final capped = supported != null && supported < untilIncome;
  return SafeToSpend(
    perDay: capped ? supported : untilIncome,
    days: days,
    until: until,
    committed: committed,
    limit: capped
        ? SafeToSpendLimit.incomeSupports
        : SafeToSpendLimit.untilIncome,
    monthlyShortfall: pace?.monthlyShortfall ?? 0,
  );
}
