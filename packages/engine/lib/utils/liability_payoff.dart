import 'dart:math' as math;

/// Result of paying a loan down month by month.
class LiabilityPayoff {
  const LiabilityPayoff({
    required this.months,
    required this.interest,
    required this.balances,
  });

  final int months;
  final double interest;

  /// What is left at the start and at the end of each year, up to the end.
  final List<double> balances;
}

/// Per-month interest rate for a rate quoted per [period] (Firefly's
/// `interestPeriod`: daily, monthly, quarterly, half-year or yearly).
double monthlyRate(double percent, String? period) {
  final yearly = switch (period) {
    'daily' => percent * 365,
    'monthly' => percent * 12,
    'quarterly' => percent * 4,
    'half-year' => percent * 2,
    _ => percent,
  };
  return yearly / 100 / 12;
}

/// Steady monthly payment that clears [balance] in [termMonths]. Firefly keeps
/// no payment schedule, so this is the stand-in the extra amount is added to.
double baselinePayment(double balance, double rate, {int termMonths = 120}) {
  if (balance <= 0) return 0;
  if (rate <= 0) return balance / termMonths;
  return balance * rate / (1 - math.pow(1 + rate, -termMonths));
}

/// Plain amortization: interest accrues monthly, [payment] comes off after it.
/// Null when the payment never beats the interest, or runs past 100 years.
LiabilityPayoff? payoff(double balance, double rate, double payment) {
  if (balance <= 0 || payment <= 0) return null;
  var left = balance;
  var interest = 0.0;
  var months = 0;
  final balances = <double>[balance];
  while (left > 0.005) {
    final charge = left * rate;
    if (payment <= charge && months > 0) return null;
    if (months >= 1200) return null;
    interest += charge;
    left = left + charge - payment;
    months++;
    if (left < 0) left = 0;
    if (months % 12 == 0) balances.add(left);
  }
  if (months % 12 != 0) balances.add(0);
  return LiabilityPayoff(
    months: months,
    interest: interest,
    balances: balances,
  );
}

/// What a loan costs when paid at the steady payment that clears it in the
/// ten-year term. Null when that payment cannot clear it.
LiabilityPayoff? steadyPayoff(double balance, double rate) =>
    payoff(balance, rate, baselinePayment(balance, rate));
