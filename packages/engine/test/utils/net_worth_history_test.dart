import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

Transaction _move({
  required String type,
  required DateTime date,
  required double amount,
}) {
  return Transaction(
    id: '${type}_${date.toIso8601String()}',
    type: type,
    date: date,
    amount: amount,
    description: 'Test',
    sourceName: 'Checking',
    destinationName: 'Other',
    categoryName: 'Food',
    currencySymbol: '€',
    currencyCode: 'EUR',
  );
}

void main() {
  group('WealthSeries', () {
    test('parses chart date keys and keeps one point per month', () {
      final series = WealthSeries.fromChartKeys(
        bucket: WealthBucket.cash,
        byKey: {
          '2026-01-01': 100,
          '2026-01-31T00:00:00+01:00': 120,
          'not a date': 999,
        },
      );

      expect(series.balances, {DateTime(2026, 1): 120});
    });
  });

  test('reads the first of a month east of UTC as that month', () {
    final series = WealthSeries.fromChartKeys(
      bucket: WealthBucket.cash,
      byKey: {
        '2026-10-01T00:00:00+01:00': 100,
        '2026-11-01T00:00:00+01:00': 200,
      },
    );

    expect(series.balances, {DateTime(2026, 10): 100, DateTime(2026, 11): 200});
  });

  group('buildWealthHistory', () {
    final jan = DateTime(2026, 1);
    final feb = DateTime(2026, 2);
    final mar = DateTime(2026, 3);

    test('sums each bucket and carries a missing month forward', () {
      final history = buildWealthHistory(
        series: [
          WealthSeries(
            bucket: WealthBucket.cash,
            balances: {jan: 1000, mar: 1300},
          ),
          WealthSeries(
            bucket: WealthBucket.investments,
            balances: {jan: 500, feb: 600, mar: 650},
          ),
          WealthSeries(bucket: WealthBucket.debts, balances: {jan: -200}),
        ],
        months: [jan, feb, mar],
      );

      expect(history.map((m) => m.of(WealthBucket.cash)), [1000, 1000, 1300]);
      expect(history.map((m) => m.of(WealthBucket.investments)), [
        500,
        600,
        650,
      ]);
      expect(history.map((m) => m.of(WealthBucket.debts)), [-200, -200, -200]);
      expect(history.map((m) => m.netWorth), [1300, 1400, 1750]);
    });

    test('counts a bucket as zero before its first point', () {
      final history = buildWealthHistory(
        series: [
          WealthSeries(bucket: WealthBucket.pension, balances: {feb: 900}),
        ],
        months: [jan, feb],
      );

      expect(history.first.of(WealthBucket.pension), 0);
      expect(history.last.of(WealthBucket.pension), 900);
    });

    test('an empty series yields zero for every bucket', () {
      final history = buildWealthHistory(series: const [], months: [jan]);

      expect(history.single.netWorth, 0);
      expect(history.single.totals.keys, WealthBucket.values);
    });
  });

  group('keptByMonth', () {
    test('nets deposits against withdrawals and leaves out transfers', () {
      final kept = keptByMonth([
        _move(type: 'deposit', date: DateTime(2026, 11, 1), amount: 25000),
        _move(type: 'withdrawal', date: DateTime(2026, 11, 20), amount: 4000),
        _move(type: 'transfer', date: DateTime(2026, 11, 25), amount: 9000),
        _move(type: 'deposit', date: DateTime(2026, 10, 3), amount: 100),
      ]);

      expect(kept, {DateTime(2026, 11): 21000, DateTime(2026, 10): 100});
    });
  });

  group('monthMove', () {
    test('takes the market as the residual of the change', () {
      final move = monthMove(start: 100000, end: 140000, saved: 25000);

      expect(move.change, 40000);
      expect(move.market, 15000);
    });

    test('a loss in the market shows as a negative residual', () {
      final move = monthMove(start: 100000, end: 90000, saved: 25000);

      expect(move.market, -35000);
    });
  });

  group('netWorthChange', () {
    test('is last month minus first', () {
      final history = [
        WealthMonth(
          month: DateTime(2026, 10),
          totals: {WealthBucket.cash: 100},
        ),
        WealthMonth(
          month: DateTime(2026, 11),
          totals: {WealthBucket.cash: 40, WealthBucket.investments: 80},
        ),
      ];

      expect(netWorthChange(history), 20);
    });

    test('is zero without two months to compare', () {
      expect(netWorthChange(const []), 0);
      expect(
        netWorthChange([WealthMonth(month: DateTime(2026), totals: const {})]),
        0,
      );
    });
  });
}
