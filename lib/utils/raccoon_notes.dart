import 'package:fireraccoon_engine/fireraccoon_engine.dart';

/// A note the raccoon leaves on the dashboard. It carries the figures behind
/// it; the wording is chosen where it is shown, so these rules hold no text.
sealed class RaccoonNote {
  const RaccoonNote();
}

final class UncategorisedNote extends RaccoonNote {
  final int count;

  const UncategorisedNote(this.count);
}

final class JarNearTargetNote extends RaccoonNote {
  final PiggyBank jar;

  /// Whole percent of the target already saved, rounded down so a jar never
  /// reads as reached before it is.
  final int percent;

  const JarNearTargetNote(this.jar, this.percent);
}

final class BudgetPaceNote extends RaccoonNote {
  /// Spent beyond the share of the budgets the month has earned so far.
  final double pace;

  const BudgetPaceNote(this.pace);
}

/// A jar reaches its note once it has this share of its target saved.
const double kJarNoteThreshold = 0.8;

/// Notes that apply now, in the order the dashboard shows them: a jar close to
/// its target first, then budgets running ahead of the month, then the
/// transactions still to sort.
List<RaccoonNote> raccoonNotes({
  required int uncategorisedCount,
  required List<PiggyBank> piggyBanks,
  required BudgetHealth budgets,
}) {
  return [
    ?_jarNearTarget(piggyBanks),
    if (budgets.aheadOfPace) BudgetPaceNote(budgets.pace),
    if (uncategorisedCount > 0) UncategorisedNote(uncategorisedCount),
  ];
}

/// The active jar closest to its target, once it is close enough and not yet
/// full. A full jar has nothing left to save, so it gets no note.
JarNearTargetNote? _jarNearTarget(List<PiggyBank> jars) {
  JarNearTargetNote? best;
  var bestRatio = 0.0;
  for (final jar in jars) {
    if (!jar.active || jar.targetAmount <= 0) continue;
    final ratio = jar.currentAmount / jar.targetAmount;
    if (ratio < kJarNoteThreshold || ratio >= 1) continue;
    if (best == null || ratio > bestRatio) {
      bestRatio = ratio;
      best = JarNearTargetNote(jar, (ratio * 100).floor());
    }
  }
  return best;
}
