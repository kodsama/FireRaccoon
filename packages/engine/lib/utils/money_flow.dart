import '../models/transaction.dart';
import 'date_range.dart';
import 'transaction_filters.dart';

/// What a stream in a [MoneyFlow] stands for. Only [category] carries a name
/// of its own; the others are worded by whoever draws the flow.
enum MoneyFlowKind {
  category,

  /// The smaller categories, folded together so the picture stays readable.
  other,

  /// What came in and was not spent.
  kept,

  /// What went out beyond what came in, so it was paid from money already
  /// there.
  fromReserves,
}

class MoneyFlowStream {
  final MoneyFlowKind kind;
  final String name;
  final double amount;

  /// Category keys this stream adds up. Empty for kept and from-savings,
  /// which stand for all money rather than one category.
  final List<String> categories;

  /// Six months ending in the anchor month, oldest first. Empty when no
  /// history was computed.
  final List<double> trend;

  /// The same stream over the comparison range, or null without one.
  final double? previous;

  /// Average of the five months before the anchor month.
  final double usual;

  /// Counterparties within the period, largest first.
  final List<MapEntry<String, double>> payees;

  /// Transactions in the period that touch this stream.
  final int count;

  const MoneyFlowStream({
    required this.kind,
    required this.amount,
    this.name = '',
    this.categories = const [],
    this.trend = const [],
    this.previous,
    this.usual = 0,
    this.payees = const [],
    this.count = 0,
  });
}

/// Where a period's money came from and where it went, balanced so both sides
/// add up to the same total.
class MoneyFlow {
  final List<MoneyFlowStream> sources;
  final List<MoneyFlowStream> uses;
  final double totalIn;
  final double totalOut;

  /// The months behind each stream's [MoneyFlowStream.trend], oldest first.
  final List<DateTime> trendMonths;

  /// Whether the period is one calendar month. A month is compared with what
  /// is usual for it; anything longer with the period before.
  final bool singleMonth;

  const MoneyFlow({
    required this.sources,
    required this.uses,
    required this.totalIn,
    required this.totalOut,
    this.trendMonths = const [],
    this.singleMonth = false,
  });

  static const empty = MoneyFlow(
    sources: [],
    uses: [],
    totalIn: 0,
    totalOut: 0,
  );

  bool get isEmpty => totalIn <= 0 && totalOut <= 0;

  /// The width of each side once balanced.
  double get total => totalIn > totalOut ? totalIn : totalOut;
}

enum MoneyFlowDirection { same, up, down }

class MoneyFlowChange {
  final MoneyFlowDirection direction;

  /// Whole percent away from the base, never negative.
  final int percent;

  const MoneyFlowChange(this.direction, this.percent);
}

/// How [value] compares with [base], or null when [base] is zero because a
/// percentage of nothing says nothing. Within 3% counts as the same: a few
/// kroner either way is not a change worth naming.
MoneyFlowChange? changeAgainst(double value, double base) {
  if (base <= 0) return null;
  final percent = ((value / base - 1) * 100).round();
  if (percent.abs() < 3) {
    return const MoneyFlowChange(MoneyFlowDirection.same, 0);
  }
  return MoneyFlowChange(
    percent > 0 ? MoneyFlowDirection.up : MoneyFlowDirection.down,
    percent.abs(),
  );
}

