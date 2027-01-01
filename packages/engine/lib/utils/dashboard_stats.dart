import 'package:intl/intl.dart';

import '../models/account.dart';
import '../models/account_prognosis.dart';
import '../models/budget.dart';
import '../models/transaction.dart';
import '../services/recurrence_scheduler.dart';
import 'date_range.dart';
import 'primary_rates.dart';
import 'transaction_filters.dart';
import 'transaction_splits.dart';

class DashboardKpis {
  final double totalBalance;
  final double periodIncome;
  final double periodSpending;
  final double periodSaved;
  final DeltaResult incomeDelta;
  final DeltaResult spendingDelta;
  final DeltaResult savedDelta;
  final String currency;
  final String periodLabel;

  const DashboardKpis({
    required this.totalBalance,
    required this.periodIncome,
    required this.periodSpending,
    required this.periodSaved,
    required this.incomeDelta,
    required this.spendingDelta,
    required this.savedDelta,
    required this.currency,
    required this.periodLabel,
  });
}

class CashFlowBucket {
  final String label;
  final double income;
  final double spending;

  const CashFlowBucket({
    required this.label,
    required this.income,
    required this.spending,
  });

  bool get hasActivity => income > 0 || spending > 0;
}

enum DeltaKind { noChange, newActivity, percent }

class DeltaResult {
  final DeltaKind kind;
  final double? percent;
  final bool isPositive;

  const DeltaResult({
    required this.kind,
    this.percent,
    required this.isPositive,
  });
}

class EndOfMonthOutlook {
  final double projectedSavings;
  final bool savedSoFarPositive;
  final bool showWarning;

  const EndOfMonthOutlook({
    required this.projectedSavings,
    required this.savedSoFarPositive,
    required this.showWarning,
  });
}

/// Single source of truth for assets, liabilities, and net worth.
class NetWorthBreakdown {
  final double assets;
  final double liabilities;
  final double netWorth;

  const NetWorthBreakdown({
    required this.assets,
    required this.liabilities,
    required this.netWorth,
  });
}

String resolveCurrency(
  String? primaryCurrencySymbol,
  List<Transaction> transactions,
) {
  if (primaryCurrencySymbol != null && primaryCurrencySymbol.isNotEmpty) {
    return primaryCurrencySymbol;
  }
  if (transactions.isNotEmpty) return transactions.first.currencySymbol;
  // Not known yet. A figure with no symbol is unfinished, one with the wrong
  // symbol is false.
  return '';
}

NetWorthBreakdown computeNetWorthBreakdown(List<Account> accounts) {
  var assets = 0.0;
  var liabilities = 0.0;

  for (final account in accounts) {
    // Match Firefly's dashboard: inactive/closed accounts are excluded from
    // net worth (they remain visible when the Accounts "show inactive" toggle
    // is on, but must not inflate totals).
    if (!account.active) continue;
    switch (account.type) {
      case 'asset':
        assets += account.currentBalance;
      case 'liability':
        liabilities += account.currentBalance.abs();
    }
  }

  return NetWorthBreakdown(
    assets: assets,
    liabilities: liabilities,
    netWorth: assets - liabilities,
  );
}

double computeAssetsTotal(List<Account> accounts) {
  return computeNetWorthBreakdown(accounts).assets;
}

double computeLiabilitiesTotal(List<Account> accounts) {
  return computeNetWorthBreakdown(accounts).liabilities;
}

double computeNetWorth(List<Account> accounts) {
  return computeNetWorthBreakdown(accounts).netWorth;
}

/// The asset accounts still open.
///
/// A closed one has nothing ahead of it and usually nothing in it either, so
/// listing it is listing a row of zeroes.
List<Account> assetAccounts(List<Account> accounts) {
  return accounts
      .where((account) => account.type == 'asset' && account.active)
      .toList();
}

List<Transaction> _transactionsInRange(
  List<Transaction> transactions,
  DateRangeBounds range,
) {
  return filterByDateRange(
    transactions,
    range,
    (transaction) => transaction.date,
  );
}

double _sumByType(List<Transaction> transactions, String type) {
  return transactions
      .where((transaction) => transaction.type == type)
      .fold(0.0, (sum, transaction) => sum + transaction.totalAmount);
}

