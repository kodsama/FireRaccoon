import 'package:clock/clock.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/mock_firefly_service.dart';

Transaction _row(String type, DateTime date, double amount) => Transaction(
  id: '${date.toIso8601String()}-$amount',
  type: type,
  date: date,
  amount: amount,
  description: 'Row',
  sourceName: type == 'withdrawal' ? 'Loan' : 'Lender',
  destinationName: type == 'withdrawal' ? 'Lender' : 'Loan',
  sourceId: type == 'withdrawal' ? 'loan' : 'lender',
  destinationId: type == 'withdrawal' ? 'lender' : 'loan',
  categoryName: '',
  currencySymbol: 'kr',
  currencyCode: 'SEK',
);

void main() {
  test('stats cover years of history and skip a future repayment', () async {
    await withClock(Clock.fixed(DateTime(2026, 12, 8)), () async {
      final container = ProviderContainer(
        overrides: [
          apiServiceProvider.overrideWithValue(
            FakeFireflyService(
              accounts: [
                Account(
                  id: 'loan',
                  name: 'Loan',
                  type: 'liability',
                  role: 'defaultAsset',
                  liabilityType: 'loan',
                  liabilityDirection: 'credit',
                  currentBalance: -700,
                  currencySymbol: 'kr',
                  currencyCode: 'SEK',
                ),
              ],
              transactions: [
                _row('withdrawal', DateTime(2021, 3, 1), 1200),
                _row('deposit', DateTime(2022, 1, 1), 500),
                _row('deposit', DateTime(2027, 1, 1), 300),
              ],
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      final stats = await container.read(liabilityStatsProvider('loan').future);

      expect(stats.borrowed, 1200);
      expect(stats.paidBack, 500);
    });
  });
}
