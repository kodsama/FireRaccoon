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
