import 'package:clock/clock.dart';
import 'package:fireraccoon/providers/card_payment_provider.dart';
import 'package:fireraccoon/providers/people_providers.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Account _account(String id, String name, {String role = 'defaultAsset'}) =>
    Account(
      id: id,
      name: name,
      type: 'asset',
      role: role,
      currentBalance: 0,
      currencySymbol: 'kr',
      currencyCode: 'SEK',
      monthlyPaymentDate: role == 'ccAsset' ? DateTime(2026, 1, 28) : null,
    );

final _everyday = _account('1', 'Everyday');
final _savings = _account('2', 'Savings');
final _card = _account('3', 'Visa', role: 'ccAsset');

Transaction _tx({
  required String id,
  required DateTime date,
  required double amount,
  required String type,
  required String sourceName,
  required String sourceId,
  required String destinationName,
  required String destinationId,
}) => Transaction(
  id: id,
  type: type,
  date: date,
  amount: amount,
  description: 'Row $id',
  sourceName: sourceName,
  sourceId: sourceId,
  destinationName: destinationName,
  destinationId: destinationId,
  categoryName: '',
  currencySymbol: 'kr',
  currencyCode: 'SEK',
);

final _purchase = _tx(
  id: 'buy',
  date: DateTime(2026, 12, 3),
  amount: 310,
  type: 'withdrawal',
  sourceName: 'Visa',
  sourceId: '3',
  destinationName: 'Groceries',
  destinationId: '9',
);

final _lastPayback = _tx(
  id: 'paid-nov',
  date: DateTime(2026, 11, 28),
  amount: 200,
  type: 'transfer',
  sourceName: 'Savings',
  sourceId: '2',
  destinationName: 'Visa',
  destinationId: '3',
);

Future<ProviderContainer> _container({
  Map<String, Object> prefs = const {},
  List<Account>? accounts,
  List<Transaction>? transactions,
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final sharedPrefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(sharedPrefs),
      ownedAccountsProvider.overrideWithValue(
        accounts ?? [_everyday, _savings, _card],
      ),
      filteredTransactionsProvider.overrideWithValue(
        transactions ?? [_purchase, _lastPayback],
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  group('CardPaymentOverridesNotifier', () {
    test('starts with no overrides', () async {
      final container = await _container();
      expect(container.read(cardPaymentOverridesProvider), isEmpty);
    });

    test(
      'a picked account and a switched-off count persist per card',
      () async {
        final container = await _container();
        final notifier = container.read(cardPaymentOverridesProvider.notifier);
        notifier.setPaybackAccount('3', '1');
        notifier.setCountInForecast('3', false);

        final override = container.read(cardPaymentOverridesProvider)['3']!;
        expect(override.paybackAccountId, '1');
        expect(override.countInForecast, isFalse);

        final prefs = container.read(sharedPreferencesProvider);
        expect(prefs.getString('cardPaymentOverrides'), isNotNull);
      },
    );

    test('overrides read back from preferences on the next launch', () async {
      final first = await _container();
      first
          .read(cardPaymentOverridesProvider.notifier)
          .setCountInForecast('3', false);

      final prefs = first.read(sharedPreferencesProvider);
      final relaunched = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(relaunched.dispose);

      final override = relaunched.read(cardPaymentOverridesProvider)['3']!;
      expect(override.countInForecast, isFalse);
      expect(override.paybackAccountId, isNull);
    });

    test('a corrupt stored value falls back to no overrides', () async {
      final container = await _container(
        prefs: {'cardPaymentOverrides': '{not json'},
      );
      expect(container.read(cardPaymentOverridesProvider), isEmpty);
    });
  });

  group('cardPaymentPlansProvider', () {
    test('takes the account behind the last payment by default', () {
      return _onDec5(() async {
        final container = await _container();
        final plan = container.read(cardPaymentPlansProvider).single;

        expect(plan.card.id, '3');
        expect(plan.paybackAccount?.id, '2');
        expect(plan.countInForecast, isTrue);
        expect(plan.projection?.amount, 310);
        expect(plan.projection?.paybackAccountName, 'Savings');
      });
    });

    test('a pick overrides the account behind the last payment', () {
      return _onDec5(() async {
        final container = await _container();
        container
            .read(cardPaymentOverridesProvider.notifier)
            .setPaybackAccount('3', '1');

        final plan = container.read(cardPaymentPlansProvider).single;
        expect(plan.paybackAccount?.id, '1');
        expect(plan.projection?.paybackAccountId, '1');
      });
    });

    test('a switched-off count reaches the projection', () {
      return _onDec5(() async {
        final container = await _container();
        container
            .read(cardPaymentOverridesProvider.notifier)
            .setCountInForecast('3', false);

        final plan = container.read(cardPaymentPlansProvider).single;
        expect(plan.countInForecast, isFalse);
        expect(plan.projection?.countedInForecast, isFalse);
      });
    });

    test('no payback history and no pick leaves the card unplanned', () {
      return _onDec5(() async {
        final container = await _container(transactions: [_purchase]);
        final plan = container.read(cardPaymentPlansProvider).single;

        expect(plan.paybackAccount, isNull);
        expect(plan.projection, isNull);
        expect(container.read(cardPaymentProjectionsProvider), isEmpty);
      });
    });

    test('only credit cards get a plan', () {
      return _onDec5(() async {
        final container = await _container();
        final ids = container
            .read(cardPaymentPlansProvider)
            .map((plan) => plan.card.id);
        expect(ids, ['3']);
      });
    });

    test('the forecast reads the projections of the planned cards', () {
      return _onDec5(() async {
        final container = await _container();
        final projections = container.read(cardPaymentProjectionsProvider);
        expect(projections.map((p) => p.cardName), ['Visa']);
      });
    });
  });
}

Future<void> _onDec5(Future<void> Function() body) {
  return withClock(Clock.fixed(DateTime(2026, 12, 5)), body);
}
