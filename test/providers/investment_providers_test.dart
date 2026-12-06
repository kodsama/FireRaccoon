import 'package:clock/clock.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fireraccoon/providers/investment_providers.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/mock_firefly_service.dart';

Account _account({
  required String id,
  required String name,
  required String type,
  required double balance,
}) => Account(
  id: id,
  name: name,
  type: type,
  role: 'defaultAsset',
  currentBalance: balance,
  currencySymbol: 'kr',
  currencyCode: 'SEK',
);

Future<ProviderContainer> _container(SharedPreferences prefs) async {
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('investment holdings snapshot', () {
    test('a saved export is read back by a later container', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final when = DateTime(2026, 12, 1, 9);

      await withClock(Clock.fixed(when), () async {
        final first = await _container(prefs);
        final holdings = parseAvanzaHoldings(
          'Värdepapper;Anskaffningsvärde;Marknadsvärde\n'
          'Fund Alpha;1000;1200\n',
        );
        await first
            .read(investmentHoldingsProvider.notifier)
            .save('isk', holdings);
      });

      final second = await _container(prefs);
      final snapshot = second.read(investmentHoldingsProvider)['isk']!;
      expect(snapshot.importedAt, when);
      expect(snapshot.holdings.value, 1200);
      expect(snapshot.holdings.paidIn, 1000);
      expect(snapshot.holdings.holdings.single.name, 'Fund Alpha');
    });

    test('a value with no paid-in column reads back with none', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final first = await _container(prefs);
      await first
          .read(investmentHoldingsProvider.notifier)
          .save(
            'isk',
            parseAvanzaHoldings('Värdepapper;Marknadsvärde\nFund;50\n'),
          );

      final second = await _container(prefs);
      expect(
        second.read(investmentHoldingsProvider)['isk']!.holdings.paidIn,
        isNull,
      );
    });

    test('unreadable stored JSON reads as nothing saved', () async {
      SharedPreferences.setMockInitialValues({
        kInvestmentHoldingsPreferenceKey: '{not json',
      });
      final prefs = await SharedPreferences.getInstance();
      final container = await _container(prefs);

      expect(container.read(investmentHoldingsProvider), isEmpty);
    });
  });

  group('home settings', () {
    test(
      'saving a mortgage link and debt persists; stopping removes it',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final first = await _container(prefs);
        final notifier = first.read(homeSettingsProvider.notifier);

        await notifier.save(
          'flat',
          const HomeSettings(loanId: 'loan-1', associationDebt: 250000),
        );

        final second = await _container(prefs);
        final stored = second.read(homeSettingsProvider)['flat']!;
        expect(stored.loanId, 'loan-1');
        expect(stored.associationDebt, 250000);

        await second.read(homeSettingsProvider.notifier).stopTracking('flat');
        final third = await _container(prefs);
        expect(third.read(homeSettingsProvider), isEmpty);
      },
    );
  });

  group('posting a value through Firefly', () {
    test('an update above the balance posts a tagged deposit', () async {
      final api = FakeFireflyService(
        accounts: [
          _account(id: 'isk', name: 'Avanza ISK', type: 'asset', balance: 1000),
        ],
      );
      final isk = api.accounts.single;
      final holdings = parseAvanzaHoldings(
        'Värdepapper;Marknadsvärde\nFund Alpha;1 250,50\n',
      );

      final written = await RevaluationService(api).store(
        account: isk,
        target: holdings.value,
        date: DateTime(2026, 12, 1),
      );

      expect(written, isNotNull);
      expect(written!.type, 'deposit');
      expect(written.amount, 250.5);
      expect(written.destinationId, 'isk');
      expect(written.tags, [kRevaluationTag]);
    });

    test('an update to the balance already held posts nothing', () async {
      final api = FakeFireflyService(
        accounts: [
          _account(id: 'flat', name: 'Flat', type: 'asset', balance: 900000),
        ],
      );

      final written = await RevaluationService(api).store(
        account: api.accounts.single,
        target: 900000,
        date: DateTime(2026, 12, 1),
      );

      expect(written, isNull);
    });
  });
}