DeltaResult _delta(
  double current,
  double previous, {
  bool lowerIsBetter = false,
}) {
  if (previous == 0 && current == 0) {
    return const DeltaResult(kind: DeltaKind.noChange, isPositive: true);
  }
  if (previous == 0) {
    return DeltaResult(kind: DeltaKind.newActivity, isPositive: !lowerIsBetter);
  }

  final change = ((current - previous) / previous) * 100;
  final isPositive = lowerIsBetter ? change <= 0 : change >= 0;
  return DeltaResult(
    kind: DeltaKind.percent,
    percent: change,
    isPositive: isPositive,
  );
}

DashboardKpis computeDashboardKpis({
  required List<Account> accounts,
  required List<Transaction> transactions,
  required DateRangeBounds periodRange,
  DateRangeBounds? comparisonRange,
  String? primaryCurrencySymbol,
  required String periodLabel,
  double? netWorth,
}) {
  final flows = withoutRevaluations(transactions);
  final periodTxs = _transactionsInRange(flows, periodRange);
  final previousTxs = comparisonRange == null
      ? const <Transaction>[]
      : _transactionsInRange(flows, comparisonRange);

  final periodIncome = _sumByType(periodTxs, 'deposit');
  final periodSpending = _sumByType(periodTxs, 'withdrawal');
  final periodSaved = periodIncome - periodSpending;

  final previousIncome = _sumByType(previousTxs, 'deposit');
  final previousSpending = _sumByType(previousTxs, 'withdrawal');
  final previousSaved = previousIncome - previousSpending;

  final incomeDelta = comparisonRange == null
      ? const DeltaResult(kind: DeltaKind.noChange, isPositive: true)
      : _delta(periodIncome, previousIncome);
  final spendingDelta = comparisonRange == null
      ? const DeltaResult(kind: DeltaKind.noChange, isPositive: true)
      : _delta(periodSpending, previousSpending, lowerIsBetter: true);
  final savedDelta = comparisonRange == null
      ? const DeltaResult(kind: DeltaKind.noChange, isPositive: true)
      : _delta(periodSaved, previousSaved);

  return DashboardKpis(
    totalBalance: netWorth ?? computeNetWorthBreakdown(accounts).netWorth,
    periodIncome: periodIncome,
    periodSpending: periodSpending,
    periodSaved: periodSaved,
    incomeDelta: incomeDelta,
    spendingDelta: spendingDelta,
    savedDelta: savedDelta,
    currency: resolveCurrency(primaryCurrencySymbol, transactions),
    periodLabel: periodLabel,
  );
}

String _formatMonthLabel(DateTime date, String languageCode) {
  return languageCode == 'en'
      ? DateFormat.MMM().format(date)
      : DateFormat.MMM(languageCode).format(date);
}

String _formatDayLabel(DateTime date, String languageCode) {
  return languageCode == 'en'
      ? DateFormat.E().format(date)
      : DateFormat.E(languageCode).format(date);
}

String _formatShortDateLabel(DateTime date, String languageCode) {
  return languageCode == 'en'
      ? DateFormat.MMMd().format(date)
      : DateFormat.MMMd(languageCode).format(date);
}

String _formatYearLabel(DateTime date, String languageCode) {
  return languageCode == 'en'
      ? DateFormat.y().format(date)
      : DateFormat.y(languageCode).format(date);
}

List<CashFlowBucket> trimEmptyCashFlowEdges(List<CashFlowBucket> buckets) {
  if (buckets.isEmpty) return buckets;

  var first = -1;
  var last = -1;
  for (var i = 0; i < buckets.length; i++) {
    if (buckets[i].hasActivity) {
      first = i;
      break;
    }
  }
  if (first == -1) return const [];

  for (var i = buckets.length - 1; i >= 0; i--) {
    if (buckets[i].hasActivity) {
      last = i;
      break;
    }
  }

  return buckets.sublist(first, last + 1);
}

