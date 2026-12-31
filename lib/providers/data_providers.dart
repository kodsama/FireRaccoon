import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:http/http.dart' as http;

import '../store/cosmos_session_client.dart';
import '../store/credential_store_locked_exception.dart';
import '../store/viewer_guard_client.dart';
import '../deployment/deployment_providers.dart';
import '../utils/web_backend_proxy.dart';
import 'auth_provider.dart';
import 'cosmos_session_provider.dart';
import 'locale_provider.dart';
import 'people_providers.dart';

final _log = AppLogger.scoped('providers.data');

/// The service, or a provider left loading while credentials are still coming.
///
/// Reading the keychain can fail until its password is typed, and until that
/// read answers there is nothing to tell a server that was never configured
/// apart from one whose token has not arrived yet. Reporting the second as the
/// first told people to connect a server they had already connected. Hydration
/// re-runs this provider with the real answer, so waiting costs only the wait.
// Deliberately not `async`: the failures below have to throw synchronously,
// the way a caller reading this service straight off the provider always did.
// Returning them as a future error instead leaves the provider in a loading
// state that carries an error and never resolves.
Future<FireflyService> requireFireflyService(Ref ref, String providerName) {
  final service = ref.watch(apiServiceProvider);
  if (service != null) return Future.value(service);

  final auth = ref.watch(authProvider);
  if (!auth.isHydrated) {
    // Nothing ever completes this. Hydration rebuilds the provider, which
    // starts a fresh body with a real answer, and staying loading until then is
    // the honest state.
    _log.finer('$providerName waiting for the credential read to answer');
    return Completer<FireflyService>().future;
  }
  if (auth.storageUnavailable) {
    _log.warning('$providerName blocked: credential storage would not answer');
    // Typed like the disconnected state, and for the same reason: a relocked
    // keychain is something to ask about, not an error to report.
    throw const CredentialStoreLockedException();
  }
  _log.warning('$providerName requested while Firefly is disconnected');
  // Typed, so the screens can show the disconnected state instead of putting
  // an exception message in front of someone mid-setup.
  throw const FireflyNotConnectedException();
}

// Build-time tuning knobs (pass via --dart-define when needed).
const _envReadMaxAttempts = String.fromEnvironment('FIREFLY_READ_MAX_ATTEMPTS');
const _envReadRetryBaseDelayMs = String.fromEnvironment(
  'FIREFLY_READ_RETRY_BASE_DELAY_MS',
);
const _envReadRetryJitterMs = String.fromEnvironment(
  'FIREFLY_READ_RETRY_JITTER_MS',
);

final apiServiceProvider = Provider<FireflyService?>((ref) {
  final authSettings = ref.watch(authProvider);
  if (authSettings.isValid) {
    final readMaxAttempts = int.tryParse(_envReadMaxAttempts);
    final readRetryBaseDelayMs = int.tryParse(_envReadRetryBaseDelayMs);
    final readRetryJitterMs = int.tryParse(_envReadRetryJitterMs);
    _log.fine('Creating API service from authenticated settings');
    _log.fine(
      'Configured Firefly retry policy: '
      'readMaxAttempts=${readMaxAttempts ?? 3}, '
      'readRetryBaseDelayMs=${readRetryBaseDelayMs ?? 200}, '
      'readRetryJitterMs=${readRetryJitterMs ?? 0}',
    );
    // Watched, not read: signing in to Cosmos has to rebuild the service so
    // the next request carries the cookie rather than waiting for something
    // else to invalidate the provider.
    ref.watch(cosmosSessionProvider);
    final httpClient = http.Client();
    final container = ref.container;
    ref.onDispose(httpClient.close);
    return FireflyApiService(
      serverUrl: resolveBackendUrlForHttp(
        authSettings.serverUrl,
        proxied: backendIsProxied(
          serverMode: ref.watch(deploymentConfigProvider).isServer,
        ),
      ),
      apiToken: authSettings.apiToken,
      readMaxAttempts: readMaxAttempts ?? 3,
      readRetryBaseDelayMs: readRetryBaseDelayMs ?? 200,
      readRetryJitterMs: readRetryJitterMs ?? 0,
      // Only wraps when there is a session to carry, so a connection that
      // never goes through Cosmos is left exactly as it was.
      client: ViewerGuardClient(
        // Asked per request: the role is not known until People have loaded.
        // Through the container, because People listen to this service and a
        // read from it counts as a circle.
        canWrite: () => container.read(canWriteFinancialDataProvider),
        inner: CosmosSessionClient(
          inner: httpClient,
          session: () => ref.read(cosmosSessionProvider),
          onSessionExpired: () =>
              ref.read(cosmosSessionProvider.notifier).expired(),
        ),
      ),
    );
  } else {
    _log.finer('API service unavailable because auth settings are invalid');
    return null;
  }
});

