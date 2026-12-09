import 'package:clock/clock.dart';
import 'package:fireraccoon/providers/budget_year_providers.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/mock_firefly_service.dart';

void main() {
  test(
    'each month of the year carries that month spend against its limit',
    () async {
      final service = _SpendGrowsByMonth();
      final container = ProviderContainer(
        overrides: [apiServiceProvider.overrideWithValue(service)],
      );
      addTearDown(container.dispose);

      final year = await withClock(
        Clock.fixed(DateTime(2026, 9, 15)),
        () => container.read(budgetYearProvider.future),
      );

      expect(year.year, 2026);
      expect(year.currentMonth, 9);
      final months = year.monthsOf('1');
      expect(months, hasLength(12));
      expect(months[0]?.spent, 100);
      expect(months[5]?.spent, 600);
      expect(months[5]?.limit, 500);
      // Not reached yet: no figures, not a zero.
      expect(months[9], isNull);
    },
  );

  test('the running month is shown but not tallied', () async {
    final service = _SpendGrowsByMonth();
    final container = ProviderContainer(
      overrides: [apiServiceProvider.overrideWithValue(service)],
    );
    addTearDown(container.dispose);

    final year = await withClock(
      Clock.fixed(DateTime(2026, 9, 15)),
      () => container.read(budgetYearProvider.future),
    );

    // January to May are inside (May is exactly 100% of 500, so near, not
    // over). June to August are over. September has only just started.
    final tally = year.tallyFor('1');
    expect(tally.within, 5);
    expect(tally.over, 3);
    expect(tally.total, 8);
    expect(year.monthsOf('1')[8]?.spent, 900);
  });

  test(
    'a yearly budget shows each month spend against its share of the year',
    () async {
      final service = _YearlyHolidays();
      final container = ProviderContainer(
        overrides: [apiServiceProvider.overrideWithValue(service)],
      );
      addTearDown(container.dispose);

      final year = await withClock(
        Clock.fixed(DateTime(2026, 9, 15)),
        () => container.read(budgetYearProvider.future),
      );

      final months = year.monthsOf('holidays');
      expect([for (final m in months.take(4)) m?.spent], [100, 9000, 0, 250]);
      expect(months[0]?.limit, 25000);
      expect(months[1]?.limit, 25000);
      expect(year.periods['holidays'], AutoBudgetPeriod.yearly);
      expect(year.isPeriodic('holidays'), isTrue);
      expect(year.averageFor('holidays')?.months, 8);
      expect(months[9], isNull);
    },
  );
}

/// A yearly budget of 300,000 whose months spend unevenly. Firefly answers a
/// read for one month's window with that month's spend, which is what the
/// year view must use.
class _YearlyHolidays extends FakeFireflyService {
  _YearlyHolidays() : super(budgets: const []);

  static const _spent = <double>[100, 9000, 0, 250, 40000, 300, 0, 120, 800];

  @override
  Future<List<Budget>> getBudgets({DateTime? start, DateTime? end}) async {
    if (start == null) return const [];
    return [
      Budget(
        id: 'holidays',
        name: 'Holidays',
        active: true,
        spent: _spent[start.month - 1],
        autoBudgetAmount: 300000,
        autoBudgetType: AutoBudgetType.reset,
        autoBudgetPeriod: AutoBudgetPeriod.yearly,
      ),
    ];
  }
}

/// A monthly budget whose spend in a window is 100 for each month elapsed,
/// so the months of the year come out as 100, 200, 300 and so on.
class _SpendGrowsByMonth extends FakeFireflyService {
  _SpendGrowsByMonth() : super(budgets: const []);

  @override
  Future<List<Budget>> getBudgets({DateTime? start, DateTime? end}) async {
    if (start == null) return const [];
    return [
      Budget(
        id: '1',
        name: 'Food',
        active: true,
        spent: 100 * start.month.toDouble(),
        autoBudgetAmount: 500,
        autoBudgetType: AutoBudgetType.reset,
        autoBudgetPeriod: AutoBudgetPeriod.monthly,
      ),
    ];
  }
}