List<CashFlowBucket> computeCashFlowBuckets(
  List<Transaction> ledger,
  DateRangeBounds range, {
  String languageCode = 'en',
  DateTime? reference,
  bool includeRevaluations = false,
}) {
  final transactions = includeRevaluations
      ? ledger
      : withoutRevaluations(ledger);
  if (range.start == null && range.end == null) {
    return _bucketByYear(transactions, languageCode: languageCode);
  }

  final start = range.start!;
  final end = range.end ?? addCalendarDays(reference ?? DateTime.now(), 1);
  final days = calendarDaysBetween(start, end);

  if (days <= 14) {
    return _bucketByDay(
      transactions,
      start: start,
      end: end,
      languageCode: languageCode,
    );
  }
  if (days <= 120) {
    return _bucketByWeek(
      transactions,
      start: start,
      end: end,
      languageCode: languageCode,
    );
  }
  if (days <= 730) {
    return _bucketByMonth(
      transactions,
      start: start,
      end: end,
      languageCode: languageCode,
    );
  }
  return _bucketByQuarter(
    transactions,
    start: start,
    end: end,
    languageCode: languageCode,
  );
}

DateTime _startOfDay(DateTime date) =>
    DateTime(date.year, date.month, date.day);

typedef _BucketBounds = ({DateTime start, DateTime end, String label});

/// Bins [transactions] into [bounds] with one pass over the list instead of
/// re-filtering the whole list per bucket. Bounds must be sorted by start;
/// gaps are allowed (rows falling in a gap are skipped).
List<CashFlowBucket> _accumulateBuckets(
  List<Transaction> transactions,
  List<_BucketBounds> bounds,
) {
  if (bounds.isEmpty) return const [];
  final income = List<double>.filled(bounds.length, 0);
  final spending = List<double>.filled(bounds.length, 0);
  final overallStart = bounds.first.start;
  final overallEnd = bounds.last.end;

  for (final transaction in transactions) {
    final isDeposit = transaction.type == 'deposit';
    if (!isDeposit && transaction.type != 'withdrawal') continue;
    final date = transaction.date;
    if (date.isBefore(overallStart) || !date.isBefore(overallEnd)) continue;

    // Binary search: last bucket whose start <= date.
    var low = 0;
    var high = bounds.length - 1;
    while (low < high) {
      final mid = (low + high + 1) >> 1;
      if (date.isBefore(bounds[mid].start)) {
        high = mid - 1;
      } else {
        low = mid;
      }
    }
    if (!date.isBefore(bounds[low].end)) continue;
    if (isDeposit) {
      income[low] += transaction.totalAmount;
    } else {
      spending[low] += transaction.totalAmount;
    }
  }

  return [
    for (var i = 0; i < bounds.length; i++)
      CashFlowBucket(
        label: bounds[i].label,
        income: income[i],
        spending: spending[i],
      ),
  ];
}

List<CashFlowBucket> _bucketByDay(
  List<Transaction> transactions, {
  required DateTime start,
  required DateTime end,
  required String languageCode,
}) {
  final bounds = <_BucketBounds>[];
  var cursor = _startOfDay(start);
  final last = addCalendarDays(end, -1);

  while (!cursor.isAfter(last)) {
    final next = addCalendarDays(cursor, 1);
    bounds.add((
      start: cursor,
      end: next,
      label: _formatDayLabel(cursor, languageCode),
    ));
    cursor = next;
  }

  final kept = bounds.length > 12 ? bounds.sublist(bounds.length - 12) : bounds;
  return trimEmptyCashFlowEdges(_accumulateBuckets(transactions, kept));
}

List<CashFlowBucket> _bucketByWeek(
  List<Transaction> transactions, {
  required DateTime start,
  required DateTime end,
  required String languageCode,
}) {
  final bounds = <_BucketBounds>[];
  var cursor = _startOfDay(start);
  final limit = _startOfDay(end);

  while (cursor.isBefore(limit)) {
    final next = addCalendarDays(cursor, 7);
    bounds.add((
      start: cursor,
      end: next.isAfter(limit) ? limit : next,
      label: _formatShortDateLabel(cursor, languageCode),
    ));
    cursor = next;
  }

  final kept = bounds.length > 12 ? bounds.sublist(bounds.length - 12) : bounds;
  return trimEmptyCashFlowEdges(_accumulateBuckets(transactions, kept));
}

