import 'dart:math' as math;

import 'package:fireraccoon_engine/fireraccoon_engine.dart';

/// Months of money moves that set a jar's saving pace.
const jarPaceWindowMonths = 3;

const _daysPerMonth = 30.4375;

typedef JarProjection = ({DateTime? filledMonth, double? monthlyPace});

/// The month a jar fills at its recent pace, and that pace per month.
///
/// Pace is the net money moved in over the last [jarPaceWindowMonths] months.
/// With no recent moves it is the average since the jar opened. With neither,
/// the jar falls back to its target date. [filledMonth] is null when the jar is
/// already full or nothing gives an answer.
JarProjection jarProjection({
  required PiggyBank jar,
  required List<PiggyBankEvent> events,
  required DateTime now,
}) {
  final pace = _monthlyPace(jar, events, now);
  final remaining = jar.targetAmount - jar.currentAmount;
  if (remaining <= 0) return (filledMonth: null, monthlyPace: pace);

  if (pace != null) {
    final months = (remaining / pace).ceil();
    return (
      filledMonth: DateTime(now.year, now.month + months),
      monthlyPace: pace,
    );
  }
  final target = jar.targetDate;
  return (
    filledMonth: target == null ? null : DateTime(target.year, target.month),
    monthlyPace: null,
  );
}

double? _monthlyPace(PiggyBank jar, List<PiggyBankEvent> events, DateTime now) {
  final since = DateTime(now.year, now.month - jarPaceWindowMonths, now.day);
  var recent = 0.0;
  for (final event in events) {
    if (event.createdAt.isBefore(since) || event.createdAt.isAfter(now)) {
      continue;
    }
    recent += event.amount;
  }
  if (recent > 0) return recent / jarPaceWindowMonths;

  final days = now.difference(jar.startDate).inDays;
  if (days <= 0 || jar.currentAmount <= 0) return null;
  return jar.currentAmount / (days / _daysPerMonth);
}

/// The open jar nearest to full, with the months its average pace needs to
/// finish it. Null when no open jar has a pace.
({PiggyBank jar, int percent, int months, double monthlyPace})? jarNearestFull(
  List<PiggyBank> jars,
  DateTime now,
) {
  ({PiggyBank jar, int percent, int months, double monthlyPace})? best;
  for (final jar in jars) {
    if (jar.targetAmount <= 0 || jar.currentAmount >= jar.targetAmount) {
      continue;
    }
    final pace = jarProjection(
      jar: jar,
      events: const [],
      now: now,
    ).monthlyPace;
    if (pace == null) continue;
    final ratio = jar.currentAmount / jar.targetAmount;
    if (best != null &&
        ratio <= best.jar.currentAmount / best.jar.targetAmount) {
      continue;
    }
    best = (
      jar: jar,
      percent: (ratio * 100).round(),
      months: ((jar.targetAmount - jar.currentAmount) / pace).ceil(),
      monthlyPace: pace,
    );
  }
  return best;
}

enum JarGoalStatus { noDate, full, passed, behind, onTrack, ahead }

typedef JarGoalPlan = ({
  JarGoalStatus status,
  double? neededMonthly,
  double actualMonthly,
});

// Within 5% of the need still counts as on track, so a rounding gap does not
// flip a jar to Behind; 25% over is clear enough to call Ahead.
const _onTrackShare = 0.95;
const _aheadShare = 1.25;

/// What a jar needs per month to hit its target date against what the last
/// [jarPaceWindowMonths] months of moves actually put in.
///
/// [neededMonthly] is set only for a dated, open jar whose date is still ahead.
/// Taking money out counts against the pace, which never drops below zero.
JarGoalPlan jarGoalPlan({
  required PiggyBank jar,
  required List<PiggyBankEvent> events,
  required DateTime now,
}) {
  final since = DateTime(now.year, now.month - jarPaceWindowMonths, now.day);
  var recent = 0.0;
  for (final event in events) {
    if (event.createdAt.isBefore(since) || event.createdAt.isAfter(now)) {
      continue;
    }
    recent += event.amount;
  }
  final actual = recent > 0 ? recent / jarPaceWindowMonths : 0.0;

  JarGoalPlan plan(JarGoalStatus status, [double? needed]) =>
      (status: status, neededMonthly: needed, actualMonthly: actual);

  final remaining = jar.targetAmount - jar.currentAmount;
  if (jar.targetAmount > 0 && remaining <= 0) return plan(JarGoalStatus.full);
  final target = jar.targetDate;
  if (target == null) return plan(JarGoalStatus.noDate);
  final today = DateTime(now.year, now.month, now.day);
  final targetDay = DateTime(target.year, target.month, target.day);
  if (targetDay.isBefore(today)) return plan(JarGoalStatus.passed);

  final months = math.max(
    1.0,
    targetDay.difference(today).inDays / _daysPerMonth,
  );
  final needed = remaining / months;
  final status = actual >= needed * _aheadShare
      ? JarGoalStatus.ahead
      : actual >= needed * _onTrackShare
      ? JarGoalStatus.onTrack
      : JarGoalStatus.behind;
  return plan(status, needed);
}
