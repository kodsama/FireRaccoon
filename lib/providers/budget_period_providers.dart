import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import 'data_providers.dart';

final budgetPeriodMetricsProvider =
    FutureProvider.family<BudgetMetricsMap, PeriodSelection>((
      ref,
      selection,
    ) async {
      final service = await requireFireflyService(
        ref,
        'budgetPeriodMetricsProvider',
      );
      return budgetPeriodMetricsFor(
        range: selection.range(reference: clock.now()),
        now: DateTime.now(),
        loadBudgets: (window) async => window == null
            ? await ref.watch(budgetsProvider.future)
            : await service.getBudgets(start: window.start, end: window.end),
      );
    });

/// Each budget as Firefly reports it for one calendar month's own window,
/// keyed by the first day of that month. A yearly budget read for its year
/// would answer with the year's spend, so the year view asks month by month.
final budgetMonthReadsProvider = FutureProvider.family<List<Budget>, DateTime>((
  ref,
  monthStart,
) async {
  final service = await requireFireflyService(ref, 'budgetMonthReadsProvider');
  final range = PeriodSelection.custom(
    from: monthStart,
    to: DateTime(monthStart.year, monthStart.month + 1, 0),
  ).range(reference: clock.now());
  return service.getBudgets(start: range.start, end: range.end);
});
