import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import '../l10n/app_localizations.dart';
import '../providers/data_providers.dart';
import '../utils/display_labels.dart';
import '../utils/locale_formatting.dart';
import '../utils/search_filter.dart';
import '../l10n/l10n_extensions.dart';

class TransactionListGroup {
  final String key;
  final List<Transaction> transactions;
  final double sum;
  final String currencySymbol;
  final DateTime? sortDate;

  const TransactionListGroup({
    required this.key,
    required this.transactions,
    required this.sum,
    required this.currencySymbol,
    this.sortDate,
  });
}

class TransactionListGroups {
  final List<Transaction> filteredTransactions;
  final List<Transaction> futureTransactions;
  final List<TransactionListGroup> groups;

  /// [futureTransactions] by month, newest first, whatever the grouping in use
  /// below.
  ///
  /// Always by month: the point of the future block is what the balance will be
  /// as each month closes, and grouping it by payee or category would answer a
  /// different question.
  final List<TransactionListGroup> futureGroups;

  const TransactionListGroups({
    required this.filteredTransactions,
    required this.futureTransactions,
    required this.groups,
    this.futureGroups = const [],
  });

  Map<String, TransactionListGroup> get groupsByKey => {
    for (final group in groups) group.key: group,
  };

  List<String> get sortedKeys => groups.map((group) => group.key).toList();
}

/// Balance at the end of each month in [futureGroups], keyed by group key.
///
/// [openingBalance] is the balance with no future activity in it, which is what
/// Firefly reports as current. Months are walked in calendar order so each one
/// carries everything before it, then keyed back so the caller can read them in
/// whatever order it renders.
///
/// Only meaningful for one account at a time: a running total across accounts
/// in different currencies is not a balance, so the caller passes a starting
/// balance only when it has one.
Map<String, double> expectedBalanceByFutureMonth({
  required double openingBalance,
  required List<TransactionListGroup> futureGroups,
}) {
  final chronological = [...futureGroups]
    ..sort((a, b) {
      final left = a.sortDate;
      final right = b.sortDate;
      if (left == null || right == null) return 0;
      return left.compareTo(right);
    });
  final expected = <String, double>{};
  var running = openingBalance;
  for (final group in chronological) {
    running += group.sum;
    expected[group.key] = running;
  }
  return expected;
}

TransactionListGroups buildTransactionListGroups({
  required List<Transaction> transactions,
  required Set<String> activeAccountFilters,
  required String searchQuery,
  required TransactionGroupType groupType,
  required LocaleFormatting format,
  required AppLocalizations l10n,
  bool isRaccoon = false,
  ReconciledFilter reconciledFilter = ReconciledFilter.all,
  Set<TransactionField> missingFields = const {},
  DateTime? referenceDate,
  String? sumAccount,
  String? sumSymbol,
  PrimaryRates? rates,
}) {
  ({double sum, String symbol}) totalOf(List<Transaction> rows) {
    final (:transactions, :symbol) = switch (rates) {
      _ when sumSymbol != null => (transactions: rows, symbol: sumSymbol),
      null => (transactions: rows, symbol: rows.first.currencySymbol),
      final rates => rates.addable(rows),
    };
    return (
      sum: transactions.fold(
        0.0,
        (sum, row) => sum + signedListAmount(row, accountName: sumAccount),
      ),
      symbol: symbol,
    );
  }

  final filtered = <Transaction>[];
  final future = <Transaction>[];
  final map = <String, _MutableTransactionListGroup>{};

  for (final transaction in transactions) {
    if (activeAccountFilters.isNotEmpty &&
        activeAccountFilters
            .intersection(transactionAccountNames(transaction))
            .isEmpty) {
      continue;
    }
    if (!transaction.matchesSearch(searchQuery)) continue;
    if (!matchesReconciledFilter(transaction, reconciledFilter)) continue;
    if (missingFields.isNotEmpty &&
        !hasMissingFields(transaction, fields: missingFields)) {
      continue;
    }

    filtered.add(transaction);
    if (isFutureTransaction(transaction.date, reference: referenceDate)) {
      future.add(transaction);
      continue;
    }

    final key = _groupKeyFor(
      transaction,
      groupType: groupType,
      format: format,
      l10n: l10n,
      isRaccoon: isRaccoon,
    );
    final existing = map[key];
    if (existing == null) {
      map[key] = _MutableTransactionListGroup(
        key: key,
        transactions: [transaction],
        sortDate: groupType == TransactionGroupType.date
            ? DateTime(transaction.date.year, transaction.date.month)
            : null,
      );
    } else {
      existing.transactions.add(transaction);
    }
  }

  // Newest first, the same direction as every dated group below, so the list
  // does not reverse itself where the future block begins.
  future.sort((a, b) => b.date.compareTo(a.date));

  final futureMonths = <String, _MutableTransactionListGroup>{};
  for (final transaction in future) {
    final key = format.formatMonthYear(transaction.date);
    final existing = futureMonths[key];
    if (existing == null) {
      futureMonths[key] = _MutableTransactionListGroup(
        key: key,
        transactions: [transaction],
        sortDate: DateTime(transaction.date.year, transaction.date.month),
      );
    } else {
      existing.transactions.add(transaction);
    }
  }
  final futureGroups =
      futureMonths.values
          .map(
            (group) => TransactionListGroup(
              key: group.key,
              transactions: group.transactions,
              sum: totalOf(group.transactions).sum,
              currencySymbol: totalOf(group.transactions).symbol,
              sortDate: group.sortDate,
            ),
          )
          .toList()
        ..sort((a, b) => b.sortDate!.compareTo(a.sortDate!));

  final groups = map.values.map((group) {
    if (groupType == TransactionGroupType.date) {
      group.transactions.sort((a, b) => b.date.compareTo(a.date));
    }
    final total = totalOf(group.transactions);
    return TransactionListGroup(
      key: group.key,
      transactions: group.transactions,
      sum: total.sum,
      currencySymbol: total.symbol,
      sortDate: group.sortDate,
    );
  }).toList();

  if (groupType == TransactionGroupType.date) {
    groups.sort((a, b) => b.sortDate!.compareTo(a.sortDate!));
  } else {
    groups.sort((a, b) => a.key.compareTo(b.key));
  }

  return TransactionListGroups(
    filteredTransactions: filtered,
    futureTransactions: future,
    groups: groups,
    futureGroups: futureGroups,
  );
}

String _groupKeyFor(
  Transaction transaction, {
  required TransactionGroupType groupType,
  required LocaleFormatting format,
  required AppLocalizations l10n,
  required bool isRaccoon,
}) {
  final key = switch (groupType) {
    TransactionGroupType.date => format.formatMonthYear(transaction.date),
    TransactionGroupType.account =>
      transaction.type == 'deposit'
          ? transaction.destinationName
          : transaction.sourceName,
    TransactionGroupType.payee =>
      transaction.type == 'deposit'
          ? transaction.sourceName
          : transaction.destinationName,
    TransactionGroupType.type => localizedTransactionType(
      transaction.type,
      l10n,
      isRaccoon: isRaccoon,
    ),
    TransactionGroupType.category => displayLabelOrUnknown(
      transaction.categoryName,
      l10n,
    ),
  };
  return key.isEmpty ? l10n.unknown : key;
}

class _MutableTransactionListGroup {
  final String key;
  final List<Transaction> transactions;
  final DateTime? sortDate;

  _MutableTransactionListGroup({
    required this.key,
    required this.transactions,
    this.sortDate,
  });
}
