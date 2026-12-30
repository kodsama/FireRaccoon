import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

void main() {
  test('a rule turned into a write loses nothing it was read with', () {
    final attributes = {
      'type': 'transfer',
      'title': 'Loan',
      'description': 'Monthly',
      'first_date': '2026-09-01',
      'repeat_until': '2027-09-01',
      'nr_of_repetitions': 12,
      'apply_rules': false,
      'active': true,
      'notes': 'standing',
      'repetitions': [
        {'type': 'monthly', 'moment': '1', 'skip': 0, 'weekend': 1},
        {'type': 'weekly', 'moment': '3', 'skip': 1, 'weekend': 4},
      ],
      'transactions': [
        {
          'id': '55',
          'description': 'Principal',
          'amount': '400.00',
          'currency_code': 'EUR',
          'source_id': '5',
          'destination_id': '20',
          'budget_id': '3',
          'category_id': '7',
          'bill_id': '4',
          'tags': ['home'],
        },
        {
          'id': '56',
          'description': 'Interest',
          'amount': '35.00',
          'currency_code': 'EUR',
          'foreign_amount': '40.00',
          'foreign_currency_code': 'USD',
          'source_id': '5',
          'destination_id': '9',
        },
      ],
    };
    final rule = Recurrence.fromJson({'id': '12', 'attributes': attributes});

    expect(rule.toInput().toJson(isUpdate: true), attributes);
    expect(rule.toInput(active: false).active, isFalse);
  });
}
