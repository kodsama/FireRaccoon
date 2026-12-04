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

  const MoneyFlowStream({
    required this.kind,
    required this.amount,
    this.name = '',
  });
}

/// Where a period's money came from and where it went, balanced so both sides
/// add up to the same total.
class MoneyFlow {
  final List<MoneyFlowStream> sources;
  final List<MoneyFlowStream> uses;
  final double totalIn;
  final double totalOut;

  const MoneyFlow({
    required this.sources,
    required this.uses,
    required this.totalIn,
    required this.totalOut,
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

/// Income by category on one side, spending by category plus what was kept on
/// the other. Transfers move money between the user's own accounts and are
/// left out. When more went out than came in, the difference shows as a
/// source of its own rather than leaving the sides unequal.
MoneyFlow computeMoneyFlow(
  List<Transaction> transactions,
  DateRangeBounds range, {
  int maxSources = 4,
  int maxUses = 7,
}) {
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

  final sources = _topWithOther(income, maxSources);
  final uses = _topWithOther(spending, maxUses);
  if (totalIn > totalOut) {
    // Kept leads the list: it is the stream people look for first.
    uses.insert(
      0,
      MoneyFlowStream(kind: MoneyFlowKind.kept, amount: totalIn - totalOut),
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
  );
}

List<MoneyFlowStream> _topWithOther(
  List<MapEntry<String, double>> sorted,
  int limit,
) {
  // Folding a single leftover would only rename it, so keep it as itself.
  final keep = sorted.length <= limit ? sorted.length : limit - 1;
  final streams = [
    for (final e in sorted.take(keep))
      MoneyFlowStream(
        kind: e.key.isEmpty ? MoneyFlowKind.other : MoneyFlowKind.category,
        name: e.key,
        amount: e.value,
      ),
  ];
  final rest = sorted.skip(keep).fold(0.0, (sum, e) => sum + e.value);
  if (rest > 0) {
    final i = streams.indexWhere((s) => s.kind == MoneyFlowKind.other);
    if (i >= 0) {
      streams[i] = MoneyFlowStream(
        kind: MoneyFlowKind.other,
        amount: streams[i].amount + rest,
      );
    } else {
      streams.add(MoneyFlowStream(kind: MoneyFlowKind.other, amount: rest));
    }
  }
  return streams;
}
