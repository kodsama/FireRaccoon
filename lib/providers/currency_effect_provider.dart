import 'package:clock/clock.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data_providers.dart';
import 'selected_period_provider.dart';

typedef CurrencyEffectKey = ({String accountId, String currencyCode});

/// The currency effect for one account over the selected period. A null
/// [effect] means the split cannot be drawn and the panel says so.
class CurrencyEffectResult {
  final CurrencyEffect? effect;
  final String accountCurrencyCode;
  final String primaryCurrencyCode;

  const CurrencyEffectResult({
    required this.effect,
    required this.accountCurrencyCode,
    required this.primaryCurrencyCode,
  });
}

const _pageSize = 200;

/// Null for an account already in the primary currency: nothing to split.
final currencyEffectProvider =
    FutureProvider.family<CurrencyEffectResult?, CurrencyEffectKey>((
      ref,
      key,
    ) async {
      final service = await requireFireflyService(
        ref,
        'currencyEffectProvider',
      );
      final primary = await ref.watch(primaryCurrencyProvider.future);
      if (primary.code == key.currencyCode) return null;
      CurrencyEffectResult unavailable() => CurrencyEffectResult(
        effect: null,
        accountCurrencyCode: key.currencyCode,
        primaryCurrencyCode: primary.code,
      );

      final range = ref
          .watch(selectedPeriodProvider)
          .range(reference: clock.now());
      final now = clock.now();
      final today = DateTime(now.year, now.month, now.day);
      final start = range.start;
      // The period's end is exclusive and may lie ahead of today, where no
      // rate or balance exists yet.
      final lastDay = [
        if (range.end != null) range.end!.subtract(const Duration(days: 1)),
        today,
      ].reduce((a, b) => a.isBefore(b) ? a : b);
      // All time has no opening day to price the balance on.
      if (start == null || lastDay.isBefore(start)) return unavailable();

      final dayBefore = DateTime(start.year, start.month, start.day - 1);
      final startRate = await service.getExchangeRate(
        key.currencyCode,
        primary.code,
        dayBefore,
      );
      final endRate = await service.getExchangeRate(
        key.currencyCode,
        primary.code,
        lastDay,
      );
      if (startRate == null || endRate == null) return unavailable();

      final startBalance = await service.getAccountBalanceAtDate(
        key.accountId,
        dayBefore,
      );
      final endBalance = await service.getAccountBalanceAtDate(
        key.accountId,
        lastDay,
      );

      final transactions = <Transaction>[];
      var page = 1;
      var totalPages = 1;
      do {
        final result = await service.getAccountTransactionsPage(
          key.accountId,
          page: page,
          limit: _pageSize,
          start: start,
          end: DateTime(lastDay.year, lastDay.month, lastDay.day + 1),
        );
        transactions.addAll(result.transactions);
        totalPages = result.totalPages;
        page++;
      } while (page <= totalPages);

      return CurrencyEffectResult(
        effect: computeCurrencyEffect(
          startBalance: startBalance,
          endBalance: endBalance,
          startRate: startRate,
          endRate: endRate,
          movements: currencyMovements(
            accountId: key.accountId,
            accountCurrency: key.currencyCode,
            primaryCurrency: primary.code,
            transactions: transactions,
          ),
        ),
        accountCurrencyCode: key.currencyCode,
        primaryCurrencyCode: primary.code,
      );
    });