/// Income by category on one side, spending by category plus what was kept on
/// the other. Transfers move money between the user's own accounts and are
/// left out. When more went out than came in, the difference shows as a
/// source of its own rather than leaving the sides unequal.
///
/// [comparison] is the range the period is measured against. [now] anchors
/// the six-month trend unless [range] is a single calendar month, which
/// anchors on its own month.
MoneyFlow computeMoneyFlow(
  List<Transaction> ledger,
  DateRangeBounds range, {
  int maxSources = 4,
  int maxUses = 7,
  DateRangeBounds? comparison,
  DateTime? now,
}) {
  final transactions = withoutRevaluations(ledger);
  final inRange = filterByDateRange(transactions, range, (t) => t.date);
  final income = sortedCategorySumEntries(
    computeCategorySums(inRange.where((t) => t.type == 'deposit')),
  ).where((e) => e.value > 0).toList();
  final spending = sortedCategorySumEntries(
    computeCategorySums(inRange.where((t) => t.type == 'withdrawal')),
  ).where((e) => e.value > 0).toList();

  final totalIn = income.fold(0.0, (sum, e) => sum + e.value);
  final totalOut = spending.fold(0.0, (sum, e) => sum + e.value);
  if (totalIn <= 0 && totalOut <= 0) return MoneyFlow.empty;

  final singleMonth = _monthStartOf(range);
  final anchor =
      singleMonth ??
      _monthOf(now ?? range.end ?? range.start ?? DateTime(1970));
  final months = [
    for (var i = 5; i >= 0; i--) DateTime(anchor.year, anchor.month - i),
  ];

  final sourceGroups = _groupTop(income, maxSources);
  final useGroups = _groupTop(spending, maxUses);
  final tally = _tallyStreams(
    transactions,
    sourceGroups: sourceGroups,
    useGroups: useGroups,
    months: [for (final m in months) _monthBounds(m)],
    range: range,
    comparison: comparison,
  );

  MoneyFlowStream describe(_Group group, _Sums sums) => MoneyFlowStream(
    kind: group.kind,
    name: group.name,
    amount: group.amount,
    categories: group.members,
    trend: sums.trend,
    previous: comparison == null ? null : sums.previous,
    usual: sums.trend.take(5).fold(0.0, (sum, v) => sum + v) / 5,
    payees: _topPayees(sums.payees),
    count: sums.count,
  );

  final sources = [
    for (final (index, group) in sourceGroups.indexed)
      describe(group, tally.sources[index]),
  ];
  final uses = [
    for (final (index, group) in useGroups.indexed)
      describe(group, tally.uses[index]),
  ];
  if (totalIn > totalOut) {
    // Kept leads the list: it is the stream people look for first.
    uses.insert(
      0,
      describe(
        _Group(MoneyFlowKind.kept, '', totalIn - totalOut, const []),
        tally.kept,
      ),
    );
  } else if (totalOut > totalIn) {
    sources.add(
      MoneyFlowStream(
        kind: MoneyFlowKind.fromReserves,
        amount: totalOut - totalIn,
      ),
    );
  }
  return MoneyFlow(
    sources: sources,
    uses: uses,
    totalIn: totalIn,
    totalOut: totalOut,
    trendMonths: months,
    singleMonth: singleMonth != null,
  );
}

class _Group {
  const _Group(this.kind, this.name, this.amount, this.members);

  final MoneyFlowKind kind;
  final String name;
  final double amount;
  final List<String> members;
}

List<_Group> _groupTop(List<MapEntry<String, double>> sorted, int limit) {
  // Folding a single leftover would only rename it, so keep it as itself.
  final keep = sorted.length <= limit ? sorted.length : limit - 1;
  final groups = [
    for (final e in sorted.take(keep))
      _Group(
        e.key.isEmpty ? MoneyFlowKind.other : MoneyFlowKind.category,
        e.key,
        e.value,
        [e.key],
      ),
  ];
  final rest = sorted.skip(keep).toList();
  if (rest.isEmpty) return groups;
  final restAmount = rest.fold(0.0, (sum, e) => sum + e.value);
  final restKeys = [for (final e in rest) e.key];
  final i = groups.indexWhere((g) => g.kind == MoneyFlowKind.other);
  if (i >= 0) {
    final other = groups[i];
    groups[i] = _Group(MoneyFlowKind.other, '', other.amount + restAmount, [
      ...other.members,
      ...restKeys,
    ]);
  } else {
    groups.add(_Group(MoneyFlowKind.other, '', restAmount, restKeys));
  }
  return groups;
}

/// What one stream adds up to over the trend months, the comparison range and
/// the period, with the payees and transactions that make it up.
class _Sums {
  _Sums() : trend = List.filled(_trendMonths, 0.0);

  final List<double> trend;
  double previous = 0;
  final Map<String, double> payees = {};
  int count = 0;

  /// The last transaction counted, so two splits of one transaction in the
  /// same stream count it once.
  int _lastCounted = -1;
}

const _trendMonths = 6;

class _Tally {
  _Tally({
    required this.sources,
    required this.uses,
    required this.inflow,
    required this.outflow,
  });

  final List<_Sums> sources;
  final List<_Sums> uses;

  /// Every deposit and withdrawal, across all categories, for kept.
  final _Sums inflow;
  final _Sums outflow;

