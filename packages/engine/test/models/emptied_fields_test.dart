import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

/// Firefly keeps any field an update leaves out, so one that was emptied has to
/// be sent empty. A create leaves it out: there is nothing to empty.
void main() {
  test('a budget sends emptied notes on an update only', () {
    const input = BudgetInput(name: 'Food', currencyCode: 'EUR', notes: ' ');
    expect(input.toJson(isUpdate: true), containsPair('notes', ''));
    expect(input.toJson(), isNot(contains('notes')));

    const silent = BudgetInput(name: 'Food', currencyCode: 'EUR');
    expect(silent.toJson(isUpdate: true), isNot(contains('notes')));
  });

  test('a bill leaves its group, and never sends what Firefly refuses', () {
    final input = BillInput(
      name: 'Rent',
      amountMin: 1,
      amountMax: 1,
      currencyCode: 'EUR',
      date: DateTime(2026),
      repeatFrequency: BillRepeatFrequency.monthly,
      notes: '',
      objectGroupTitle: '',
    );
    final update = input.toJson(isUpdate: true);
    expect(update, containsPair('object_group_title', ''));
    expect(update.keys, isNot(contains('notes')));
    expect(update.keys, isNot(contains('end_date')));
    expect(input.toJson(), isNot(contains('object_group_title')));
  });

  test('a piggy bank drops its target date and notes', () {
    final input = PiggyBankInput(
      name: 'Holiday',
      targetAmount: 10,
      currencyCode: 'EUR',
      accountIds: const ['1'],
      startDate: DateTime(2026),
      notes: '',
      objectGroupTitle: '',
    );
    final update = input.toUpdateJson();
    expect(update, containsPair('target_date', null));
    expect(update, containsPair('notes', ''));
    expect(update, isNot(contains('object_group_title')));
    expect(input.toCreateJson(), isNot(contains('target_date')));
  });

  test('categories and tags carry what is written on them', () {
    final category = Category.fromJson(const {
      'id': '1',
      'attributes': {'name': 'Food', 'notes': 'eating out too'},
    });
    final tag = Tag.fromJson(const {
      'id': '1',
      'attributes': {'tag': 'trip', 'description': 'Lisbon'},
    });
    expect(category.notes, 'eating out too');
    expect(tag.description, 'Lisbon');
  });
}
