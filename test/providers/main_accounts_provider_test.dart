import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_secure_storage/test/test_flutter_secure_storage_platform.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fireraccoon/models/people_models.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/providers/main_accounts_provider.dart';
import 'package:fireraccoon/providers/people_providers.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import '../helpers/fake_biometric_auth.dart';
import '../helpers/fixed_accounts_notifier.dart';
import '../helpers/fixed_transactions_notifier.dart';
import '../helpers/password_cost.dart';

Account _account(
  String id, {
  String role = 'savingAsset',
  double balance = 0,
  String currencyCode = 'EUR',
  double? primaryCurrencyRate,
}) => Account(
  id: id,
  name: 'Account $id',
  type: 'asset',
  role: role,
  currentBalance: balance,
  currencySymbol: '€',
  currencyCode: currencyCode,
  primaryCurrencyRate: primaryCurrencyRate,
);

Transaction _from(String accountId) => Transaction(
  id: 't-$accountId-${DateTime.now().microsecondsSinceEpoch}',
  type: 'withdrawal',
  date: DateTime(2026, 12, 1),
  amount: 1,
  description: 'x',
  sourceId: accountId,
  sourceName: accountId,
  destinationName: 'Shop',
  categoryName: 'Food',
  currencySymbol: '€',
  currencyCode: 'EUR',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStoragePlatform.instance = TestFlutterSecureStoragePlatform(
      {},
    );
  });

  /// Builds a container with the given accounts and transactions, and with
  /// people on or off as the test needs.
  Future<ProviderContainer> buildContainer({
    required List<Account> accounts,
    List<Transaction> transactions = const [],
    Map<String, Object> prefs = const {},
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
        accountsProvider.overrideWith(() => FixedAccountsNotifier(accounts)),
        transactionsProvider.overrideWith(
          () => FixedTransactionsNotifier(transactions),
        ),
        primaryCurrencyProvider.overrideWith(
          (ref) async => const FireflyCurrency(
            id: '1',
            code: 'EUR',
            name: 'Euro',
            symbol: '€',
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(peopleProvider, (_, _) {});
    await container.read(accountsProvider.future);
    await container.read(transactionsProvider.future);
    await container.read(primaryCurrencyProvider.future);
    await _waitHydrated(container);
    return container;
  }

  group('main accounts per person', () {
    late ProviderContainer container;

    setUp(() async {
      container = await buildContainer(
        accounts: [
          _account('everyday', role: 'defaultAsset'),
          _account('alex-savings', role: 'savingAsset'),
          _account('bob-wallet', role: 'savingAsset'),
        ],
      );
      final people = container.read(peopleProvider.notifier);
      final alex = await people.addPerson(name: 'Alex', colorValue: 0xFF3B82F6);
      final bob = await people.addPerson(name: 'Bob', colorValue: 0xFF10B981);
      await people.setAccountOwners('alex-savings', ownerIds: [alex.id]);
      await people.setAccountOwners('bob-wallet', ownerIds: [bob.id]);
      await people.selectPerson(alex.id);
    });

    test('each person keeps their own picks', () async {
      await container.read(mainAccountsActionsProvider).setPicked([
        'alex-savings',
      ]);
      expect(_ids(container), ['alex-savings']);

      await container
          .read(peopleProvider.notifier)
          .selectPerson(_personId(container, 'Bob'));
      await container.read(mainAccountsActionsProvider).setPicked([
        'bob-wallet',
      ]);
      expect(_ids(container), ['bob-wallet']);

      await container
          .read(peopleProvider.notifier)
          .selectPerson(_personId(container, 'Alex'));
      expect(_ids(container), ['alex-savings']);
    });

    test('a person is only offered accounts they can see', () async {
      await container
          .read(peopleProvider.notifier)
          .selectPerson(_personId(container, 'Bob'));
      final offered = container
          .read(mainAccountCandidatesProvider)
          .map((a) => a.id);
      expect(offered, containsAll(['everyday', 'bob-wallet']));
      expect(offered, isNot(contains('alex-savings')));
    });

    test('an account picked by someone else does not come through', () async {
      await container.read(mainAccountsActionsProvider).setPicked([
        'alex-savings',
      ]);

      await container
          .read(peopleProvider.notifier)
          .selectPerson(_personId(container, 'Bob'));
      expect(_ids(container), ['everyday']);
    });

    test('viewing another person uses their picks', () async {
      await container
          .read(peopleProvider.notifier)
          .selectPerson(_personId(container, 'Bob'));
      await container.read(mainAccountsActionsProvider).setPicked([
        'bob-wallet',
      ]);

      // Alex is signed in and looks at Bob's view: the figures are Bob's, so
      // Bob's pick holds although Alex has no share of the account.
      await container
          .read(peopleProvider.notifier)
          .selectPerson(_personId(container, 'Alex'));
      container
          .read(activePersonFilterProvider.notifier)
          .setPersonFilter(_personId(container, 'Bob'));
      expect(_ids(container), ['bob-wallet']);
      expect(
        container.read(mainAccountCandidatesProvider).map((a) => a.id),
        isNot(contains('alex-savings')),
      );
    });

    test('viewing another person falls back to their own accounts', () async {
      final people = container.read(peopleProvider.notifier);
      final alexId = _personId(container, 'Alex');
      final bobId = _personId(container, 'Bob');
      // Nobody-owned accounts count for everyone; give the shared default to
      // Alex so the fallback has to choose between the two people's accounts.
      await people.setAccountOwners('everyday', ownerIds: [alexId]);
      container
          .read(activePersonFilterProvider.notifier)
          .setPersonFilter(bobId);

      expect(_ids(container), ['bob-wallet']);
      expect(_everydayIds(container), isNot(contains('everyday')));
    });

    test('a theme change keeps the picks stored with the person', () async {
      await container.read(mainAccountsActionsProvider).setPicked([
        'alex-savings',
      ]);

      container.read(themeProvider.notifier).setThemeMode(ThemeMode.dark);
      await _settle();

      final alex = container.read(currentPersonProvider)!;
      expect(alex.preferences.mainAccountIds, ['alex-savings']);
      expect(alex.preferences.themeModeName, ThemeMode.dark.name);
    });

    test('picks survive the export and import round trip', () async {
      await container.read(mainAccountsActionsProvider).setPicked([
        'alex-savings',
      ]);
      final alex = container.read(currentPersonProvider)!;

      final restored = Person.fromJson(alex.toJson());
      expect(restored.preferences.mainAccountIds, ['alex-savings']);
    });
  });

  group('main accounts without people', () {
    test('picks are kept on the device', () async {
      final container = await buildContainer(
        accounts: [
          _account('everyday', role: 'defaultAsset'),
          _account('holiday'),
        ],
      );

      await container.read(mainAccountsActionsProvider).setPicked(['holiday']);
      expect(_ids(container), ['holiday']);

      final prefs = container.read(sharedPreferencesProvider);
      expect(prefs.getStringList(kDeviceMainAccountIdsKey), ['holiday']);
    });
  });

  group('main accounts default and balance', () {
    test(
      'nothing picked uses the default account with most transactions',
      () async {
        final container = await buildContainer(
          accounts: [
            _account('quiet', role: 'defaultAsset'),
            _account('busy', role: 'defaultAsset'),
            _account('savings', role: 'savingAsset'),
          ],
          transactions: [
            _from('busy'),
            _from('busy'),
            _from('quiet'),
            for (var i = 0; i < 5; i++) _from('savings'),
          ],
        );

        expect(_ids(container), ['busy']);
      },
    );

    test('several picks sum into one combined balance', () async {
      final container = await buildContainer(
        accounts: [
          _account('everyday', role: 'defaultAsset', balance: 100),
          _account('holiday', balance: 250),
          _account('rainy-day', balance: 40),
        ],
      );

      await container.read(mainAccountsActionsProvider).setPicked([
        'everyday',
        'holiday',
      ]);

      expect(_ids(container), ['everyday', 'holiday']);
      expect(container.read(mainAccountsBalanceProvider), 350);
    });
  });

  group('safe to spend', () {
    test('counts the shown person\'s share, in the primary currency', () async {
      final container = await buildContainer(
        accounts: [
          _account('mine', role: 'defaultAsset', balance: 1000),
          _account('joint', role: 'defaultAsset', balance: 4000),
          _account(
            'krona',
            role: 'defaultAsset',
            balance: 1000,
            currencyCode: 'SEK',
            primaryCurrencyRate: 0.09,
          ),
          // Firefly valued no dollar balance, so it cannot be added in.
          _account(
            'dollar',
            role: 'defaultAsset',
            balance: 500,
            currencyCode: 'USD',
          ),
        ],
      );
      final people = container.read(peopleProvider.notifier);
      final alex = await people.addPerson(name: 'Alex', colorValue: 0xFF3B82F6);
      final bob = await people.addPerson(name: 'Bob', colorValue: 0xFF10B981);
      for (final id in ['mine', 'krona', 'dollar']) {
        await people.setAccountOwners(id, ownerIds: [alex.id]);
      }
      await people.setAccountOwners('joint', ownerIds: [alex.id, bob.id]);
      await people.selectPerson(alex.id);
      container
          .read(activePersonFilterProvider.notifier)
          .setPersonFilter(alex.id);

      final safe = container.read(safeToSpendProvider);

      // Nothing dated ahead, so the whole of it spreads over the month.
      expect(safe.perDay * safe.days, closeTo(1000 + 2000 + 90, 1e-6));
    });
  });

  group('everyday accounts', () {
    final accounts = [
      _account('checking', role: 'defaultAsset', balance: 2500),
      _account('savings', balance: 9000),
      _account('card', role: 'ccAsset', balance: -400),
      _account('Investment fund', role: 'defaultAsset', balance: 7000),
    ];

    test('the picked main accounts are the everyday money', () async {
      final container = await buildContainer(
        accounts: accounts,
        prefs: {
          'main_account_ids': ['checking'],
        },
      );

      expect(_everydayIds(container), ['checking']);
    });

    test(
      'without picks, everyday is every asset not kept as savings',
      () async {
        final container = await buildContainer(accounts: accounts);

        expect(_everydayIds(container), ['checking']);
      },
    );

    test(
      'a pick that no longer exists falls back to the unpicked rule',
      () async {
        final container = await buildContainer(
          accounts: accounts,
          prefs: {
            'main_account_ids': ['closed'],
          },
        );

        expect(_everydayIds(container), ['checking']);
      },
    );
  });
}

List<String> _everydayIds(ProviderContainer container) => [
  for (final account in container.read(everydayAccountsProvider)) account.id,
];

List<String> _ids(ProviderContainer container) => [
  for (final account in container.read(mainAccountsProvider)) account.id,
];

String _personId(ProviderContainer container, String name) => container
    .read(peopleSettingsProvider)
    .people
    .firstWhere((person) => person.name == name)
    .id;

Future<void> _waitHydrated(ProviderContainer container) async {
  for (var i = 0; i < 40; i++) {
    if (container.read(peopleProvider).isHydrated) return;
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  fail('people provider never hydrated');
}

Future<void> _settle() async {
  for (var i = 0; i < 10; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}
