import 'dart:math' as math;

import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../l10n/l10n_extensions.dart';
import '../providers/budget_year_providers.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/locale_formatting.dart';

const double _barAreaHeight = 120;

/// One column per month of this year: spent as a bar, the month's share of the
/// limit as a tick across it, and the average of the finished months as a
/// dashed line. The running month is outlined, not coloured, since it has not
/// finished.
class BudgetMonthBars extends ConsumerWidget {
  const BudgetMonthBars({
    super.key,
    required this.budgetId,
    required this.currencySymbol,
    this.selectedMonth,
    this.onSelectMonth,
  });

  final String budgetId;
  final String currencySymbol;

  /// First day of the month picked, marked on its bar.
  final DateTime? selectedMonth;

  /// Picks a month that has figures, so its rows can be listed.
  final ValueChanged<DateTime>? onSelectMonth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final year = ref.watch(budgetYearProvider).value;
    if (year == null) return const SizedBox.shrink();
    final colors = context.colors;
    final l10n = context.l10n;
    final format = ref.watch(localeFormattingProvider);
    final months = year.monthsOf(budgetId);
    final average = year.averageFor(budgetId);

    var top = 0.0;
    for (final figures in months) {
      if (figures == null) continue;
      top = math.max(top, math.max(figures.spent, figures.limit));
    }
    if (average != null) top = math.max(top, average.spent);
    // Headroom above the tallest figure, so it does not touch the top edge.
    top = top > 0 ? top * 1.05 : 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.budgetMonthBarsTitle,
          style: TextStyle(
            color: colors.text2,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: _barAreaHeight,
          child: Stack(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var index = 0; index < 12; index++)
                    Expanded(
                      child: _MonthColumn(
                        figures: months.length > index ? months[index] : null,
                        isCurrent: index == year.currentMonth - 1,
                        isFuture: index >= year.currentMonth,
                        isSelected:
                            selectedMonth == DateTime(year.year, index + 1),
                        onTap: onSelectMonth == null
                            ? null
                            : () => onSelectMonth!(
                                DateTime(year.year, index + 1),
                              ),
                        top: top,
                        tooltip: _tooltip(
                          l10n: l10n,
                          format: format,
                          monthName: format.formatShortMonth(
                            DateTime(year.year, index + 1),
                          ),
                          figures: months.length > index ? months[index] : null,
                        ),
                      ),
                    ),
                ],
              ),
              if (average != null)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: math.min(
                    math.max(average.spent / top * _barAreaHeight - 0.75, 0),
                    _barAreaHeight - 1.5,
                  ),
                  height: 1.5,
                  child: CustomPaint(
                    painter: _DashedLinePainter(color: colors.text),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            for (var index = 0; index < 12; index++)
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    format.formatShortMonth(DateTime(year.year, index + 1)),
                    style: TextStyle(color: colors.text3, fontSize: 11),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (average != null) ...[
          Text(
            l10n.budgetMonthAverage(
              format.formatMoney(average.spent, currencySymbol),
            ),
            style: TextStyle(
              color: colors.text,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
        ],
        Text(
          l10n.budgetMonthBarsLimitNote,
          style: TextStyle(color: colors.text3, fontSize: 12),
        ),
      ],
    );
  }

  String? _tooltip({
    required AppLocalizations l10n,
    required LocaleFormatting format,
    required String monthName,
    required BudgetMonthFigures? figures,
  }) {
    if (figures == null) return null;
    return l10n.budgetMonthBarTooltip(
      monthName,
      format.formatMoney(figures.spent, currencySymbol),
      format.formatMoney(figures.limit, currencySymbol),
    );
  }
}

class _MonthColumn extends StatelessWidget {
  const _MonthColumn({
    required this.figures,
    required this.isCurrent,
    required this.isFuture,
    required this.isSelected,
    required this.onTap,
    required this.top,
    required this.tooltip,
  });

  final BudgetMonthFigures? figures;
  final bool isCurrent;
  final bool isFuture;
  final bool isSelected;
  final VoidCallback? onTap;
  final double top;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final figures = this.figures;
    if (figures == null || isFuture) {
      return const SizedBox(height: _barAreaHeight);
    }

    final barHeight = (figures.spent / top * _barAreaHeight).clamp(
      figures.spent > 0 ? 3.0 : 0.0,
      _barAreaHeight,
    );
    final limitBottom = (figures.limit / top * _barAreaHeight).clamp(
      0.0,
      _barAreaHeight,
    );
    final decoration = isCurrent
        ? BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: colors.text2, width: 1.5),
          )
        : BoxDecoration(
            color: _fillFor(colors, figures),
            borderRadius: BorderRadius.circular(5),
          );

    final column = SizedBox(
      height: _barAreaHeight,
      child: Stack(
        children: [
          if (isSelected)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.accent.acc.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: colors.accent.acc, width: 1.5),
                ),
              ),
            ),
          Positioned(
            left: 2,
            right: 2,
            bottom: 0,
            height: barHeight,
            child: DecoratedBox(decoration: decoration),
          ),
          if (figures.limit > 0)
            Positioned(
              left: 0,
              right: 0,
              bottom: limitBottom - 1,
              height: 2,
              child: ColoredBox(color: colors.text),
            ),
        ],
      ),
    );
    final message = tooltip;
    final tappable = onTap == null
        ? column
        : Semantics(
            button: true,
            selected: isSelected,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTap,
                child: column,
              ),
            ),
          );
    return message == null
        ? tappable
        : Tooltip(message: message, child: tappable);
  }

  Color _fillFor(AppColors colors, BudgetMonthFigures figures) {
    return switch (classifyBudgetMonth(
      spent: figures.spent,
      limit: figures.limit,
    )) {
      BudgetMonthBand.under => colors.success,
      BudgetMonthBand.near => colors.warning,
      BudgetMonthBand.over => colors.danger,
      null => colors.trackStrong,
    };
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.height;
    final y = size.height / 2;
    for (var x = 0.0; x < size.width; x += 7) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + 4, size.width), y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}
