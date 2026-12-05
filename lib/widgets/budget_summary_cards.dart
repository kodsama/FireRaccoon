import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/budget_summary.dart';
import '../utils/locale_formatting.dart';

/// Totals across every budget for the shared period, above the budget list.
class BudgetSummaryCards extends StatelessWidget {
  const BudgetSummaryCards({
    super.key,
    required this.summary,
    required this.periodLabel,
    required this.currencySymbol,
    required this.format,
  });

  final BudgetSummary summary;
  final String periodLabel;
  final String currencySymbol;
  final LocaleFormatting format;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final perDayLeft = summary.perDayLeft;

    final used = _UsedCard(
      label: l10n.budgetSummaryTitle(periodLabel),
      value: l10n.budgetSummaryUsed(
        format.formatMoney(summary.spent, currencySymbol),
        format.formatMoney(summary.limit, currencySymbol),
      ),
      spent: summary.spent,
      limit: summary.limit,
      elapsed: summary.elapsed,
    );
    if (perDayLeft == null) return used;

    final perDay = _PlainCard(
      label: l10n.budgetSummaryPerDay(
        format.formatMoney(perDayLeft, currencySymbol),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [used, const SizedBox(height: 16), perDay],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 2, child: used),
            const SizedBox(width: 16),
            Expanded(child: perDay),
          ],
        );
      },
    );
  }
}

class _UsedCard extends StatelessWidget {
  const _UsedCard({
    required this.label,
    required this.value,
    required this.spent,
    required this.limit,
    required this.elapsed,
  });

  final String label;
  final String value;
  final double spent;
  final double limit;

  /// Null while the period is not under way, which hides the pace tick.
  final double? elapsed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hero = colors.accent;
    final progress = limit > 0 ? (spent / limit).clamp(0.0, 1.0) : 0.0;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: hero.deep,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: hero.hi, fontSize: 13)),
          const SizedBox(height: 14),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFFFFFFFF),
              fontSize: 30,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.6,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 14),
          _ProgressBar(progress: progress, elapsed: elapsed, hero: hero),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({
    required this.progress,
    required this.elapsed,
    required this.hero,
  });

  final double progress;
  final double? elapsed;
  final AppAccent hero;

  @override
  Widget build(BuildContext context) {
    const trackHeight = 12.0;
    const tickHeight = 22.0;
    const tickWidth = 3.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return SizedBox(
          height: tickHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: (tickHeight - trackHeight) / 2,
                height: trackHeight,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0x29FFFFFF),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: progress,
                      heightFactor: 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: hero.hi,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (elapsed != null)
                Positioned(
                  key: const ValueKey('budget-pace-tick'),
                  left: (elapsed! * width - tickWidth / 2).clamp(
                    0.0,
                    width - tickWidth,
                  ),
                  top: 0,
                  width: tickWidth,
                  height: tickHeight,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFFFF),
                      borderRadius: BorderRadius.circular(2),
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

class _PlainCard extends StatelessWidget {
  const _PlainCard({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border, width: 1.5),
      ),
      child: Text(label, style: TextStyle(color: colors.text2, fontSize: 13)),
    );
  }
}
