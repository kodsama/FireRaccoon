import 'dashboard_period.dart';
import 'date_range.dart';
import 'pay_cycle.dart';

/// A whole calendar month, quarter or year.
enum CalendarUnit {
  month(1),
  quarter(3),
  year(12);

  const CalendarUnit(this.months);

  final int months;
}

/// The one period every date-dependent view shows.
///
/// A [PresetPeriod] keeps its meaning as the calendar moves on, so "this month"
/// is always the month being lived in. A [CustomPeriod] names fixed days and
/// stays put until someone picks another period.
sealed class PeriodSelection {
  const PeriodSelection();

  const factory PeriodSelection.preset(DashboardPeriod period) = PresetPeriod;

  /// Both days are inclusive. Times of day are ignored.
  factory PeriodSelection.custom({
    required DateTime from,
    required DateTime to,
  }) {
    final start = _dayOf(from);
    final end = _dayOf(to);
    if (end.isBefore(start)) {
      throw ArgumentError.value(to, 'to', 'is before from');
    }
    return CustomPeriod._(start, end);
  }

  /// The pay cycle running today, from one payday to the day before the next.
  /// It keeps following the calendar, like the current month does. [payday] is
  /// the day of the month, 1 to 31; see [payCycleStart] for how weekends and
  /// short months move it.
  factory PeriodSelection.payCycle(int payday) = PayCyclePeriod;

  /// Reads what [toStored] wrote. A custom range wins when both of its dates
  /// are usable, so a stale preset name cannot shadow it. Null when neither
  /// form is usable, which leaves the caller to choose its own default.
  ///
  /// A stored "last" preset from before the menu dropped them reads as the step
  /// back from its current period, so the arrows keep working from it.
  ///
  /// A pay cycle is stored as its own name or as its two days, and the payday
  /// setting is what turns those back into a cycle. [payday] is that setting.
  /// Days that are no longer a cycle of it, because the payday changed since,
  /// stay a plain range.
  static PeriodSelection? fromStored({
    String? preset,
    String? from,
    String? to,
    int? payday,
    DateTime? reference,
  }) {
    final start = _parseDay(from);
    final end = _parseDay(to);
    if (start != null && end != null && !end.isBefore(start)) {
      if (payday != null) {
        final cycle = payCycleContaining(start, payday);
        if (cycle.start == start && _previousDay(cycle.end) == end) {
          return PayCyclePeriod._earlier(payday, start, end);
        }
      }
      return PeriodSelection.custom(from: start, to: end);
    }
    if (preset == PayCyclePeriod.storedName && payday != null) {
      return PeriodSelection.payCycle(payday);
    }
    final period = DashboardPeriod.values.asNameMap()[preset];
    if (period == null) return null;
    final current = _currentOfLegacy(period);
    if (current == null) return PeriodSelection.preset(period);
    return PeriodSelection.preset(current).step(-1, reference: reference);
  }

  /// The current period a removed "last" preset was the step back from.
  /// Null for every other preset.
  static DashboardPeriod? _currentOfLegacy(DashboardPeriod period) =>
      switch (period) {
        DashboardPeriod.lastWeek => DashboardPeriod.thisWeek,
        DashboardPeriod.lastMonth => DashboardPeriod.thisMonth,
        DashboardPeriod.lastQuarter => DashboardPeriod.thisQuarter,
        DashboardPeriod.lastYear => DashboardPeriod.thisYear,
        _ => null,
      };

  /// The length the menu marks: the current week, month, quarter or year, or
  /// the multi-year span or all time. Null for a run of days that is no whole
  /// unit, such as a range picked by hand.
  DashboardPeriod? get length;

  /// All time has no neighbour, so it is the one period that cannot step.
  bool get canStep => switch (this) {
    PresetPeriod(:final period) => period != DashboardPeriod.all,
    CustomPeriod() || PayCyclePeriod() => true,
  };

  /// Inclusive start, exclusive end. Null bounds mean open-ended, which only
  /// all time is.
  DateRangeBounds range({DateTime? reference}) => switch (this) {
    PresetPeriod(:final period) => resolveDashboardDateRange(
      period: period,
      reference: reference,
    ),
    CustomPeriod(:final from, :final to) => DateRangeBounds(
      start: from,
      end: _nextDay(to),
    ),
    PayCyclePeriod() => _cycleWindow(this as PayCyclePeriod, reference),
  };

  /// The period of the same size just before this one, or null when there is
  /// none.
  DateRangeBounds? previous({DateTime? reference}) => switch (this) {
    PresetPeriod(:final period) => previousDashboardPeriodRange(
      period: period,
      reference: reference,
    ),
    CustomPeriod() => previousRangeForBounds(
      range(reference: reference),
      reference: reference,
    ),
    PayCyclePeriod() => () {
      final cycle = this as PayCyclePeriod;
      final before = payCycleContaining(
        _previousDay(_cycleWindow(cycle, reference).start!),
        cycle.payday,
      );
      return DateRangeBounds(start: before.start, end: before.end);
    }(),
  };

