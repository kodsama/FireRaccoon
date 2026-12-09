import '../models/account.dart';
import '../models/transaction.dart';
import 'transaction_splits.dart';

/// What a liability has taken and given back over its whole life.
class LiabilityStats {
  const LiabilityStats({
    required this.owed,
    required this.borrowed,
    required this.paidBack,
  });

  final double owed;
  final double borrowed;
  final double paidBack;

  /// Share of [borrowed] that was paid back, or null when nothing was.
  double? get progress =>
      paidBack > 0 && borrowed > 0 ? paidBack / borrowed : null;
}

/// Borrowed and paid back for [account] across every transaction in
/// [transactions] dated up to the end of [today], plus its opening balance.
///
/// The caller must pass the full history: a window hides old repayments and
/// makes both figures wrong. Firefly books a credit liability as a negative
/// balance, so a leg that makes it more negative raises the debt. A debit
/// liability (money owed to the user) is the mirror image. Transfers,
/// withdrawals and deposits count alike, since only the signed effect on the
/// account matters. Rows dated after [today] are recurring entries written
/// ahead and have not happened yet.
LiabilityStats liabilityStats({
  required Account account,
  required Iterable<Transaction> transactions,
  required DateTime today,
}) {
  final tomorrow = DateTime(today.year, today.month, today.day + 1);
  final raisesDebt = account.liabilityDirection == 'debit' ? 1.0 : -1.0;
  var borrowed = account.openingBalance?.abs() ?? 0.0;
  var paidBack = 0.0;
  for (final transaction in transactions) {
    // Firefly also lists the opening balance as a journal, already counted.
    if (transaction.type.replaceAll('-', ' ') == 'opening balance') continue;
    if (!transaction.date.isBefore(tomorrow)) continue;
    final effect =
        signedAmountForAccountById(transaction, account.id) * raisesDebt;
    if (effect > 0) {
      borrowed += effect;
    } else {
      paidBack -= effect;
    }
  }
  return LiabilityStats(
    owed: account.currentBalance.abs(),
    borrowed: borrowed,
    paidBack: paidBack,
  );
}
