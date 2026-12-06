import 'package:clock/clock.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../providers/data_providers.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/jar_projection.dart';
import '../utils/locale_formatting.dart';

/// Per-month need against actual saving for a jar with a target date, a status
/// chip, and the month the current pace reaches the goal.
///
/// Draws nothing for a full jar. Without a target date only the pace line shows.
class JarGoalPlanView extends ConsumerWidget {
  final PiggyBank piggyBank;
  final List<PiggyBankEvent>? events;
  final bool showPaceDate;

  /// Pass [events] when the caller already holds them; otherwise they load here.
  const JarGoalPlanView({
    super.key,
    required this.piggyBank,
    this.events,
    this.showPaceDate = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loaded =
        events ?? ref.watch(piggyBankEventsProvider(piggyBank.id)).value ?? [];
    final now = clock.now();
    final plan = jarGoalPlan(jar: piggyBank, events: loaded, now: now);
    if (plan.status == JarGoalStatus.full) return const SizedBox.shrink();

    final colors = context.colors;
    final l10n = context.l10n;
    final format = ref.watch(localeFormattingProvider);
    String money(double v) => format.formatMoney(v, piggyBank.currencySymbol);
    final style = TextStyle(color: colors.text2, fontSize: 14);
    final filled = jarProjection(
      jar: piggyBank,
      events: loaded,
      now: now,
    ).filledMonth;
    final needed = plan.neededMonthly;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (plan.status != JarGoalStatus.noDate) ...[
          _GoalChip(status: plan.status, colors: colors),
          const SizedBox(height: 8),
        ],
        if (needed != null)
          Text(
            l10n.jarNeededPerMonth(money(needed)),
            textAlign: TextAlign.center,
            style: style,
          ),
        if (plan.status != JarGoalStatus.noDate)
          Text(
            l10n.jarPutInPerMonth(money(plan.actualMonthly)),
            textAlign: TextAlign.center,
            style: style,
          ),
        if (showPaceDate)
          Text(
            filled == null
                ? l10n.jarNoPace
                : l10n.jarReachingAtPace(format.formatMonthYear(filled)),
            textAlign: TextAlign.center,
            style: style,
          ),
      ],
    );
  }
}

class _GoalChip extends StatelessWidget {
  final JarGoalStatus status;
  final AppColors colors;

  const _GoalChip({required this.status, required this.colors});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, bg, fg) = switch (status) {
      JarGoalStatus.ahead => (
        l10n.jarGoalAhead,
        colors.moneyInSoft,
        colors.moneyInText,
      ),
      JarGoalStatus.onTrack => (
        l10n.jarGoalOnTrack,
        colors.moneyKeptSoft,
        colors.moneyKeptText,
      ),
      JarGoalStatus.passed => (
        l10n.jarGoalPassed,
        colors.dangerSoft,
        colors.danger,
      ),
      _ => (l10n.jarGoalBehind, colors.warningSoft, colors.warning),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontWeight: FontWeight.w700),
      ),
    );
  }
}
