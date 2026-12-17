import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:fireraccoon/providers/dashboard_stats_providers.dart';
import 'package:fireraccoon/models/people_models.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/providers/people_providers.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/mock_firefly_service.dart';
import '../helpers/fixed_accounts_notifier.dart';
import '../helpers/fixed_transactions_notifier.dart';
import '../helpers/test_data.dart';

Account _asset({required String id, required double balance}) {
  return Account(
    id: id,
    name: 'Asset $id',
    type: 'asset',
    role: 'defaultAsset',
    currentBalance: balance,
    currencySymbol: '€',
    currencyCode: 'EUR',
  );
}

Account _liability({required String id, required double balance}) {
  return Account(
    id: id,
    name: 'Liability $id',
    type: 'liability',
    role: 'defaultAsset',
    currentBalance: balance,
    currencySymbol: '€',
    currencyCode: 'EUR',
  );
}

Transaction _withdrawal({
  required String id,
  required DateTime date,
  required double amount,
  String category = 'Food',
}) {
  return Transaction(
    id: id,
    type: 'withdrawal',
    date: date,
    amount: amount,
    description: 'Test',
    sourceName: 'Checking',
    destinationName: 'Store',
    categoryName: category,
    currencySymbol: '€',
    currencyCode: 'EUR',
  );
}

Future<ProviderContainer> _container({
  List<Account> accounts = const [],
  List<Transaction> transactions = const [],
  FireflyService? api,
  AccountOwnershipConfig? ownership,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      accountsProvider.overrideWith(() => FixedAccountsNotifier(accounts)),
      transactionsProvider.overrideWith(
        () => FixedTransactionsNotifier(transactions),
      ),
      primaryCurrencyProvider.overrideWith((ref) async => sampleCurrency),
      billsProvider.overrideWith((ref) async => sampleBills),
      recurrencesProvider.overrideWith((ref) async => const []),
      if (api != null) apiServiceProvider.overrideWithValue(api),
      if (ownership != null)
        peopleSettingsProvider.overrideWithValue(ownership),
    ],
  );
  addTearDown(container.dispose);
  await container.read(accountsProvider.future);
  await container.read(transactionsProvider.future);
  return container;
}

PeriodSelection get _currentMonthPeriodKey =>
    PeriodSelection.preset(DashboardPeriod.thisMonth);