  /// Moves [delta] periods of this size, back when negative and forward when
  /// positive. A step that lands on the current week, month, quarter or year
  /// returns that preset, so stepping forward from October lands on this month
  /// again and the choice keeps following the calendar. Earlier periods stay
  /// custom: one step back from this month is October, not "last month".
  PeriodSelection step(int delta, {DateTime? reference}) {
    final now = reference ?? DateTime.now();
    var current = this;
    for (var i = 0; i < delta.abs(); i++) {
      final next = current._neighbour(delta.isNegative ? -1 : 1, now);
      if (next == null) return current;
      current = next;
    }
    return current;
  }

  /// What preferences hold for this selection: a preset name, or both days as
  /// yyyy-MM-dd. The fields that do not apply are null.
  ({String? preset, String? from, String? to}) toStored() => switch (this) {
    PresetPeriod(:final period) => (preset: period.name, from: null, to: null),
    CustomPeriod(:final from, :final to) => (
      preset: null,
      from: _isoDay(from),
      to: _isoDay(to),
    ),
    PayCyclePeriod(:final from, :final to) =>
      from == null || to == null
          ? (preset: PayCyclePeriod.storedName, from: null, to: null)
          : (preset: null, from: _isoDay(from), to: _isoDay(to)),
  };

  PeriodSelection? _neighbour(int direction, DateTime now) {
    if (this case final PayCyclePeriod cycle) {
      final window = _cycleWindow(cycle, now);
      final next = payCycleContaining(
        direction < 0 ? _previousDay(window.start!) : window.end!,
        cycle.payday,
      );
      return _resolveCycle(cycle.payday, next, now);
    }
    final size = _stepSize();
    final window = _windowAt(now);
    if (size == null || window == null) return null;

    final DateTime start;
    final DateTime end;
    if (direction < 0) {
      start = _shift(window.start, -size.months, -size.days);
      end = window.start;
    } else {
      start = window.end;
      end = _shift(window.end, size.months, size.days);
    }
    return _resolve(start, end, now);
  }

  /// Whole calendar months for month, quarter and year periods, whole days for
  /// weeks and other custom runs, and years for the rolling spans. Null for all
  /// time.
  ({int months, int days})? _stepSize() => switch (this) {
    PresetPeriod(:final period) => switch (period) {
      DashboardPeriod.all => null,
      DashboardPeriod.thisWeek ||
      DashboardPeriod.lastWeek => (months: 0, days: 7),
      DashboardPeriod.thisMonth ||
      DashboardPeriod.lastMonth => (months: 1, days: 0),
      DashboardPeriod.thisQuarter ||
      DashboardPeriod.lastQuarter => (months: 3, days: 0),
      DashboardPeriod.thisYear ||
      DashboardPeriod.lastYear => (months: 12, days: 0),
      DashboardPeriod.last2Years => (months: 24, days: 0),
      DashboardPeriod.last5Years => (months: 60, days: 0),
      DashboardPeriod.last10Years => (months: 120, days: 0),
    },
    PayCyclePeriod() => null,
    CustomPeriod(:final from, :final to, :final wholeUnit) =>
      wholeUnit != null
          ? (months: wholeUnit.months, days: 0)
          : (months: 0, days: _daysBetween(from, _nextDay(to))),
  };

  /// The span this period occupies as a step sees it: inclusive start,
  /// exclusive end. Null for all time.
  ({DateTime start, DateTime end})? _windowAt(DateTime now) => switch (this) {
    PresetPeriod(:final period) => _presetWindow(period, now),
    CustomPeriod(:final from, :final to) => (start: from, end: _nextDay(to)),
    PayCyclePeriod() => null,
  };
}

/// One of the [DashboardPeriod] presets. It is read against the calendar each
/// time it is needed.
final class PresetPeriod extends PeriodSelection {
  const PresetPeriod(this.period);

  final DashboardPeriod period;

  @override
  DashboardPeriod get length => period;

  @override
  bool operator ==(Object other) =>
      other is PresetPeriod && other.period == period;

  @override
  int get hashCode => period.hashCode;

  @override
  String toString() => 'PeriodSelection.preset(${period.name})';
}

/// A run of whole days that does not move with the calendar.
final class CustomPeriod extends PeriodSelection {
  const CustomPeriod._(this.from, this.to);

  /// First day, inclusive.
  final DateTime from;

  /// Last day, inclusive.
  final DateTime to;

  /// The whole calendar month, quarter or year this range covers exactly, or
  /// null for any other run of days. A whole month steps by a month: stepping
  /// back from February lands on January, not on the 28 days before February.
  CalendarUnit? get wholeUnit {
    final end = _nextDay(to);
    if (from.day != 1) return null;
    if (from.month == 1 && end == DateTime(from.year + 1)) {
      return CalendarUnit.year;
    }
    if ((from.month - 1) % 3 == 0 &&
        end == DateTime(from.year, from.month + 3)) {
      return CalendarUnit.quarter;
    }
    if (end == DateTime(from.year, from.month + 1)) {
      return CalendarUnit.month;
    }
    return null;
  }

