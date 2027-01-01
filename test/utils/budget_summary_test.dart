import 'package:fireraccoon/utils/budget_summary.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final december = DateRangeBounds(
    start: DateTime(2026, 12, 1),
    end: DateTime(2027, 1, 1),
  );

  (BudgetPeriodMetrics, double?) budget(
    double spent,
    double limit, {
    double? rate = 1,
  }) => (BudgetPeriodMetrics(spent: spent, periodLimit: limit), rate);

  test('sums spent and limit over every budget', () {
    final summary = summarizeBudgets(
      metrics: [budget(100, 300), budget(50, 200)],
      range: december,
      now: DateTime(2026, 12, 1, 9),
    );

    expect(summary.spent, 150);
    expect(summary.limit, 500);
  });

  test('adds up at each budget\'s rate, without the ones that have none', () {
    final summary = summarizeBudgets(
      metrics: [
        budget(100, 300),
        budget(5, 20, rate: 11),
        budget(900, 900, rate: null),
      ],
      range: december,
      now: DateTime(2026, 12, 1, 9),
    );

    expect(summary.spent, 155);
    expect(summary.limit, 520);
  });

  test('spreads what is left over the days still to come, today included', () {
    // 5 December: 27 days from today to the 31st inclusive.
    final summary = summarizeBudgets(
      metrics: [budget(100, 300), budget(50, 200)],
      range: december,
      now: DateTime(2026, 12, 5, 23),
    );

    expect(summary.perDayLeft, closeTo(350 / 27, 1e-9));
  });

  test('per-day is zero, not negative, once spending is past the limit', () {
    final summary = summarizeBudgets(
      metrics: [budget(600, 500)],
      range: december,
      now: DateTime(2026, 12, 5),
    );

    expect(summary.perDayLeft, 0);
  });

  test('no per-day figure once the period is over', () {
    final summary = summarizeBudgets(
      metrics: [budget(100, 300)],
      range: december,
      now: DateTime(2027, 1, 2),
    );

    expect(summary.perDayLeft, isNull);
  });

  test('no per-day figure before the period has started', () {
    final summary = summarizeBudgets(
      metrics: [budget(0, 300)],
      range: december,
      now: DateTime(2026, 11, 20),
    );

    expect(summary.perDayLeft, isNull);
  });

  test('elapsed is the share of the period gone while it is under way', () {
    final summary = summarizeBudgets(
      metrics: [budget(100, 300)],
      range: december,
      now: DateTime(2026, 12, 5, 23),
    );

    expect(summary.elapsed, closeTo(4 / 31, 1e-9));
  });

  test('no elapsed share once the period is over', () {
    final summary = summarizeBudgets(
      metrics: [budget(100, 300)],
      range: december,
      now: DateTime(2027, 1, 2),
    );

    expect(summary.elapsed, isNull);
  });

  test('no per-day figure for a period without bounds', () {
    final summary = summarizeBudgets(
      metrics: [budget(100, 300)],
      range: const DateRangeBounds(start: null, end: null),
      now: DateTime(2026, 12, 5),
    );

    expect(summary.perDayLeft, isNull);
  });
}
