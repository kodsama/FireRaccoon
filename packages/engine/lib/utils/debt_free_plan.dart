import '../models/account.dart';
import '../models/transaction.dart';
import 'liability_payoff.dart';

/// Longest plan read, so a budget that never clears the debts ends here.
const int kDebtPlanCapMonths = 600;

/// How many completed months of payments feed the usual monthly payment.
const int kDebtHistoryMonths = 3;

const double _settled = 0.005;

/// One loan or card as the plan sees it.
class DebtPlanDebt {
  const DebtPlanDebt({
    required this.id,
    required this.balance,
    required this.monthlyRate,
    required this.minimumPayment,
  });

  final String id;
  final double balance;

  /// Interest per month as a fraction, so 0.01 is 1%.
  final double monthlyRate;

  /// Paid every month before any extra goes to a debt.
  final double minimumPayment;
}

/// Which debt gets the money left over after every minimum is paid.
enum DebtStrategy {
  /// Highest interest rate first: the cheapest order in interest.
  avalanche,

  /// Smallest balance first: clears debts sooner, one by one.
  snowball,
}

class DebtFreePlan {
  const DebtFreePlan({
    required this.months,
    required this.totalInterest,
    required this.payoffMonths,
  });

  /// Payments until the last debt clears. Null when it never does.
  final int? months;

  /// Null whenever [months] is null.
  final double? totalInterest;

  /// Payment count at which each debt clears, keyed by [DebtPlanDebt.id].
  /// Null for a debt that never clears.
  final Map<String, int?> payoffMonths;

  bool get isDebtFree => months != null;
}

/// Pays every debt month by month within [budget].
///
/// Interest accrues on each open debt, then every minimum comes off, then the
/// rest of [budget] goes to the debts in [strategy] order. A budget below the
/// sum of the minimums reports never, since the plan would miss a payment.
DebtFreePlan planDebtFree({
  required List<DebtPlanDebt> debts,
  required double budget,
  required DebtStrategy strategy,
  int capMonths = kDebtPlanCapMonths,
}) {
  final open = [
    for (var i = 0; i < debts.length; i++)
      if (debts[i].balance > _settled) i,
  ];
  final payoffMonths = <String, int?>{
    for (final debt in debts) debt.id: debt.balance > _settled ? null : 0,
  };
  if (open.isEmpty) {
    return DebtFreePlan(
      months: 0,
      totalInterest: 0,
      payoffMonths: payoffMonths,
    );
  }

  final minimumsDue = open.fold(0.0, (sum, i) => sum + debts[i].minimumPayment);
  if (budget < minimumsDue) {
    return DebtFreePlan(
      months: null,
      totalInterest: null,
      payoffMonths: payoffMonths,
    );
  }

  final balance = [for (final debt in debts) debt.balance];
  var interest = 0.0;
  var stillOpen = open;

  for (var month = 1; month <= capMonths; month++) {
    for (final i in stillOpen) {
      final charge = balance[i] * debts[i].monthlyRate;
      balance[i] += charge;
      interest += charge;
    }

    var remaining = budget;
    for (final i in stillOpen) {
      final payment = _min(debts[i].minimumPayment, balance[i]);
      balance[i] -= payment;
      remaining -= payment;
    }

    final order = _ordered(stillOpen, debts, balance, strategy);
    for (final i in order) {
      if (remaining <= 0) break;
      final extra = _min(remaining, balance[i]);
      balance[i] -= extra;
      remaining -= extra;
    }

    for (final i in stillOpen) {
      if (balance[i] <= _settled) {
        balance[i] = 0;
        payoffMonths[debts[i].id] = month;
      }
    }
    stillOpen = [
      for (final i in stillOpen)
        if (balance[i] > 0) i,
    ];
    if (stillOpen.isEmpty) {
      return DebtFreePlan(
        months: month,
        totalInterest: interest,
        payoffMonths: payoffMonths,
      );
    }
  }

  return DebtFreePlan(
    months: null,
    totalInterest: null,
    payoffMonths: payoffMonths,
  );
}

/// The strategy that costs less interest. Null when neither plan clears the
/// debts. Avalanche wins a tie, since it is never dearer in interest.
DebtStrategy? recommendedStrategy({
  required DebtFreePlan avalanche,
  required DebtFreePlan snowball,
}) {
  final a = avalanche.totalInterest;
  final s = snowball.totalInterest;
  if (a == null && s == null) return null;
  if (a == null) return DebtStrategy.snowball;
  if (s == null) return DebtStrategy.avalanche;
  return s < a ? DebtStrategy.snowball : DebtStrategy.avalanche;
}

/// Payment a debt needs each month. Its usual payment when there is one,
/// otherwise the steady payment that clears it in ten years.
double minimumPaymentFor({
  required double usualPayment,
  required double balance,
  required double monthlyRate,
}) => usualPayment > 0 ? usualPayment : baselinePayment(balance, monthlyRate);

