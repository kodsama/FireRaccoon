import '../models/budget.dart';
import '../models/piggy_bank.dart';
import '../models/transaction.dart';
import 'cash_forecast.dart';
import 'dashboard_stats.dart';
import 'date_range.dart';
import 'primary_rates.dart';
import 'transaction_completeness.dart';

/// A note the raccoon leaves on the dashboard. It carries the figures behind
/// it; the wording is chosen where it is shown, so these rules hold no text.
sealed class RaccoonNote {
  const RaccoonNote();
}

final class UncategorisedNote extends RaccoonNote {
  final int count;

  /// How many of [count] fall in the period on screen. Zero names no period.
  final int inPeriod;

  const UncategorisedNote(this.count, {this.inPeriod = 0});
}

final class JarNearTargetNote extends RaccoonNote {
  final PiggyBank jar;

  /// Whole percent of the target already saved, rounded down so a jar never
  /// reads as reached before it is.
  final int percent;

  const JarNearTargetNote(this.jar, this.percent);
}

final class BudgetAheadNote extends RaccoonNote {
  /// Spent beyond the share of the budgets the month has earned so far.
  final double pace;

  const BudgetAheadNote(this.pace);
}

/// An account the forecast takes below zero before money comes back in.
final class TopUpNote extends RaccoonNote {
  final TopUpNeed need;

  const TopUpNote(this.need);
}

/// A jar reaches its note once it has this share of its target saved.
const double kJarNoteThreshold = 0.8;

/// Notes that apply now, in the order the dashboard shows them: an account
/// about to run short first, soonest short first, since a missed payment costs
/// money; then a jar close to its target, budgets running ahead of the month,
/// and the transactions still to sort.
List<RaccoonNote> raccoonNotes({
  required int uncategorisedCount,
  required List<PiggyBank> piggyBanks,
  required BudgetHealth budgets,
  int uncategorisedInPeriod = 0,
  List<TopUpNeed> topUps = const [],
}) {
  return [
    for (final need in [
      ...topUps,
    ]..sort((a, b) => a.shortOn.compareTo(b.shortOn)))
      TopUpNote(need),
    ?_jarNearTarget(piggyBanks),
    if (budgets.aheadOfPace) BudgetAheadNote(budgets.pace),
    if (uncategorisedCount > 0)
      UncategorisedNote(uncategorisedCount, inPeriod: uncategorisedInPeriod),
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

/// What the dashboard asks the user to deal with: the transactions still
/// without a category, and the notes the raccoon leaves about the month.
class DashboardAttention {
  final List<Transaction> uncategorised;
  final List<RaccoonNote> notes;

  const DashboardAttention({required this.uncategorised, required this.notes});
}

/// How many of [uncategorised] fall in [period]. All time has no share to
/// name, so it counts none and the banner says no period.
int uncategorisedWithin(
  Iterable<Transaction> uncategorised,
  DateRangeBounds? period,
) {
  if (period == null || (period.start == null && period.end == null)) return 0;
  return uncategorised.where((t) => period.contains(t.date)).length;
}

/// Reads the dashboard's attention items from the same transactions, jars,
/// budgets and forecast it shows, so an MCP read and the screen cannot
/// disagree. Pass the whole ledger for the count the banner gives; [period]
/// only sets its share.
DashboardAttention dashboardAttention({
  required Iterable<Transaction> transactions,
  required List<PiggyBank> piggyBanks,
  required List<Budget> budgets,
  required DateTime reference,
  DateRangeBounds? period,
  List<TopUpNeed> topUps = const [],
  PrimaryRates? rates,
}) {
  final uncategorised = uncategorisedTransactions(transactions);
  return DashboardAttention(
    uncategorised: uncategorised,
    notes: raccoonNotes(
      uncategorisedCount: uncategorised.length,
      uncategorisedInPeriod: uncategorisedWithin(uncategorised, period),
      piggyBanks: piggyBanks,
      budgets: budgetHealth(budgets, reference: reference, rates: rates),
      topUps: topUps,
    ),
  );
}
