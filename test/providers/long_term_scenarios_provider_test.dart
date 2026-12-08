import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/providers/long_term_scenarios_provider.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import '../helpers/fixed_accounts_notifier.dart';
import '../helpers/fixed_transactions_notifier.dart';

LongTermScenario _scenario(String id, {String name = 'Plan'}) =>
    LongTermScenario(
      id: id,
      name: name,
      changes: [OneOffChange(date: DateTime(2027, 4, 10), amount: -150000)],
    );

Account _asset(
  String id, {
  String role = 'defaultAsset',
  double balance = 500,
}) => Account(
  id: id,
  name: 'Account $id',
  type: 'asset',
  role: role,
  currentBalance: balance,
  currencySymbol: 'kr',
  currencyCode: 'SEK',
);

void main() {
  Future<ProviderContainer> buildContainer({
    Map<String, Object> prefs = const {},
    List<Account> accounts = const [],
  }) async {
    SharedPreferences.setMockInitialValues(prefs);
    final sharedPrefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPrefs),
        accountsProvider.overrideWith(() => FixedAccountsNotifier(accounts)),
        transactionsProvider.overrideWith(
          () => FixedTransactionsNotifier(const []),
        ),
        billsProvider.overrideWith((ref) async => const []),
        recurrencesProvider.overrideWith((ref) async => const []),
      ],
    );
    addTearDown(container.dispose);
    await container.read(accountsProvider.future);
    await container.read(transactionsProvider.future);
    return container;
  }

  String? savedJson(ProviderContainer container) => container
      .read(sharedPreferencesProvider)
      .getString(kLongTermScenariosKey);

  group('saved scenarios', () {
    test('start empty and accept up to four', () async {
      final container = await buildContainer();
      final notifier = container.read(longTermScenariosProvider.notifier);

      expect(container.read(longTermScenariosProvider), isEmpty);
      expect(notifier.canAdd, isTrue);

      for (var i = 0; i < kMaxLongTermScenarios + 1; i++) {
        notifier.add(_scenario('s$i', name: 'Plan $i'));
      }

      final saved = container.read(longTermScenariosProvider);
      expect(saved.map((s) => s.id), ['s0', 's1', 's2', 's3']);
      expect(notifier.canAdd, isFalse);
    });

    test(
      'are written to preferences and read back by a new container',
      () async {
        final first = await buildContainer();
        first.read(longTermScenariosProvider.notifier).add(_scenario('a'));

        final json = savedJson(first);
        expect(json, isNotNull);
        expect(jsonDecode(json!) as List, hasLength(1));

        final prefs = await SharedPreferences.getInstance();
        final second = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(second.dispose);

        final restored = second.read(longTermScenariosProvider).single;
        expect(restored.id, 'a');
        expect(restored.changes.single, isA<OneOffChange>());
      },
    );

    test('replace swaps the scenario with the same id', () async {
      final container = await buildContainer();
      final notifier = container.read(longTermScenariosProvider.notifier)
        ..add(_scenario('a', name: 'Old'))
        ..add(_scenario('b', name: 'Other'));

      notifier.replace(_scenario('a', name: 'New'));

      final saved = container.read(longTermScenariosProvider);
      expect(saved.map((s) => s.name), ['New', 'Other']);
    });

    test('remove drops the scenario with that id', () async {
      final container = await buildContainer();
      final notifier = container.read(longTermScenariosProvider.notifier)
        ..add(_scenario('a'))
        ..add(_scenario('b'));

      notifier.remove('a');

      expect(container.read(longTermScenariosProvider).map((s) => s.id), ['b']);
    });

    test('unreadable saved data reads as none', () async {
      final container = await buildContainer(
        prefs: {
          kLongTermScenariosKey:
              '[{"id":"x","name":"y","changes":[{"kind":"windfall"}]}]',
        },
      );

      expect(container.read(longTermScenariosProvider), isEmpty);
    });

    test('data that is not a list reads as none', () async {
      final container = await buildContainer(
        prefs: {kLongTermScenariosKey: '{"not":"a list"}'},
      );

      expect(container.read(longTermScenariosProvider), isEmpty);
    });
  });

  group('baseline', () {
    test('nets every account and counts the default account as main', () async {
      final container = await buildContainer(
        accounts: [
          _asset('main', balance: 500),
          _asset('savings', role: 'savingAsset', balance: 3000),
          Account(
            id: 'loan',
            name: 'Loan',
            type: 'liability',
            role: 'defaultAsset',
            currentBalance: -2000,
            currencySymbol: 'kr',
            currencyCode: 'SEK',
          ),
        ],
      );

      final baseline = container.read(longTermBaselineProvider);

      expect(baseline.netWorth.length, scenarioMaxMonths + 1);
      expect(baseline.netWorth.first, closeTo(1500, 1e-6));
      expect(baseline.mainAccounts.first, closeTo(500, 1e-6));
      expect(baseline.loans['loan']!.owed, 2000);
    });

    test('the cushion is whatever Ahead saved, or none', () async {
      final unset = await buildContainer();
      expect(unset.read(aheadCushionProvider), isNull);

      final set = await buildContainer(prefs: {kAheadCushionKey: 250.0});
      expect(set.read(aheadCushionProvider), 250);
    });
  });
}
