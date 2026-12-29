import 'dart:math' as math;

import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../l10n/l10n_extensions.dart';
import '../providers/budget_year_providers.dart';
import '../providers/data_providers.dart';
import '../router/budgets_route.dart';
import '../router/route_navigation.dart';
import '../theme/app_theme.dart';
import '../utils/budget_year.dart';
import '../utils/locale_formatting.dart';
import 'budget_over_line.dart';

const double _nameWidth = 150;
const double _yearWidth = 170;
const double _minTableWidth = 880;
const double _phoneBreakpoint = 600;

/// Every budget against every month of this year, each cell shaded by how the
/// month landed against its limit. Phones get one stacked row per budget.
class BudgetYearGrid extends ConsumerWidget {
  const BudgetYearGrid({super.key, required this.budgets});

  final List<Budget> budgets;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final year = ref.watch(budgetYearProvider).value;
    if (year == null || budgets.isEmpty) return const SizedBox.shrink();

    final colors = context.colors;
    final l10n = context.l10n;
    final format = ref.watch(localeFormattingProvider);
    final currencySymbol =
        ref.watch(primaryCurrencyProvider).asData?.value.symbol ?? '';

    var within = 0;
    var total = 0;
    for (final budget in budgets) {
      final tally = year.tallyFor(budget.id);
      within += tally.within;
      total += tally.total;
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 16,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.budgetYearTitle,
                    style: TextStyle(
                      fontFamily: AppTypography.headingFont,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (total > 0) ...[
                    const SizedBox(height: 2),
                    Text(
                      l10n.budgetYearSummary(within, total),
                      style: TextStyle(color: colors.text2, fontSize: 14),
                    ),
                  ],
                ],
              ),
              _Legend(l10n: l10n),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < _phoneBreakpoint) {
                return _StackedYear(
                  budgets: budgets,
                  year: year,
                  currencySymbol: currencySymbol,
                  format: format,
                );
              }
              return _WideYear(
                budgets: budgets,
                year: year,
                currencySymbol: currencySymbol,
                format: format,
                maxWidth: constraints.maxWidth,
              );
            },
          ),
          const SizedBox(height: 12),
          Text(
            l10n.budgetYearCurrentMonthNote,
            style: TextStyle(color: colors.text3, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget item(Color fill, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(color: colors.text2, fontSize: 13)),
      ],
    );
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: [
        item(colors.successSoft, l10n.budgetYearLegendUnder),
        item(colors.warningSoft, l10n.budgetYearLegendNear),
        item(colors.dangerSoft, l10n.budgetYearLegendOver),
      ],
    );
  }
}

class _WideYear extends StatelessWidget {
  const _WideYear({
    required this.budgets,
    required this.year,
    required this.currencySymbol,
    required this.format,
    required this.maxWidth,
  });