final primaryCurrencyProvider = FutureProvider<FireflyCurrency>((ref) async {
  final service = await requireFireflyService(ref, 'primaryCurrencyProvider');
  _log.fine('Loading primary currency');
  return service.getPrimaryCurrency();
});

final currentUserProvider = FutureProvider<FireflyUser>((ref) async {
  final service = await requireFireflyService(ref, 'currentUserProvider');
  _log.fine('Loading current user');
  return service.getCurrentUser();
});

class AccountsNotifier extends AsyncNotifier<List<Account>> {
  @override
  Future<List<Account>> build() async {
    final service = await requireFireflyService(ref, 'accountsProvider');
    _log.fine('Loading accounts');
    return service.getAccounts();
  }

  Future<void> refresh() async {
    // Only ever asked for by someone looking at the list, so there is nothing
    // worth waiting on here: if the credentials are not in yet, the build that
    // follows hydration does this work anyway.
    final service = ref.read(apiServiceProvider);
    if (service == null) return;
    // Do not clear to AsyncLoading: keep the previous list visible while the
    // round-trip runs so sidebar balances do not flash empty on refresh.
    state = await AsyncValue.guard(() => service.getAccounts());
  }

  void applyTransactionDelta({Transaction? upsert, Transaction? remove}) {
    if (!state.hasValue) return;
    final currentAccounts = state.value!;
    if (currentAccounts.isEmpty) return;

    final existing = upsert == null
        ? null
        : ref
              .read(transactionsProvider)
              .asData
              ?.value
              .where((t) => t.id == upsert.id)
              .firstOrNull;
    // By id: the sum by name guesses for an account the row does not name, which
    // moved every other account's balance by each withdrawal.
    final updated = currentAccounts.map((account) {
      var balance = account.currentBalance;
      if (upsert != null) {
        if (existing != null) {
          balance -= signedAmountForAccountById(existing, account.id);
        }
        balance += signedAmountForAccountById(upsert, account.id);
      } else if (remove != null) {
        balance -= signedAmountForAccountById(remove, account.id);
      }
      if (balance == account.currentBalance) return account;
      return account.copyWith(currentBalance: balance);
    }).toList();

    state = AsyncData(updated);
  }
}

final accountsProvider = AsyncNotifierProvider<AccountsNotifier, List<Account>>(
  AccountsNotifier.new,
);

/// Expense and revenue accounts, used as transaction counterparties in forms
/// that need real account ids (e.g. recurring transactions). Kept separate
/// from [accountsProvider] so account screens keep listing asset/liability
/// accounts only.
final counterpartyAccountsProvider = FutureProvider<List<Account>>((ref) async {
  final service = await requireFireflyService(
    ref,
    'counterpartyAccountsProvider',
  );
  _log.fine('Loading counterparty accounts');
  return service.getAccounts(types: const ['expense', 'revenue']);
});

