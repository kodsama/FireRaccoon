import 'dashboard_stats.dart';

/// What can go on day-to-day spending each day until money next comes in,
/// once the bills already dated before then are set aside.
class SafeToSpend {
  final double perDay;

  /// Whole days from today up to, not including, [until].
  final int days;

  /// When money next comes in; null when nothing is dated inside the horizon.
  final DateTime? until;

  /// The dated money leaving before [until], as a positive amount.
  final double committed;

  const SafeToSpend({
    required this.perDay,
    required this.days,
    required this.until,
    required this.committed,
  });
}

SafeToSpend computeSafeToSpend({
  required double balance,
  required List<UpcomingMovement> movements,
  required DateTime reference,
  int horizonDays = 31,
}) {
  final today = DateTime(reference.year, reference.month, reference.day);
  // A move between two of the user's own accounts is dated twice, once out
  // and once in, under the same description. Netting by day and description
  // keeps it from passing for income or for a bill.
  final net = <(DateTime, String), double>{};
  for (final m in movements) {
    final day = DateTime(m.date.year, m.date.month, m.date.day);
    if (day.isBefore(today) || !m.counted) continue;
    final key = (day, m.description);
    net[key] = (net[key] ?? 0) + m.amount;
  }
  final dated = net.entries.where((e) => e.value.abs() > 0.005).toList()
    ..sort((a, b) => a.key.$1.compareTo(b.key.$1));

  DateTime? until;
  for (final e in dated) {
    if (e.value > 0 && e.key.$1.isAfter(today)) {
      until = e.key.$1;
      break;
    }
  }
  final end = until ?? today.add(Duration(days: horizonDays));
  final committed = -dated
      .where((e) => e.value < 0 && e.key.$1.isBefore(end))
      .fold(0.0, (sum, e) => sum + e.value);
  final days = end.difference(today).inDays;
  final free = balance - committed;
  return SafeToSpend(
    perDay: days > 0 && free > 0 ? free / days : 0,
    days: days,
    until: until,
    committed: committed,
  );
}
