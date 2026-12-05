import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../providers/budget_year_providers.dart';
import '../theme/app_theme.dart';

/// How many finished months this budget has gone over its limit in this year.
/// Shows nothing until a month has finished with a limit to measure against.
class BudgetOverLine extends ConsumerWidget {
  const BudgetOverLine({super.key, required this.budgetId});

  final String budgetId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final year = ref.watch(budgetYearProvider).value;
    if (year == null) return const SizedBox.shrink();
    final tally = year.tallyFor(budgetId);
    if (tally.total == 0) return const SizedBox.shrink();

    final colors = context.colors;
    final l10n = context.l10n;
    final neverOver = tally.over == 0;
    return Text(
      neverOver
          ? l10n.budgetNeverOverThisYear
          : l10n.budgetOverInMonths(tally.over, tally.total),
      style: TextStyle(
        fontFamily: AppTypography.bodyFont,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: neverOver ? colors.text2 : colors.danger,
      ),
    );
  }
}
