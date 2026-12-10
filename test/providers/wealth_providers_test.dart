import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_secure_storage/test/test_flutter_secure_storage_platform.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/providers/people_providers.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon/providers/wealth_providers.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import '../helpers/fake_biometric_auth.dart';
import '../helpers/fixed_accounts_notifier.dart';
import '../helpers/fixed_transactions_notifier.dart';
import '../helpers/mock_firefly_service.dart';
import '../helpers/password_cost.dart';

final _now = DateTime(2026, 12, 5, 9);

Account _asset(
  String name, {
  required double balance,
  String role = 'defaultAsset',
  String type = 'asset',
}) {
  return Account(
    id: name,
    name: name,
    type: type,
    role: role,
    currentBalance: balance,
    currencySymbol: '€',
    currencyCode: 'EUR',
  );
}

Transaction _flow({
  required String type,
  required DateTime date,
  required double amount,
  String? destinationId,
  String? sourceId,
}) {
  return Transaction(
    id: '$type-${date.toIso8601String()}-$amount',
    type: type,
    date: date,
    amount: amount,
    description: 'Test',
    sourceName: 'Source',
    destinationName: 'Destination',
    categoryName: 'Food',
    currencySymbol: '€',
    currencyCode: 'EUR',
    sourceId: sourceId,
    destinationId: destinationId,
  );
}

Future<ProviderContainer> _container({
  List<Account> accounts = const [],
  List<Transaction> transactions = const [],
  FireflyService? api,
  bool withApi = true,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      apiServiceProvider.overrideWithValue(
        withApi ? (api ?? FakeFireflyService()) : null,
      ),
      accountsProvider.overrideWith(() => FixedAccountsNotifier(accounts)),
      transactionsProvider.overrideWith(
        () => FixedTransactionsNotifier(transactions),
      ),
    ],
  );
  addTearDown(container.dispose);
  await container.read(accountsProvider.future);
  await container.read(transactionsProvider.future);
  return container;
}

WealthWindow _thisMonthWindow() =>
    (from: DateTime(2026, 12), to: DateTime(2026, 12));