/// Median of the payments made to [accountId] in the last
/// [kDebtHistoryMonths] completed months before [today]'s month. A month
/// without a payment counts as zero, so one missed month does not hide the
/// usual amount.
double usualMonthlyPayment({
  required Iterable<Transaction> transactions,
  required String accountId,
  required DateTime today,
}) {
  final totals = List<double>.filled(kDebtHistoryMonths, 0);
  for (final transaction in transactions) {
    if (transaction.type != 'transfer') continue;
    final paid = transaction
        .resolvedSplits()
        .where((leg) => leg.destinationId == accountId)
        .fold(0.0, (sum, leg) => sum + leg.amount.abs());
    if (paid == 0) continue;
    for (var i = 0; i < kDebtHistoryMonths; i++) {
      final start = DateTime(today.year, today.month - 1 - i);
      final end = DateTime(today.year, today.month - i);
      if (!transaction.date.isBefore(start) && transaction.date.isBefore(end)) {
        totals[i] += paid;
        break;
      }
    }
  }
  totals.sort();
  return totals[kDebtHistoryMonths ~/ 2];
}

List<int> _ordered(
  List<int> open,
  List<DebtPlanDebt> debts,
  List<double> balance,
  DebtStrategy strategy,
) {
  final order = [...open];
  order.sort((x, y) {
    final byRate = debts[y].monthlyRate.compareTo(debts[x].monthlyRate);
    final byBalance = balance[x].compareTo(balance[y]);
    return switch (strategy) {
      DebtStrategy.avalanche => byRate != 0 ? byRate : byBalance,
      DebtStrategy.snowball => byBalance != 0 ? byBalance : byRate,
    };
  });
  return order;
}

double _min(double a, double b) => a < b ? a : b;

/// Loans and cards the debt-free plan covers: active, and still owing money.
List<Account> debtPlanAccounts(Iterable<Account> accounts) => [
  for (final account in accounts)
    if (account.active && account.currentBalance.abs() > 0) account,
];

/// One loan or card as the plan reads it. [usualPayment] is what it is usually
/// paid each month, zero when nothing was paid.
DebtPlanDebt debtPlanDebt(Account account, {required double usualPayment}) {
  final balance = account.currentBalance.abs();
  final interest = account.interest ?? 0;
  final rate = interest > 0
      ? monthlyRate(interest, account.interestPeriod)
      : 0.0;
  return DebtPlanDebt(
    id: account.id,
    balance: balance,
    monthlyRate: rate,
    minimumPayment: minimumPaymentFor(
      usualPayment: usualPayment,
      balance: balance,
      monthlyRate: rate,
    ),
  );
}

/// The plan on one monthly budget, under both strategies.
class DebtFreeOverview {
  const DebtFreeOverview({
    required this.budget,
    required this.minimums,
    required this.suggestedBudget,
    required this.recommended,
    required this.avalanche,
    required this.snowball,
    required this.unratedIds,
    required this.compares,
  });

  /// The budget the plans were run on.
  final int budget;

  /// What every debt needs paid in a month, added up.
  final double minimums;

  /// The smallest whole budget that covers every minimum payment.
  final int suggestedBudget;

  /// Null when neither strategy clears the debts, or when [compares] is false.
  final DebtStrategy? recommended;
  final DebtFreePlan avalanche;
  final DebtFreePlan snowball;

  /// Debts with no interest rate. Their interest is unknown, not zero.
  final List<String> unratedIds;

  /// Whether the two strategies are worth showing side by side. A missing rate
  /// makes both tie on a made-up zero interest, and a real tie offers no
  /// choice, so either way there is one plan and no recommendation.
  final bool compares;
}

/// Runs [debts] on [budget], or on the suggested budget when none is given.
DebtFreeOverview debtFreeOverview({
  required List<DebtPlanDebt> debts,
  int? budget,
}) {
  final minimums = debts.fold(0.0, (sum, debt) => sum + debt.minimumPayment);
  final suggested = minimums.ceil();
  final spent = budget ?? suggested;
  final avalanche = planDebtFree(
    debts: debts,
    budget: spent.toDouble(),
    strategy: DebtStrategy.avalanche,
  );
  final snowball = planDebtFree(
    debts: debts,
    budget: spent.toDouble(),
    strategy: DebtStrategy.snowball,
  );
  final unrated = [
    for (final debt in debts)
      if (debt.monthlyRate <= 0) debt.id,
  ];
  final compares =
      unrated.isEmpty &&
      !(avalanche.months == snowball.months &&
          avalanche.totalInterest == snowball.totalInterest);
  return DebtFreeOverview(
    budget: spent,
    minimums: minimums,
    suggestedBudget: suggested,
    recommended: compares
        ? recommendedStrategy(avalanche: avalanche, snowball: snowball)
        : null,
    avalanche: avalanche,
    snowball: snowball,
    unratedIds: unrated,
    compares: compares,
  );
}
