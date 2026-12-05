import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import '../utils/budget_year.dart';
import 'budget_period_providers.dart';

/// Every budget's spent against its limit for each month of this year, up to
/// the current one. Built from the same per-month metrics the budget cards
/// read, so the year view and the cards cannot disagree.
final budgetYearProvider = FutureProvider<BudgetYear>((ref) async {
  final now = clock.now();
  final year = now.year;
  final currentMonth = now.month;
  final monthly = await Future.wait([
    for (var month = 1; month <= currentMonth; month++)
      ref.watch(
        budgetPeriodMetricsProvider(
          PeriodSelection.custom(
            from: DateTime(year, month, 1),
            to: DateTime(year, month + 1, 0),
          ),
        ).future,
      ),
  ]);

  final byBudget = <String, List<BudgetMonthFigures?>>{};
  for (var index = 0; index < monthly.length; index++) {
    for (final entry in monthly[index].entries) {
      final months = byBudget.putIfAbsent(
        entry.key,
        () => List<BudgetMonthFigures?>.filled(12, null),
      );
      months[index] = BudgetMonthFigures(
        spent: entry.value.spent,
        limit: entry.value.periodLimit,
      );
    }
  }
  return BudgetYear(year: year, currentMonth: currentMonth, byBudget: byBudget);
});