  final List<Budget> budgets;
  final BudgetYear year;
  final String currencySymbol;
  final LocaleFormatting format;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final monthNames = [
      for (var index = 0; index < 12; index++)
        format.formatShortMonth(DateTime(year.year, index + 1)),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: math.max(_minTableWidth, maxWidth),
        child: Column(
          children: [
            Row(
              children: [
                SizedBox(
                  width: _nameWidth,
                  child: Text(
                    l10n.budgetYearBudgetColumn,
                    style: TextStyle(color: colors.text2, fontSize: 12),
                  ),
                ),
                for (final name in monthNames)
                  Expanded(
                    child: Text(
                      name,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colors.text2, fontSize: 12),
                    ),
                  ),
                SizedBox(
                  width: _yearWidth,
                  child: Text(
                    l10n.budgetYearTotalColumn,
                    textAlign: TextAlign.end,
                    style: TextStyle(color: colors.text2, fontSize: 12),
                  ),
                ),
              ],
            ),
            for (final budget in budgets)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    SizedBox(
                      width: _nameWidth,
                      child: _BudgetNameButton(budget: budget),
                    ),
                    for (var index = 0; index < 12; index++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: _YearCell(
                            budgetName: budget.name,
                            monthName: monthNames[index],
                            figures: _figuresAt(year, budget.id, index),
                            isCurrent: index == year.currentMonth - 1,
                            isFuture: index >= year.currentMonth,
                            height: 36,
                            showPercent: true,
                          ),
                        ),
                      ),
                    SizedBox(
                      width: _yearWidth,
                      child: _YearTotal(
                        budgetId: budget.id,
                        year: year,
                        currencySymbol: currencySymbol,
                        format: format,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StackedYear extends StatelessWidget {
  const _StackedYear({
    required this.budgets,
    required this.year,
    required this.currencySymbol,
    required this.format,
  });

  final List<Budget> budgets;
  final BudgetYear year;
  final String currencySymbol;
  final LocaleFormatting format;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final monthNames = [
      for (var index = 0; index < 12; index++)
        format.formatShortMonth(DateTime(year.year, index + 1)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (final name in monthNames)
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    name,
                    style: TextStyle(color: colors.text3, fontSize: 11),
                  ),
                ),
              ),
          ],
        ),
        for (final budget in budgets)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(child: _BudgetNameButton(budget: budget)),
                    const SizedBox(width: 8),
                    Flexible(child: BudgetOverLine(budgetId: budget.id)),
                  ],
                ),
                _YearTotal(
                  budgetId: budget.id,
                  year: year,
                  currencySymbol: currencySymbol,
                  format: format,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    for (var index = 0; index < 12; index++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 1),
                          child: _YearCell(
                            budgetName: budget.name,
                            monthName: monthNames[index],
                            figures: _figuresAt(year, budget.id, index),
                            isCurrent: index == year.currentMonth - 1,
                            isFuture: index >= year.currentMonth,
                            height: 22,
                            showPercent: false,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _BudgetNameButton extends StatelessWidget {
  const _BudgetNameButton({required this.budget});

  final Budget budget;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => context.goPreservingSearch(
          BudgetsRoute.location(budget: budget.name),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            budget.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          ),
        ),
      ),
    );
  }
}

class _YearTotal extends StatelessWidget {
  const _YearTotal({
    required this.budgetId,
    required this.year,
    required this.currencySymbol,
    required this.format,
  });

  final String budgetId;
  final BudgetYear year;
  final String currencySymbol;
  final LocaleFormatting format;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final totals = year.yearTotalsFor(budgetId);
    return Text(
      context.l10n.budgetSpentFraction(
        format.formatMoney(totals.spent, currencySymbol),
        format.formatMoney(totals.limit, currencySymbol),
      ),
      textAlign: TextAlign.end,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(color: colors.text2, fontSize: 13),
    );
  }
}

class _YearCell extends StatelessWidget {
  const _YearCell({
    required this.budgetName,
    required this.monthName,
    required this.figures,
    required this.isCurrent,
    required this.isFuture,
    required this.height,
    required this.showPercent,
  });

  final String budgetName;
  final String monthName;
  final BudgetMonthFigures? figures;
  final bool isCurrent;
  final bool isFuture;
  final double height;
  final bool showPercent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final figures = isFuture ? null : this.figures;
    final band = figures == null
        ? null
        : classifyBudgetMonth(spent: figures.spent, limit: figures.limit);
    final fill = switch (band) {
      BudgetMonthBand.under => colors.successSoft,
      BudgetMonthBand.near => colors.warningSoft,
      BudgetMonthBand.over => colors.dangerSoft,
      null => colors.surface2,
    };
    final percent = figures == null || band == null
        ? null
        : budgetUsedPercent(figures);
    final label = showPercent && percent != null ? '$percent%' : null;

    final cell = Container(
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isCurrent ? colors.surface : fill,
        borderRadius: BorderRadius.circular(8),
        border: isCurrent ? Border.all(color: colors.text2, width: 1.5) : null,
      ),
      child: label == null
          ? null
          : Text(
              label,
              maxLines: 1,
              style: TextStyle(color: colors.text, fontSize: 12),
            ),
    );
    if (percent == null) return cell;
    return Semantics(
      label: l10n.budgetYearCellLabel(budgetName, monthName, percent),
      excludeSemantics: true,
      child: cell,
    );
  }
}

BudgetMonthFigures? _figuresAt(BudgetYear year, String budgetId, int index) {
  final months = year.monthsOf(budgetId);
  return index < months.length ? months[index] : null;
}
