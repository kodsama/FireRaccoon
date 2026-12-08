import '../models/transaction.dart';

/// One leg's effect on an account balance: [amount] is signed and in the
/// account's own currency, [rate] converts it into the primary currency.
/// A null rate means the ledger did not say.
typedef CurrencyMovement = ({double amount, double? rate});

/// How a foreign-currency account's value, in the primary currency, changed
/// over a period.
class CurrencyEffect {
  /// End value minus start value, in the primary currency.
  final double totalChange;

  /// Transactions converted at their own rates.
  final double moved;

  /// What is left once the money that moved is taken out: the balance held
  /// across the period, repriced by the rate drifting underneath it.
  final double rateEffect;

  /// Primary units per one unit of the account currency, at both ends.
  final double startRate;
  final double endRate;

  const CurrencyEffect({
    required this.totalChange,
    required this.moved,
    required this.rateEffect,
    required this.startRate,
    required this.endRate,
  });

  /// Positive when the account currency gained on the primary one.
  double get rateChangePercent => (endRate / startRate - 1) * 100;
}

/// Splits the change in value into money moved and exchange-rate effect.
///
/// Null when either end rate is missing or unusable: the residual is only as
/// good as the rates, so no split beats a made-up one.
CurrencyEffect? computeCurrencyEffect({
  required double startBalance,
  required double endBalance,
  required double? startRate,
  required double? endRate,
  required Iterable<CurrencyMovement> movements,
}) {
  if (startRate == null || endRate == null) return null;
  if (startRate <= 0 || endRate <= 0) return null;
  // A leg with no rate of its own is priced at the middle of the period,
  // which keeps its error from leaning toward either end.
  final fallback = (startRate + endRate) / 2;
  var moved = 0.0;
  for (final movement in movements) {
    moved += movement.amount * (movement.rate ?? fallback);
  }
  final total = endBalance * endRate - startBalance * startRate;
  return CurrencyEffect(
    totalChange: total,
    moved: moved,
    rateEffect: total - moved,
    startRate: startRate,
    endRate: endRate,
  );
}

/// The legs of [transactions] that touch [accountId], read in the account's
/// own currency with the rate Firefly recorded for them where it did.
List<CurrencyMovement> currencyMovements({
  required String accountId,
  required String accountCurrency,
  required String primaryCurrency,
  required Iterable<Transaction> transactions,
}) {
  final movements = <CurrencyMovement>[];
  for (final tx in transactions) {
    for (final leg in tx.resolvedSplits()) {
      final sign = leg.destinationId == accountId
          ? 1.0
          : leg.sourceId == accountId
          ? -1.0
          : null;
      if (sign == null) continue;
      final foreign = leg.foreignAmount;
      final double own;
      if (leg.currencyCode == accountCurrency) {
        own = leg.amount.abs();
      } else if (leg.foreignCurrencyCode == accountCurrency &&
          foreign != null) {
        own = foreign.abs();
      } else {
        continue;
      }
      movements.add((
        amount: sign * own,
        rate: _legRate(leg, accountCurrency, primaryCurrency, own),
      ));
    }
  }
  return movements;
}

double? _legRate(
  Transaction leg,
  String accountCurrency,
  String primaryCurrency,
  double own,
) {
  if (own == 0) return null;
  final native = leg.nativeAmount;
  if (leg.currencyCode == accountCurrency &&
      native != null &&
      (leg.nativeCurrencyCode ?? primaryCurrency) == primaryCurrency) {
    return native.abs() / own;
  }
  if (leg.currencyCode == accountCurrency &&
      leg.foreignCurrencyCode == primaryCurrency &&
      leg.foreignAmount != null) {
    return leg.foreignAmount!.abs() / own;
  }
  if (leg.foreignCurrencyCode == accountCurrency &&
      leg.currencyCode == primaryCurrency) {
    return leg.amount.abs() / own;
  }
  return null;
}
