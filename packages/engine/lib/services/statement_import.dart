import '../models/account.dart';
import '../models/transaction.dart';
import '../utils/name_matching.dart';
import '../utils/transaction_splits.dart';
import 'statement_matching.dart';

/// One statement line with its verdict for the import review.
class StatementImportLine {
  const StatementImportLine({
    required this.row,
    required this.alreadyInFirefly,
    this.suggestion,
  });

  final StatementRow row;

  /// True for an exact match and for a near match. A near match is a recorded
  /// estimate the bank has since corrected; the import never writes it again,
  /// and correcting it in place is left to the ledger's own edit path.
  final bool alreadyInFirefly;

  /// The past transaction the new line most resembles, whose payee, category,
  /// budget and tags the new one takes. Null for lines already recorded and
  /// for lines with no similar history.
  final Transaction? suggestion;
}

/// Classifies every line of [rows] against [history], the account's recorded
/// transactions over a window reaching back far enough to hold the payments a
/// new line resembles.
///
/// Rows come back in the order given, so the review reads like the statement.
List<StatementImportLine> planStatementImport({
  required String accountId,
  required String currencyCode,
  required List<StatementRow> rows,
  required List<Transaction> history,
}) {
  if (rows.isEmpty) return const [];
  final dates = [for (final row in rows) row.date]..sort();
  final plan = matchStatementRows(
    accountId: accountId,
    rows: rows,
    recorded: history,
    periodStart: dates.first,
    periodEnd: dates.last,
    currencyCode: currencyCode,
  );
  final recorded = {
    for (final match in [...plan.matched, ...plan.near]) match.row.rowId,
  };
  return [
    for (final row in rows)
      if (recorded.contains(row.rowId))
        StatementImportLine(row: row, alreadyInFirefly: true)
      else
        StatementImportLine(
          row: row,
          alreadyInFirefly: false,
          suggestion: suggestPastTransaction(
            row: row,
            accountId: accountId,
            history: history,
          ),
        ),
  ];
}

/// The account a statement most likely belongs to, or null when neither the
/// printed account number nor the file name settles it on one account.
///
/// The number is tried first, against the account number and the tail of the
/// IBAN, where a Swedish account number sits. The file name is the fallback,
/// matched on the account's name, so a bank export named after its account
/// preselects it.
Account? preselectStatementAccount({
  required List<Account> accounts,
  required String fileName,
  String? accountDigits,
}) {
  final candidates = [
    for (final account in accounts)
      if (account.type == 'asset' || account.type == 'liability') account,
  ];
  if (accountDigits != null && accountDigits.isNotEmpty) {
    final byNumber = [
      for (final account in candidates)
        if (digitsOnly(account.accountNumber ?? '') == accountDigits ||
            digitsOnly(account.iban ?? '').endsWith(accountDigits))
          account,
    ];
    if (byNumber.length == 1) return byNumber.single;
    if (byNumber.length > 1) return null;
  }
  final folded = foldAccountName(fileName);
  final byName = [
    for (final account in candidates)
      if (foldAccountName(account.name) case final name
          when name.length >= 4 && folded.contains(name))
        account,
  ];
  return byName.length == 1 ? byName.single : null;
}

/// The recorded transaction a new statement line most resembles.
///
/// Only a leg on the same side of the account counts, so a refund is never
/// modelled on the payment it reverses. A payment that names the same party
/// outranks one that merely lands at a similar amount, since a payee's own
/// history is what carries its category. Among equals the closer amount wins,
/// then the more recent payment.
Transaction? suggestPastTransaction({
  required StatementRow row,
  required String accountId,
  required List<Transaction> history,
}) {
  final candidates = <_Candidate>[];
  for (final transaction in history) {
    if (transaction.isSplitGroup) continue;
    // A reconciliation or an opening balance is Firefly's own bookkeeping.
    if (!_writableTypes.contains(transaction.type)) continue;
    final signed = signedAmountForSplitById(transaction, accountId);
    if (signed == 0 || signed.isNegative != row.amount.isNegative) continue;

    final alike = _namesSameParty(row, transaction);
    final deltaPct = _amountDeltaPct(row.amount, signed);
    if (!alike && deltaPct > kStatementNearAmountTolerancePct) continue;
    candidates.add(_Candidate(transaction, alike, deltaPct));
  }
  if (candidates.isEmpty) return null;
  candidates.sort((a, b) {
    if (a.alike != b.alike) return a.alike ? -1 : 1;
    final byAmount = a.deltaPct.compareTo(b.deltaPct);
    if (byAmount != 0) return byAmount;
    return b.transaction.date.compareTo(a.transaction.date);
  });
  return candidates.first.transaction;
}

const _writableTypes = {'withdrawal', 'deposit', 'transfer'};

class _Candidate {
  const _Candidate(this.transaction, this.alike, this.deltaPct);

  final Transaction transaction;
  final bool alike;

  /// Unsigned: how far the recorded amount sits from the statement's, as a
  /// share of the statement's.
  final double deltaPct;
}

bool _namesSameParty(StatementRow row, Transaction transaction) {
  final text = row.text;
  if (text == null) return false;
  for (final name in [
    transaction.destinationName,
    transaction.sourceName,
    transaction.description,
  ]) {
    if (name.isNotEmpty && textNamesSameParty(text, name) == true) return true;
  }
  return false;
}

double _amountDeltaPct(double statement, double recorded) => statement == 0
    ? 0
    : (recorded.abs() - statement.abs()).abs() / statement.abs();

/// The transaction a line becomes when written.
///
/// A negative line leaves [account] and a positive one arrives in it. The
/// payee and the source come from [suggestion] when there is one, so the new
/// line carries the same party as the payment it resembles. Otherwise the
/// bank's text stands in for the name, and Firefly resolves it to a payee by
/// name, so the raw text goes to notes where it stays traceable.
Transaction newTransactionForStatementRow({
  required StatementRow row,
  required Account account,
  Transaction? suggestion,
}) {
  final text = (row.text ?? '').trim();
  final outgoing = row.amount.isNegative;
  final counterparty = suggestion == null
      ? text
      : (outgoing ? suggestion.destinationName : suggestion.sourceName);
  final counterpartyId = suggestion == null
      ? null
      : (outgoing ? suggestion.destinationId : suggestion.sourceId);

  return Transaction(
    id: '',
    // The accounts come from the suggestion, and Firefly takes a pair of own
    // accounts only as the type it was recorded under.
    type: suggestion?.type ?? (outgoing ? 'withdrawal' : 'deposit'),
    date: row.date,
    amount: row.amount.abs(),
    description: suggestion?.description.isNotEmpty == true
        ? suggestion!.description
        : text,
    sourceName: outgoing ? account.name : counterparty,
    sourceId: outgoing ? account.id : counterpartyId,
    destinationName: outgoing ? counterparty : account.name,
    destinationId: outgoing ? counterpartyId : account.id,
    categoryName: suggestion?.categoryName ?? '',
    categoryId: suggestion?.categoryId,
    budgetId: suggestion?.budgetId,
    budgetName: suggestion?.budgetName,
    tags: suggestion?.tags ?? const [],
    currencySymbol: account.currencySymbol,
    currencyCode: account.currencyCode,
    notes: text.isEmpty ? null : text,
  );
}
