import 'package:fireraccoon/utils/undo_payload.dart';
import 'package:flutter_test/flutter_test.dart';

Never linesChanged() => throw StateError('lines came or went');

void main() {
  group('renameIds', () {
    test('follows an id through values, lists and map keys', () {
      final payload = {
        'name': 'Holiday 7',
        'sourceId': '7',
        'accountIds': ['7', '8'],
        'currentAmounts': {'7': 12.5, '8': 1.0},
        'splits': [
          {'id': '7', 'destinationId': '7'},
        ],
      };

      expect(
        renameIds(payload, {
          for (final key in [
            'sourceId',
            'destinationId',
            'accountIds',
            'currentAmounts',
          ])
            key: {'7': '9'},
        }),
        {
          'name': 'Holiday 7',
          'sourceId': '9',
          'accountIds': ['9', '8'],
          'currentAmounts': {'9': 12.5, '8': 1.0},
          'splits': [
            // Another table's id, which happens to be the same number.
            {'id': '7', 'destinationId': '9'},
          ],
        },
      );
    });

    test('hands back the same map when it names nothing', () {
      final payload = {
        'sourceId': '1',
        'splits': [
          {'sourceId': '2'},
        ],
      };
      expect(
        identical(
          renameIds(payload, {
            'sourceId': {'7': '9'},
          }),
          payload,
        ),
        isTrue,
      );
    });
  });

  group('payloadWithout', () {
    Map<String, Object?> split(List<(String, String, double)> lines) => {
      'splits': [
        for (final (id, category, amount) in lines)
          {'journalId': id, 'categoryName': category, 'amount': amount},
      ],
    };

    test('takes back its own change and leaves the later one', () {
      expect(
        payloadWithout(
          before: {'notes': 'old', 'amount': 10.0, 'budgetId': null},
          after: {'notes': 'new', 'amount': 10.0, 'budgetId': null},
          now: {'notes': 'new', 'amount': 20.0, 'budgetId': '3'},
          onLinesChanged: linesChanged,
        ),
        {'notes': 'old', 'amount': 20.0, 'budgetId': '3'},
      );
    });

    test('wins over a later change to the very same field', () {
      expect(
        payloadWithout(
          before: {'amount': 10.0},
          after: {'amount': 20.0},
          now: {'amount': 30.0},
          onLinesChanged: linesChanged,
        ),
        {'amount': 10.0},
      );
    });

    test('works line by line in a split', () {
      expect(
        payloadWithout(
          before: split([('1', 'Food', 5), ('2', 'Food', 6)]),
          after: split([('1', 'Fun', 5), ('2', 'Food', 6)]),
          now: split([('1', 'Fun', 5), ('2', 'Food', 9)]),
          onLinesChanged: linesChanged,
        ),
        split([('1', 'Food', 5), ('2', 'Food', 9)]),
      );
    });

    test('works on the further lines of a repeating transaction', () {
      Map<String, Object?> rule(double first, double second) => {
        'transactionLineId': '1',
        'amount': first,
        'moreTransactions': [
          {'transactionLineId': '2', 'amount': second},
        ],
      };
      expect(
        payloadWithout(
          before: rule(1, 1),
          after: rule(1, 2),
          now: rule(5, 2),
          onLinesChanged: linesChanged,
        ),
        rule(5, 1),
      );
      expect(
        () => payloadWithout(
          before: rule(1, 1),
          after: rule(1, 2),
          now: {'transactionLineId': '1', 'amount': 1.0},
          onLinesChanged: linesChanged,
        ),
        throwsStateError,
      );
    });

    test('refuses when a line has come or gone since', () {
      expect(
        () => payloadWithout(
          before: split([('1', 'Food', 5), ('2', 'Food', 6)]),
          after: split([('1', 'Fun', 5), ('2', 'Food', 6)]),
          now: split([('1', 'Fun', 11)]),
          onLinesChanged: linesChanged,
        ),
        throwsStateError,
      );
    });
  });

  test('emptiedFields names what had something and has nothing', () {
    expect(
      emptiedFields(
        {...kBillKeeps, ...kBudgetKeeps},
        {'notes': 'a', 'endDate': '2026-01-01', 'autoBudgetType': 'reset'},
        {'notes': ' ', 'endDate': '2027-01-01', 'autoBudgetType': 'none'},
      ),
      ['notes', 'autoBudgetType'],
    );
  });
}
