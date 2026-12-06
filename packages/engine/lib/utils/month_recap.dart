import '../models/transaction.dart';
import 'date_range.dart';
import 'transaction_filters.dart';

/// How far back a month is judged: the usual is the average of these months,
/// and a best-since claim cannot reach past them.
const int kRecapLookbackMonths = 12;

/// Within this many percent of the usual, a category reads as about usual.
const int kRecapUsualBandPercent = 3;

enum RecapLabel {
  aboutUsual,
  moreThanUsual,
  lessThanUsual,
  bestThisYear,
  newThisMonth,
}

class MonthRecapRow {
  final String name;
  final double amount;
  final double usual;
  final RecapLabel label;

  /// Rounded percent away from the usual. Zero when there is no usual to
  /// compare with.
  final int percentFromUsual;

  const MonthRecapRow({
    required this.name,
    required this.amount,
    required this.usual,
    required this.label,
    required this.percentFromUsual,
  });
}

class MonthRecap {
  final DateTime month;
  final double income;
  final double spending;

  /// Income minus spending, the same figure the money flow card calls kept.
  final double kept;

  /// First month of the run this month beats, when it beats every month in
  /// that run and kept is positive. Null otherwise.
  final DateTime? bestSince;

  final List<MonthRecapRow> incomeRows;
  final List<MonthRecapRow> spendingRows;

  const MonthRecap({
    required this.month,
    required this.income,
    required this.spending,
    required this.kept,
    required this.bestSince,
    required this.incomeRows,
    required this.spendingRows,
  });

  bool get isBestSince => bestSince != null;

  bool get hasActivity => income > 0 || spending > 0;
}

/// The newest month that has ended, which is what a recap is written about.
DateTime lastClosedMonth(DateTime today) =>
    DateTime(today.year, today.month - 1);

/// Income, spending and their per-category sums for one calendar month.
class _MonthTotals {
  final double income;
  final double spending;
  final Map<String, double> incomeByCategory;
  final Map<String, double> spendingByCategory;

  const _MonthTotals({
    required this.income,
    required this.spending,
    required this.incomeByCategory,
    required this.spendingByCategory,
  });

  double get kept => income - spending;
}

_MonthTotals _totalsFor(List<Transaction> transactions, DateTime start) {
  final range = DateRangeBounds(
    start: start,
    end: DateTime(start.year, start.month + 1),
  );
  final inMonth = filterByDateRange(transactions, range, (t) => t.date);
  final incomeByCategory = computeCategorySums(
    inMonth.where((t) => t.type == 'deposit'),
  );
  final spendingByCategory = computeCategorySums(
    inMonth.where((t) => t.type == 'withdrawal'),
  );
  return _MonthTotals(
    income: incomeByCategory.values.fold(0.0, (sum, v) => sum + v),
    spending: spendingByCategory.values.fold(0.0, (sum, v) => sum + v),
    incomeByCategory: incomeByCategory,
    spendingByCategory: spendingByCategory,
  );
}

/// Recap of [month], judged against the [kRecapLookbackMonths] before it.
///
/// Transfers are left out, as they are everywhere a flow is measured. Any day
/// within [month] selects it.
MonthRecap computeMonthRecap(List<Transaction> ledger, DateTime month) {
  final transactions = withoutRevaluations(ledger);
  final current = DateTime(month.year, month.month);

  DateTime monthsBefore(int n) => DateTime(current.year, current.month - n);

  final priorStarts = [
    for (var n = 1; n <= kRecapLookbackMonths; n++) monthsBefore(n),
  ];
  final yearStarts = [
    for (var m = 1; m < current.month; m++) DateTime(current.year, m),
  ];
  final totals = <DateTime, _MonthTotals>{
    for (final start in [current, ...priorStarts, ...yearStarts])
      start: _totalsFor(transactions, start),
  };
  final now = totals[current]!;

  final bestSince = _bestSince(now.kept, [
    for (final start in priorStarts) totals[start]!.kept,
  ], current);

  final incomeRows = _rows(
    now.incomeByCategory,
    (name) => [
      for (final start in priorStarts)
        totals[start]!.incomeByCategory[name] ?? 0,
    ],
    yearBefore: (name) => [
      for (final start in yearStarts)
        totals[start]!.incomeByCategory[name] ?? 0,
    ],
  );
  final spendingRows = _rows(
    now.spendingByCategory,
    (name) => [
      for (final start in priorStarts)
        totals[start]!.spendingByCategory[name] ?? 0,
    ],
  );

  return MonthRecap(
    month: current,
    income: now.income,
    spending: now.spending,
    kept: now.kept,
    bestSince: bestSince,
    incomeRows: incomeRows,
    spendingRows: spendingRows,
  );
}

/// Walks back from the month before [current] while earlier months keep at
/// least as much as this one. The first month beaten by the run is where
/// the claim starts; a month that beats nothing earns no claim.
DateTime? _bestSince(double kept, List<double> priorKept, DateTime current) {
  if (kept <= 0) return null;
  var beaten = 0;
  for (final prior in priorKept) {
    if (prior >= kept) break;
    beaten++;
  }
  if (beaten == 0) return null;
  return DateTime(current.year, current.month - beaten);
}

/// Rows for one side of the month, biggest first. [yearBefore] is given for
/// income only: a category that peaked this year earns the best-this-year
/// label instead of a comparison with the usual.
List<MonthRecapRow> _rows(
  Map<String, double> currentByCategory,
  List<double> Function(String name) priorAmounts, {
  List<double> Function(String name)? yearBefore,
}) {
  final rows = <MonthRecapRow>[];
  for (final entry in currentByCategory.entries) {
    if (entry.value <= 0) continue;
    final name = entry.key;
    final prior = priorAmounts(name);
    final usual = prior.fold(0.0, (sum, v) => sum + v) / prior.length;
    final percent = usual == 0
        ? 0
        : ((entry.value - usual) / usual * 100).round();

    final RecapLabel label;
    if (yearBefore != null && _isBestThisYear(entry.value, yearBefore(name))) {
      label = RecapLabel.bestThisYear;
    } else if (prior.every((v) => v == 0)) {
      label = RecapLabel.newThisMonth;
    } else if (percent.abs() < kRecapUsualBandPercent) {
      label = RecapLabel.aboutUsual;
    } else {
      label = percent > 0 ? RecapLabel.moreThanUsual : RecapLabel.lessThanUsual;
    }

    rows.add(
      MonthRecapRow(
        name: name,
        amount: entry.value,
        usual: usual,
        label: label,
        percentFromUsual: percent,
      ),
    );
  }
  rows.sort((a, b) => b.amount.compareTo(a.amount));
  return rows;
}

/// Strictly above every earlier month of the year that had any amount, so a
/// tie with last month is not a new best. [yearBefore] holds earlier months only.
bool _isBestThisYear(double current, List<double> yearBefore) {
  final earlier = yearBefore.where((v) => v != 0).toList();
  if (earlier.isEmpty) return false;
  return current > earlier.reduce((a, b) => a > b ? a : b);
}
