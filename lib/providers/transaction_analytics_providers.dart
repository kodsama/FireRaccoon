import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import 'data_providers.dart';
import 'people_providers.dart';
import '../router/stats_route.dart';

typedef TransactionAnalyticsKey = ({
  PeriodSelection period,
  TransactionTypeFilter type,
  String? account,
});

bool _sameSet<T>(Set<T> a, Set<T> b) =>
    a.length == b.length && a.containsAll(b);

/// A fetch plus the category, tag and budget sets that narrow it. A class
/// rather than a record because a record compares sets by identity, and a
/// provider keyed on one would refetch on every rebuild.
class TransactionListFilterKey {
  final TransactionAnalyticsKey scope;
  final Set<String> categories;
  final Set<String> tags;
  final Set<String> budgets;

  const TransactionListFilterKey({
    required this.scope,
    this.categories = const {},
    this.tags = const {},
    this.budgets = const {},
  });

  @override
  bool operator ==(Object other) =>
      other is TransactionListFilterKey &&
      other.scope == scope &&
      _sameSet(other.categories, categories) &&
      _sameSet(other.tags, tags) &&
      _sameSet(other.budgets, budgets);

  @override
  int get hashCode => Object.hash(
    scope,
    Object.hashAllUnordered(categories),
    Object.hashAllUnordered(tags),
    Object.hashAllUnordered(budgets),
  );
}

/// What Stats fetches: the period and types, and none of the filters that
/// only narrow what was fetched. Accounts are one of those, since the fetch
/// narrows to an account on the device anyway.
class StatsScope {
  final PeriodSelection period;
  final Set<TransactionTypeFilter> types;

  const StatsScope({required this.period, required this.types});

  TransactionAnalyticsKey keyFor(TransactionTypeFilter type) =>
      (period: period, type: type, account: null);

  @override
  bool operator ==(Object other) =>
      other is StatsScope &&
      other.period == period &&
      _sameSet(other.types, types);

  @override
  int get hashCode => Object.hash(period, Object.hashAllUnordered(types));
}

DateRangeBounds _dateRangeForKey(TransactionAnalyticsKey key) =>
    key.period.range(reference: clock.now());

/// Holds a released scope for a while, so toggling back does not refetch and
/// scopes no longer watched do not pile up for the whole session.
void _keepForGrace(Ref ref) {
  final link = ref.keepAlive();
  final graceTimer = Timer(const Duration(minutes: 3), link.close);
  ref.onDispose(graceTimer.cancel);
}

/// Fetches only the transactions needed for the active analytics filters.
final scopedTransactionsProvider = FutureProvider.autoDispose
    .family<List<Transaction>, TransactionAnalyticsKey>((ref, key) async {
      _keepForGrace(ref);
      final service = await requireFireflyService(
        ref,
        'scopedTransactionsProvider',
      );

      final dateRange = _dateRangeForKey(key);
      // Let the server filter by type so expense/income screens do not
      // download deposits/transfers they immediately discard.
      final transactions = await service.getTransactions(
        start: dateRange.start,
        end: dateRange.end,
        type: transactionTypeForFilter(key.type),
      );
      final filtered = filterTransactions(
        transactions,
        type: key.type,
        account: key.account,
        dateRange: dateRange,
      )..sort((a, b) => b.date.compareTo(a.date));
      return filtered;
    });

/// Every transaction of the scope's types touching the selected person's
/// accounts, newest first. Each type is fetched on its own so switching one
/// on or off reuses what the others already loaded, and switching person
/// narrows what is already here rather than fetching again.
final statsTransactionsProvider = FutureProvider.autoDispose
    .family<List<Transaction>, StatsScope>((ref, scope) async {
      _keepForGrace(ref);
      final perType = [
        for (final type in statsTypes.where(scope.types.contains))
          ref.watch(scopedTransactionsProvider(scope.keyFor(type)).future),
      ];
      final personId = ref.watch(activePersonFilterProvider);
      final ownedIds = ref.watch(ownedAccountIdsProvider);
      final lists = await Future.wait(perType);
      return [
        for (final list in lists)
          for (final transaction in list)
            if (personId == null ||
                touchesPersonAccounts(transaction, ownedIds))
              transaction,
      ]..sort((a, b) => b.date.compareTo(a.date));
    });

/// Scoped transaction list for analytics drill-down and filtered list routes.
final filteredTransactionListProvider = FutureProvider.autoDispose
    .family<List<Transaction>, TransactionListFilterKey>((ref, key) async {
      _keepForGrace(ref);
      final transactions = await ref.watch(
        scopedTransactionsProvider(key.scope).future,
      );
      return filterTransactions(
        transactions,
        type: TransactionTypeFilter.all,
        categories: key.categories,
        tags: key.tags,
        budgets: key.budgets,
      );
    });