List<CashFlowBucket> _bucketByMonth(
  List<Transaction> transactions, {
  required DateTime start,
  required DateTime end,
  required String languageCode,
}) {
  final bounds = <_BucketBounds>[];
  var cursor = DateTime(start.year, start.month, 1);
  final limit = DateTime(end.year, end.month, 1);

  while (!cursor.isAfter(limit)) {
    final next = DateTime(cursor.year, cursor.month + 1, 1);
    bounds.add((
      start: cursor,
      end: next,
      label: _formatMonthLabel(cursor, languageCode),
    ));
    cursor = next;
  }

  final kept = bounds.length > 12 ? bounds.sublist(bounds.length - 12) : bounds;
  return trimEmptyCashFlowEdges(_accumulateBuckets(transactions, kept));
}

List<CashFlowBucket> _bucketByQuarter(
  List<Transaction> transactions, {
  required DateTime start,
  required DateTime end,
  required String languageCode,
}) {
  final bounds = <_BucketBounds>[];
  var cursor = DateTime(start.year, ((start.month - 1) ~/ 3) * 3 + 1, 1);
  final limit = DateTime(end.year, end.month, 1);

  while (!cursor.isAfter(limit)) {
    final next = DateTime(cursor.year, cursor.month + 3, 1);
    bounds.add((
      start: cursor,
      end: next,
      label: 'Q${((cursor.month - 1) ~/ 3) + 1} ${cursor.year}',
    ));
    cursor = next;
  }

  return trimEmptyCashFlowEdges(_accumulateBuckets(transactions, bounds));
}

List<CashFlowBucket> _bucketByYear(
  List<Transaction> transactions, {
  required String languageCode,
}) {
  if (transactions.isEmpty) return const [];

  final years =
      transactions.map((transaction) => transaction.date.year).toSet().toList()
        ..sort();
  final bounds = <_BucketBounds>[
    for (final year in years)
      (
        start: DateTime(year, 1, 1),
        end: DateTime(year + 1, 1, 1),
        label: _formatYearLabel(DateTime(year), languageCode),
      ),
  ];
  return _accumulateBuckets(transactions, bounds);
}

List<Transaction> recentTransactions(
  List<Transaction> transactions,
  DateRangeBounds range, {
  int limit = 6,
}) {
  // Read on every build of the dashboard, so it keeps the few it needs rather
  // than sorting a period that can be the whole ledger.
  final newest = <Transaction>[];
  for (final transaction in _transactionsInRange(transactions, range)) {
    var at = newest.length;
    while (at > 0 && transaction.date.isAfter(newest[at - 1].date)) {
      at--;
    }
    if (at >= limit) continue;
    newest.insert(at, transaction);
    if (newest.length > limit) newest.removeLast();
  }
  return newest;
}

List<Transaction> transactionsInRange(
  List<Transaction> transactions,
  DateRangeBounds range,
) {
  final periodTxs = _transactionsInRange(transactions, range);
  return periodTxs..sort((a, b) => b.date.compareTo(a.date));
}

EndOfMonthOutlook computeEndOfMonthOutlook({
  required List<Transaction> transactions,
  DateTime? reference,
}) {
  final flows = withoutRevaluations(transactions);
  final now = reference ?? DateTime.now();
  final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
  final daysElapsed = now.day.clamp(1, daysInMonth);
  final monthRange = DateRangeBounds(
    start: DateTime(now.year, now.month, 1),
    end: DateTime(now.year, now.month + 1, 1),
  );
  final monthTxs = _transactionsInRange(flows, monthRange);

  final income = _sumByType(monthTxs, 'deposit');
  final spending = _sumByType(monthTxs, 'withdrawal');
  final savedSoFar = income - spending;

  final projectedIncome = income / daysElapsed * daysInMonth;
  final projectedSpending = spending / daysElapsed * daysInMonth;
  final projectedSavings = projectedIncome - projectedSpending;
  final dailyPace = savedSoFar / daysElapsed;

  return EndOfMonthOutlook(
    projectedSavings: projectedSavings,
    savedSoFarPositive: savedSoFar >= 0,
    showWarning: projectedSavings < 0 || dailyPace < 0,
  );
}

