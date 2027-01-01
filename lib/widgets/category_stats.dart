import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import 'category_table.dart';

/// Money one payee took from a category over the stats window.
class CategoryPayeeSpend {
  final String name;
  final double total;
  final int trips;

  const CategoryPayeeSpend({
    required this.name,
    required this.total,
    required this.trips,
  });
}

/// What the ledger says about one category: this month and a usual month,
/// the spend per month over the last few months, where that money went, and
/// the latest lines filed under it.
class CategoryStats {
  final String name;
  final CategoryFlow flow;

  /// Withdrawals per month for the window ending at the current month, oldest
  /// first.
  final List<double> monthly;

  /// Payees in the window, largest first.
  final List<CategoryPayeeSpend> payees;

  /// Withdrawals and deposits, newest first.
  final List<Transaction> recent;

  /// Every line ever filed under the category, withdrawals and deposits.
  final int count;

  const CategoryStats({
    required this.name,
    required this.flow,
    required this.monthly,
    required this.payees,
    required this.recent,
    required this.count,
  });

  /// Stats for [name] from [transactions]. Lines are read per split, so a
  /// split journal counts each leg under its own category. [rates] adds them
  /// up in the primary currency; the recent lines stay as the ledger has them.
  static CategoryStats of(
    String name, {
    required List<Transaction> transactions,
    required DateTime now,
    PrimaryRates? rates,
    int months = 6,
    int recentCount = 5,
  }) {
    List<Transaction> linesOf(List<Transaction> journals) => [
      for (final journal in journals)
        for (final leg in journal.resolvedSplits())
          if (leg.categoryName == name &&
              (leg.type == 'withdrawal' || leg.type == 'deposit'))
            leg,
    ]..sort((a, b) => b.date.compareTo(a.date));

    final lines = linesOf(transactions);
    final valued = rates?.transactions(transactions) ?? transactions;

    final monthly = List<double>.filled(months, 0);
    final trips = <String, int>{};
    final totals = <String, double>{};
    for (final leg in linesOf(valued)) {
      if (leg.type != 'withdrawal') continue;
      final ago = (now.year - leg.date.year) * 12 + now.month - leg.date.month;
      if (ago < 0 || ago >= months) continue;
      monthly[months - 1 - ago] += leg.amount;
      if (leg.destinationName.isEmpty) continue;
      totals.update(
        leg.destinationName,
        (v) => v + leg.amount,
        ifAbsent: () => leg.amount,
      );
      trips.update(leg.destinationName, (v) => v + 1, ifAbsent: () => 1);
    }
    final payees = [
      for (final e in totals.entries)
        CategoryPayeeSpend(name: e.key, total: e.value, trips: trips[e.key]!),
    ]..sort((a, b) => b.total.compareTo(a.total));

    return CategoryStats(
      name: name,
      flow: categoryFlowsFor(valued, now)[name] ?? const CategoryFlow(),
      monthly: monthly,
      payees: payees,
      recent: lines.take(recentCount).toList(),
      count: lines.length,
    );
  }
}
