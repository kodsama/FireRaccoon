/// A Firefly rule that files matching new transactions under a category.
///
/// Built for the "make it a rule" suggestion, so it only models the one shape
/// that feature writes: a single "contains" trigger and a `set_category`
/// action.
class RuleInput {
  const RuleInput({
    required this.title,
    required this.triggerType,
    required this.stem,
    required this.category,
  });

  /// A rule that files withdrawals to a payee whose name contains [stem].
  const RuleInput.withdrawal({
    required String title,
    required String stem,
    required String category,
  }) : this(
         title: title,
         triggerType: 'destination_account_contains',
         stem: stem,
         category: category,
       );

  /// A rule that files deposits from a payee whose name contains [stem].
  const RuleInput.deposit({
    required String title,
    required String stem,
    required String category,
  }) : this(
         title: title,
         triggerType: 'source_account_contains',
         stem: stem,
         category: category,
       );

  final String title;
  final String triggerType;
  final String stem;
  final String category;

  /// The body of `POST /api/v1/rules`.
  ///
  /// `store-journal` runs it on new transactions only: rewriting history is a
  /// separate decision Firefly already offers on the rule itself.
  Map<String, dynamic> toJson(String ruleGroupId) => {
    'title': title,
    'rule_group_id': ruleGroupId,
    'trigger': 'store-journal',
    'active': true,
    'strict': true,
    'stop_processing': false,
    'triggers': [
      {
        'type': triggerType,
        'value': stem,
        'active': true,
        'prohibited': false,
        'stop_processing': false,
        'order': 1,
      },
    ],
    'actions': [
      {
        'type': 'set_category',
        'value': category,
        'active': true,
        'stop_processing': false,
        'order': 1,
      },
    ],
  };
}
