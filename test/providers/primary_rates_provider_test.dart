import 'package:fireraccoon/providers/dashboard_stats_providers.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/providers/main_accounts_provider.dart';
import 'package:fireraccoon/providers/primary_rates_provider.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fixed_accounts_notifier.dart';
import '../helpers/fixed_transactions_notifier.dart';
import '../helpers/mock_firefly_service.dart';

Account _account(String id, double balance, String code, {double? rate}) =>
    Account(
      id: id,
      name: id,
      type: 'asset',
      role: 'defaultAsset',
      currentBalance: balance,
      currencySymbol: code,
      currencyCode: code,
      primaryCurrencyRate: rate,
    );

Transaction _spent(double amount, String code, String from) => Transaction(
  id: '$code$amount',
  type: 'withdrawal',
  date: DateTime(2026, 11, 10),
  amount: amount,
  description: 'x',
  sourceName: from,
  sourceId: from,
  destinationName: 'Shop',
  categoryName: 'Food',
  currencySymbol: code,
  currencyCode: code,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<(ProviderContainer, FakeFireflyService)> load({
    required List<Account> accounts,
    List<Transaction> transactions = const [],
    Map<String, double> rates = const {},
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final service = FakeFireflyService()..exchangeRates.addAll(rates);
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        apiServiceProvider.overrideWithValue(service),
        accountsProvider.overrideWith(() => FixedAccountsNotifier(accounts)),
        transactionsProvider.overrideWith(
          () => FixedTransactionsNotifier(transactions),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(uncountedCurrenciesProvider, (_, _) {});
    await container.read(accountsProvider.future);
    await container.read(transactionsProvider.future);
    await container.read(primaryCurrencyProvider.future);
    for (var i = 0; i < 20; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    return (container, service);
  }

  test('balances count at what Firefly valued them, or at its rate', () async {
    final (container, _) = await load(
      accounts: [
        _account('euro', 100, 'EUR'),
        _account('kronor', 1000, 'SEK', rate: 0.09),
        _account('dollars', 10, 'USD'),
        _account('dong', 90000, 'VND'),
      ],
      rates: {'USD>EUR': 0.9},
    );

    expect(container.read(netWorthBreakdownProvider).netWorth, 100 + 90 + 9);
    // Named on the dashboard, where the total leaves it out.
    expect(container.read(uncountedCurrenciesProvider), ['VND']);
  });

  test('everyday money in krona alone is counted in euro', () async {
    final (container, _) = await load(
      accounts: [_account('kronor', 1000, 'SEK', rate: 0.09)],
    );

    expect(container.read(mainAccountsBalanceProvider), 90);
  });

  test(
    'spending counts at the same rates, and lists stay as they are',
    () async {
      final paid = [_spent(50, 'EUR', 'euro'), _spent(100, 'SEK', 'kronor')];
      final (container, _) = await load(
        accounts: [
          _account('euro', 100, 'EUR'),
          _account('kronor', 1000, 'SEK', rate: 0.09),
        ],
        transactions: paid,
      );

      final kpis = container.read(
        dashboardKpisProvider((
          period: PeriodSelection.custom(
            from: DateTime(2026, 11),
            to: DateTime(2026, 11, 30),
          ),
          periodLabel: '',
        )),
      );
      expect(kpis.periodSpending, 59);
      expect(container.read(transactionsProvider).value, paid);
    },
  );
}