final payeesProvider = FutureProvider<List<Account>>((ref) async {
  final service = await requireFireflyService(ref, 'payeesProvider');
  _log.fine('Loading payees (expense accounts)');
  return service.getAccounts(types: const ['expense']);
});

enum TransactionGroupType { date, account, payee, type, category }

/// Full transaction cache with in-place patching so mutations do not trigger
/// a full refetch of the lookback window.
class TransactionsNotifier extends AsyncNotifier<List<Transaction>> {
  @override
  Future<List<Transaction>> build() async {
    final service = await requireFireflyService(ref, 'transactionsProvider');
    _log.fine('Loading transactions');
    final transactions = await service.getTransactions(
      onFirstPage: (firstPage) {
        // Progressive cold-start paint: the newest page renders immediately
        // while the rest of the window downloads. Never downgrade an
        // existing cache during a refresh.
        if (state.hasValue) return;
        final partial = List<Transaction>.from(firstPage)
          ..sort((a, b) => b.date.compareTo(a.date));
        _log.finer('Emitting first transaction page early (${partial.length})');
        state = AsyncData(partial);
      },
    );
    transactions.sort((a, b) => b.date.compareTo(a.date));
    _log.finer('Transactions loaded and sorted (${transactions.length})');
    return transactions;
  }

  /// Inserts or replaces [transaction] in the cached list without refetching.
  void upsert(Transaction transaction) {
    final current = state.value;
    if (current == null) {
      // No cached data to patch (still loading or errored): refetch instead
      // so the mutation is not lost.
      ref.invalidateSelf();
      return;
    }
    final next = [
      for (final t in current)
        if (t.id != transaction.id) t,
      transaction,
    ]..sort((a, b) => b.date.compareTo(a.date));
    state = AsyncData(next);
  }

  /// Removes the transaction with [id] from the cached list without refetching.
  void remove(String id) {
    final current = state.value;
    if (current == null) {
      ref.invalidateSelf();
      return;
    }
    final next = [
      for (final t in current)
        if (t.id != id) t,
    ];
    if (next.length == current.length) return;
    state = AsyncData(next);
  }
}

final transactionsProvider =
    AsyncNotifierProvider<TransactionsNotifier, List<Transaction>>(
      TransactionsNotifier.new,
    );

typedef DateWindowKey = ({DateTime start, DateTime? end});

/// Transactions for an explicit date window, used when a view needs data
/// older than the default lookback of [transactionsProvider].
final rangedTransactionsProvider = FutureProvider.autoDispose
    .family<List<Transaction>, DateWindowKey>((ref, key) async {
      // Long windows ('all', multi-year) are large; release them when the
      // dashboard stops watching, with a grace period so quick period
      // toggles do not refetch.
      final link = ref.keepAlive();
      final graceTimer = Timer(const Duration(minutes: 3), link.close);
      ref.onDispose(graceTimer.cancel);

      final service = await requireFireflyService(
        ref,
        'rangedTransactionsProvider',
      );
      _log.fine('Loading ranged transactions (${key.start} .. ${key.end})');
      final transactions = await service.getTransactions(
        start: key.start,
        end: key.end,
      );
      transactions.sort((a, b) => b.date.compareTo(a.date));
      return transactions;
    });

/// Withdrawals and deposits with no category across all time, newest first.
/// The dashboard banner counts this and the Transactions list shows it, so
/// the two cannot disagree. Firefly picks out the rows, because this is read
/// again after every edit and refresh, far too often to page the whole ledger.
final uncategorisedLedgerProvider = FutureProvider<List<Transaction>>((
  ref,
) async {
  final service = await requireFireflyService(
    ref,
    'uncategorisedLedgerProvider',
  );
  _log.fine('Loading the uncategorised ledger');
  Future<TransactionPageResult> read(int page) => service
      .searchTransactionsPage('has_no_category:true', page: page, limit: 200);
  final first = await read(1);
  final transactions = [...first.transactions];
  // Three at a time, as the ledger itself is read.
  for (var page = 2; page <= first.totalPages; page += 3) {
    final results = await Future.wait([
      for (var next = page; next < page + 3 && next <= first.totalPages; next++)
        read(next),
    ]);
    for (final result in results) {
      transactions.addAll(result.transactions);
    }
  }
  // The search matches transfers too, which are not work to categorise.
  return uncategorisedTransactions(mergeTransactionGroups(transactions))
      .toList()
    ..sort((a, b) => b.date.compareTo(a.date));
});