  /// Seven days from a Monday: the week the arrows step by.
  bool get isWholeWeek =>
      from.weekday == DateTime.monday && _daysBetween(from, _nextDay(to)) == 7;

  @override
  DashboardPeriod? get length {
    if (isWholeWeek) return DashboardPeriod.thisWeek;
    return switch (wholeUnit) {
      CalendarUnit.month => DashboardPeriod.thisMonth,
      CalendarUnit.quarter => DashboardPeriod.thisQuarter,
      CalendarUnit.year => DashboardPeriod.thisYear,
      null => null,
    };
  }

  @override
  bool operator ==(Object other) =>
      other is CustomPeriod && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(from, to);

  @override
  String toString() =>
      'PeriodSelection.custom(${_isoDay(from)}..${_isoDay(to)})';
}

/// A pay cycle between two paydays. Today's cycle follows the calendar, like
/// the current month; one a step has moved away to is fixed to its days.
final class PayCyclePeriod extends PeriodSelection {
  /// Today's cycle for [payday], a day of the month from 1 to 31.
  PayCyclePeriod(this.payday) : from = null, to = null {
    if (payday < 1 || payday > 31) {
      throw ArgumentError.value(payday, 'payday', 'is not a day of the month');
    }
  }

  const PayCyclePeriod._earlier(this.payday, DateTime this.from, this.to);

  /// What preferences hold for the cycle that follows the calendar.
  static const storedName = 'payCycle';

  final int payday;

  /// First and last day, inclusive. Both null for today's cycle.
  final DateTime? from;
  final DateTime? to;

  /// The menu marks the pay cycle by type: it is no [DashboardPeriod].
  @override
  DashboardPeriod? get length => null;

  @override
  bool operator ==(Object other) =>
      other is PayCyclePeriod &&
      other.payday == payday &&
      other.from == from &&
      other.to == to;

  @override
  int get hashCode => Object.hash(payday, from, to);

  @override
  String toString() => from == null
      ? 'PeriodSelection.payCycle($payday)'
      : 'PeriodSelection.payCycle($payday, ${_isoDay(from!)}..${_isoDay(to!)})';
}

DateRangeBounds _cycleWindow(PayCyclePeriod cycle, DateTime? reference) {
  final from = cycle.from;
  final to = cycle.to;
  if (from != null && to != null) {
    return DateRangeBounds(start: from, end: _nextDay(to));
  }
  final current = payCycleContaining(reference ?? DateTime.now(), cycle.payday);
  return DateRangeBounds(start: current.start, end: current.end);
}

/// A step that lands on today's cycle goes back to following the calendar.
PeriodSelection _resolveCycle(int payday, PayCycleRange next, DateTime now) {
  final today = payCycleContaining(now, payday);
  if (today == next) return PayCyclePeriod(payday);
  return PayCyclePeriod._earlier(payday, next.start, _previousDay(next.end));
}

/// The presets a step can land on. Only the current period is kept relative:
/// a step back shows the earlier month, quarter or year by its name, which is
/// what the period label reads.
const _currentPresets = [
  DashboardPeriod.thisWeek,
  DashboardPeriod.thisMonth,
  DashboardPeriod.thisQuarter,
  DashboardPeriod.thisYear,
];

/// A week still running is stepped as the whole week, so stepping reads the
/// week and not just the days so far.
({DateTime start, DateTime end})? _presetWindow(
  DashboardPeriod period,
  DateTime now,
) {
  final bounds = resolveDashboardDateRange(period: period, reference: now);
  final start = bounds.start;
  final end = bounds.end;
  if (start == null || end == null) return null;
  final isWeek =
      period == DashboardPeriod.thisWeek || period == DashboardPeriod.lastWeek;
  return (start: start, end: isWeek ? _shift(start, 0, 7) : end);
}

PeriodSelection _resolve(DateTime start, DateTime end, DateTime now) {
  for (final period in _currentPresets) {
    final window = _presetWindow(period, now);
    if (window != null && window.start == start && window.end == end) {
      return PeriodSelection.preset(period);
    }
  }
  return PeriodSelection.custom(from: start, to: _previousDay(end));
}

DateTime _dayOf(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime _nextDay(DateTime day) => DateTime(day.year, day.month, day.day + 1);

DateTime _previousDay(DateTime day) =>
    DateTime(day.year, day.month, day.day - 1);

/// Calendar arithmetic. Adding a Duration would drift by an hour across a
/// daylight saving change, so the fields are moved instead.
DateTime _shift(DateTime day, int months, int days) =>
    DateTime(day.year, day.month + months, day.day + days);

int _daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

final _isoDayPattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

DateTime? _parseDay(String? text) {
  if (text == null) return null;
  final match = _isoDayPattern.firstMatch(text);
  if (match == null) return null;
  final year = int.parse(match[1]!);
  final month = int.parse(match[2]!);
  final day = int.parse(match[3]!);
  final parsed = DateTime(year, month, day);
  return parsed.month == month && parsed.day == day ? parsed : null;
}

String _isoDay(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';
