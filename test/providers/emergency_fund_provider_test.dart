import 'package:clock/clock.dart';
import 'package:fireraccoon/models/people_models.dart';
import 'package:fireraccoon/providers/access_speed_provider.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/providers/emergency_fund_provider.dart';
import 'package:fireraccoon/providers/people_providers.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon/utils/access_speed.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_secure_storage/test/test_flutter_secure_storage_platform.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_biometric_auth.dart';
import '../helpers/fixed_accounts_notifier.dart';
import '../helpers/fixed_transactions_notifier.dart';
import '../helpers/password_cost.dart';

Account _account(
  String id, {
  String name = 'Account',
  String role = 'defaultAsset',
  double balance = 0,
}) => Account(
  id: id,
  name: name,
  type: 'asset',
  role: role,
  currentBalance: balance,
  currencySymbol: 'kr',
  currencyCode: 'SEK',
);

Transaction _spend(DateTime date, double amount, String category) =>
    Transaction(
      id: '${date.microsecondsSinceEpoch}-$category',
      type: 'withdrawal',
      date: date,
      amount: amount,
      description: 'x',
      sourceName: 'Everyday',
      destinationName: 'Shop',
      categoryName: category,
      currencySymbol: 'kr',
      currencyCode: 'SEK',
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStoragePlatform.instance = TestFlutterSecureStoragePlatform(
      {},
    );
  });

  Future<ProviderContainer> build({
    Map<String, Object> prefs = const {},
    List<Transaction> transactions = const [],
  }) async {
    SharedPreferences.setMockInitialValues(prefs);
    final sharedPrefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPrefs),
        peopleProvider.overrideWith(
          () => PeopleNotifier(
            storage: const FlutterSecureStorage(),
            biometricAuth: FakeBiometricAuth(),
            pbkdf2Iterations: kTestPbkdf2Iterations,
          ),
        ),
        accountsProvider.overrideWith(
          () => FixedAccountsNotifier([
            _account('everyday', balance: 30000),
            _account(
              'funds',
              name: 'Funds',
              role: 'investment',
              balance: 12000,
            ),
            _account('pension', name: 'Pension', balance: 80000),
          ]),
        ),
        transactionsProvider.overrideWith(
          () => FixedTransactionsNotifier(transactions),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(peopleProvider, (_, _) {});
    await container.read(accountsProvider.future);
    await container.read(transactionsProvider.future);
    for (var i = 0; i < 40; i++) {
      if (container.read(peopleProvider).isHydrated) break;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    return container;
  }

  final history = [
    _spend(DateTime(2026, 1, 5), 1, 'Other'),
    _spend(DateTime(2026, 6, 5), 6000, 'Rent'),
    _spend(DateTime(2026, 11, 5), 6000, 'Rent'),
    _spend(DateTime(2026, 11, 6), 9999, 'Fun'),
  ];

  test('months figure counts now and within days, not locked money', () async {
    final container = await build(transactions: history);
    await withClock(Clock.fixed(DateTime(2026, 12, 5)), () async {
      await container
          .read(emergencySettingsActionsProvider)
          .setEssential('Rent', true);
      final fund = container.read(emergencyFundProvider)!;
      expect(fund.reachable, 42000);
      expect(fund.essentialMonthly, 2000);
      expect(fund.months, 21);
      expect(fund.targetMonths, 6);
    });
  });

  test('nothing essential means no figure', () async {
    final container = await build(transactions: history);
    expect(container.read(emergencyFundProvider), isNull);
  });

  test('target and categories are kept on the device without people', () async {
    final container = await build();
    final actions = container.read(emergencySettingsActionsProvider);
    await actions.setEssential('Rent', true);
    await actions.setEssential('Food', true);
    await actions.setEssential('Food', false);
    await actions.setTargetMonths(9);

    final settings = container.read(emergencySettingsProvider);
    expect(settings.essentialCategories, {'Rent'});
    expect(settings.targetMonths, 9);

    final prefs = container.read(sharedPreferencesProvider);
    expect(prefs.getStringList(kDeviceEssentialCategoriesKey), ['Rent']);
    expect(prefs.getInt(kDeviceEmergencyTargetKey), 9);
  });

  test('settings load from the device and default the target', () async {
    final container = await build(
      prefs: {
        kDeviceEssentialCategoriesKey: ['Rent'],
      },
    );
    final settings = container.read(emergencySettingsProvider);
    expect(settings.essentialCategories, {'Rent'});
    expect(settings.targetMonths, kDefaultEmergencyTargetMonths);
  });

  test('each person keeps their own settings', () async {
    final container = await build();
    final people = container.read(peopleProvider.notifier);
    final alex = await people.addPerson(name: 'Alex', colorValue: 0xFF3B82F6);
    await people.selectPerson(alex.id);

    final actions = container.read(emergencySettingsActionsProvider);
    await actions.setEssential('Rent', true);
    await actions.setTargetMonths(4);

    final stored = container.read(currentPersonProvider)!.preferences;
    expect(stored.essentialCategories, ['Rent']);
    expect(stored.emergencyTargetMonths, 4);
    expect(container.read(emergencySettingsProvider).targetMonths, 4);
    expect(container.read(canEditEmergencySettingsProvider), isTrue);

    final restored = Person.fromJson(
      container.read(currentPersonProvider)!.toJson(),
    );
    expect(restored.preferences.essentialCategories, ['Rent']);
    expect(restored.preferences.emergencyTargetMonths, 4);
  });

  test('access speed overrides persist and change the totals', () async {
    final container = await build();
    expect(container.read(accessSpeedTotalsProvider), {
      AccessSpeed.now: 30000,
      AccessSpeed.withinDays: 12000,
      AccessSpeed.locked: 80000,
    });

    final overrides = container.read(accessSpeedOverridesProvider.notifier);
    await overrides.set('funds', AccessSpeed.locked);
    expect(
      container.read(accessSpeedTotalsProvider)[AccessSpeed.locked],
      92000,
    );

    final reloaded = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(
          container.read(sharedPreferencesProvider),
        ),
      ],
    );
    addTearDown(reloaded.dispose);
    expect(reloaded.read(accessSpeedOverridesProvider), {
      'funds': AccessSpeed.locked,
    });

    await overrides.set('funds', null);
    expect(container.read(accessSpeedOverridesProvider), isEmpty);
  });

  test('a corrupt override blob is ignored', () async {
    final container = await build(
      prefs: {kAccessSpeedOverridesKey: 'not json'},
    );
    expect(container.read(accessSpeedOverridesProvider), isEmpty);
  });
}
