import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

Transaction _tx(String type, double amount, String category, DateTime date) {
  return Transaction(
    id: '$type-$category-$amount-${date.toIso8601String()}',
    type: type,
    date: date,
    amount: amount,
    description: 'Test',
    sourceName: 'A',
    destinationName: 'B',
    categoryName: category,
    currencySymbol: 'kr',
    currencyCode: 'SEK',
  );
}

DateTime _day(int year, int month) => DateTime(year, month, 10);

/// Puts [kept] into [month] as one deposit, with no spending.
Transaction _keptIn(int year, int month, double kept) =>
    _tx('deposit', kept, 'Salary', _day(year, month));

void main() {
  group('kept', () {
    test('is income minus spending, transfers left out', () {
      final recap = computeMonthRecap([
        _tx('deposit', 38400, 'Salary', _day(2026, 11)),
        _tx('deposit', 6200, 'Freelance', _day(2026, 11)),
        _tx('withdrawal', 14900, 'Housing', _day(2026, 11)),
        _tx('withdrawal', 5830, 'Groceries', _day(2026, 11)),
        _tx('transfer', 5000, 'Savings', _day(2026, 11)),
      ], DateTime(2026, 11));

      expect(recap.income, 44600);
      expect(recap.spending, 20730);
      expect(recap.kept, 23870);
    });

    test('is negative when more went out than came in', () {
      final recap = computeMonthRecap([
        _keptIn(2026, 11, 1000),
        _tx('withdrawal', 2500, 'Rent', _day(2026, 11)),
      ], DateTime(2026, 11));

      expect(recap.kept, -1500);
      expect(recap.bestSince, isNull);
    });

    test('only counts transactions dated inside the month', () {
      final recap = computeMonthRecap([
        _keptIn(2026, 10, 9000),
        _keptIn(2026, 11, 4000),
        _keptIn(2026, 12, 9000),
      ], DateTime(2026, 11, 20));

      expect(recap.month, DateTime(2026, 11));
      expect(recap.kept, 4000);
    });
  });

  group('best since', () {
    test('names the month after the last one this month fails to beat', () {
      // Nov 10 000 beats Oct, Sep, Aug, Jul and Jun, but not May at 12 000.
      final recap = computeMonthRecap([
        _keptIn(2026, 11, 10000),
        _keptIn(2026, 10, 8000),
        _keptIn(2026, 9, 7900),
        _keptIn(2026, 8, 9200),
        _keptIn(2026, 7, 4800),
        _keptIn(2026, 6, 6100),
        _keptIn(2026, 5, 12000),
      ], DateTime(2026, 11));

      expect(recap.isBestSince, isTrue);
      expect(recap.bestSince, DateTime(2026, 6));
    });

    test('is not claimed when the month before was at least as good', () {
      final recap = computeMonthRecap([
        _keptIn(2026, 11, 10000),
        _keptIn(2026, 10, 12000),
      ], DateTime(2026, 11));

      expect(recap.bestSince, isNull);
    });

    test('reaches back the whole lookback when nothing beats it', () {
      final recap = computeMonthRecap([
        _keptIn(2026, 11, 10000),
        for (var n = 1; n <= kRecapLookbackMonths; n++)
          _keptIn(2026, 11 - n, 1000),
      ], DateTime(2026, 11));

      expect(recap.bestSince, DateTime(2025, 11));
    });

    test('is not claimed for a month that kept nothing', () {
      final recap = computeMonthRecap([
        _keptIn(2026, 10, 500),
      ], DateTime(2026, 11));

      expect(recap.kept, 0);
      expect(recap.bestSince, isNull);
    });
  });

  group('category rows', () {
    test('compare the month with the average of the twelve before', () {
      final history = [
        for (var n = 1; n <= 12; n++)
          _tx('withdrawal', 6000, 'Groceries', _day(2026, 11 - n)),
      ];
      final recap = computeMonthRecap([
        ...history,
        _tx('withdrawal', 5830, 'Groceries', _day(2026, 11)),
        _tx('withdrawal', 3480, 'Shopping', _day(2026, 11)),
        _tx('withdrawal', 3000, 'Shopping', _day(2026, 10)),
      ], DateTime(2026, 11));

      final groceries = recap.spendingRows.firstWhere(
        (r) => r.name == 'Groceries',
      );
      expect(groceries.usual, 6000);
      expect(groceries.label, RecapLabel.lessThanUsual);
      expect(groceries.percentFromUsual, -3);

      final shopping = recap.spendingRows.firstWhere(
        (r) => r.name == 'Shopping',
      );
      expect(shopping.usual, 250);
      expect(shopping.label, RecapLabel.moreThanUsual);
      expect(shopping.percentFromUsual, 1292);
    });

    test('within three percent of the usual reads as about usual', () {
      final recap = computeMonthRecap([
        for (var n = 1; n <= 12; n++)
          _tx('withdrawal', 6100, 'Transport', _day(2026, 11 - n)),
        _tx('withdrawal', 6000, 'Transport', _day(2026, 11)),
      ], DateTime(2026, 11));

      final transport = recap.spendingRows.single;
      expect(transport.percentFromUsual, -2);
      expect(transport.label, RecapLabel.aboutUsual);
    });

    test('a category with no history reads as new this month', () {
      final recap = computeMonthRecap([
        _tx('withdrawal', 900, 'Gadgets', _day(2026, 11)),
      ], DateTime(2026, 11));

      expect(recap.spendingRows.single.label, RecapLabel.newThisMonth);
    });

    test('an income category at its high for the year is best this year', () {
      final recap = computeMonthRecap([
        _tx('deposit', 2000, 'Freelance', _day(2026, 1)),
        _tx('deposit', 4400, 'Freelance', _day(2026, 3)),
        _tx('deposit', 6200, 'Freelance', _day(2026, 11)),
        _tx('deposit', 38400, 'Salary', _day(2026, 1)),
        _tx('deposit', 38400, 'Salary', _day(2026, 11)),
      ], DateTime(2026, 11));

      final freelance = recap.incomeRows.firstWhere(
        (r) => r.name == 'Freelance',
      );
      expect(freelance.label, RecapLabel.bestThisYear);

      final salary = recap.incomeRows.firstWhere((r) => r.name == 'Salary');
      expect(salary.label, isNot(RecapLabel.bestThisYear));
    });

    test('best this year needs an earlier month of the year to compare', () {
      final recap = computeMonthRecap([
        _tx('deposit', 6200, 'Freelance', _day(2026, 11)),
      ], DateTime(2026, 11));

      expect(recap.incomeRows.single.label, isNot(RecapLabel.bestThisYear));
    });

    test('rows are split by side and biggest first', () {
      final recap = computeMonthRecap([
        _tx('deposit', 850, 'Refunds', _day(2026, 11)),
        _tx('deposit', 38400, 'Salary', _day(2026, 11)),
        _tx('withdrawal', 2140, 'Transport', _day(2026, 11)),
        _tx('withdrawal', 14900, 'Housing', _day(2026, 11)),
      ], DateTime(2026, 11));

      expect(recap.incomeRows.map((r) => r.name), ['Salary', 'Refunds']);
      expect(recap.spendingRows.map((r) => r.name), ['Housing', 'Transport']);
    });
  });

  group('lastClosedMonth', () {
    test('is the month before today', () {
      expect(lastClosedMonth(DateTime(2026, 12, 5)), DateTime(2026, 11));
    });

    test('wraps back into the year before in January', () {
      expect(lastClosedMonth(DateTime(2026, 1, 5)), DateTime(2025, 12));
    });
  });
}
