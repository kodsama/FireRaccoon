import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

extension BudgetPaceColors on AppColors {
  /// Bar fill: green while on pace, amber when spending runs ahead of the
  /// calendar, red once over. The status is also spelled out beside the bar.
  Color paceFill(BudgetPaceStatus status) => switch (status) {
    BudgetPaceStatus.onTrack => success,
    BudgetPaceStatus.ahead => warning,
    BudgetPaceStatus.over => danger,
  };

  /// Text shades of the same three, dark enough to read.
  Color paceText(BudgetPaceStatus status) => switch (status) {
    BudgetPaceStatus.onTrack => moneyKeptText,
    BudgetPaceStatus.ahead => moneyOutText,
    BudgetPaceStatus.over => danger,
  };
}

/// A budget's bar with a dark tick where today falls in the period, so being
/// ahead of or behind the calendar shows at a glance.
class BudgetPaceBar extends StatelessWidget {
  const BudgetPaceBar({
    super.key,
    required this.progress,
    required this.pace,
    required this.todayLabel,
  });

  final double progress;
  final BudgetPace pace;
  final String todayLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final elapsed = pace.elapsed;
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        return SizedBox(
          height: 16,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 4,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor: colors.track,
                    color: colors.paceFill(pace.status),
                  ),
                ),
              ),
              if (elapsed != null && elapsed > 0 && elapsed < 1)
                Positioned(
                  left: (w * elapsed - 1.5).clamp(0, w - 3),
                  top: 0,
                  child: Semantics(
                    label: todayLabel,
                    child: Container(
                      key: const ValueKey('budget-today-mark'),
                      width: 3,
                      height: 16,
                      decoration: BoxDecoration(
                        color: colors.text,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// One line on how the period is going: where spending lands at this rate,
/// or what is left to spend each day while it is too early to tell.
class BudgetPaceNote extends StatelessWidget {
  const BudgetPaceNote({
    super.key,
    required this.pace,
    required this.isOver,
    required this.remaining,
    required this.format,
  });

  final BudgetPace pace;
  final bool isOver;
  final double remaining;
  final String Function(double) format;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final projected = pace.projected;
    final String? text;
    if (isOver) {
      text = null;
    } else if (projected != null) {
      final landing = l10n.budgetLandsNear(format(projected));
      text = pace.status == BudgetPaceStatus.ahead
          ? '${l10n.budgetPaceAhead} · $landing'
          : landing;
    } else if (pace.daysLeft > 0 && remaining > 0) {
      text = l10n.budgetPerDayLeft(format(remaining / pace.daysLeft));
    } else {
      text = null;
    }
    if (text == null) return const SizedBox.shrink();
    final color = colors.paceText(pace.status);
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Icon(
          pace.status == BudgetPaceStatus.ahead
              ? LucideIcons.clock
              : LucideIcons.check,
          size: 14,
          color: color,
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontFamily: AppTypography.bodyFont,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
