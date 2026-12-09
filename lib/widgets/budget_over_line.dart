import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../providers/budget_year_providers.dart';
import '../theme/app_theme.dart';

/// How this budget has done in this year. A monthly budget counts the finished
/// months it went over. A quarterly, half-year or yearly one is judged as a
/// whole, since a single month of a yearly budget says nothing about its limit.
/// Shows nothing until a month has figures to measure against.
class BudgetOverLine extends ConsumerWidget {
  const BudgetOverLine({super.key, required this.budgetId});

  final String budgetId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final year = ref.watch(budgetYearProvider).value;
    if (year == null) return const SizedBox.shrink();

    final colors = context.colors;
    final l10n = context.l10n;
    final String text;
    final bool over;
    if (year.isPeriodic(budgetId)) {
      final months = year.monthsOf(budgetId);
      if (months.every((figures) => figures == null)) {
        return const SizedBox.shrink();
      }
      over = budgetOverAsWhole(months);
      text = over ? l10n.budgetOverThisYear : l10n.budgetNeverOverThisYear;
    } else {
      final tally = year.tallyFor(budgetId);
      if (tally.total == 0) return const SizedBox.shrink();
      over = tally.over > 0;
      text = over
          ? l10n.budgetOverInMonths(tally.over, tally.total)
          : l10n.budgetNeverOverThisYear;
    }

    return Text(
      text,
      style: TextStyle(
        fontFamily: AppTypography.bodyFont,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: over ? colors.danger : colors.text2,
      ),
    );
  }
}
