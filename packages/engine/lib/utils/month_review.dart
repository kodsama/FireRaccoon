import 'date_range.dart';
import '../models/account.dart';
import '../models/transaction.dart';
import 'balance_check.dart';
import 'budget_period.dart';
import 'dashboard_stats.dart';
import 'primary_rates.dart';
import 'transaction_completeness.dart';
import 'transaction_splits.dart';

/// A spend counts as unusual when it reaches this multiple of its payee's usual
/// and beats it by at least [kUnusualMinExcess]. The absolute floor keeps a
/// 4 kr coffee that doubled to 8 kr out of the list.
const double kUnusualRatio = 2;
const double kUnusualMinExcess = 50;

/// A payee needs this many earlier withdrawals before it has a usual at all.
const int kUnusualMinPriorPayments = 3;

/// How far back a payee's usual is read.
const int kUnusualLookbackMonths = 12;

enum ReviewStatus { clear, attention, pending }

class UnusualSpend {
  final Transaction transaction;

  /// Median of the payee's withdrawals over [kUnusualLookbackMonths] before
  /// the month.
  final double usual;

  const UnusualSpend({required this.transaction, required this.usual});
}

class BudgetOutcome {
  final int onTrack;
  final int over;

  const BudgetOutcome({required this.onTrack, required this.over});

  int get counted => onTrack + over;
}

/// Key for a month in stored preferences, such as `2026-11`.
String monthReviewKey(DateTime month) =>
    '${month.year}-${month.month.toString().padLeft(2, '0')}';

DateTime _monthStart(DateTime month) => DateTime(month.year, month.month);

DateTime _nextMonthStart(DateTime month) =>
    DateTime(month.year, month.month + 1);

bool _inMonth(DateTime date, DateTime month) =>
    !date.isBefore(_monthStart(month)) && date.isBefore(_nextMonthStart(month));

/// Withdrawals in [month] well above what the same payee usually takes.
///
/// Biggest first. A payee with fewer than [kUnusualMinPriorPayments] earlier
/// withdrawals has no usual to be above, so none of its spends are flagged.
List<UnusualSpend> unusualSpending(
  List<Transaction> transactions,
  DateTime month,
) {
  final start = _monthStart(month);
  final lookbackStart = DateTime(
    start.year,
    start.month - kUnusualLookbackMonths,
  );
  final byPayee = <String, List<Transaction>>{};
  for (final transaction in transactions) {
    if (transaction.type != 'withdrawal' ||
        transaction.destinationName.isEmpty) {
      continue;
    }
    byPayee.putIfAbsent(transaction.destinationName, () => []).add(transaction);
  }

  final flagged = <UnusualSpend>[];
  for (final payments in byPayee.values) {
    final prior = [
      for (final t in payments)
        if (!t.date.isBefore(lookbackStart) && t.date.isBefore(start))
          t.totalAmount,
    ];
    if (prior.length < kUnusualMinPriorPayments) continue;
    final usual = _median(prior);
    for (final t in payments) {
      if (!_inMonth(t.date, month)) continue;
      if (t.totalAmount < usual * kUnusualRatio) continue;
      if (t.totalAmount - usual < kUnusualMinExcess) continue;
      flagged.add(UnusualSpend(transaction: t, usual: usual));
    }
  }
  flagged.sort(
    (a, b) => b.transaction.totalAmount.compareTo(a.transaction.totalAmount),
  );
  return flagged;
}

double _median(List<double> values) {
  final sorted = [...values]..sort();
  final mid = sorted.length ~/ 2;
  return sorted.length.isOdd
      ? sorted[mid]
      : (sorted[mid - 1] + sorted[mid]) / 2;
}

/// Withdrawals and deposits dated in [month] that have no category.
List<Transaction> uncategorisedInMonth(
  List<Transaction> transactions,
  DateTime month,
) => uncategorisedTransactions(
  transactions.where((t) => _inMonth(t.date, month)),
);

/// Budgets that had a limit for the month, split by whether spending stayed
/// inside it. A budget with no limit has nothing to hold to and is not counted.
BudgetOutcome budgetOutcome(Iterable<BudgetPeriodMetrics> metrics) {
  var onTrack = 0;
  var over = 0;
  for (final metric in metrics) {
    if (metric.periodLimit <= 0) continue;
    if (metric.isOver) {
      over++;
    } else {
      onTrack++;
    }
  }
  return BudgetOutcome(onTrack: onTrack, over: over);
}

/// Accounts with every transaction dated on or after [from] taken back off, so
/// each balance reads as it stood at the start of [from].
///
/// Firefly counts a balance up to [today], so a row dated later is in none of
/// them and is not taken off.
List<Account> accountsAsOf(
  List<Account> accounts,
  List<Transaction> transactions,
  DateTime from, {
  DateTime? today,
}) {
  final tomorrow = addCalendarDays(today ?? DateTime.now(), 1);
  final later = [
    for (final t in transactions)
      if (!t.date.isBefore(from) && t.date.isBefore(tomorrow)) t,
  ];
  return [
    for (final account in accounts)
      account.copyWith(currentBalance: _rewound(account, later)),
  ];
}

double _rewound(Account account, List<Transaction> later) {
  var balance = account.currentBalance;
  for (final transaction in later) {
    for (final split in transaction.resolvedSplits()) {
      balance -= signedAmountForSplitById(split, account.id);
    }
  }
  return balance;
}

