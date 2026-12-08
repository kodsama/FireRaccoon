import 'dart:math' as math;

import '../models/transaction.dart';
import 'date_range.dart';
import 'money_flow.dart';

const double kFireMinWithdrawalRate = 2.5;
const double kFireMaxWithdrawalRate = 5;
const double kFireDefaultWithdrawalRate = 3.5;
const double kFireDefaultRealReturn = 4;

/// Beyond this many years the answer stops being a plan.
const int kFireMaxYears = 60;

/// One complete month of income against spending.
class FireMonth {
  final DateTime month;
  final double income;
  final double spending;

  const FireMonth({
    required this.month,
    required this.income,
    required this.spending,
  });

  double get kept => income - spending;

  /// Share of income kept, negative when more went out than came in. Null
  /// without income, because a share of nothing says nothing.
  double? get savingsRate => income > 0 ? kept / income : null;
}

enum FireOutlook {
  /// Assets already cover the FIRE number.
  reached,

  /// [FireResult.yearsToFi] holds the answer.
  years,

  /// The answer is past [kFireMaxYears].
  overCap,

  /// Nothing saved and no growth that gets there.
  never,
}

class FireResult {
  /// Spending over the last twelve complete months.
  final double annualSpending;
  final double fireNumber;
  final double assets;

  /// Kept over the same twelve months.
  final double annualSavings;

  /// Oldest first.
  final List<FireMonth> months;
  final FireOutlook outlook;
  final double? yearsToFi;

  const FireResult({
    required this.annualSpending,
    required this.fireNumber,
    required this.assets,
    required this.annualSavings,
    required this.months,
    required this.outlook,
    this.yearsToFi,
  });

  /// Assets over the FIRE number, 0 to 1 and beyond. Zero while there is no
  /// spending to size a number from.
  double get progress => fireNumber > 0 ? assets / fireNumber : 0;
}

/// Years to grow [assets] to [target] adding [yearlySavings] at the end of
/// each year at [realReturn] (a fraction, already net of inflation), or null
/// when it never gets there. Not capped.
double? yearsToTarget({
  required double assets,
  required double target,
  required double yearlySavings,
  required double realReturn,
}) {
  if (assets >= target) return 0;
  if (realReturn <= 0) {
    return yearlySavings > 0 ? (target - assets) / yearlySavings : null;
  }
  // The pot at which yearly growth equals the yearly saving, carried by the
  // formula n = ln((T + S/r) / (A + S/r)) / ln(1 + r).
  final shift = yearlySavings / realReturn;
  if (assets + shift <= 0) return null;
  return math.log((target + shift) / (assets + shift)) /
      math.log(1 + realReturn);
}

/// The FIRE figures as of [now]: spending and savings over the twelve complete
/// months before the current one, sized against [assets].
///
/// [withdrawalRate] and [realReturn] are percent.
FireResult computeFire(
  List<Transaction> transactions, {
  required double assets,
  required DateTime now,
  double withdrawalRate = kFireDefaultWithdrawalRate,
  double realReturn = kFireDefaultRealReturn,
}) {
  final rate = withdrawalRate.clamp(
    kFireMinWithdrawalRate,
    kFireMaxWithdrawalRate,
  );
  final months = <FireMonth>[];
  for (var i = 12; i >= 1; i--) {
    final month = DateTime(now.year, now.month - i);
    final totals = flowTotals(
      transactions,
      DateRangeBounds(start: month, end: DateTime(month.year, month.month + 1)),
    );
    months.add(
      FireMonth(month: month, income: totals.income, spending: totals.spending),
    );
  }

  final spending = months.fold(0.0, (sum, m) => sum + m.spending);
  final savings = months.fold(0.0, (sum, m) => sum + m.kept);
  final number = spending / (rate / 100);

  final FireOutlook outlook;
  double? years;
  if (number > 0 && assets >= number) {
    outlook = FireOutlook.reached;
    years = 0;
  } else if (number <= 0) {
    // No spending on record, so there is no number to reach.
    outlook = FireOutlook.never;
  } else {
    years = yearsToTarget(
      assets: assets,
      target: number,
      yearlySavings: savings,
      realReturn: realReturn / 100,
    );
    if (years == null) {
      outlook = FireOutlook.never;
    } else if (years > kFireMaxYears) {
      outlook = FireOutlook.overCap;
      years = null;
    } else {
      outlook = FireOutlook.years;
    }
  }

  return FireResult(
    annualSpending: spending,
    fireNumber: number,
    assets: assets,
    annualSavings: savings,
    months: months,
    outlook: outlook,
    yearsToFi: years,
  );
}
