import 'dart:math' as math;

/// Decimal places Firefly gives a currency that states none of its own.
const int defaultCurrencyDecimals = 2;

/// How an amount in a currency is put on a request.
typedef AmountFormat = String Function(double amount, String? currencyCode);

/// [AmountFormat] for an amount in cents, which nearly every one is.
String centsFormat(double amount, [String? currencyCode]) =>
    amount.toStringAsFixed(defaultCurrencyDecimals);

/// The most places any currency in use has; bitcoin has these.
const int _maxCurrencyDecimals = 8;

/// Whether [amount] is whole cents, float noise aside.
bool isWholeCents(double amount) =>
    (amount - roundMoney(amount)).abs() < 1e-9 + amount.abs() * 1e-15;

/// [amount] with two decimals, or with as many as it holds.
///
/// For a field somebody edits and saves again: two places there would cut a
/// bitcoin amount on its way back.
String amountText(double amount) {
  if (isWholeCents(amount)) return centsFormat(amount);
  final text = amount.toStringAsFixed(_maxCurrencyDecimals);
  return text.replaceFirst(RegExp(r'0+$'), '');
}

/// [value] rounded to [decimals], so a total made of binary floats reads as
/// the money it is.
///
/// Adding a dozen legs leaves a tail around 1e-12: a gap that is exactly zero
/// compares false against zero, and a payback whose legs sum to 5522.18 comes
/// back as 5522.1799999999985. A caller cannot tell that apart from a real
/// difference without a tolerance of its own, and a tolerance wide enough for
/// float noise is also wide enough to swallow a one-cent error. Rounding where
/// the sum is taken settles the comparison and the reading together.
///
/// Anything not finite is handed back untouched; there is no rounding of an
/// infinity or a NaN that means more than the value itself.
double roundMoney(double value, {int decimals = defaultCurrencyDecimals}) {
  if (!value.isFinite) return value;
  final factor = math.pow(10, decimals).toDouble();
  return (value * factor).roundToDouble() / factor;
}