final accountTransactionsProvider =
    FutureProvider.family<List<Transaction>, String>((ref, accountName) async {
      final service = await requireFireflyService(
        ref,
        'accountTransactionsProvider',
      );
      _log.fine('Loading transactions for account name="$accountName"');
      final accounts = await ref.watch(accountsProvider.future);
      final account = accounts.where((a) => a.name == accountName).firstOrNull;
      if (account == null) {
        _log.warning('Account lookup failed for "$accountName"');
        throw StateError(ref.l10n.accountNotFound(accountName));
      }
      return service.getAccountTransactions(account.id);
    });

/// One account and the day to read its balance at.
///
/// Value equality is what lets Riverpod cache a day rather than refetch it on
/// every rebuild, so [date] must already be a plain calendar day.
class AccountBalanceDateKey {
  const AccountBalanceDateKey({required this.accountId, required this.date});

  final String accountId;
  final DateTime date;

  @override
  bool operator ==(Object other) =>
      other is AccountBalanceDateKey &&
      other.accountId == accountId &&
      other.date == date;

  @override
  int get hashCode => Object.hash(accountId, date);
}

/// Ledger balance for one account at the end of [AccountBalanceDateKey.date].
///
/// Firefly answers this directly and counts everything dated up to that day,
/// future-dated rows included, so a date ahead of today gives the balance the
/// ledger already expects rather than a forecast of it.
final accountBalanceAtDateProvider =
    FutureProvider.family<double, AccountBalanceDateKey>((ref, key) async {
      final service = await requireFireflyService(
        ref,
        'accountBalanceAtDateProvider',
      );
      _log.fine('Loading balance for account=${key.accountId} at ${key.date}');
      return service.getAccountBalanceAtDate(key.accountId, key.date);
    });

/// How many past months the paid-in-full streak reads, which caps the streak.
const int kCardStreakLookbackMonths = 12;

/// Consecutive past months a card was paid in full on its payment day.
final cardPaidInFullStreakProvider = FutureProvider.family<int, String>((
  ref,
  accountId,
) async {
  final accounts = await ref.watch(accountsProvider.future);
  final matches = accounts.where((a) => a.id == accountId);
  final days = cardPaymentDaysBefore(
    clock.now(),
    months: kCardStreakLookbackMonths,
    paymentDay: matches.isEmpty ? null : matches.first.monthlyPaymentDate?.day,
  );
  final balances = await Future.wait([
    for (final day in days)
      ref.watch(
        accountBalanceAtDateProvider(
          AccountBalanceDateKey(accountId: accountId, date: day),
        ).future,
      ),
  ]);
  return paidInFullStreak([for (final balance in balances) -balance]);
});

/// The payment a loan or card usually gets each month, from the last
/// [kDebtHistoryMonths] completed months. Zero when nothing was paid.
final usualMonthlyPaymentProvider = FutureProvider.family<double, String>((
  ref,
  accountId,
) async {
  final service = await requireFireflyService(
    ref,
    'usualMonthlyPaymentProvider',
  );
  final today = clock.now();
  final transactions = await service.getAccountTransactions(
    accountId,
    start: DateTime(today.year, today.month - kDebtHistoryMonths, 1),
    end: DateTime(today.year, today.month, 1),
  );
  return usualMonthlyPayment(
    transactions: transactions,
    accountId: accountId,
    today: today,
  );
});

