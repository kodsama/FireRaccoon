import 'package:clock/clock.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fixed_accounts_notifier.dart';

Account _card({DateTime? paymentDate}) => Account(
  id: 'card-1',
  name: 'Visa',
  type: 'asset',
  role: 'ccAsset',
  currentBalance: 0,
  currencySymbol: 'kr',
  currencyCode: 'SEK',
  monthlyPaymentDate: paymentDate,
);

void main() {
  test(
    'counts the months a card was paid in full, from the payment days',
    () async {
      await withClock(Clock.fixed(DateTime(2026, 12, 5)), () async {
        // Owed on each payment day: paid in full for Nov, Oct and Sep, not Aug.
        final owedOn = <DateTime, double>{
          DateTime(2026, 11, 28): 0,
          DateTime(2026, 10, 28): 0,
          DateTime(2026, 9, 28): 0,
          DateTime(2026, 8, 28): 412,
        };
        final asked = <DateTime>[];
        final container = ProviderContainer(
          overrides: [
            accountsProvider.overrideWith(
              () => FixedAccountsNotifier([
                _card(paymentDate: DateTime(2026, 1, 28)),
              ]),
            ),
            accountBalanceAtDateProvider.overrideWith((ref, key) async {
              asked.add(key.date);
              return -(owedOn[key.date] ?? 0);
            }),
          ],
        );
        addTearDown(container.dispose);

        final streak = await container.read(
          cardPaidInFullStreakProvider('card-1').future,
        );

        expect(streak, 3);
        expect(asked.first, DateTime(2026, 11, 28));
        expect(asked.last, DateTime(2025, 12, 28));
        expect(asked, hasLength(kCardStreakLookbackMonths));
      });
    },
  );

  test('a card with no payment day is read on each month end', () async {
    await withClock(Clock.fixed(DateTime(2026, 12, 5)), () async {
      final asked = <DateTime>[];
      final container = ProviderContainer(
        overrides: [
          accountsProvider.overrideWith(() => FixedAccountsNotifier([_card()])),
          accountBalanceAtDateProvider.overrideWith((ref, key) async {
            asked.add(key.date);
            return 0;
          }),
        ],
      );
      addTearDown(container.dispose);

      await container.read(cardPaidInFullStreakProvider('card-1').future);

      expect(asked.first, DateTime(2026, 11, 30));
      expect(asked[1], DateTime(2026, 10, 31));
    });
  });

  test('a card owing on the newest payment day has no streak', () async {
    await withClock(Clock.fixed(DateTime(2026, 12, 5)), () async {
      final container = ProviderContainer(
        overrides: [
          accountsProvider.overrideWith(
            () => FixedAccountsNotifier([
              _card(paymentDate: DateTime(2026, 1, 28)),
            ]),
          ),
          accountBalanceAtDateProvider.overrideWith((ref, key) async {
            return key.date.month == 11 ? -3120 : 0;
          }),
        ],
      );
      addTearDown(container.dispose);

      final streak = await container.read(
        cardPaidInFullStreakProvider('card-1').future,
      );

      expect(streak, 0);
    });
  });
}
