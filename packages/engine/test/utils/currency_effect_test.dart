import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

Transaction _leg({
  required String type,
  required double amount,
  String? sourceId,
  String? destinationId,
  String currencyCode = 'EUR',
  double? foreignAmount,
  String? foreignCurrencyCode,
  double? nativeAmount,
  String? nativeCurrencyCode,
}) => Transaction(
  id: '1',
  type: type,
  date: DateTime(2026, 11, 3),
  amount: amount,
  description: 'x',
  sourceName: 's',
  destinationName: 'd',
  categoryName: '',
  currencySymbol: '',
  currencyCode: currencyCode,
  sourceId: sourceId,
  destinationId: destinationId,
  foreignAmount: foreignAmount,
  foreignCurrencyCode: foreignCurrencyCode,
  nativeAmount: nativeAmount,
  nativeCurrencyCode: nativeCurrencyCode,
);

void main() {
  group('computeCurrencyEffect', () {
    test('a rising rate with no transactions is all exchange rate', () {
      final effect = computeCurrencyEffect(
        startBalance: 1000,
        endBalance: 1000,
        startRate: 10,
        endRate: 11,
        movements: const [],
      )!;
      expect(effect.moved, 0);
      expect(effect.rateEffect, closeTo(1000, 1e-9));
      expect(effect.totalChange, closeTo(1000, 1e-9));
      expect(effect.rateChangePercent, closeTo(10, 1e-9));
    });

    test('a falling rate gives a negative exchange-rate effect', () {
      final effect = computeCurrencyEffect(
        startBalance: 1000,
        endBalance: 1000,
        startRate: 11,
        endRate: 10,
        movements: const [],
      )!;
      expect(effect.rateEffect, closeTo(-1000, 1e-9));
      expect(effect.rateChangePercent, closeTo(-9.0909, 1e-3));
    });

    test('money moved is priced at each leg own rate', () {
      // Held 1000 EUR at 10, spent 100 EUR at 10.5, ended at 11 with 900.
      final effect = computeCurrencyEffect(
        startBalance: 1000,
        endBalance: 900,
        startRate: 10,
        endRate: 11,
        movements: const [(amount: -100, rate: 10.5)],
      )!;
      expect(effect.moved, closeTo(-1050, 1e-9));
      expect(effect.totalChange, closeTo(-100, 1e-9));
      expect(effect.rateEffect, closeTo(950, 1e-9));
    });

    test('a leg without a rate is priced at the middle of the period', () {
      final effect = computeCurrencyEffect(
        startBalance: 100,
        endBalance: 0,
        startRate: 10,
        endRate: 12,
        movements: const [(amount: -100, rate: null)],
      )!;
      expect(effect.moved, closeTo(-1100, 1e-9));
    });

    test('missing or unusable end rates give no split', () {
      for (final rates in [
        (null, 10.0),
        (10.0, null),
        (0.0, 10.0),
        (10.0, -1.0),
      ]) {
        expect(
          computeCurrencyEffect(
            startBalance: 1,
            endBalance: 1,
            startRate: rates.$1,
            endRate: rates.$2,
            movements: const [],
          ),
          isNull,
        );
      }
    });
  });

  group('currencyMovements', () {
    List<CurrencyMovement> read(List<Transaction> txs) => currencyMovements(
      accountId: 'a',
      accountCurrency: 'EUR',
      primaryCurrency: 'SEK',
      transactions: txs,
    );

    test('signs by direction and prices from the native amount', () {
      final movements = read([
        _leg(
          type: 'withdrawal',
          amount: 50,
          sourceId: 'a',
          nativeAmount: 550,
          nativeCurrencyCode: 'SEK',
        ),
        _leg(type: 'deposit', amount: 20, destinationId: 'a'),
      ]);
      expect(movements[0].amount, -50);
      expect(movements[0].rate, closeTo(11, 1e-9));
      expect(movements[1].amount, 20);
      expect(movements[1].rate, isNull);
    });

    test('a native amount in another currency is not a primary rate', () {
      final movements = read([
        _leg(
          type: 'withdrawal',
          amount: 50,
          sourceId: 'a',
          nativeAmount: 60,
          nativeCurrencyCode: 'USD',
        ),
      ]);
      expect(movements.single.rate, isNull);
    });

    test('a primary-currency foreign amount gives the rate', () {
      final movements = read([
        _leg(
          type: 'withdrawal',
          amount: 10,
          sourceId: 'a',
          foreignAmount: 108,
          foreignCurrencyCode: 'SEK',
        ),
      ]);
      expect(movements.single.rate, closeTo(10.8, 1e-9));
    });

    test('a leg booked in the primary currency reads the account side', () {
      final movements = read([
        _leg(
          type: 'withdrawal',
          amount: 108,
          sourceId: 'a',
          currencyCode: 'SEK',
          foreignAmount: 10,
          foreignCurrencyCode: 'EUR',
        ),
      ]);
      expect(movements.single.amount, -10);
      expect(movements.single.rate, closeTo(10.8, 1e-9));
    });

    test('legs that do not touch the account or its currency are skipped', () {
      final movements = read([
        _leg(type: 'withdrawal', amount: 5, sourceId: 'other'),
        _leg(type: 'withdrawal', amount: 5, sourceId: 'a', currencyCode: 'USD'),
      ]);
      expect(movements, isEmpty);
    });

    test('split groups are read leg by leg', () {
      final group = _leg(type: 'withdrawal', amount: 30, sourceId: 'a')
          .copyWith(
            splits: [
              _leg(type: 'withdrawal', amount: 10, sourceId: 'a'),
              _leg(type: 'withdrawal', amount: 20, sourceId: 'a'),
            ],
          );
      expect(read([group]).map((m) => m.amount), [-10, -20]);
    });

    test('a zero amount has no rate', () {
      final movements = read([
        _leg(type: 'withdrawal', amount: 0, sourceId: 'a', nativeAmount: 0),
      ]);
      expect(movements.single.rate, isNull);
    });
  });

  test('Transaction.fromJson keeps the native amount Firefly converted', () {
    final tx = Transaction.fromJson({
      'id': '9',
      'attributes': {
        'transactions': [
          {
            'type': 'withdrawal',
            'date': '2026-11-03T10:00:00+00:00',
            'amount': '50.00',
            'currency_code': 'EUR',
            'native_amount': '550.00',
            'native_currency_code': 'SEK',
          },
        ],
      },
    });
    expect(tx.nativeAmount, 550);
    expect(tx.nativeCurrencyCode, 'SEK');
    expect(tx.copyWith(description: 'x').nativeAmount, 550);
  });
}
