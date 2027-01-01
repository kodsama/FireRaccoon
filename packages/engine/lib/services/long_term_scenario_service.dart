import 'dart:math' as math;

import '../models/account.dart';
import '../models/account_prognosis.dart';
import '../models/long_term_scenario.dart';
import '../utils/primary_rates.dart';

/// The baseline plans an existing loan over this many months from today.
/// Firefly keeps no payment schedule, so the payoff planner uses the same
/// stand-in.
const existingLoanTermMonths = 120;

/// Longest projection a baseline carries: ten years.
const scenarioMaxMonths = 120;

/// Account rate quoted per [period] as an annual percentage.
double yearlyRatePercent(double rate, String? period) => switch (period) {
  'daily' => rate * 365,
  'monthly' => rate * 12,
  'quarterly' => rate * 4,
  'half-year' => rate * 2,
  _ => rate,
};

/// Money owed on a loan account, as a positive figure with its annual rate.
class ExistingLoan {
  final double owed;
  final double annualRatePercent;

  const ExistingLoan({required this.owed, required this.annualRatePercent});

  /// Null for anything but a liability that is in debt.
  static ExistingLoan? fromAccount(Account account) {
    if (account.type != 'liability' || account.currentBalance >= 0) return null;
    return ExistingLoan(
      owed: -account.currentBalance,
      annualRatePercent: yearlyRatePercent(
        account.interest ?? 0,
        account.interestPeriod,
      ),
    );
  }
}

/// Today's balances and where they go, month end by month end.
///
/// Index 0 is [reference] itself and index m is the end of the m-th calendar
/// month after it. Net worth is every asset and liability; main accounts are
/// the picked ids only.
class ScenarioBaseline {
  final DateTime reference;
  final List<double> netWorth;
  final List<double> mainAccounts;
  final Map<String, ExistingLoan> loans;

  const ScenarioBaseline({
    required this.reference,
    required this.netWorth,
    required this.mainAccounts,
    required this.loans,
  });

  factory ScenarioBaseline.fromPrognosis({
    required AccountPrognosisResult prognosis,
    required List<Account> accounts,
    required Set<String> mainAccountIds,
    required DateTime reference,
    AccountWeight? weigh,
  }) {
    double weightOf(AccountPrognosis p) =>
        weigh == null ? 1 : weigh(p.accountId) ?? 0;
    final dates = [
      for (var m = 0; m <= scenarioMaxMonths; m++) _pointDate(reference, m),
    ];
    final mainPrognoses = [
      for (final account in prognosis.accounts)
        if (mainAccountIds.contains(account.accountId)) account,
    ];
    return ScenarioBaseline(
      reference: reference,
      netWorth: [
        for (final date in dates)
          _sum(
            prognosis.accounts,
            (p) => p.snapshotOn(date).expected * weightOf(p),
          ),
      ],
      mainAccounts: [
        for (final date in dates)
          _sum(mainPrognoses, (p) => p.snapshotOn(date).expected * weightOf(p)),
      ],
      loans: {
        for (final account in accounts)
          account.id: ?ExistingLoan.fromAccount(account),
      },
    );
  }

  static DateTime _pointDate(DateTime reference, int m) =>
      m == 0 ? reference : DateTime(reference.year, reference.month + m + 1, 0);

  static double _sum(
    List<AccountPrognosis> accounts,
    double Function(AccountPrognosis) value,
  ) => accounts.fold(0.0, (sum, account) => sum + value(account));
}

/// A scenario laid over the baseline. Index 0 is the baseline's today.
class ScenarioSeries {
  final List<double> netWorth;
  final List<double> mainAccounts;

  const ScenarioSeries({required this.netWorth, required this.mainAccounts});
}

class ScenarioComparison {
  final double endNetWorth;
  final double lowestMainAccounts;

  /// Null when there is no cushion to measure against.
  final int? monthsBelowCushion;

  const ScenarioComparison({
    required this.endNetWorth,
    required this.lowestMainAccounts,
    required this.monthsBelowCushion,
  });
}

class LongTermScenarioService {
  /// Level payment that clears [principal] at [monthlyRate] over [termMonths].
  /// A term that has run out asks for the whole balance at once.
  static double annuityPayment(
    double principal,
    double monthlyRate,
    int termMonths,
  ) {
    if (principal <= 0) return 0;
    if (termMonths <= 0) return principal;
    if (monthlyRate == 0) return principal / termMonths;
    return principal *
        monthlyRate /
        (1 - math.pow(1 + monthlyRate, -termMonths).toDouble());
  }