List<double> reconstructAccountBalance(
  String accountName,
  double currentBalance,
  List<Transaction> transactions,
) {
  final accountTransactions =
      transactions
          .where(
            (transaction) =>
                transaction.sourceName == accountName ||
                transaction.destinationName == accountName,
          )
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  final history = <double>[currentBalance];
  var balance = currentBalance;

  for (final transaction in accountTransactions) {
    reverseSplitBalanceDelta(
      transaction: transaction,
      accountName: accountName,
      apply: (delta) => balance += delta,
    );
    history.insert(0, balance);
  }

  if (history.length < 2) {
    history.insert(0, currentBalance);
  }

  return history;
}

List<double> reconstructAccountBalanceInRange({
  required String accountName,
  required double openingBalance,
  required List<Transaction> transactions,
  required DateTime start,
  required DateTime end,
}) {
  final accountTransactions =
      transactions
          .where(
            (transaction) =>
                !transaction.date.isBefore(start) &&
                !transaction.date.isAfter(end) &&
                (transaction.sourceName == accountName ||
                    transaction.destinationName == accountName),
          )
          .toList()
        ..sort((a, b) => a.date.compareTo(b.date));

  final history = <double>[openingBalance];
  var balance = openingBalance;

  for (final transaction in accountTransactions) {
    applySplitBalanceDelta(
      transaction: transaction,
      accountName: accountName,
      apply: (delta) => balance += delta,
    );
    history.add(balance);
  }

  if (history.length < 2) {
    history.add(openingBalance);
  }

  return history;
}

List<double> netWorthSparklineFromBuckets({
  required double netWorth,
  required List<CashFlowBucket> buckets,
}) {
  if (buckets.isEmpty) return [netWorth, netWorth];

  final values = <double>[];
  var running = netWorth;
  for (final bucket in buckets.reversed) {
    running -= bucket.income - bucket.spending;
    values.insert(0, running);
  }
  values.add(netWorth);
  return values;
}

/// Net worth reads the balances, so the steps back through time have to
/// carry revaluations too or the line would not land on the figure it ends at.
List<double> netWorthSparkline({
  required List<Account> accounts,
  required List<Transaction> transactions,
  required DateRangeBounds range,
  String languageCode = 'en',
  double? netWorth,
}) {
  final resolvedNetWorth = netWorth ?? computeNetWorth(accounts);
  final buckets = computeCashFlowBuckets(
    transactions,
    range,
    languageCode: languageCode,
    includeRevaluations: true,
  );
  return netWorthSparklineFromBuckets(
    netWorth: resolvedNetWorth,
    buckets: buckets,
  );
}

/// The forecast for every asset account, added up day by day.
class ProjectionOutlook {
  /// One total per day, starting at [start] and running to the last day
  /// covered. The first entry is where the accounts stand today.
  final List<double> series;
  final DateTime start;

  /// The lowest the total goes over the run, and the day it happens.
  final double low;
  final DateTime lowDate;

  /// The first day the total is below zero, if it ever is.
  final DateTime? firstNegativeDate;

  const ProjectionOutlook({
    required this.series,
    required this.start,
    required this.low,
    required this.lowDate,
    this.firstNegativeDate,
  });

  double get today => series.first;
  double get atEnd => series.last;
  double get delta => atEnd - today;
  bool get dipsBelowToday => low < today;
}

/// Adds the forecast of every asset account together, one figure per day.
///
/// [prognosis] has to reach at least [days] ahead; past its own end each
/// account answers with its last forecast day, so a shorter one flattens out
/// rather than reporting a fall it knows nothing about. [weigh] says what one
/// unit in each account counts for, and leaves out the accounts it cannot value.
ProjectionOutlook projectionOutlook(
  AccountPrognosisResult prognosis, {
  required DateTime reference,
  int days = 90,
  AccountWeight? weigh,
}) {
  final start = prognosisStartOfDay(reference);
  final assets = [
    for (final account in prognosis.accounts)
      if (account.accountType == 'asset')
        if (weigh == null ? 1.0 : weigh(account.accountId) case final weight?)
          (account, weight),
  ];

  final series = <double>[];
  var low = double.infinity;
  var lowDate = start;
  DateTime? firstNegative;

  for (var offset = 0; offset <= days; offset++) {
    final day = DateTime(start.year, start.month, start.day + offset);
    var total = 0.0;
    for (final (account, weight) in assets) {
      total += account.snapshotOn(day).expected * weight;
    }
    series.add(total);
    if (total < low) {
      low = total;
      lowDate = day;
    }
    if (total < 0 && firstNegative == null) firstNegative = day;
  }

  return ProjectionOutlook(
    series: series,
    start: start,
    low: series.isEmpty ? 0 : low,
    lowDate: lowDate,
    firstNegativeDate: firstNegative,
  );
}

