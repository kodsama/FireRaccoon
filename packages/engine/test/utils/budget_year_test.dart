import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

Budget _read({
  required double spent,
  required double amount,
  AutoBudgetPeriod? period,
  String id = 'holidays',
}) => Budget(
  id: id,
  name: 'Holidays',
  active: true,
  spent: spent,
  autoBudgetAmount: amount,
  autoBudgetType: AutoBudgetType.reset,
  autoBudgetPeriod: period,
);

void main() {
  group('budgetMonthShare', () {
    test('a monthly or unset limit is already the month', () {
      expect(
        budgetMonthShare(amount: 1400, budgetPeriod: AutoBudgetPeriod.monthly),
        1400,
      );
      expect(budgetMonthShare(amount: 1400, budgetPeriod: null), 1400);
    });

    test('a longer period is spread evenly over the months it covers', () {
      expect(
        budgetMonthShare(amount: 300000, budgetPeriod: AutoBudgetPeriod.yearly),
        25000,
      );
      expect(
        budgetMonthShare(
          amount: 300000,
          budgetPeriod: AutoBudgetPeriod.halfYear,
        ),
        50000,
      );
      expect(
        budgetMonthShare(
          amount: 300000,
          budgetPeriod: AutoBudgetPeriod.quarterly,
        ),
        100000,
      );
    });

    test('a week or a day is averaged over the months of a year', () {
      expect(
        budgetMonthShare(amount: 120, budgetPeriod: AutoBudgetPeriod.weekly),
        closeTo(520, 1e-9),
      );
      expect(
        budgetMonthShare(amount: 10, budgetPeriod: AutoBudgetPeriod.daily),
        closeTo(304.1666, 0.001),
      );
    });
  });

  group('budgetMonthSeries', () {
    test('a yearly budget gives each month its own spend and its share', () {
      // September is running, so the reads stop there.
      final reads = {
        1: _read(spent: 100, amount: 300000, period: AutoBudgetPeriod.yearly),
        2: _read(spent: 9000, amount: 300000, period: AutoBudgetPeriod.yearly),
        3: _read(spent: 0, amount: 300000, period: AutoBudgetPeriod.yearly),
        4: _read(spent: 250, amount: 300000, period: AutoBudgetPeriod.yearly),
        5: _read(spent: 40000, amount: 300000, period: AutoBudgetPeriod.yearly),
        6: _read(spent: 300, amount: 300000, period: AutoBudgetPeriod.yearly),
        7: _read(spent: 0, amount: 300000, period: AutoBudgetPeriod.yearly),
        8: _read(spent: 120, amount: 300000, period: AutoBudgetPeriod.yearly),
        9: _read(spent: 800, amount: 300000, period: AutoBudgetPeriod.yearly),
      };

      final series = budgetMonthSeries(reads);

      expect(series, hasLength(12));
      expect(
        [for (final m in series.take(9)) m?.spent],
        [100, 9000, 0, 250, 40000, 300, 0, 120, 800],
      );
      expect(series.take(9).every((m) => m?.limit == 25000), isTrue);
      expect(series[9], isNull);
      expect(series[11], isNull);
    });

    test('a month with no read has no figures', () {
      final series = budgetMonthSeries({
        3: _read(spent: 40, amount: 1400, period: AutoBudgetPeriod.monthly),
      });

      expect(series[1], isNull);
      expect(series[2]?.spent, 40);
      expect(series[2]?.limit, 1400);
    });
  });

  group('budgetMonthlyAverage', () {
    test('averages the months with figures and counts those above it', () {
      final average = budgetMonthlyAverage(const [
        BudgetMonthFigures(spent: 100, limit: 25000),
        null,
        BudgetMonthFigures(spent: 9000, limit: 25000),
        BudgetMonthFigures(spent: 0, limit: 25000),
        BudgetMonthFigures(spent: 40000, limit: 25000),
      ]);

      expect(average?.spent, 49100 / 4);
      expect(average?.months, 4);
      expect(average?.above, 1);
    });

    test('no month with figures has no average', () {
      expect(budgetMonthlyAverage(const [null, null]), isNull);
      expect(budgetMonthlyAverage(const []), isNull);
    });
  });

  group('budgetOverAsWhole', () {
    test('a yearly budget is over when the year so far has spent more', () {
      final months = [
        for (final spent in <double>[
          100,
          9000,
          0,
          250,
          40000,
          300,
          0,
          120,
          800,
        ])
          BudgetMonthFigures(spent: spent, limit: 25000),
      ];

      // Over in one month, but 50,570 against 225,000 for the year so far.
      expect(tallyBudgetMonths(months).over, 1);
      expect(budgetOverAsWhole(months), isFalse);
    });

    test('is over once the year so far has spent past its limit', () {
      final months = List<BudgetMonthFigures?>.filled(
        4,
        const BudgetMonthFigures(spent: 30000, limit: 25000),
      );

      expect(budgetOverAsWhole(months), isTrue);
    });

    test('no limit or no figures is never over', () {
      expect(budgetOverAsWhole(const [null]), isFalse);
      expect(
        budgetOverAsWhole(const [BudgetMonthFigures(spent: 5, limit: 0)]),
        isFalse,
      );
    });
  });

  group('monthly budgets', () {
    test('each month is judged against that month limit, as before', () {
      final series = budgetMonthSeries({
        for (var month = 1; month <= 3; month++)
          month: _read(
            spent: month == 2 ? 1500 : 1000,
            amount: 1400,
            period: AutoBudgetPeriod.monthly,
          ),
      });

      final tally = tallyBudgetMonths(series);
      expect(tally.over, 1);
      expect(tally.within, 2);
      expect(series[1]?.limit, 1400);
    });

    test('a month without a limit is left out of the tally', () {
      // Limits set for January to March only; April to June carry none.
      final series = budgetMonthSeries({
        for (var month = 1; month <= 6; month++)
          month: _read(
            spent: 1000,
            amount: month <= 3 ? 1400 : 0,
            period: AutoBudgetPeriod.monthly,
          ),
      });

      final tally = tallyBudgetMonths(series);
      expect(tally.total, 3);
      expect(series[4]?.limit, 0);
      // 6,000 spent against the 4,200 that was set, so the year is over.
      expect(budgetOverAsWhole(series), isTrue);
      // The year header adds up the limits that were actually set.
      expect(series.fold<double>(0, (sum, m) => sum + (m?.limit ?? 0)), 4200);
    });
  });

  group('budgetMonthMetrics', () {
    test('a month review judges a yearly budget against its share', () {
      final metrics = budgetMonthMetrics([
        _read(spent: 9000, amount: 300000, period: AutoBudgetPeriod.yearly),
        _read(
          spent: 50,
          amount: 1400,
          period: AutoBudgetPeriod.monthly,
          id: 'telecom',
        ),
      ]);

      expect(metrics[0].spent, 9000);
      expect(metrics[0].periodLimit, 25000);
      expect(metrics[0].isOver, isFalse);
      expect(metrics[1].periodLimit, 1400);
    });
  });

  group('budgetUsedPercent', () {
    test('rounds to the nearest whole percent', () {
      expect(
        budgetUsedPercent(const BudgetMonthFigures(spent: 1234, limit: 1000)),
        123,
      );
      expect(
        budgetUsedPercent(const BudgetMonthFigures(spent: 1995, limit: 2000)),
        100,
      );
    });
  });
}
