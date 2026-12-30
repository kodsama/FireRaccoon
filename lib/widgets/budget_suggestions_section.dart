import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import '../l10n/l10n_extensions.dart';
import '../providers/budget_period_providers.dart';
import '../providers/budget_suggestion_providers.dart';
import '../providers/data_providers.dart';
import '../providers/undo_history_provider.dart';
import '../theme/app_theme.dart';
import '../utils/app_feedback.dart';
import '../utils/budget_suggestions.dart';
import '../utils/locale_formatting.dart';

/// Patterns in recent spend worth one tap, with a way to leave them be.
class BudgetSuggestionsSection extends ConsumerWidget {
  const BudgetSuggestionsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final budgets = ref.watch(budgetsProvider).value ?? const <Budget>[];
    final history = ref.watch(budgetSpendHistoryProvider).value ?? const {};
    final dismissed = ref.watch(dismissedBudgetSuggestionsProvider);
    final derived = deriveBudgetSuggestions(
      budgets: budgets,
      spendByBudget: history,
    );
    final liveIds = {for (final s in derived) s.id};
    final suggestions = derived
        .where((s) => !dismissed.contains(s.id))
        .toList();

    if (suggestions.isEmpty) return const SizedBox.shrink();

    final format = ref.watch(localeFormattingProvider);
    final primarySymbol =
        ref.watch(primaryCurrencyProvider).asData?.value.symbol ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.budgetSuggestionsTitle,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: colors.text,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.budgetSuggestionsSubtitle,
          style: TextStyle(color: colors.text2, fontSize: 13),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            for (final suggestion in suggestions)
              _BudgetSuggestionCard(
                key: ValueKey(suggestion.id),
                suggestion: suggestion,
                liveIds: liveIds,
                money: (amount) => format.formatMoney(
                  amount,
                  suggestion.budget.currencySymbol ?? primarySymbol,
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _BudgetSuggestionCard extends ConsumerStatefulWidget {
  final BudgetSuggestion suggestion;
  final Set<String> liveIds;
  final String Function(double) money;

  const _BudgetSuggestionCard({
    super.key,
    required this.suggestion,
    required this.liveIds,
    required this.money,
  });

  @override
  ConsumerState<_BudgetSuggestionCard> createState() =>
      _BudgetSuggestionCardState();
}

class _BudgetSuggestionCardState extends ConsumerState<_BudgetSuggestionCard> {
  bool _saving = false;

  Future<void> _accept() async {
    final suggestion = widget.suggestion;
    final budget = suggestion.budget;
    final currencyCode =
        budget.currencyCode ??
        ref.read(primaryCurrencyProvider).asData?.value.code ??
        '';
    final payload = {
      'name': budget.name,
      'active': budget.active,
      'notes': budget.notes,
      'autoBudgetType': budget.autoBudgetType.apiValue,
      'autoBudgetPeriod': budget.autoBudgetPeriod?.apiValue,
      'currencyCode': currencyCode,
    };

    setState(() => _saving = true);
    try {
      // Outlives the screen, so leaving mid-request still records the undo.
      final container = ref.container;
      final service = container.read(apiServiceProvider);
      await service?.updateBudget(
        budget.id,
        BudgetInput(
          name: budget.name,
          active: budget.active,
          notes: budget.notes,
          autoBudgetType: budget.autoBudgetType,
          autoBudgetAmount: suggestion.suggestedLimit,
          autoBudgetPeriod: budget.autoBudgetPeriod,
          currencyCode: currencyCode,
        ),
      );
      container
          .read(undoHistoryProvider.notifier)
          .record(
            title: container.l10n.undoActionTypeBudgetUpdate,
            details: container.l10n.historyDetailBudgetUpdated(budget.name),
            type: UndoActionType.budgetUpdate,
            undoPayload: {
              ...payload,
              'budgetId': budget.id,
              'autoBudgetAmount': suggestion.currentLimit,
            },
            redoPayload: {
              ...payload,
              'budgetId': budget.id,
              'autoBudgetAmount': suggestion.suggestedLimit,
            },
          );
      container.invalidate(budgetsProvider);
      container.invalidate(budgetPeriodMetricsProvider);
      container.invalidate(budgetMonthReadsProvider);
    } catch (e) {
      if (mounted) {
        reportError(
          context,
          context.l10n.errorGeneric(readableError(e)),
          error: e,
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _leaveBe() {
    ref
        .read(dismissedBudgetSuggestionsProvider.notifier)
        .dismiss(widget.suggestion.id, widget.liveIds);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final suggestion = widget.suggestion;
    final money = widget.money;
    final window = '$budgetSuggestionWindowMonths';

    final (title, body, accept) = switch (suggestion.kind) {
      BudgetSuggestionKind.raiseLimit => (
        l10n.budgetSuggestionRaiseTitle('${suggestion.monthsOver}', window),
        l10n.budgetSuggestionRaiseBody(
          money(suggestion.averageSpend),
          money(suggestion.currentLimit),
        ),
        l10n.budgetSuggestionAccept(money(suggestion.suggestedLimit)),
      ),
      BudgetSuggestionKind.lowerLimit => (
        l10n.budgetSuggestionLowerTitle(
          '${(budgetSuggestionLowerShare * 100).round()}%',
          window,
        ),
        l10n.budgetSuggestionLowerBody(
          money(suggestion.peakSpend),
          money(suggestion.currentLimit),
          money(suggestion.currentLimit - suggestion.suggestedLimit),
        ),
        l10n.budgetSuggestionAccept(money(suggestion.suggestedLimit)),
      ),
    };

    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 260, maxWidth: 360),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colors.border, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              suggestion.budget.name,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.4,
                color: colors.text2,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: colors.text,
              ),
            ),
            const SizedBox(height: 10),
            Text(body, style: TextStyle(color: colors.text2)),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton(
                  onPressed: _saving ? null : _accept,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.accent.acc,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(accept),
                ),
                TextButton(
                  onPressed: _saving ? null : _leaveBe,
                  child: Text(l10n.budgetSuggestionLeave),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