/// Each account's balance on the last day of [month], keyed by account id.
Map<String, double> balancesAtMonthEnd(
  List<Account> accounts,
  List<Transaction> transactions,
  DateTime month,
) {
  final atEnd = accountsAsOf(accounts, transactions, _nextMonthStart(month));
  return {for (final account in atEnd) account.id: account.currentBalance};
}

/// How much net worth moved over [month]: the figure at its end less the
/// figure at its start.
double netWorthChangeInMonth(
  List<Account> accounts,
  List<Transaction> transactions,
  DateTime month, {
  PrimaryRates? rates,
}) {
  double worthAt(DateTime day) {
    // Wound back in each account's own currency, and only then added up.
    final held = accountsAsOf(accounts, transactions, day);
    return computeNetWorthBreakdown(rates?.accounts(held) ?? held).netWorth;
  }

  return worthAt(_nextMonthStart(month)) - worthAt(_monthStart(month));
}

/// Clear when every account's statement balance is entered and agrees with the
/// ledger. Attention as soon as one differs. Pending while any is still blank
/// or cannot be read as an amount.
ReviewStatus bankMatchStatus(Iterable<BalanceCheckResult> results) {
  var pending = false;
  for (final result in results) {
    switch (result) {
      case BalanceCheckMismatch():
        return ReviewStatus.attention;
      case BalanceCheckMatch():
        break;
      case BalanceCheckNoInput() || BalanceCheckInvalidInput():
        pending = true;
    }
  }
  return pending ? ReviewStatus.pending : ReviewStatus.clear;
}

ReviewStatus flagStatus(int flagged) =>
    flagged == 0 ? ReviewStatus.clear : ReviewStatus.attention;

ReviewStatus budgetStatus(BudgetOutcome outcome) =>
    outcome.over == 0 ? ReviewStatus.clear : ReviewStatus.attention;

ReviewStatus netWorthStatus(double change) =>
    change < 0 ? ReviewStatus.attention : ReviewStatus.clear;

/// Where the review's transactions start: the month, the usual before it, and
/// the earlier activity the month-end balances are rewound over.
DateTime monthReviewWindowStart(DateTime month) =>
    DateTime(month.year, month.month - kUnusualLookbackMonths - 1);

/// An asset account's statement check: its ledger balance at month end against
/// the statement balance typed in, if any.
class BankCheck {
  const BankCheck({
    required this.account,
    required this.expected,
    required this.result,
  });

  final Account account;
  final double expected;
  final BalanceCheckResult result;
}

/// Every check the month review shows, each with the state it reads.
class MonthReviewSummary {
  const MonthReviewSummary({
    required this.bank,
    required this.bankState,
    required this.uncategorised,
    required this.unusual,
    required this.budgets,
    required this.budgetsState,
    required this.netWorthChange,
    required this.netWorthState,
  });

  final List<BankCheck> bank;
  final ReviewStatus bankState;
  final List<Transaction> uncategorised;
  final List<UnusualSpend> unusual;

  /// Null until the month's budgets have loaded.
  final BudgetOutcome? budgets;
  final ReviewStatus budgetsState;
  final double netWorthChange;
  final ReviewStatus netWorthState;

  ReviewStatus get uncategorisedState => flagStatus(uncategorised.length);
  ReviewStatus get unusualState => flagStatus(unusual.length);

  int get bankMismatches =>
      bank.where((c) => c.result is BalanceCheckMismatch).length;

  int get bankUnread => bank
      .where(
        (c) =>
            c.result is BalanceCheckNoInput ||
            c.result is BalanceCheckInvalidInput,
      )
      .length;
}

/// The month review for [month] over [accounts] (the accounts the person owns)
/// and [transactions] from [monthReviewWindowStart]. [statementBalances] is the
/// text typed per account id; [budgets] is null while they are still loading.
/// [rates] puts what is added up or compared in the primary currency.
MonthReviewSummary monthReviewSummary({
  required DateTime month,
  required List<Account> accounts,
  required List<Transaction> transactions,
  required Map<String, String> statementBalances,
  required BudgetOutcome? budgets,
  PrimaryRates? rates,
}) {
  final endBalances = balancesAtMonthEnd(accounts, transactions, month);
  final bank = <BankCheck>[];
  for (final account in assetAccounts(accounts)) {
    final expected = endBalances[account.id] ?? account.currentBalance;
    bank.add(
      BankCheck(
        account: account,
        expected: expected,
        result: compareBalances(
          expected: expected,
          enteredText: statementBalances[account.id],
        ),
      ),
    );
  }
  final netWorthChange = netWorthChangeInMonth(
    accounts,
    transactions,
    month,
    rates: rates,
  );
  return MonthReviewSummary(
    bank: bank,
    bankState: bankMatchStatus(bank.map((c) => c.result)),
    uncategorised: uncategorisedInMonth(transactions, month),
    unusual: unusualSpending(
      rates?.transactions(transactions) ?? transactions,
      month,
    ),
    budgets: budgets,
    budgetsState: budgets == null
        ? ReviewStatus.pending
        : budgetStatus(budgets),
    netWorthChange: netWorthChange,
    netWorthState: netWorthStatus(netWorthChange),
  );
}
