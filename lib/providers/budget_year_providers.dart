import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import '../utils/budget_year.dart';
import 'budget_period_providers.dart';

/// Every budget's spent against its limit for each month of this year, up to
/// the current one. Each month is read for its own window, so a yearly budget
/// shows what that month cost, measured against its share of the year.
final budgetYearProvider = FutureProvider<BudgetYear>((ref) async {
  final now = clock.now();
  final year = now.year;
  final currentMonth = now.month;
  final monthly = await Future.wait([
    for (var month = 1; month <= currentMonth; month++)
      ref.watch(budgetMonthReadsProvider(DateTime(year, month, 1)).future),
  ]);

  final readsByBudget = <String, Map<int, Budget>>{};
  final periods = <String, AutoBudgetPeriod?>{};
  for (var index = 0; index < monthly.length; index++) {
    for (final budget in monthly[index]) {
      readsByBudget.putIfAbsent(budget.id, () => {})[index + 1] = budget;
      periods[budget.id] = budget.autoBudgetPeriod;
    }
  }
  return BudgetYear(
    year: year,
    currentMonth: currentMonth,
    byBudget: {
      for (final entry in readsByBudget.entries)
        entry.key: budgetMonthSeries(entry.value),
    },
    periods: periods,
  );
});
