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

  MoneyFlowStream describe(_Group group, String type) {
    final measure = _measure(transactions, group, type);
    final members = group.members.toSet();
    final trend = [for (final m in months) measure(_monthBounds(m))];
    final isKept = group.kind == MoneyFlowKind.kept;
    return MoneyFlowStream(
      kind: group.kind,
      name: group.name,
      amount: group.amount,
      categories: group.members,
      trend: trend,
      previous: comparison == null ? null : measure(comparison),
      usual: trend.take(5).fold(0.0, (sum, v) => sum + v) / 5,
      payees: isKept
          ? const []
          : _payeesFor(transactions, range, type, members),
      count: isKept ? 0 : _countFor(transactions, range, type, members),
    );
  }

  final sources = [
    for (final g in _groupTop(income, maxSources)) describe(g, 'deposit'),
  ];
  final uses = [
    for (final g in _groupTop(spending, maxUses)) describe(g, 'withdrawal'),
  ];
  if (totalIn > totalOut) {
    // Kept leads the list: it is the stream people look for first.
    uses.insert(
      0,
      describe(
        _Group(MoneyFlowKind.kept, '', totalIn - totalOut, const []),
        'withdrawal',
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

/// The stream's amount over a range. Kept is money in less money out across
/// every category, so it has no member list of its own.
double Function(DateRangeBounds bounds) _measure(
  List<Transaction> transactions,
  _Group group,
  String type,
) {
  if (group.kind == MoneyFlowKind.kept) {
    return (bounds) =>
        _sumSplits(transactions, bounds, 'deposit', null) -
        _sumSplits(transactions, bounds, 'withdrawal', null);
  }
  final members = group.members.toSet();
  return (bounds) => _sumSplits(transactions, bounds, type, members);
}

double _sumSplits(
  Iterable<Transaction> transactions,
  DateRangeBounds bounds,
  String type,
  Set<String>? members,
) {
  var total = 0.0;
  for (final t in transactions) {
    if (t.type != type || !bounds.contains(t.date)) continue;
    for (final split in t.resolvedSplits()) {
      if (members == null ||
          members.contains(categoryGroupKey(split.categoryName))) {
        total += split.amount;
      }
    }
  }
  return total;
}

List<MapEntry<String, double>> _payeesFor(
  Iterable<Transaction> transactions,
  DateRangeBounds range,
  String type,
  Set<String> members,
) {
  const shown = 8;
  final totals = <String, double>{};
  for (final t in transactions) {
    if (t.type != type || !range.contains(t.date)) continue;
    for (final split in t.resolvedSplits()) {
      if (!members.contains(categoryGroupKey(split.categoryName))) continue;
      // Money out goes to a payee; money in comes from a payer.
      final name =
          (type == 'withdrawal' ? split.destinationName : split.sourceName)
              .trim();
      if (name.isEmpty) continue;
      totals[name] = (totals[name] ?? 0) + split.amount;
    }
  }
  final sorted = totals.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return sorted.take(shown).toList();
}

int _countFor(
  Iterable<Transaction> transactions,
  DateRangeBounds range,
  String type,
  Set<String> members,
) {
  return transactions.where((t) {
    return t.type == type &&
        range.contains(t.date) &&
        t.resolvedSplits().any(
          (split) => members.contains(categoryGroupKey(split.categoryName)),
        );
  }).length;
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
  income: _sumSplits(transactions, range, 'deposit', null),
  spending: _sumSplits(transactions, range, 'withdrawal', null),
);