/// Borrowed and paid back for one liability over its whole life. Reads from
/// the start of the ledger because a window would hide old repayments.
final liabilityStatsProvider = FutureProvider.family<LiabilityStats, String>((
  ref,
  accountId,
) async {
  final service = await requireFireflyService(ref, 'liabilityStatsProvider');
  final accounts = await ref.watch(accountsProvider.future);
  final account = accounts.firstWhere((a) => a.id == accountId);
  final today = clock.now();
  final transactions = await service.getAccountTransactions(
    accountId,
    start: kFireflyLedgerStart,
    end: DateTime(today.year, today.month, today.day + 1),
  );
  return liabilityStats(
    account: account,
    transactions: transactions,
    today: today,
  );
});

final budgetsProvider = FutureProvider<List<Budget>>((ref) async {
  final service = await requireFireflyService(ref, 'budgetsProvider');
  _log.fine('Loading budgets');
  // Without a window Firefly says nothing about what was spent.
  final today = clock.now();
  return service.getBudgets(
    start: DateTime(today.year, today.month),
    end: DateTime(today.year, today.month + 1),
  );
});

final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  final service = await requireFireflyService(ref, 'categoriesProvider');
  _log.fine('Loading categories');
  return service.getCategories();
});

final tagsProvider = FutureProvider<List<Tag>>((ref) async {
  final service = await requireFireflyService(ref, 'tagsProvider');
  _log.fine('Loading tags');
  return service.getTags();
});

final billsProvider = FutureProvider<List<Bill>>((ref) async {
  final service = await requireFireflyService(ref, 'billsProvider');
  _log.fine('Loading bills');
  return service.getBills();
});

final recurrencesProvider = FutureProvider<List<Recurrence>>((ref) async {
  final service = await requireFireflyService(ref, 'recurrencesProvider');
  _log.fine('Loading recurrences');
  return service.getRecurrences();
});

final currenciesProvider = FutureProvider<List<FireflyCurrency>>((ref) async {
  final service = await requireFireflyService(ref, 'currenciesProvider');
  _log.fine('Loading currencies');
  return service.getCurrencies();
});

final piggyBanksProvider = FutureProvider<List<PiggyBank>>((ref) async {
  final service = await requireFireflyService(ref, 'piggyBanksProvider');
  _log.fine('Loading piggy banks');
  return service.getPiggyBanks();
});

final piggyBankEventsProvider =
    FutureProvider.family<List<PiggyBankEvent>, String>((
      ref,
      piggyBankId,
    ) async {
      final service = await requireFireflyService(
        ref,
        'piggyBankEventsProvider',
      );
      _log.fine('Loading piggy bank events for $piggyBankId');
      return service.getPiggyBankEvents(piggyBankId);
    });

/// End of the month [date] falls in, at the last moment of its last day.
DateTime endOfMonthFor(DateTime date) =>
    DateTime(date.year, date.month + 1, 0, 23, 59, 59);

/// Day the accounts view reports balances for.
///
/// Null means the end of the current month, which is the only figure the column
/// could show before the date became selectable, so nothing moves until someone
/// picks a date.
class AccountBalanceDateNotifier extends Notifier<DateTime?> {
  @override
  DateTime? build() => null;

  /// Kept at the last moment of the chosen day, so a balance "at" a date
  /// includes everything dated that day.
  void select(DateTime? date) {
    state = date == null
        ? null
        : DateTime(date.year, date.month, date.day, 23, 59, 59);
  }

  void reset() => state = null;
}

final accountBalanceDateProvider =
    NotifierProvider<AccountBalanceDateNotifier, DateTime?>(
      AccountBalanceDateNotifier.new,
    );

/// The date the accounts view is actually reporting.
final resolvedAccountBalanceDateProvider = Provider<DateTime>((ref) {
  return ref.watch(accountBalanceDateProvider) ?? endOfMonthFor(DateTime.now());
});
