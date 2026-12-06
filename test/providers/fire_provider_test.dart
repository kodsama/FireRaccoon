import 'package:clock/clock.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/providers/fire_provider.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fixed_accounts_notifier.dart';
import '../helpers/fixed_transactions_notifier.dart';

Transaction _tx(DateTime date, String type, double amount) => Transaction(
  id: '$date-$type',
  type: type,
  date: date,
  amount: amount,
  description: 'Test',
  sourceName: 'A',
  destinationName: 'B',
  categoryName: 'C',
  currencySymbol: 'kr',
  currencyCode: 'SEK',
);

Account _asset(double balance, {bool active = true}) => Account(
  id: '$balance',
  name: 'Asset $balance',
  type: 'asset',
  role: 'defaultAsset',
  currentBalance: balance,
  currencySymbol: 'kr',
  currencyCode: 'SEK',
  active: active,
);

Future<ProviderContainer> _container({
  Map<String, Object> prefs = const {},
  List<Transaction> ranged = const [],
  List<Account> accounts = const [],
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(
        await SharedPreferences.getInstance(),
      ),
      accountsProvider.overrideWith(() => FixedAccountsNotifier(accounts)),
      transactionsProvider.overrideWith(
        () => FixedTransactionsNotifier(const []),
      ),
      rangedTransactionsProvider.overrideWith((ref, key) async => ranged),
    ],
  );
  addTearDown(container.dispose);
  await container.read(accountsProvider.future);
  await container.read(transactionsProvider.future);
  return container;
}

void main() {
  test('settings start at 3.5 and 4 percent', () async {
    final container = await _container();
    final settings = container.read(fireSettingsProvider);
    expect(settings.withdrawalRate, 3.5);
    expect(settings.realReturn, 4);
  });

  test('settings persist and are held to their ranges', () async {
    final container = await _container();
    final notifier = container.read(fireSettingsProvider.notifier);

    notifier.setWithdrawalRate(9);
    notifier.setRealReturn(-3);
    expect(container.read(fireSettingsProvider).withdrawalRate, 5);
    expect(container.read(fireSettingsProvider).realReturn, 0);

    notifier.setWithdrawalRate(3);
    notifier.setRealReturn(6);
    final prefs = container.read(sharedPreferencesProvider);
    expect(prefs.getDouble('fireWithdrawalRate'), 3);
    expect(prefs.getDouble('fireRealReturn'), 6);
  });

  test('a stored rate out of range is pulled back in', () async {
    final container = await _container(prefs: {'fireWithdrawalRate': 1.0});
    expect(container.read(fireSettingsProvider).withdrawalRate, 2.5);
  });

  test('figures come from twelve complete months and asset accounts', () async {
    await withClock(Clock.fixed(DateTime(2026, 12, 5)), () async {
      final container = await _container(
        accounts: [_asset(1000000), _asset(500000, active: false)],
        ranged: [
          for (var m = 0; m < 12; m++) ...[
            _tx(DateTime(2025, 12 + m, 10), 'deposit', 30000),
            _tx(DateTime(2025, 12 + m, 12), 'withdrawal', 20000),
          ],
        ],
      );
      await container.read(
        rangedTransactionsProvider((start: DateTime(2025, 12), end: null))
            .future,
      );

      container.read(fireSettingsProvider.notifier).setWithdrawalRate(4);
      final fire = container.read(fireProvider);
      expect(fire.annualSpending, 240000);
      expect(fire.fireNumber, closeTo(6000000, 0.001));
      expect(fire.assets, 1000000);
    });
  });
}
