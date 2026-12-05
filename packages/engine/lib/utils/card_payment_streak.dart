import 'dart:math' as math;

/// Owed at or below this counts as paid in full, so float dust does not break a streak.
const double _paidInFullTolerance = 0.005;

/// The payment day of each of the [months] months before [today]'s month, newest first.
///
/// [paymentDay] is the card's day of the month. Without one, the payment falls
/// on the last day of the month. A day past the end of a short month is pulled
/// back to that month's last day.
///
/// The current month is left out because its payment day may not have come yet.
List<DateTime> cardPaymentDaysBefore(
  DateTime today, {
  required int months,
  int? paymentDay,
}) => [
  for (var i = 1; i <= months; i++)
    _paymentDayIn(today.year, today.month - i, paymentDay),
];

DateTime _paymentDayIn(int year, int month, int? paymentDay) {
  final lastDay = DateTime(year, month + 1, 0).day;
  return DateTime(
    year,
    month,
    paymentDay == null ? lastDay : math.min(paymentDay, lastDay),
  );
}

/// Consecutive months, from the newest, in which the card was paid in full.
///
/// [owedNewestFirst] holds what was owed on each payment day, newest first.
/// A balance in credit owes nothing and counts as paid.
int paidInFullStreak(Iterable<double> owedNewestFirst) {
  var streak = 0;
  for (final owed in owedNewestFirst) {
    if (owed > _paidInFullTolerance) break;
    streak++;
  }
  return streak;
}
