import 'package:fireraccoon_engine/fireraccoon_engine.dart';

/// What the ledger says about one payee: money out to it, how often, and what
/// it is usually filed under.
class PayeeStats {
  final double total;
  final int count;
  final DateTime? lastPaid;
  final String? usualCategory;
  final String currencySymbol;

  /// Newest first.
  final List<Transaction> recent;

  /// Withdrawals per month for the 12 months ending at the current one,
  /// oldest first.
  final List<double> monthly;

  const PayeeStats({
    required this.total,
    required this.count,
    required this.lastPaid,
    required this.usualCategory,
    required this.currencySymbol,
    required this.recent,
    required this.monthly,
  });

  double get average => count == 0 ? 0 : total / count;

  /// Stats for every payee name in one pass over [transactions], so a long
  /// list does not rescan the ledger once per card. [rates] adds up in the
  /// primary currency; the recent payments stay as the ledger has them.
  static Map<String, PayeeStats> byPayee(
    List<Transaction> transactions, {
    PrimaryRates? rates,
    int recentCount = 5,
    DateTime? now,
  }) {
    final today = now ?? DateTime.now();
    final legs = _legsByPayee(transactions);
    final valued = rates == null
        ? legs
        : _legsByPayee(rates.transactions(transactions));
    return {
      for (final MapEntry(key: name, value: paid) in legs.entries)
        name: _of(
          paid,
          valued[name] ?? const [],
          rates?.primary.symbol ?? paid.first.currencySymbol,
          recentCount,
          today,
        ),
    };
  }

  static Map<String, List<Transaction>> _legsByPayee(
    List<Transaction> transactions,
  ) {
    final legs = <String, List<Transaction>>{};
    for (final t in transactions) {
      for (final leg in t.resolvedSplits()) {
        if (leg.type != 'withdrawal' || leg.destinationName.isEmpty) continue;
        legs.putIfAbsent(leg.destinationName, () => []).add(leg);
      }
    }
    return legs;
  }

  /// Sums [legs] into the 12 calendar months ending at [now]'s month, oldest
  /// first. Anything older is left out.
  static List<double> monthlyTotals(Iterable<Transaction> legs, DateTime now) {
    final months = List<double>.filled(12, 0);
    for (final t in legs) {
      final ago = (now.year - t.date.year) * 12 + now.month - t.date.month;
      if (ago >= 0 && ago < 12) months[11 - ago] += t.amount;
    }
    return months;
  }

  /// Counted and listed from [legs], added up from [valued].
  static PayeeStats _of(
    List<Transaction> legs,
    List<Transaction> valued,
    String symbol,
    int recentCount,
    DateTime now,
  ) {
    final sorted = [...legs]..sort((a, b) => b.date.compareTo(a.date));
    final perCategory = <String, int>{};
    final total = valued.fold(0.0, (sum, t) => sum + t.amount);
    for (final t in sorted) {
      if (t.categoryName.isNotEmpty) {
        perCategory[t.categoryName] = (perCategory[t.categoryName] ?? 0) + 1;
      }
    }
    // Ties go to the category used most recently, which is the one a new
    // payment would most likely follow.
    String? usual;
    var best = 0;
    for (final t in sorted) {
      final n = perCategory[t.categoryName] ?? 0;
      if (n > best) {
        best = n;
        usual = t.categoryName;
      }
    }
    return PayeeStats(
      total: total,
      count: sorted.length,
      lastPaid: sorted.first.date,
      usualCategory: usual,
      currencySymbol: symbol,
      recent: sorted.take(recentCount).toList(),
      monthly: monthlyTotals(valued, now),
    );
  }
}