  /// Money in less money out, which is what kept stands for.
  _Sums get kept {
    final net = _Sums();
    for (var i = 0; i < net.trend.length; i++) {
      net.trend[i] = inflow.trend[i] - outflow.trend[i];
    }
    net.previous = inflow.previous - outflow.previous;
    return net;
  }
}

/// Reads every stream off [transactions] in one walk. Each stream is summed in
/// ledger order, which keeps the floating-point totals identical to summing
/// each stream on its own.
_Tally _tallyStreams(
  List<Transaction> transactions, {
  required List<_Group> sourceGroups,
  required List<_Group> useGroups,
  required List<DateRangeBounds> months,
  required DateRangeBounds range,
  DateRangeBounds? comparison,
}) {
  final tally = _Tally(
    sources: [for (final _ in sourceGroups) _Sums()],
    uses: [for (final _ in useGroups) _Sums()],
    inflow: _Sums(),
    outflow: _Sums(),
  );
  final sourceAt = _groupIndex(sourceGroups);
  final useAt = _groupIndex(useGroups);

  for (var index = 0; index < transactions.length; index++) {
    final t = transactions[index];
    final isDeposit = t.type == 'deposit';
    if (!isDeposit && t.type != 'withdrawal') continue;
    final all = isDeposit ? tally.inflow : tally.outflow;
    final sums = isDeposit ? tally.sources : tally.uses;
    final groupAt = isDeposit ? sourceAt : useAt;
    final month = _bucketOf(t.date, months);
    final compared = comparison != null && comparison.contains(t.date);
    final inPeriod = range.contains(t.date);

    for (final split in t.resolvedSplits()) {
      final amount = split.amount;
      if (month >= 0) all.trend[month] += amount;
      if (compared) all.previous += amount;

      final group = groupAt[categoryGroupKey(split.categoryName)];
      if (group == null) continue;
      final stream = sums[group];
      if (month >= 0) stream.trend[month] += amount;
      if (compared) stream.previous += amount;
      if (!inPeriod) continue;
      // Money out goes to a payee; money in comes from a payer.
      final name = (isDeposit ? split.sourceName : split.destinationName)
          .trim();
      if (name.isNotEmpty) {
        stream.payees[name] = (stream.payees[name] ?? 0) + amount;
      }
      if (stream._lastCounted != index) {
        stream._lastCounted = index;
        stream.count++;
      }
    }
  }
  return tally;
}

Map<String, int> _groupIndex(List<_Group> groups) => {
  for (var group = 0; group < groups.length; group++)
    for (final key in groups[group].members) key: group,
};

/// The index of the month [date] falls in, or -1 when none of [months] does.
int _bucketOf(DateTime date, List<DateRangeBounds> months) {
  for (var i = 0; i < months.length; i++) {
    if (months[i].contains(date)) return i;
  }
  return -1;
}

double _sumSplits(
  Iterable<Transaction> transactions,
  DateRangeBounds bounds,
  String type,
) {
  var total = 0.0;
  for (final t in transactions) {
    if (t.type != type || !bounds.contains(t.date)) continue;
    for (final split in t.resolvedSplits()) {
      total += split.amount;
    }
  }
  return total;
}

List<MapEntry<String, double>> _topPayees(Map<String, double> totals) {
  const shown = 8;
  final sorted = totals.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return sorted.take(shown).toList();
}

/// The first day of [range] when it is exactly one calendar month, else null.
DateTime? _monthStartOf(DateRangeBounds range) {
  final start = range.start;
  final end = range.end;
  if (start != null &&
      end != null &&
      start.day == 1 &&
      end.day == 1 &&
      (end.year * 12 + end.month) - (start.year * 12 + start.month) == 1) {
    return DateTime(start.year, start.month);
  }
  return null;
}

DateTime _monthOf(DateTime date) => DateTime(date.year, date.month);

DateRangeBounds _monthBounds(DateTime month) =>
    DateRangeBounds(start: month, end: DateTime(month.year, month.month + 1));

/// What came in and what went out over [range], by the same rules the money
/// flow uses: deposits and withdrawals only, transfers left out. Kept is the
/// difference.
({double income, double spending}) flowTotals(
  Iterable<Transaction> transactions,
  DateRangeBounds range,
) => (
  income: _sumSplits(transactions, range, 'deposit'),
  spending: _sumSplits(transactions, range, 'withdrawal'),
);
