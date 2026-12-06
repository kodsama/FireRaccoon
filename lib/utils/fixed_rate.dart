import 'package:fireraccoon_engine/fireraccoon_engine.dart';

/// How far ahead the "fixed rate ends" chip starts to show.
const int kFixedRateChipMonths = 6;

/// When a loan's fixed rate ends and the market rate assumed after it. Firefly
/// has no field for either, so the app keeps them per account on the device.
class FixedRateTerms {
  const FixedRateTerms({required this.endsOn, required this.assumedRate});

  final DateTime endsOn;

  /// Yearly percent, as typed.
  final double assumedRate;

  Map<String, dynamic> toJson() => {
    'endsOn': endsOn.toIso8601String(),
    'assumedRate': assumedRate,
  };

  static FixedRateTerms? tryParse(Object? json) {
    if (json is! Map) return null;
    final endsOn = DateTime.tryParse('${json['endsOn']}');
    final rate = json['assumedRate'];
    if (endsOn == null || rate is! num) return null;
    return FixedRateTerms(endsOn: endsOn, assumedRate: rate.toDouble());
  }
}

/// True once the day after the end date has come.
bool fixedRateEnded(DateTime now, DateTime endsOn) {
  final today = DateTime(now.year, now.month, now.day);
  return today.isAfter(DateTime(endsOn.year, endsOn.month, endsOn.day));
}

/// True from [kFixedRateChipMonths] months before the end date until the day
/// itself; once the rate has changed the chip has nothing left to warn about.
bool showFixedRateChip(DateTime now, DateTime endsOn) {
  final today = DateTime(now.year, now.month, now.day);
  final end = DateTime(endsOn.year, endsOn.month, endsOn.day);
  if (fixedRateEnded(now, endsOn)) return false;
  final windowStart = DateTime(
    end.year,
    end.month - kFixedRateChipMonths,
    end.day,
  );
  return !today.isBefore(windowStart);
}

/// Monthly payment on a loan today and at the assumed rate, both from the
/// same stand-in schedule the payoff planner uses.
class FixedRatePayments {
  const FixedRatePayments({required this.now, required this.after});

  final double now;
  final double after;

  double get change => after - now;
}

FixedRatePayments fixedRatePayments({
  required double owed,
  required double currentRate,
  required double assumedYearlyPercent,
}) => FixedRatePayments(
  now: baselinePayment(owed, currentRate),
  after: baselinePayment(owed, monthlyRate(assumedYearlyPercent, 'yearly')),
);
