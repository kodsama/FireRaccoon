import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

Transaction _tx({
  String type = 'withdrawal',
  String source = 'Checking',
  String destination = 'ICA Maxi',
}) => Transaction(
  id: '1',
  journalId: '1',
  type: type,
  date: DateTime(2026, 7, 14),
  amount: 10,
  description: 'x',
  sourceName: source,
  destinationName: destination,
  categoryName: '',
  currencySymbol: 'kr',
  currencyCode: 'SEK',
);

({PayeeKind kind, String name}) _w(String name) =>
    (kind: PayeeKind.withdrawal, name: name);

void main() {
  group('PayeeKind.of', () {
    test('withdrawals name the destination, deposits the source', () {
      expect(PayeeKind.of(_tx())?.name, 'ICA Maxi');
      expect(PayeeKind.of(_tx())?.kind, PayeeKind.withdrawal);
      final deposit = PayeeKind.of(_tx(type: 'deposit', source: ' Employer '));
      expect(deposit?.name, 'Employer');
      expect(deposit?.kind, PayeeKind.deposit);
    });

    test('transfers and nameless counterparties have no payee', () {
      expect(PayeeKind.of(_tx(type: 'transfer')), isNull);
      expect(PayeeKind.of(_tx(destination: '  ')), isNull);
      expect(PayeeKind.of(_tx(destination: 'Unknown')), isNull);
    });
  });

  group('defaultStem', () {
    test('identical names keep their full text', () {
      expect(defaultStem(['ICA Maxi', 'ica  maxi ']), 'ica maxi');
    });

    test('different names default to the shared leading words', () {
      expect(defaultStem(['ICA Maxi', 'ICA Kvantum']), 'ICA');
      expect(
        defaultStem(['Coop Extra Odenplan', 'coop extra Hornstull']),
        'Coop Extra',
      );
    });

    test('names with nothing shared fall back to the latest first word', () {
      expect(defaultStem(['ICA Maxi', 'Willys Hemma']), 'Willys');
    });

    test('blank input gives nothing', () {
      expect(defaultStem(['', '  ']), '');
      expect(defaultStem([]), '');
    });
  });

  group('RuleSuggestionLedger', () {
    test('first filing offers nothing, second offers a rule', () {
      final ledger = RuleSuggestionLedger();
      expect(ledger.record([_w('ICA Maxi')], 'Groceries'), isNull);
      final offer = ledger.record([_w('ica maxi ')], 'Groceries');
      expect(offer, isNotNull);
      expect(offer!.stem, 'ICA Maxi');
      expect(offer.category, 'Groceries');
      expect(offer.kind, PayeeKind.withdrawal);
    });

    test('shops sharing a first word build one tally with a shared stem', () {
      final ledger = RuleSuggestionLedger();
      ledger.record([_w('ICA Maxi')], 'Groceries');
      final offer = ledger.record([_w('ICA Kvantum')], 'Groceries');
      expect(offer?.stem, 'ICA');
      expect(offer?.payees, ['ICA Maxi', 'ICA Kvantum']);
    });

    test('a different category or side starts its own tally', () {
      final ledger = RuleSuggestionLedger();
      ledger.record([_w('ICA')], 'Groceries');
      expect(ledger.record([_w('ICA')], 'Dining'), isNull);
      expect(
        ledger.record([(kind: PayeeKind.deposit, name: 'ICA')], 'Groceries'),
        isNull,
      );
    });

    test('a bulk action counts each payee once', () {
      final ledger = RuleSuggestionLedger();
      expect(
        ledger.record([_w('ICA'), _w('ica'), _w('ICA ')], 'Groceries'),
        isNull,
      );
      expect(ledger.record([_w('ICA')], 'Groceries'), isNotNull);
    });

    test('uncategorising never counts', () {
      final ledger = RuleSuggestionLedger();
      expect(ledger.record([_w('ICA')], ' '), isNull);
      expect(ledger.record([_w('ICA')], ''), isNull);
    });

    test('a settled pair is not offered again', () {
      final ledger = RuleSuggestionLedger();
      ledger.record([_w('ICA')], 'Groceries');
      final offer = ledger.record([_w('ICA')], 'Groceries')!;
      ledger.settle(offer, offer.stem);
      expect(ledger.record([_w('ICA')], 'Groceries'), isNull);
      expect(ledger.record([_w('ICA')], 'Groceries'), isNull);
    });

    test('settling survives a round trip through JSON', () {
      final ledger = RuleSuggestionLedger();
      ledger.record([_w('ICA')], 'Groceries');
      final offer = ledger.record([_w('ICA')], 'Groceries')!;
      ledger.settle(offer, 'ICA');

      final restored = RuleSuggestionLedger.fromJson(ledger.toJson());
      expect(restored.record([_w('ICA')], 'Groceries'), isNull);

      final pending = RuleSuggestionLedger()..record([_w('Coop')], 'Food');
      final back = RuleSuggestionLedger.fromJson(pending.toJson());
      expect(back.record([_w('Coop')], 'Food'), isNotNull);
    });

    test('unreadable stored data starts fresh', () {
      expect(
        RuleSuggestionLedger.fromJson('{nope').record([_w('A')], 'B'),
        isNull,
      );
      expect(RuleSuggestionLedger.fromJson(null).toJson(), '{}');
      expect(RuleSuggestionLedger.fromJson('').toJson(), '{}');
    });

    test('only the six latest payee names are kept', () {
      final ledger = RuleSuggestionLedger();
      RuleSuggestion? offer;
      for (var i = 1; i <= 8; i++) {
        offer = ledger.record([_w('Shop N$i')], 'Food');
      }
      expect(offer?.payees, hasLength(6));
      expect(offer?.payees.first, 'Shop N3');
    });
  });

  group('RuleInput', () {
    test('withdrawal rule matches the destination and sets the category', () {
      final json = const RuleInput.withdrawal(
        title: 'ICA to Groceries',
        stem: 'ICA',
        category: 'Groceries',
      ).toJson('7');
      expect(json['rule_group_id'], '7');
      expect(json['trigger'], 'store-journal');
      expect(json['active'], true);
      final trigger = (json['triggers'] as List).single as Map;
      expect(trigger['type'], 'destination_account_contains');
      expect(trigger['value'], 'ICA');
      final action = (json['actions'] as List).single as Map;
      expect(action['type'], 'set_category');
      expect(action['value'], 'Groceries');
    });

    test('deposit rule matches the source', () {
      final json = const RuleInput.deposit(
        title: 't',
        stem: 'Employer',
        category: 'Salary',
      ).toJson('1');
      expect(
        ((json['triggers'] as List).single as Map)['type'],
        'source_account_contains',
      );
    });
  });
}
