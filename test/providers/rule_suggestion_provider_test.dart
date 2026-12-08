import 'package:fireraccoon/providers/rule_suggestion_provider.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/mock_firefly_service.dart';

Transaction _tx({
  String type = 'withdrawal',
  String source = 'Checking',
  String destination = 'ICA Maxi',
  String category = '',
}) => Transaction(
  id: '1',
  journalId: '1',
  type: type,
  date: DateTime(2026, 7, 14),
  amount: 10,
  description: 'x',
  sourceName: source,
  destinationName: destination,
  categoryName: category,
  currencySymbol: 'kr',
  currencyCode: 'SEK',
);

({Transaction previous, Transaction updated}) _filed(
  Transaction tx,
  String category,
) => (previous: tx, updated: tx.copyWith(categoryName: category));

Future<RuleSuggestions> _suggestions() async {
  SharedPreferences.setMockInitialValues({});
  return RuleSuggestions(await SharedPreferences.getInstance());
}

void main() {
  test(
    'the second filing of a payee under a category earns an offer',
    () async {
      final s = await _suggestions();
      expect(s.recordCategoryChanges([_filed(_tx(), 'Groceries')]), isNull);
      final offer = s.recordCategoryChanges([
        _filed(_tx(destination: 'ICA Kvantum'), 'Groceries'),
      ]);
      expect(offer?.stem, 'ICA');
      expect(offer?.category, 'Groceries');
    },
  );

  test('a save that leaves the category alone does not count', () async {
    final s = await _suggestions();
    final same = _tx(category: 'Groceries');
    for (var i = 0; i < 3; i++) {
      expect(
        s.recordCategoryChanges([
          (previous: same, updated: same.copyWith(description: 'y')),
        ]),
        isNull,
      );
    }
  });

  test(
    'clearing the category, transfers and unknown payees never count',
    () async {
      final s = await _suggestions();
      final categorised = _tx(category: 'Groceries');
      for (var i = 0; i < 3; i++) {
        expect(
          s.recordCategoryChanges([
            _filed(categorised, ''),
            _filed(_tx(type: 'transfer'), 'Groceries'),
            _filed(_tx(destination: 'Unknown'), 'Groceries'),
          ]),
          isNull,
        );
      }
    },
  );

  test('deposits are counted by their source', () async {
    final s = await _suggestions();
    final deposit = _tx(
      type: 'deposit',
      source: 'Employer',
      destination: 'Checking',
    );
    s.recordCategoryChanges([_filed(deposit, 'Salary')]);
    final offer = s.recordCategoryChanges([_filed(deposit, 'Salary')]);
    expect(offer?.kind, PayeeKind.deposit);
    expect(offer?.stem, 'Employer');
  });

  test('a bulk action over several categories records each one', () async {
    final s = await _suggestions();
    s.recordCategoryChanges([
      _filed(_tx(), 'Groceries'),
      _filed(_tx(destination: 'Pressbyran'), 'Snacks'),
    ]);
    final offer = s.recordCategoryChanges([
      _filed(_tx(), 'Groceries'),
      _filed(_tx(destination: 'Pressbyran'), 'Snacks'),
    ]);
    expect(offer?.category, 'Groceries');
    s.dismiss(offer!);
    expect(
      s.recordCategoryChanges([
        _filed(_tx(destination: 'Pressbyran'), 'Snacks'),
      ])?.category,
      'Snacks',
    );
  });

  test('not now is remembered across launches', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final first = RuleSuggestions(prefs);
    first.recordCategoryChanges([_filed(_tx(), 'Groceries')]);
    final offer = first.recordCategoryChanges([_filed(_tx(), 'Groceries')])!;
    first.dismiss(offer);

    final relaunched = RuleSuggestions(prefs);
    expect(
      relaunched.recordCategoryChanges([_filed(_tx(), 'Groceries')]),
      isNull,
    );
  });

  test(
    'making the rule writes it into the suggestions group and settles',
    () async {
      final s = await _suggestions();
      s.recordCategoryChanges([_filed(_tx(), 'Groceries')]);
      final offer = s.recordCategoryChanges([_filed(_tx(), 'Groceries')])!;
      final service = FakeFireflyService();

      await s.makeRule(service, offer, 'ICA');

      expect(service.ensuredRuleGroups, [kRuleSuggestionGroupTitle]);
      final rule = service.createdRules.single;
      expect(rule.ruleGroupId, 'group-1');
      expect(rule.input.triggerType, 'destination_account_contains');
      expect(rule.input.stem, 'ICA');
      expect(rule.input.category, 'Groceries');
      expect(rule.input.title, 'ICA to Groceries');
      expect(s.recordCategoryChanges([_filed(_tx(), 'Groceries')]), isNull);
    },
  );

  test('a deposit rule triggers on the source account', () async {
    final s = await _suggestions();
    final deposit = _tx(
      type: 'deposit',
      source: 'Employer',
      destination: 'Checking',
    );
    s.recordCategoryChanges([_filed(deposit, 'Salary')]);
    final offer = s.recordCategoryChanges([_filed(deposit, 'Salary')])!;
    final service = FakeFireflyService();

    await s.makeRule(service, offer, 'Employer');

    expect(
      service.createdRules.single.input.triggerType,
      'source_account_contains',
    );
  });

  test('a refused rule leaves the offer standing', () async {
    final s = await _suggestions();
    s.recordCategoryChanges([_filed(_tx(), 'Groceries')]);
    final offer = s.recordCategoryChanges([_filed(_tx(), 'Groceries')])!;
    final service = FakeFireflyService()..throwOn = Exception('refused');

    await expectLater(s.makeRule(service, offer, 'ICA'), throwsException);

    expect(s.recordCategoryChanges([_filed(_tx(), 'Groceries')]), isNotNull);
  });
}
