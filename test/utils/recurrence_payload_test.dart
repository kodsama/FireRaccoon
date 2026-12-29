import 'package:fireraccoon/utils/recurrence_payload.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final rule = Recurrence(
    id: '12',
    type: RecurrenceTransactionType.transfer,
    title: 'Loan',
    firstDate: DateTime(2026, 9, 1),
    repeatUntil: DateTime(2027, 9, 1),
    notes: 'standing',
    repetitions: const [
      RecurrenceRepetition(type: RecurrenceRepetitionType.monthly, moment: '1'),
      RecurrenceRepetition(
        type: RecurrenceRepetitionType.weekly,
        moment: '3',
        skip: 1,
        weekend: RecurrenceWeekendMode.nextMonday,
      ),
    ],
    transactions: const [
      RecurrenceTransactionLine(
        id: '55',
        description: 'Principal',
        amount: 400,
        currencyCode: 'EUR',
        sourceId: '5',
        destinationId: '20',
        tags: ['home'],
      ),
      RecurrenceTransactionLine(
        id: '56',
        description: 'Interest',
        amount: 35,
        currencyCode: 'EUR',
        foreignAmount: 40,
        foreignCurrencyCode: 'USD',
        sourceId: '5',
        destinationId: '9',
      ),
    ],
  );

  test('a rule reads back whole, every schedule and line', () {
    final input = rule.toInput();

    final read = recurrenceInputFromPayload(recurrenceInputPayload(input))!;

    expect(read.toJson(isUpdate: true), input.toJson(isUpdate: true));
  });

  test('a line that cannot be read refuses the rule', () {
    final payload = recurrenceInputPayload(rule.toInput());
    ((payload['moreTransactions']! as List).single as Map).remove('amount');

    // Leaving it out would have Firefly delete it.
    expect(recurrenceInputFromPayload(payload), isNull);
  });
}