  /// Net worth and main accounts for [scenario] over [years] from the
  /// baseline. Changes sum into cash that moves the main accounts, and loan
  /// balances that move net worth only.
  static ScenarioSeries project(
    LongTermScenario scenario,
    ScenarioBaseline baseline, {
    required int years,
  }) {
    final horizon = years * 12;
    if (horizon < 1 || horizon > scenarioMaxMonths) {
      throw RangeError.range(years, 1, scenarioMaxMonths ~/ 12, 'years');
    }
    final reference = baseline.reference;
    final cash = List.filled(horizon + 1, 0.0);
    final debt = List.filled(horizon + 1, 0.0);

    for (final change in scenario.changes) {
      switch (change) {
        case RecurringChange():
          final signed = switch (change.kind) {
            RecurringKind.income => change.amountPerMonth,
            RecurringKind.spending => -change.amountPerMonth,
          };
          final first = math.max(1, _monthIndex(reference, change.from));
          final last = change.months == null
              ? horizon
              : math.min(horizon, first + change.months! - 1);
          for (var m = first; m <= last; m++) {
            cash[m] += signed;
          }
        case OneOffChange():
          if (!_isAfter(change.date, reference)) continue;
          final m = math.max(1, _monthIndex(reference, change.date));
          if (m <= horizon) cash[m] += change.amount;
        case NewLoanChange():
          if (!_isAfter(change.start, reference)) continue;
          final start = math.max(1, _monthIndex(reference, change.start));
          if (start > horizon) continue;
          final path = _amortise(
            months: horizon,
            startMonth: start,
            balance: change.principal,
            annualRatePercent: change.annualRatePercent,
            termMonths: change.termMonths,
          );
          cash[start] += change.principal;
          for (var m = 1; m <= horizon; m++) {
            cash[m] -= path.paid[m];
            debt[m] -= path.owed[m];
          }
        case LoanRateChange():
          final loan = baseline.loans[change.accountId];
          if (loan == null) continue;
          final from = math.max(1, _monthIndex(reference, change.from));
          if (from > horizon) continue;
          final plan = _amortise(
            months: horizon,
            startMonth: 1,
            balance: loan.owed,
            annualRatePercent: loan.annualRatePercent,
            termMonths: existingLoanTermMonths,
          );
          final repriced = _amortise(
            months: horizon,
            startMonth: 1,
            balance: loan.owed,
            annualRatePercent: loan.annualRatePercent,
            termMonths: existingLoanTermMonths,
            changeMonth: from,
            changedRatePercent: change.annualRatePercent,
          );
          for (var m = 1; m <= horizon; m++) {
            cash[m] += plan.paid[m] - repriced.paid[m];
            debt[m] += plan.owed[m] - repriced.owed[m];
          }
      }
    }

    final netWorth = List.filled(horizon + 1, 0.0);
    final mainAccounts = List.filled(horizon + 1, 0.0);
    var cumulativeCash = 0.0;
    for (var m = 0; m <= horizon; m++) {
      cumulativeCash += cash[m];
      mainAccounts[m] = baseline.mainAccounts[m] + cumulativeCash;
      netWorth[m] = baseline.netWorth[m] + cumulativeCash + debt[m];
    }
    return ScenarioSeries(netWorth: netWorth, mainAccounts: mainAccounts);
  }

  /// Net worth at the end, the lowest main balance, and the month ends that
  /// sit under [cushion].
  static ScenarioComparison compare(ScenarioSeries series, {double? cushion}) {
    final main = series.mainAccounts;
    return ScenarioComparison(
      endNetWorth: series.netWorth.last,
      lowestMainAccounts: main.reduce(math.min),
      monthsBelowCushion: cushion == null
          ? null
          : main.skip(1).where((balance) => balance < cushion).length,
    );
  }

  /// Walks a loan month by month. [changeMonth] reprices it from that month on
  /// and re-amortises what is left over the months the term still has.
  static _LoanPath _amortise({
    required int months,
    required int startMonth,
    required double balance,
    required double annualRatePercent,
    required int termMonths,
    int? changeMonth,
    double? changedRatePercent,
  }) {
    final owed = List.filled(months + 1, 0.0);
    final paid = List.filled(months + 1, 0.0);
    var rate = annualRatePercent / 1200;
    var payment = annuityPayment(balance, rate, termMonths);
    var left = balance;
    for (var m = startMonth; m <= months; m++) {
      if (m == changeMonth && changedRatePercent != null) {
        rate = changedRatePercent / 1200;
        payment = annuityPayment(left, rate, termMonths - (m - startMonth));
      }
      final charge = left * rate;
      final due = math.min(payment, left + charge);
      left = left + charge - due;
      if (left < 1e-6) left = 0;
      owed[m] = left;
      paid[m] = due;
    }
    return _LoanPath(owed: owed, paid: paid);
  }

  static int _monthIndex(DateTime reference, DateTime date) =>
      (date.year - reference.year) * 12 + date.month - reference.month;

  /// A change dated today or earlier is already in today's balances.
  static bool _isAfter(DateTime date, DateTime reference) => DateTime(
    date.year,
    date.month,
    date.day,
  ).isAfter(DateTime(reference.year, reference.month, reference.day));
}

class _LoanPath {
  final List<double> owed;
  final List<double> paid;

  const _LoanPath({required this.owed, required this.paid});
}
