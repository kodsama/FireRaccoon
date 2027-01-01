import 'package:fireraccoon/providers/access_speed_provider.dart';
import 'package:fireraccoon/providers/dashboard_stats_providers.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/providers/emergency_fund_provider.dart';
import 'package:fireraccoon/providers/fire_provider.dart';
import 'package:fireraccoon/providers/long_term_scenarios_provider.dart';
import 'package:fireraccoon/providers/main_accounts_provider.dart';
import 'package:fireraccoon/providers/primary_rates_provider.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon/providers/wealth_providers.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fixed_accounts_notifier.dart';
import '../helpers/fixed_transactions_notifier.dart';
import '../helpers/mock_firefly_service.dart';

/// Ten kronor to the euro, so the same ledger can be told in either.
const _rate = 0.1;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// Every figure added up over accounts, by name, for a ledger whose second
  /// account is in kronor, or the same money in euro.
  Future<Map<String, List<double>>> figures({required bool kronor}) async {
    final (code, scale) = kronor ? ('SEK', 1 / _rate) : ('EUR', 1.0);
    final now = DateTime.now();
    final daily = Account(
      id: '1',
      name: 'Daily',
      type: 'asset',
      role: 'defaultAsset',
      currentBalance: 2000,
      currencySymbol: '€',
      currencyCode: 'EUR',
    );
    final abroad = Account(
      id: '2',
      name: 'Abroad',
      type: 'asset',
      role: 'defaultAsset',
      currentBalance: 3000 * scale,
      currencySymbol: code,
      currencyCode: code,
      primaryCurrencyRate: kronor ? _rate : null,
    );
    Transaction paid(String type, int daysAgo, double amount, Account account) {
      final from = type == 'withdrawal';
      return Transaction(
        id: '$type$daysAgo${account.id}',
        type: type,
        date: DateTime(now.year, now.month, now.day - daysAgo),
        amount: amount * (account == abroad ? scale : 1),
        description: type,
        sourceId: from ? account.id : '90',
        sourceName: from ? account.name : 'Employer',
        destinationId: from ? '91' : account.id,
        destinationName: from ? 'Shop' : account.name,
        categoryName: 'Food',
        currencySymbol: account.currencySymbol,
        currencyCode: account.currencyCode,
      );
    }

    final accounts = [daily, abroad];
    SharedPreferences.setMockInitialValues({
      kDeviceEssentialCategoriesKey: ['Food'],
    });
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        apiServiceProvider.overrideWithValue(
          FakeFireflyService(
            budgets: [
              Budget(
                id: '1',
                name: 'Food',
                active: true,
                spent: 200 * scale,
                currencyCode: code,
                autoBudgetAmount: 300 * scale,
                autoBudgetType: AutoBudgetType.reset,
                autoBudgetPeriod: AutoBudgetPeriod.monthly,
              ),
            ],
          ),
        ),
        accountsProvider.overrideWith(() => FixedAccountsNotifier(accounts)),
        transactionsProvider.overrideWith(
          () => FixedTransactionsNotifier([
            for (final account in accounts)
              for (var month = 0; month < 5; month++) ...[
                paid('deposit', month * 30, 1500, account),
                paid('withdrawal', month * 30, 400, account),
              ],
          ]),
        ),
      ],
    );
    addTearDown(container.dispose);
    container
      ..listen(primaryRatesProvider, (_, _) {})
      ..listen(budgetsProvider, (_, _) {});
    await container.read(accountsProvider.future);
    await container.read(transactionsProvider.future);
    await container.read(primaryCurrencyProvider.future);
    await container.read(budgetsProvider.future);

    final period = PeriodSelection.custom(
      from: DateTime(now.year, now.month - 3),
      to: now,
    );
    final chart = (period: period, languageCode: 'en');
    final flow = container.read(moneyFlowProvider(period));
    final kpis = container.read(
      dashboardKpisProvider((period: period, periodLabel: '')),
    );
    final wealth = await container.read(
      wealthHistoryProvider(container.read(wealthWindowProvider(period)))
          .future,
    );
    final baseline = container.read(longTermBaselineProvider);
    final fire = container.read(fireProvider);
    final fund = container.read(emergencyFundProvider)!;
    final safe = container.read(safeToSpendProvider);
    final health = container.read(budgetHealthProvider);
    return {
      'kpis': [kpis.totalBalance, kpis.periodIncome, kpis.periodSpending],
      'cash flow': [
        for (final bucket in container.read(
          cashFlowBucketsProvider(chart),
        )) ...[bucket.income, bucket.spending],
      ],
      'money flow': [flow.totalIn, flow.totalOut],
      'sparkline': container.read(netWorthSparklineProvider(chart)),
      'month end': [container.read(endOfMonthOutlookProvider).projectedSavings],
      'outlook': container.read(ninetyDayOutlookProvider).series,
      'budgets': [health.spent, health.budgeted],
      'access speed': [...container.read(accessSpeedTotalsProvider).values],
      'emergency fund': [fund.reachable, fund.essentialMonthly],
      'fire': [fire.annualSpending, fire.annualSavings, fire.assets],
      'wealth': [
        for (final month in wealth.months) month.netWorth,
        ...wealth.keptByMonth.values,
      ],
      'ten years': baseline.netWorth,
      'safe to spend': [safe.perDay, safe.committed],
    };
  }

  test('a ledger partly in kronor totals what it does in euro', () async {
    final mixed = await figures(kronor: true);
    final inEuro = await figures(kronor: false);

    for (final MapEntry(key: name, value: expected) in inEuro.entries) {
      expect(
        expected.any((figure) => figure != 0),
        isTrue,
        reason: '$name has nothing to compare',
      );
      expect(mixed[name], [
        for (final figure in expected) closeTo(figure, 1e-6),
      ], reason: name);
    }
  });
}
