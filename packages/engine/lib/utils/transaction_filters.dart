import '../models/transaction.dart';
import 'date_range.dart';

String categoryGroupKey(String? name) => (name ?? '').trim();

/// Tag on a journal that moves no money: it records a change in what an
/// investment or property is worth. Net worth counts it through the account
/// balance; every flow figure leaves it out.
const kRevaluationTag = 'revaluation';

bool isRevaluation(Transaction transaction) => transaction.resolvedSplits().any(
  (split) => split.tags.contains(kRevaluationTag),
);

List<Transaction> withoutRevaluations(Iterable<Transaction> transactions) => [
  for (final transaction in transactions)
    if (!isRevaluation(transaction)) transaction,
];

enum TransactionTypeFilter { all, expense, income, transfer }

enum ReconciledFilter { all, reconciled, unreconciled }

/// Whether [date] falls after [reference] (calendar day comparison).
bool isFutureTransaction(DateTime date, {DateTime? reference}) {
  final ref = reference ?? DateTime.now();
  final day = DateTime(date.year, date.month, date.day);
  final today = DateTime(ref.year, ref.month, ref.day);
  return day.isAfter(today);
}

bool matchesReconciledFilter(Transaction transaction, ReconciledFilter filter) {
  return switch (filter) {
    ReconciledFilter.all => true,
    ReconciledFilter.reconciled => transaction.isReconciled,
    ReconciledFilter.unreconciled => transaction.hasUnreconciledSplits,
  };
}

String? transactionTypeForFilter(TransactionTypeFilter filter) {
  return switch (filter) {
    TransactionTypeFilter.all => null,
    TransactionTypeFilter.expense => 'withdrawal',
    TransactionTypeFilter.income => 'deposit',
    TransactionTypeFilter.transfer => 'transfer',
  };
}

/// Each set narrows to groups with a leg matching any of its values; an
/// empty set does not narrow at all.
List<Transaction> filterTransactions(
  List<Transaction> transactions, {
  TransactionTypeFilter type = TransactionTypeFilter.expense,
  Set<String> categories = const {},
  Set<String> tags = const {},
  Set<String> budgets = const {},
  String? account,
  DateRangeBounds? dateRange,
}) {
  final typeValue = transactionTypeForFilter(type);
  final categoryKeys = categories.map(categoryGroupKey).toSet();

  return transactions.where((transaction) {
    if (isRevaluation(transaction)) return false;
    if (typeValue != null && transaction.type != typeValue) return false;
    final splits = transaction.resolvedSplits();
    if (categoryKeys.isNotEmpty &&
        !splits.any(
          (split) =>
              categoryKeys.contains(categoryGroupKey(split.categoryName)),
        )) {
      return false;
    }
    if (tags.isNotEmpty &&
        !splits.any((split) => split.tags.any(tags.contains))) {
      return false;
    }
    if (budgets.isNotEmpty &&
        !splits.any(
          (split) => budgets.contains((split.budgetName ?? '').trim()),
        )) {
      return false;
    }
    if (account != null &&
        !splits.any(
          (split) =>
              split.sourceName == account || split.destinationName == account,
        )) {
      return false;
    }
    if (dateRange != null && !dateRange.contains(transaction.date)) {
      return false;
    }
    return true;
  }).toList();
}

Map<String, double> computeCategorySums(Iterable<Transaction> transactions) {
  final totals = <String, double>{};
  for (final transaction in transactions) {
    for (final split in transaction.resolvedSplits()) {
      final key = categoryGroupKey(split.categoryName);
      totals[key] = (totals[key] ?? 0) + split.amount;
    }
  }
  return totals;
}

List<MapEntry<String, double>> sortedCategorySumEntries(
  Map<String, double> categorySums,
) {
  return categorySums.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
}

String totalLabelForType(TransactionTypeFilter type) {
  return switch (type) {
    TransactionTypeFilter.expense => 'Total spent this period',
    TransactionTypeFilter.income => 'Total income this period',
    TransactionTypeFilter.transfer => 'Total transferred this period',
    TransactionTypeFilter.all => 'Total this period',
  };
}
