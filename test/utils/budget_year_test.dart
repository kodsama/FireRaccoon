import 'package:fireraccoon/utils/budget_year.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('classifyBudgetMonth', () {
    test('under the 90% line is under', () {
      expect(
        classifyBudgetMonth(spent: 899, limit: 1000),
        BudgetMonthBand.under,
      );
    });

    test('exactly 90% is already near the limit', () {
      expect(
        classifyBudgetMonth(spent: 900, limit: 1000),
        BudgetMonthBand.near,
      );
    });

    test('exactly the limit is near, not over', () {
      expect(
        classifyBudgetMonth(spent: 1000, limit: 1000),
        BudgetMonthBand.near,
      );
    });

    test('one cent past the limit is over', () {
      expect(
        classifyBudgetMonth(spent: 1000.01, limit: 1000),
        BudgetMonthBand.over,
      );
    });

    test('no limit has no band to fall in', () {
      expect(classifyBudgetMonth(spent: 50, limit: 0), isNull);
      expect(classifyBudgetMonth(spent: 50, limit: -1), isNull);
    });

    test('nothing spent is under, even against a tiny limit', () {
      expect(classifyBudgetMonth(spent: 0, limit: 1), BudgetMonthBand.under);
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

  group('tallyBudgetMonths', () {
    test('counts inside and over months, skipping missing and limitless', () {
      final tally = tallyBudgetMonths(const [
        BudgetMonthFigures(spent: 100, limit: 1000),
        BudgetMonthFigures(spent: 950, limit: 1000),
        BudgetMonthFigures(spent: 1200, limit: 1000),
        null,
        BudgetMonthFigures(spent: 40, limit: 0),
      ]);

      expect(tally.within, 2);
      expect(tally.over, 1);
      expect(tally.total, 3);
    });
  });

  group('BudgetYear', () {
    // September is running, so January to August are the finished months.
    BudgetYear yearWith(List<BudgetMonthFigures?> months) => BudgetYear(
      year: 2026,
      currentMonth: 9,
      byBudget: {
        'food': [
          ...months,
          ...List<BudgetMonthFigures?>.filled(12 - months.length, null),
        ],
      },
    );

    test('the running month is left out of the count', () {
      final months = List<BudgetMonthFigures?>.filled(
        9,
        const BudgetMonthFigures(spent: 2000, limit: 1000),
      );
      final tally = yearWith(months).tallyFor('food');

      expect(tally.total, 8);
      expect(tally.over, 8);
      expect(tally.within, 0);
    });

    test('an unknown budget tallies nothing', () {
      final tally = yearWith(const []).tallyFor('missing');

      expect(tally.total, 0);
    });

    test('year totals include the running month', () {
      final months = List<BudgetMonthFigures?>.filled(
        9,
        const BudgetMonthFigures(spent: 100, limit: 400),
      );
      final totals = yearWith(months).yearTotalsFor('food');

      expect(totals.spent, 900);
      expect(totals.limit, 3600);
    });

    test('finished months are January to the month before the current one', () {
      expect(yearWith(const []).finishedMonths, 8);
    });
  });
}