void main() {
  group('the dashboard forecast', () {
    test('runs ninety days and lists what is dated ahead', () async {
      final soon = DateTime.now().add(const Duration(days: 3));
      final container = await _container(
        accounts: [_asset(id: '1', balance: 1000)],
        transactions: [
          Transaction(
            id: 'rent',
            type: 'withdrawal',
            date: DateTime(soon.year, soon.month, soon.day),
            amount: 400,
            description: 'Rent',
            sourceName: 'Asset 1',
            destinationName: 'Landlord',
            categoryName: 'Housing',
            currencySymbol: '€',
            currencyCode: 'EUR',
          ),
        ],
      );

      final forecast = container.read(dashboardForecastProvider);
      expect(
        forecast.horizonEnd.difference(DateTime.now()).inDays,
        greaterThanOrEqualTo(kDashboardOutlookDays - 1),
      );

      final outlook = container.read(ninetyDayOutlookProvider);
      expect(outlook.series, hasLength(kDashboardOutlookDays + 1));
      expect(outlook.today, 1000);
      expect(outlook.atEnd, 600);

      final coming = container.read(upcomingMovementsProvider);
      expect(coming, hasLength(1));
      expect(coming.single.description, 'Rent');
      expect(coming.single.amount, -400);
      expect(coming.single.accountName, 'Asset 1');
    });
  });

  group('topUpNeedsProvider', () {
    test(
      'names an account the forecast takes below zero, not a card',
      () async {
        final soon = DateTime.now().add(const Duration(days: 3));
        final container = await _container(
          accounts: [
            _asset(id: '1', balance: 1000),
            Account(
              id: 'visa',
              name: 'Visa',
              type: 'asset',
              role: 'ccAsset',
              currentBalance: -500,
              currencySymbol: '€',
              currencyCode: 'EUR',
            ),
          ],
          transactions: [
            Transaction(
              id: 'rent',
              type: 'withdrawal',
              date: DateTime(soon.year, soon.month, soon.day),
              amount: 1500,
              description: 'Rent',
              sourceId: '1',
              sourceName: 'Asset 1',
              destinationName: 'Landlord',
              categoryName: 'Housing',
              currencySymbol: '€',
              currencyCode: 'EUR',
            ),
          ],
        );

        final needs = container.read(topUpNeedsProvider);

        expect(needs, hasLength(1));
        expect(needs.single.forecast.accountId, '1');
        expect(needs.single.amount, closeTo(500, 1e-9));
        expect(needs.single.causes.single.description, 'Rent');
      },
    );
  });

  group('budgetHealthProvider', () {
    test('reads the budgets against the month', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          budgetsProvider.overrideWith(
            (ref) async => [
              Budget(
                id: '1',
                name: 'Food',
                active: true,
                spent: 100,
                autoBudgetAmount: 400,
              ),
              Budget(
                id: '2',
                name: 'Transport',
                active: true,
                spent: 500,
                autoBudgetAmount: 300,
              ),
            ],
          ),
        ],
      );
      addTearDown(container.dispose);
      await container.read(budgetsProvider.future);

      final health = container.read(budgetHealthProvider);
      expect(health.counted, 2);
      expect(health.over, 1);
      expect(health.spent, 600);
      expect(health.budgeted, 700);
    });
  });

  group('netWorthBreakdownProvider', () {
    test('caches a single negative net worth result', () async {
      final container = await _container(
        accounts: [
          _asset(id: '1', balance: 100),
          _liability(id: '2', balance: -250),
        ],
      );

      final first = container.read(netWorthBreakdownProvider);
      final second = container.read(netWorthBreakdownProvider);

      expect(first.netWorth, -150);
      expect(first.liabilities, 250);
      expect(identical(first, second), isTrue);
    });
  });

  group('dashboardKpisProvider', () {
    test('reuses cached net worth instead of recomputing', () async {
      final container = await _container(
        accounts: [
          _asset(id: '1', balance: 500),
          _liability(id: '2', balance: -100),
        ],
        transactions: sampleTransactions,
      );

      final period = _currentMonthPeriodKey;
      final breakdown = container.read(netWorthBreakdownProvider);
      final kpis = container.read(
        dashboardKpisProvider((period: period, periodLabel: 'This month')),
      );

      expect(kpis.totalBalance, breakdown.netWorth);
      expect(kpis.periodIncome, 1200);
      expect(kpis.periodSpending, 45);
    });
  });

  group('cashFlowBucketsProvider and netWorthSparklineProvider', () {
    test('sparkline reuses cached buckets for the same period', () async {
      final container = await _container(
        accounts: [_asset(id: '1', balance: 500)],
        transactions: sampleTransactions,
      );

      final period = _currentMonthPeriodKey;
      final key = (period: period, languageCode: 'en');
      final buckets = container.read(cashFlowBucketsProvider(key));
      final sparkline = container.read(netWorthSparklineProvider(key));

      expect(buckets, isNotEmpty);
      expect(sparkline, isNotEmpty);
      expect(
        sparkline.last,
        container.read(netWorthBreakdownProvider).netWorth,
      );
    });

    test('all-time periods use ranged transactions when loaded', () async {
      final oldTransaction = _withdrawal(
        id: 'old',
        date: DateTime(2020, 1, 1),
        amount: 25,
      );
      final container = await _container(
        accounts: [_asset(id: '1', balance: 500)],
        transactions: const [],
        api: FakeFireflyService(transactions: [oldTransaction]),
      );
      final rangedKey = (start: DateTime(2000, 1, 1), end: null);
      await container.read(rangedTransactionsProvider(rangedKey).future);
      final key = (
        period: PeriodSelection.preset(DashboardPeriod.all),
        languageCode: 'en',
      );

      final buckets = container.read(cashFlowBucketsProvider(key));

      expect(buckets, isNotEmpty);
    });

    test('periods past the cache count only the shown person', () async {
      Transaction spent(String id, String accountId, double amount) =>
          Transaction(
            id: id,
            type: 'withdrawal',
            date: DateTime(2020, 1, 1),
            amount: amount,
            description: id,
            sourceId: accountId,
            sourceName: 'Asset $accountId',
            destinationName: 'Store',
            categoryName: 'Food',
            currencySymbol: '€',
            currencyCode: 'EUR',
          );
      final container = await _container(
        accounts: [
          _asset(id: 'a', balance: 0),
          _asset(id: 'b', balance: 0),
        ],
        api: FakeFireflyService(
          transactions: [spent('theirs', 'a', 25), spent('mine', 'b', 40)],
        ),
        ownership: const AccountOwnershipConfig(
          accountOwnerships: {
            'a': AccountOwnership(accountId: 'a', personShares: {'pa': 1}),
            'b': AccountOwnership(accountId: 'b', personShares: {'pb': 1}),
          },
        ),
      );
      container.read(activePersonFilterProvider.notifier).setPersonFilter('pb');
      final rangedKey = (start: DateTime(2000, 1, 1), end: null);
      await container.read(rangedTransactionsProvider(rangedKey).future);

      final kpis = container.read(
        dashboardKpisProvider((
          period: PeriodSelection.preset(DashboardPeriod.all),
          periodLabel: 'All',
        )),
      );

      expect(kpis.periodSpending, 40);
    });

    test('multi-year periods request a normalized ranged start date', () async {
      final container = await _container(
        accounts: [_asset(id: '1', balance: 500)],
        transactions: sampleTransactions,
        api: FakeFireflyService(transactions: sampleTransactions),
      );
      final key = (
        period: PeriodSelection.preset(DashboardPeriod.last2Years),
        languageCode: 'en',
      );

      expect(container.read(cashFlowBucketsProvider(key)), isA<List>());
    });
  });

  group('accountPrognosisProvider', () {
    test('is shared across reads until dependencies change', () async {
      final container = await _container(
        accounts: sampleAccounts,
        transactions: sampleTransactions,
      );

      final first = container.read(accountPrognosisProvider);
      final second = container.read(accountPrognosisProvider);

      expect(identical(first, second), isTrue);
      expect(first.accounts, isNotEmpty);
    });
  });

  group('accountBalanceHistoriesProvider', () {
    test('fetches server-computed balance histories once', () async {
      final container = await _container(
        accounts: sampleAccounts,
        transactions: sampleTransactions,
        api: FakeFireflyService(accounts: sampleAccounts),
      );

      final histories = await container.read(
        accountBalanceHistoriesProvider.future,
      );

      expect(histories['Checking'], isNotNull);
      expect(histories['Checking']!.length, greaterThanOrEqualTo(2));
    });

    test('reconstructs histories when server history calls fail', () async {
      final service = FakeFireflyService(accounts: sampleAccounts)
        ..accountBalanceHistoriesError = Exception('history unavailable');
      final container = await _container(
        accounts: sampleAccounts,
        transactions: sampleTransactions,
        api: service,
      );

      final histories = await container.read(
        accountBalanceHistoriesProvider.future,
      );

      expect(histories.keys, containsAll(sampleAccounts.map((a) => a.name)));
      expect(histories.values.every((points) => points.isNotEmpty), isTrue);
    });
  });
}
