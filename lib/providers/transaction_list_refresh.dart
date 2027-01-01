import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import 'dashboard_stats_providers.dart';
import 'data_providers.dart';
import 'paginated_transactions_provider.dart';
import 'transaction_analytics_providers.dart';
import 'transaction_search_provider.dart';

/// Refreshes transaction caches after a mutation.
///
/// When the mutated transaction is known ([upsert] or [remove]), the cached
/// lists are patched in place instead of refetched, so a single edit does not
/// re-download the whole lookback window. Live account-filtered list
/// instances for every account the transaction touches are patched too.
///
/// Pass a whole batch as [upserts]: refreshed row by row, importing a year of
/// statements read every account and balance again for each line.
///
/// Without any of them, live lists are refetched from Firefly. Pass
/// [alsoRefreshAccounts] to include extra account-filtered instances (for
/// example the payment account after a credit-card payback).
Future<void> refreshTransactionLists(
  WidgetRef ref,
  String? filterAccount, {
  Transaction? upsert,
  List<Transaction> upserts = const [],
  Transaction? remove,
  Iterable<String> alsoRefreshAccounts = const [],
}) => refreshTransactionListsIn(
  ref.container,
  filterAccount,
  upsert: upsert,
  upserts: upserts,
  remove: remove,
  alsoRefreshAccounts: alsoRefreshAccounts,
);

/// [refreshTransactionLists] for callers without a widget. Undo and redo go
/// through here too, so the accounts and balances they touch follow them.
Future<void> refreshTransactionListsIn(
  ProviderContainer container,
  String? filterAccount, {
  Transaction? upsert,
  List<Transaction> upserts = const [],
  Transaction? remove,
  Iterable<String> alsoRefreshAccounts = const [],
}) async {
  container.invalidate(scopedTransactionsProvider);
  container.invalidate(filteredTransactionListProvider);
  container.invalidate(rangedTransactionsProvider);
  container.invalidate(uncategorisedLedgerProvider);
  container.invalidate(serverSearchResultsProvider);
  container.invalidate(categoriesProvider);
  container.invalidate(budgetsProvider);
  container.invalidate(counterpartyAccountsProvider);
  container.invalidate(tagsProvider);
  container.invalidate(accountBalanceHistoriesProvider);
  container.invalidate(accountBalanceAtDateProvider);
  container.invalidate(cardPaidInFullStreakProvider);
  container.invalidate(usualMonthlyPaymentProvider);

  final saved = [?upsert, ...upserts];
  if (container.read(accountsProvider.exists)) {
    final accountsNotifier = container.read(accountsProvider.notifier);
    for (final transaction in saved) {
      accountsNotifier.applyTransactionDelta(upsert: transaction);
    }
    if (remove != null) accountsNotifier.applyTransactionDelta(remove: remove);
    unawaited(accountsNotifier.refresh());
  }

  final patched = [...saved, ?remove];
  if (patched.isNotEmpty) {
    final transactionsNotifier = container.read(transactionsProvider.notifier);
    for (final transaction in patched) {
      // Patch the warmed all-accounts instance, the currently viewed instance,
      // and any live instance for an account the transaction touches, without
      // instantiating instances nobody is watching.
      final accountKeys =
          <String?>{
            null,
            filterAccount,
            ...transactionAccountNames(transaction),
          }..removeWhere(
            (key) =>
                key != null &&
                !container.read(paginatedTransactionsProvider(key).exists),
          );
      final paginatedNotifiers = [
        for (final key in accountKeys)
          container.read(paginatedTransactionsProvider(key).notifier),
      ];
      if (identical(transaction, remove)) {
        transactionsNotifier.remove(transaction.id);
        for (final notifier in paginatedNotifiers) {
          notifier.removeTransaction(transaction.id);
        }
      } else {
        transactionsNotifier.upsert(transaction);
        for (final notifier in paginatedNotifiers) {
          notifier.upsertTransaction(transaction);
        }
      }
    }
    return;
  }

  container.invalidate(transactionsProvider);
  final refreshAccounts = <String?>{null, filterAccount, ...alsoRefreshAccounts}
    ..removeWhere(
      (key) =>
          key != null &&
          !container.read(paginatedTransactionsProvider(key).exists),
    );
  await Future.wait([
    for (final key in refreshAccounts)
      container.read(paginatedTransactionsProvider(key).notifier).refresh(),
  ]);
}
