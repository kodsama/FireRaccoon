import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme_provider.dart';

const kRuleSuggestionGroupTitle = 'FireRaccoon suggestions';
const _ledgerKey = 'ruleSuggestionLedger';

/// Watches how the person files payees and offers to turn a repeat into a
/// Firefly rule.
///
/// The tally lives in preferences so "twice" holds across launches, and so a
/// "Not now" is still remembered the next time the same payee comes up.
class RuleSuggestions {
  RuleSuggestions(this._prefs)
    : _ledger = RuleSuggestionLedger.fromJson(_prefs.getString(_ledgerKey));

  final SharedPreferences _prefs;
  final RuleSuggestionLedger _ledger;

  /// Records the category changes in one action and returns the offer it
  /// earned, if any.
  ///
  /// Rows whose category did not change, or that have no payee, are ignored so
  /// re-saving a transaction without touching its category never counts.
  RuleSuggestion? recordCategoryChanges(
    Iterable<({Transaction previous, Transaction updated})> changes,
  ) {
    final byCategory = <String, List<({PayeeKind kind, String name})>>{};
    for (final change in changes) {
      final category = change.updated.categoryName.trim();
      if (category.isEmpty || category == change.previous.categoryName.trim()) {
        continue;
      }
      final payee = PayeeKind.of(change.updated);
      if (payee != null) (byCategory[category] ??= []).add(payee);
    }
    RuleSuggestion? offer;
    for (final entry in byCategory.entries) {
      final earned = _ledger.record(entry.value, entry.key);
      offer ??= earned;
    }
    _prefs.setString(_ledgerKey, _ledger.toJson());
    return offer;
  }

  /// Writes the rule for [stem] and ends the offer.
  ///
  /// The offer is only settled after Firefly accepted the rule, so a failed
  /// write leaves it to come back rather than vanish.
  Future<void> makeRule(
    FireflyService service,
    RuleSuggestion suggestion,
    String stem,
  ) async {
    final title = '$stem to ${suggestion.category}';
    final input = suggestion.kind == PayeeKind.withdrawal
        ? RuleInput.withdrawal(
            title: title,
            stem: stem,
            category: suggestion.category,
          )
        : RuleInput.deposit(
            title: title,
            stem: stem,
            category: suggestion.category,
          );
    final groupId = await service.ensureRuleGroup(kRuleSuggestionGroupTitle);
    await service.createRule(input, ruleGroupId: groupId);
    _settle(suggestion, stem);
  }

  void dismiss(RuleSuggestion suggestion) =>
      _settle(suggestion, suggestion.stem);

  void _settle(RuleSuggestion suggestion, String stem) {
    _ledger.settle(suggestion, stem);
    _prefs.setString(_ledgerKey, _ledger.toJson());
  }
}

final ruleSuggestionsProvider = Provider<RuleSuggestions>(
  (ref) => RuleSuggestions(ref.watch(sharedPreferencesProvider)),
);
