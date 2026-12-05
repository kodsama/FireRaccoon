import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/budget_suggestions.dart';
import 'data_providers.dart';
import 'theme_provider.dart';

/// Spend per complete month for each budget that could take a suggestion,
/// oldest month first.
///
/// Firefly scopes each budget's `spent` to the window asked for, so one
/// budgets request per month gives every budget's history. Only monthly
/// limits are asked about, so a ledger without any skips the requests.
final budgetSpendHistoryProvider = FutureProvider<Map<String, List<double>>>((
  ref,
) async {
  final budgets = await ref.watch(budgetsProvider.future);
  final judged = budgets.where(
    (b) =>
        b.active &&
        b.autoBudgetType != AutoBudgetType.none &&
        b.autoBudgetPeriod == AutoBudgetPeriod.monthly &&
        b.autoBudgetAmount > 0,
  );
  if (judged.isEmpty) return const {};

  final service = await requireFireflyService(
    ref,
    'budgetSpendHistoryProvider',
  );
  final now = clock.now();
  final months = [
    for (var back = budgetSuggestionWindowMonths; back >= 1; back--)
      DateTime(now.year, now.month - back, 1),
  ];

  final perMonth = await Future.wait([
    for (final month in months)
      service.getBudgets(
        start: month,
        end: DateTime(month.year, month.month + 1, 0),
      ),
  ]);

  return {
    for (final budget in judged)
      budget.id: [
        for (final budgetsInMonth in perMonth)
          budgetsInMonth.where((b) => b.id == budget.id).firstOrNull?.spent ??
              0,
      ],
  };
});

/// Suggestion ids the user has dismissed, kept across launches.
class DismissedBudgetSuggestionsNotifier extends Notifier<Set<String>> {
  static const _key = 'dismissedBudgetSuggestions';

  late SharedPreferences _prefs;

  @override
  Set<String> build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    return {...?_prefs.getStringList(_key)};
  }

  /// Keeps only dismissals that still match a current suggestion, so ids for
  /// patterns that have since resolved or moved do not pile up in storage.
  void dismiss(String suggestionId, Set<String> currentSuggestionIds) {
    state = {...state.intersection(currentSuggestionIds), suggestionId};
    _prefs.setStringList(_key, state.toList());
  }
}

final dismissedBudgetSuggestionsProvider =
    NotifierProvider<DismissedBudgetSuggestionsNotifier, Set<String>>(
      DismissedBudgetSuggestionsNotifier.new,
    );
