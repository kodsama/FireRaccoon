import 'dart:math' as math;

import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

Transaction _on(DateTime date, String type, double amount) => Transaction(
  id: '$date-$type-$amount',
  type: type,
  date: date,
  amount: amount,
  description: 'Test',
  sourceName: 'A',
  destinationName: 'B',
  categoryName: 'C',
  currencySymbol: 'kr',
  currencyCode: 'SEK',
);

final _now = DateTime(2026, 12, 5);

/// Twelve complete months, Dec 2025 to Nov 2026.
List<Transaction> _year({double income = 30000, double spending = 20000}) => [
  for (var m = 0; m < 12; m++) ...[
    if (income > 0) _on(DateTime(2025, 12 + m, 10), 'deposit', income),
    if (spending > 0) _on(DateTime(2025, 12 + m, 12), 'withdrawal', spending),
  ],
];

void main() {
  test('number is yearly spending over the withdrawal rate', () {
    final fire = computeFire(
      _year(),
      assets: 1200000,
      now: _now,
      withdrawalRate: 4,
    );
    expect(fire.annualSpending, 240000);
    expect(fire.fireNumber, closeTo(6000000, 0.001));
    expect(fire.progress, closeTo(0.2, 1e-9));
    expect(fire.annualSavings, 120000);
  });

  test('transfers and the running month stay out', () {
    final fire = computeFire(
      [
        ..._year(),
        _on(DateTime(2026, 5, 3), 'transfer', 99999),
        _on(DateTime(2026, 12, 1), 'withdrawal', 99999),
        _on(DateTime(2025, 11, 30), 'withdrawal', 99999),
      ],
      assets: 0,
      now: _now,
    );
    expect(fire.annualSpending, 240000);
    expect(fire.months.length, 12);
    expect(fire.months.first.month, DateTime(2025, 12));
    expect(fire.months.last.month, DateTime(2026, 11));
  });

  test('withdrawal rate is held to 2.5 to 5', () {
    expect(
      computeFire(_year(), assets: 0, now: _now, withdrawalRate: 1).fireNumber,
      closeTo(240000 / 0.025, 0.001),
    );
    expect(
      computeFire(_year(), assets: 0, now: _now, withdrawalRate: 9).fireNumber,
      closeTo(240000 / 0.05, 0.001),
    );
  });

  test('years follow the standard formula', () {
    final fire = computeFire(
      _year(),
      assets: 1200000,
      now: _now,
      withdrawalRate: 4,
      realReturn: 4,
    );
    final expected =
        math.log((6000000 + 3000000) / (1200000 + 3000000)) / math.log(1.04);
    expect(fire.outlook, FireOutlook.years);
    expect(fire.yearsToFi, closeTo(expected, 1e-9));
  });

  test('zero return divides what is left by the yearly saving', () {
    final fire = computeFire(
      _year(),
      assets: 1200000,
      now: _now,
      withdrawalRate: 4,
      realReturn: 0,
    );
    expect(fire.yearsToFi, closeTo(40, 1e-9));
  });

  test('already there reports reached', () {
    final fire = computeFire(_year(), assets: 7000000, now: _now);
    expect(fire.outlook, FireOutlook.reached);
    expect(fire.yearsToFi, 0);
    expect(fire.progress, greaterThan(1));
  });

  test('past 60 years is capped', () {
    final fire = computeFire(
      _year(income: 20500),
      assets: 0,
      now: _now,
      realReturn: 0,
    );
    expect(fire.outlook, FireOutlook.overCap);
    expect(fire.yearsToFi, isNull);
  });

  test('zero income gives no rate and no way there without assets', () {
    final fire = computeFire(_year(income: 0), assets: 0, now: _now);
    expect(fire.months.every((m) => m.savingsRate == null), isTrue);
    expect(fire.annualSavings, -240000);
    expect(fire.outlook, FireOutlook.never);
  });

  test('negative savings show a negative rate', () {
    final fire = computeFire(
      _year(income: 10000, spending: 20000),
      assets: 100000,
      now: _now,
    );
    expect(fire.months.first.savingsRate, -1);
    expect(fire.outlook, FireOutlook.never);
  });

  test('negative savings still reach the number when growth outruns them', () {
    final years = yearsToTarget(
      assets: 1000000,
      target: 1100000,
      yearlySavings: -1000,
      realReturn: 0.04,
    );
    expect(years, isNotNull);
    expect(years, greaterThan(0));
  });

  test('no spending means no number to reach', () {
    final fire = computeFire(const [], assets: 500, now: _now);
    expect(fire.fireNumber, 0);
    expect(fire.progress, 0);
    expect(fire.outlook, FireOutlook.never);
  });

  test('zero return and no saving never arrives', () {
    expect(
      yearsToTarget(assets: 1, target: 2, yearlySavings: 0, realReturn: 0),
      isNull,
    );
  });

  test('savings rate is kept over income', () {
    final fire = computeFire(_year(), assets: 0, now: _now);
    expect(fire.months.last.savingsRate, closeTo(1 / 3, 1e-9));
  });
}
