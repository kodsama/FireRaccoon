import 'package:clock/clock.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/mock_firefly_service.dart';

Transaction _payment(DateTime date, double amount) => Transaction(
  id: '${date.toIso8601String()}-$amount',
  type: 'transfer',
  date: date,
  amount: amount,
  description: 'Payment',
  sourceName: 'Checking',
  destinationName: 'Loan',
  destinationId: 'loan',
  categoryName: '',
  currencySymbol: 'kr',
  currencyCode: 'SEK',
);

void main() {
  test('reads the usual monthly payment from the last three months', () async {
    await withClock(Clock.fixed(DateTime(2026, 12, 5)), () async {
      final container = ProviderContainer(
        overrides: [
          apiServiceProvider.overrideWithValue(
            FakeFireflyService(
              transactions: [
                _payment(DateTime(2026, 11, 25), 4000),
                _payment(DateTime(2026, 10, 25), 4000),
                _payment(DateTime(2026, 9, 25), 3500),
              ],
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      final usual = await container.read(
        usualMonthlyPaymentProvider('loan').future,
      );

      expect(usual, 4000);
    });
  });

  test('a loan with no payments in the window has no usual payment', () async {
    await withClock(Clock.fixed(DateTime(2026, 12, 5)), () async {
      final container = ProviderContainer(
        overrides: [apiServiceProvider.overrideWithValue(FakeFireflyService())],
      );
      addTearDown(container.dispose);

      final usual = await container.read(
        usualMonthlyPaymentProvider('loan').future,
      );

      expect(usual, 0);
    });
  });
}
