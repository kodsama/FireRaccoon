import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

void main() {
  group('cardPaymentDaysBefore', () {
    test('lists the payment day of each past month, newest first', () {
      final days = cardPaymentDaysBefore(
        DateTime(2026, 12, 5),
        months: 3,
        paymentDay: 28,
      );
      expect(days, [
        DateTime(2026, 11, 28),
        DateTime(2026, 10, 28),
        DateTime(2026, 9, 28),
      ]);
    });

    test('leaves the current month out even after its payment day', () {
      final days = cardPaymentDaysBefore(
        DateTime(2026, 12, 30),
        months: 1,
        paymentDay: 28,
      );
      expect(days, [DateTime(2026, 11, 28)]);
    });

    test('wraps back across the year boundary', () {
      final days = cardPaymentDaysBefore(
        DateTime(2026, 2, 10),
        months: 3,
        paymentDay: 28,
      );
      expect(days, [
        DateTime(2026, 1, 28),
        DateTime(2025, 12, 28),
        DateTime(2025, 11, 28),
      ]);
    });

    test('uses the given payment day', () {
      final days = cardPaymentDaysBefore(
        DateTime(2026, 12, 5),
        months: 1,
        paymentDay: 5,
      );
      expect(days, [DateTime(2026, 11, 5)]);
    });

    test('falls back to the last day of each month without a payment day', () {
      final days = cardPaymentDaysBefore(DateTime(2026, 3, 10), months: 2);
      expect(days, [DateTime(2026, 2, 28), DateTime(2026, 1, 31)]);
    });

    test('pulls a payment day past a short month back to its last day', () {
      final days = cardPaymentDaysBefore(
        DateTime(2026, 3, 10),
        months: 1,
        paymentDay: 31,
      );
      expect(days, [DateTime(2026, 2, 28)]);
    });
  });

  group('paidInFullStreak', () {
    test('counts paid months from the newest until the first unpaid one', () {
      expect(paidInFullStreak([0, 0, 0, 120, 0]), 3);
    });

    test('is zero when the newest month was not paid in full', () {
      expect(paidInFullStreak([3120, 0, 0]), 0);
    });

    test('is zero for no history', () {
      expect(paidInFullStreak(const []), 0);
    });

    test('counts a balance in credit as paid', () {
      expect(paidInFullStreak([-0.001, -50, 10]), 2);
    });

    test('does not count an owed amount above the rounding tolerance', () {
      expect(paidInFullStreak([0.004, 0.01]), 1);
    });
  });
}