void main() {
  setUp(() {
    FlutterSecureStoragePlatform.instance = TestFlutterSecureStoragePlatform(
      {},
    );
  });

  group('wealthWindowProvider', () {
    Future<WealthWindow> windowFor(PeriodSelection period) async {
      final container = await _container();
      return container.read(wealthWindowProvider(period));
    }

    test(
      'an open-ended period falls back to the default months back',
      () async {
        await withClock(Clock.fixed(_now), () async {
          final window = await windowFor(
            PeriodSelection.preset(DashboardPeriod.all),
          );

          expect(window.from, DateTime(2025, 12));
          expect(window.to, DateTime(2026, 12));
        });
      },
    );

    test(
      'a custom period starts at its first month and ends at its last day',
      () async {
        await withClock(Clock.fixed(_now), () async {
          final window = await windowFor(
            PeriodSelection.custom(
              from: DateTime(2024, 3, 15),
              to: DateTime(2024, 9, 30),
            ),
          );

          expect(window.from, DateTime(2024, 3));
          expect(window.to, DateTime(2024, 9));
        });
      },
    );

    test('a period older than the cap is cut back to it', () async {
      await withClock(Clock.fixed(_now), () async {
        final window = await windowFor(
          PeriodSelection.custom(
            from: DateTime(2000, 1, 1),
            to: DateTime(2026, 11, 1),
          ),
        );

        expect(window.from, DateTime(2021, 12));
      });
    });

    test('a period ending in the future stops at the current month', () async {
      await withClock(Clock.fixed(_now), () async {
        final window = await windowFor(
          PeriodSelection.custom(
            from: DateTime(2026, 10, 1),
            to: DateTime(2027, 2, 1),
          ),
        );

        expect(window.to, DateTime(2026, 12));
      });
    });
  });

  group('wealthHistoryProvider', () {
    test('no connection gives an empty history', () async {
      await withClock(Clock.fixed(_now), () async {
        final container = await _container(withApi: false);

        final overTime = await container.read(
          wealthHistoryProvider(_thisMonthWindow()).future,
        );

        expect(overTime.months, isEmpty);
        expect(overTime.moves, isEmpty);
      });
    });

    test('no asset or liability accounts gives an empty history', () async {
      await withClock(Clock.fixed(_now), () async {
        final container = await _container(accounts: const []);

        final overTime = await container.read(
          wealthHistoryProvider(_thisMonthWindow()).future,
        );

        expect(overTime.months, isEmpty);
      });
    });

    test('splits the move into saved and market over the month', () async {
      await withClock(Clock.fixed(_now), () async {
        final container = await _container(
          accounts: [
            _asset('Checking', balance: 1000),
            _asset('Loan', balance: -300, type: 'liability'),
          ],
          transactions: [
            _flow(type: 'deposit', date: DateTime(2026, 12, 1), amount: 2000),
            _flow(type: 'withdrawal', date: DateTime(2026, 12, 3), amount: 500),
            _flow(type: 'transfer', date: DateTime(2026, 12, 4), amount: 9999),
          ],
        );

        final overTime = await container.read(
          wealthHistoryProvider(_thisMonthWindow()).future,
        );

        // The fake answers the prior month at 90% of today's balance. The
        // liability is owed, so it counts negative in both months.
        expect(overTime.months.map((m) => m.netWorth), [630, 700]);
        expect(overTime.months.last.of(WealthBucket.debts), -300);
        expect(overTime.change, 70);

        final move = overTime.moves.last.move;
        expect(overTime.moves.last.month, overTime.months.last.month);
        expect(move.saved, 1500);
        expect(move.market, 70 - 1500);
        expect(move.end, 700);
      });
    });

    test(
      'reads older transactions directly when the window passes the cache',
      () async {
        await withClock(Clock.fixed(_now), () async {
          SharedPreferences.setMockInitialValues({});
          final prefs = await SharedPreferences.getInstance();
          final container = ProviderContainer(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              apiServiceProvider.overrideWithValue(FakeFireflyService()),
              accountsProvider.overrideWith(
                () =>
                    FixedAccountsNotifier([_asset('Checking', balance: 1000)]),
              ),
              transactionsProvider.overrideWith(
                () => FixedTransactionsNotifier(const []),
              ),
              rangedTransactionsProvider.overrideWith(
                (ref, key) async => [
                  _flow(
                    type: 'deposit',
                    date: DateTime(2024, 7, 4),
                    amount: 500,
                  ),
                ],
              ),
            ],
          );
          addTearDown(container.dispose);
          await container.read(accountsProvider.future);

          final overTime = await container.read(
            wealthHistoryProvider((
              from: DateTime(2024, 6),
              to: DateTime(2026, 12),
            )).future,
          );

          expect(overTime.keptByMonth, {DateTime(2024, 7): 500});
        });
      },
    );

    test('counts only the accounts and flows the viewed person owns', () async {
      await withClock(Clock.fixed(_now), () async {
        final container = await _ownedContainer();
        final people = container.read(peopleProvider.notifier);
        final alex = await people.addPerson(
          name: 'Alex',
          colorValue: 0xFF3B82F6,
        );
        final bob = await people.addPerson(name: 'Bob', colorValue: 0xFF10B981);
        await people.setAccountOwners('alex-savings', ownerIds: [alex.id]);
        await people.setAccountOwners('bob-wallet', ownerIds: [bob.id]);
        await people.selectPerson(alex.id);
        container
            .read(activePersonFilterProvider.notifier)
            .setPersonFilter(alex.id);

        final overTime = await container.read(
          wealthHistoryProvider(_thisMonthWindow()).future,
        );

        expect(overTime.months.map((m) => m.netWorth), [900, 1000]);
        expect(overTime.keptByMonth, {DateTime(2026, 12): 300});
      });
    });
  });
}

/// The people store needs a hydrated secure-storage and a person to select, so
/// a person-scoped view is set up the same way the main accounts tests do it.
Future<ProviderContainer> _ownedContainer() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      peopleProvider.overrideWith(
        () => PeopleNotifier(
          storage: const FlutterSecureStorage(),
          biometricAuth: FakeBiometricAuth(),
          pbkdf2Iterations: kTestPbkdf2Iterations,
        ),
      ),
      apiServiceProvider.overrideWithValue(FakeFireflyService()),
      accountsProvider.overrideWith(
        () => FixedAccountsNotifier([
          _asset('alex-savings', balance: 1000),
          _asset('bob-wallet', balance: 500),
        ]),
      ),
      transactionsProvider.overrideWith(
        () => FixedTransactionsNotifier([
          _flow(
            type: 'deposit',
            date: DateTime(2026, 12, 2),
            amount: 300,
            destinationId: 'alex-savings',
          ),
          _flow(
            type: 'deposit',
            date: DateTime(2026, 12, 2),
            amount: 700,
            destinationId: 'bob-wallet',
          ),
        ]),
      ),
    ],
  );
  addTearDown(container.dispose);
  container.listen(peopleProvider, (_, _) {});
  await container.read(accountsProvider.future);
  await container.read(transactionsProvider.future);
  for (var i = 0; i < 40 && !container.read(peopleProvider).isHydrated; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  return container;
}