/// One dated movement the forecast expects, named for a list.
class UpcomingMovement {
  final DateTime date;
  final String description;
  final String accountId;
  final String accountName;
  final String currencySymbol;
  final double amount;
  final PrognosisEventSource source;

  /// False for a projection the user chose not to count against the balance.
  final bool counted;

  const UpcomingMovement({
    required this.date,
    required this.description,
    required this.accountId,
    required this.accountName,
    required this.currencySymbol,
    required this.amount,
    required this.source,
    this.counted = true,
  });

  bool get isIncome => amount > 0;
}

/// What the forecast has dated over the next [days], soonest first.
///
/// Only asset accounts: a scheduled card payment shows as the money leaving
/// the account that pays it, and counting the card's own side would have it
/// twice. The biggest movement wins a tie so that a day's rent sorts above
/// its coffee.
List<UpcomingMovement> upcomingMovements(
  AccountPrognosisResult prognosis, {
  required DateTime reference,
  int days = 30,
  int limit = 8,
}) {
  final start = prognosisStartOfDay(reference);
  final end = DateTime(start.year, start.month, start.day + days);

  final movements = <UpcomingMovement>[];
  for (final account in prognosis.accounts) {
    if (account.accountType != 'asset') continue;
    for (final event in account.events) {
      final day = prognosisStartOfDay(event.date);
      if (day.isBefore(start) || day.isAfter(end)) continue;
      if (event.expectedDelta == 0) continue;
      movements.add(
        UpcomingMovement(
          date: day,
          description: event.description,
          accountId: account.accountId,
          accountName: account.accountName,
          currencySymbol: account.currencySymbol,
          amount: event.expectedDelta,
          source: event.source,
          counted: event.counted,
        ),
      );
    }
  }

  movements.sort((a, b) {
    final byDate = a.date.compareTo(b.date);
    if (byDate != 0) return byDate;
    return b.amount.abs().compareTo(a.amount.abs());
  });

  return movements.take(limit).toList();
}

/// How the budgets are holding up.
class BudgetHealth {
  final double spent;
  final double budgeted;

  /// Budgets still inside what was set for them, and those past it.
  final int within;
  final int over;

  /// What is spent beyond the share of the budget the month has earned so
  /// far. Positive means spending faster than the month is passing; negative
  /// means there is room in hand.
  final double pace;

  const BudgetHealth({
    required this.spent,
    required this.budgeted,
    required this.within,
    required this.over,
    required this.pace,
  });

  int get counted => within + over;
  bool get hasBudgets => counted > 0;
  double get progress => budgeted == 0 ? 0 : spent / budgeted;
  bool get aheadOfPace => pace > 0;
}

/// Reads [budgets] against the part of the month already gone.
///
/// Only budgets with an amount set are counted: one with nothing set has
/// nothing to hold to. Firefly also runs weekly and yearly budgets, and this
/// measures all of them against the calendar month, which is the period the
/// dashboard itself is about. [rates] adds them up in the primary currency.
BudgetHealth budgetHealth(
  List<Budget> budgets, {
  required DateTime reference,
  PrimaryRates? rates,
}) {
  final counted = budgets
      .where((budget) => budget.active && budget.autoBudgetAmount > 0)
      .toList();

  var spent = 0.0;
  var budgeted = 0.0;
  var within = 0;
  var over = 0;
  for (final budget in counted) {
    final rate = rates == null ? 1.0 : rates.rateOf(budget.currencyCode);
    if (rate != null) {
      spent += budget.spent * rate;
      budgeted += budget.autoBudgetAmount * rate;
    }
    if (budget.spent > budget.autoBudgetAmount) {
      over++;
    } else {
      within++;
    }
  }

  final daysInMonth = DateTime(reference.year, reference.month + 1, 0).day;
  final monthGone = reference.day / daysInMonth;

  return BudgetHealth(
    spent: spent,
    budgeted: budgeted,
    within: within,
    over: over,
    pace: spent - budgeted * monthGone,
  );
}
