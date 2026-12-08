import 'package:fireraccoon_engine/fireraccoon_engine.dart';

/// Complete months each budget is judged on.
const budgetSuggestionWindowMonths = 6;

/// Months over the limit that make a limit worth raising.
const budgetSuggestionRaiseMonths = 4;

/// A budget whose worst month stays under this share of its limit is far under.
const budgetSuggestionLowerShare = 0.6;

/// Suggested limits land on a multiple of this, so they read as round numbers.
const _roundStep = 50.0;

/// Headroom kept above the worst month when lowering a limit.
const _lowerHeadroom = 1.25;

enum BudgetSuggestionKind { raiseLimit, lowerLimit }

class BudgetSuggestion {
  final Budget budget;
  final BudgetSuggestionKind kind;
  final double suggestedLimit;

  /// Mean spend per month over the window.
  final double averageSpend;

  /// Highest single-month spend over the window.
  final double peakSpend;

  /// Months over the limit in the window.
  final int monthsOver;

  const BudgetSuggestion({
    required this.budget,
    required this.kind,
    required this.suggestedLimit,
    required this.averageSpend,
    required this.peakSpend,
    required this.monthsOver,
  });

  /// Keyed by the amount too, so a dismissal ends when the suggested figure
  /// moves and the suggestion is put back in front of the user.
  String get id => '${budget.id}:${kind.name}:$suggestedLimit';

  double get currentLimit => budget.autoBudgetAmount;
}

/// Suggests a new monthly limit for each budget whose recent spend says the
/// current one is wrong.
///
/// [spendByBudget] maps a budget id to its spend per complete month, oldest
/// first. A budget with fewer than [budgetSuggestionWindowMonths] months of
/// figures gets no suggestion, so a new budget is not judged on one month.
///
/// Only active monthly budgets with a limit are considered. Raising wins when
/// the spend averages above the limit in enough months; lowering needs every
/// month well under the limit. The two cannot both hold.
List<BudgetSuggestion> deriveBudgetSuggestions({
  required List<Budget> budgets,
  required Map<String, List<double>> spendByBudget,
}) {
  final suggestions = <BudgetSuggestion>[];
  for (final budget in budgets) {
    if (!budget.active ||
        budget.autoBudgetType == AutoBudgetType.none ||
        budget.autoBudgetPeriod != AutoBudgetPeriod.monthly ||
        budget.autoBudgetAmount <= 0) {
      continue;
    }
    final spend = spendByBudget[budget.id];
    if (spend == null || spend.length != budgetSuggestionWindowMonths) continue;

    final limit = budget.autoBudgetAmount;
    final average = spend.reduce((a, b) => a + b) / spend.length;
    final peak = spend.reduce((a, b) => a > b ? a : b);
    final monthsOver = spend.where((s) => s > limit).length;

    if (monthsOver >= budgetSuggestionRaiseMonths && average > limit) {
      suggestions.add(
        BudgetSuggestion(
          budget: budget,
          kind: BudgetSuggestionKind.raiseLimit,
          suggestedLimit: _roundUp(average),
          averageSpend: average,
          peakSpend: peak,
          monthsOver: monthsOver,
        ),
      );
    } else if (peak > 0 && peak < limit * budgetSuggestionLowerShare) {
      final lowered = _roundUp(peak * _lowerHeadroom);
      if (lowered < limit) {
        suggestions.add(
          BudgetSuggestion(
            budget: budget,
            kind: BudgetSuggestionKind.lowerLimit,
            suggestedLimit: lowered,
            averageSpend: average,
            peakSpend: peak,
            monthsOver: monthsOver,
          ),
        );
      }
    }
  }
  return suggestions;
}

double _roundUp(double amount) => (amount / _roundStep).ceil() * _roundStep;
