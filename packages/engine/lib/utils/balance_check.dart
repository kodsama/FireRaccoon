import 'bank_amount.dart';
import 'money.dart';

/// Result of comparing a user-entered statement balance to the ledger balance.
sealed class BalanceCheckResult {
  const BalanceCheckResult();

  double get expected;
  double? get entered;
  double? get difference;
  bool get hasEntered => entered != null;
  bool get isMatch => false;
}

class BalanceCheckNoInput extends BalanceCheckResult {
  const BalanceCheckNoInput(this.expected);

  @override
  final double expected;

  @override
  double? get entered => null;

  @override
  double? get difference => null;
}

class BalanceCheckInvalidInput extends BalanceCheckResult {
  const BalanceCheckInvalidInput(this.expected);

  @override
  final double expected;

  @override
  double? get entered => null;

  @override
  double? get difference => null;
}

class BalanceCheckMatch extends BalanceCheckResult {
  const BalanceCheckMatch({required this.expected, required this.entered});

  @override
  final double expected;

  @override
  final double entered;

  @override
  double? get difference => 0;

  @override
  bool get isMatch => true;
}

class BalanceCheckMismatch extends BalanceCheckResult {
  const BalanceCheckMismatch({
    required this.expected,
    required this.entered,
    required this.difference,
  });

  @override
  final double expected;

  @override
  final double entered;

  @override
  final double difference;

  @override
  bool get isMatch => false;
}

/// `1,000`, a thousand to one person and one to another.
///
/// With a dot only when it ends in a zero. [amountText] fills a field with
/// `1.234` for a currency of three decimals, and never with a zero at the end.
final _eitherWay = RegExp(r'^[-+]?[1-9]\d{0,2}(,\d{3}|\.\d\d0)$');

final _separator = RegExp('[.,]');

/// Parses a typed amount, with a comma or a dot for the decimals.
///
/// Null for one that can be read two ways. Taken as decimals, a typed `1,000`
/// was saved as 1.
double? parseBalanceAmount(String? text) {
  if (text == null) return null;
  final compact = text.replaceAll(RegExp(r'\s'), '');
  if (compact.isEmpty || _eitherWay.hasMatch(compact)) return null;
  if (_separator.allMatches(compact).length > 1) {
    return switch (parseBankAmount(compact)) {
      BankAmountValue(:final value) => value,
      _ => null,
    };
  }
  return double.tryParse(compact.replaceAll(',', '.'));
}

/// Compares [enteredText] against [expected], using [tolerance] for equality.
BalanceCheckResult compareBalances({
  required double expected,
  required String? enteredText,
  double tolerance = kAmountEqualityTolerance,
}) {
  final entered = parseBalanceAmount(enteredText);
  if (enteredText == null || enteredText.trim().isEmpty) {
    return BalanceCheckNoInput(expected);
  }
  if (entered == null) {
    return BalanceCheckInvalidInput(expected);
  }
  final difference = entered - expected;
  if (difference.abs() <= tolerance) {
    return BalanceCheckMatch(expected: expected, entered: entered);
  }
  return BalanceCheckMismatch(
    expected: expected,
    entered: entered,
    difference: difference,
  );
}

/// Two amounts are the same when they agree to the cent.
///
/// The statement matcher and the balance check both decide "same amount", and a
/// second copy of this number would let them drift apart silently.
const double kAmountEqualityTolerance = 0.005;
