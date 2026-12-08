import '../models/transaction.dart';

/// The parts net worth is split into. Debts hold liabilities and overdrawn
/// credit cards, and are negative.
enum WealthBucket { cash, investments, home, pension, debts }

DateTime monthOf(DateTime date) => DateTime(date.year, date.month);

/// One account's balance at the start of each month it has a point for.
class WealthSeries {
  final WealthBucket bucket;
  final Map<DateTime, double> balances;

  WealthSeries({required this.bucket, required Map<DateTime, double> balances})
    : balances = {
        for (final entry in balances.entries) monthOf(entry.key): entry.value,
      };

  /// Firefly labels each bucket by its date in the server's zone, as in
  /// 2026-11-01T00:00:00+01:00. Only the calendar date is read: converting the
  /// stamp would move the first of a month east of UTC into the month before.
  /// A key that does not parse as a date is dropped rather than guessed at.
  factory WealthSeries.fromChartKeys({
    required WealthBucket bucket,
    required Map<String, double> byKey,
  }) {
    final parsed = <DateTime, double>{};
    for (final entry in byKey.entries) {
      final key = entry.key;
      final date = DateTime.tryParse(
        key.length > 10 ? key.substring(0, 10) : key,
      );
      if (date == null) continue;
      parsed[monthOf(date)] = entry.value;
    }
    return WealthSeries(bucket: bucket, balances: parsed);
  }
}

class WealthMonth {
  final DateTime month;
  final Map<WealthBucket, double> totals;

  const WealthMonth({required this.month, required this.totals});

  double get netWorth => totals.values.fold(0.0, (sum, value) => sum + value);

  double of(WealthBucket bucket) => totals[bucket] ?? 0;
}

/// Net worth on each of [months], one bucket at a time.
///
/// Firefly skips a bucket when nothing moved in it, so a missing month carries
/// the last balance forward. Before an account's first point it counts as
/// zero: the chart has no earlier balance to show.
List<WealthMonth> buildWealthHistory({
  required List<WealthSeries> series,
  required List<DateTime> months,
}) {
  final lastKnown = List<double?>.filled(series.length, null);
  final history = <WealthMonth>[];

  for (final month in months) {
    final key = monthOf(month);
    final totals = {for (final bucket in WealthBucket.values) bucket: 0.0};
    for (var i = 0; i < series.length; i++) {
      final point = series[i].balances[key];
      if (point != null) lastKnown[i] = point;
      final bucket = series[i].bucket;
      totals[bucket] = totals[bucket]! + (lastKnown[i] ?? 0);
    }
    history.add(WealthMonth(month: key, totals: totals));
  }

  return history;
}

/// Income less spending dated in each month. Transfers between own accounts
/// are left out: they move money without changing what is kept.
Map<DateTime, double> keptByMonth(List<Transaction> transactions) {
  final kept = <DateTime, double>{};
  for (final transaction in transactions) {
    final sign = switch (transaction.type) {
      'deposit' => 1.0,
      'withdrawal' => -1.0,
      _ => 0.0,
    };
    if (sign == 0) continue;
    final month = monthOf(transaction.date);
    kept[month] = (kept[month] ?? 0) + sign * transaction.totalAmount;
  }
  return kept;
}

/// How one month's net worth change splits. [market] is the residual, so it
/// also takes in revaluations, not only price moves.
class MonthMove {
  final double start;
  final double saved;
  final double market;
  final double end;

  const MonthMove({
    required this.start,
    required this.saved,
    required this.market,
    required this.end,
  });

  double get change => end - start;
}

MonthMove monthMove({
  required double start,
  required double end,
  required double saved,
}) {
  return MonthMove(
    start: start,
    saved: saved,
    market: end - start - saved,
    end: end,
  );
}

/// Change in net worth from the first month of [history] to the last. Zero
/// when there is no history to compare.
double netWorthChange(List<WealthMonth> history) {
  if (history.length < 2) return 0;
  return history.last.netWorth - history.first.netWorth;
}
