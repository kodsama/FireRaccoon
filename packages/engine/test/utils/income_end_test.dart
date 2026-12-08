import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

Recurrence _rec({
  String title = 'Benefit',
  RecurrenceTransactionType type = RecurrenceTransactionType.deposit,
  DateTime? until,
  bool active = true,
}) => Recurrence(
  id: title,
  type: type,
  title: title,
  firstDate: DateTime(2026, 1, 25),
  repeatUntil: until,
  active: active,
);

Transaction _tx(String type, DateTime date, double amount) => Transaction(
  id: '$date$amount',
  type: type,
  date: date,
  amount: amount,
  description: 'x',
  sourceName: 'A',
  destinationName: 'B',
  categoryName: '',
  currencySymbol: 'kr',
  currencyCode: 'SEK',
);

void main() {
  group('incomeEnds', () {
    final from = DateTime(2026, 12, 5);
    final to = DateTime(2027, 6, 5);

    test('keeps active deposits ending inside the window, soonest first', () {
      final ends = incomeEnds(
        recurrences: [
          _rec(title: 'Late', until: DateTime(2027, 5, 1)),
          _rec(title: 'Soon', until: DateTime(2027, 3, 14)),
        ],
        from: from,
        to: to,
      );
      expect(ends.map((e) => e.name), ['Soon', 'Late']);
      expect(ends.first.date, DateTime(2027, 3, 14));
    });

    test('drops open-ended, past, beyond, inactive and non-deposit', () {
      final ends = incomeEnds(
        recurrences: [
          _rec(title: 'open'),
          _rec(title: 'past', until: DateTime(2026, 12, 4)),
          _rec(title: 'beyond', until: DateTime(2027, 6, 6)),
          _rec(title: 'off', until: DateTime(2027, 1, 1), active: false),
          _rec(
            title: 'rent',
            until: DateTime(2027, 1, 1),
            type: RecurrenceTransactionType.withdrawal,
          ),
        ],
        from: from,
        to: to,
      );
      expect(ends, isEmpty);
    });

    test('window edges are inclusive', () {
      final ends = incomeEnds(
        recurrences: [
          _rec(title: 'a', until: from),
          _rec(title: 'b', until: to),
        ],
        from: from,
        to: to,
      );
      expect(ends, hasLength(2));
    });
  });

  group('usualMonthlySpending', () {
    final reference = DateTime(2026, 12, 5);

    test('averages withdrawals of the three full months before', () {
      final spend = usualMonthlySpending(
        transactions: [
          _tx('withdrawal', DateTime(2026, 9, 1), 3000),
          _tx('withdrawal', DateTime(2026, 11, 30), 6000),
          _tx('withdrawal', DateTime(2026, 8, 31), 9999),
          _tx('withdrawal', DateTime(2026, 12, 1), 9999),
          _tx('transfer', DateTime(2026, 10, 1), 9999),
          _tx('deposit', DateTime(2026, 10, 1), 9999),
        ],
        reference: reference,
      );
      expect(spend, 3000);
    });

    test('is null without spending', () {
      expect(
        usualMonthlySpending(transactions: [], reference: reference),
        null,
      );
    });
  });

  group('runwayMonths', () {
    test('balance over spending', () {
      expect(runwayMonths(liquidBalance: 165000, monthlySpending: 30000), 5.5);
    });
    test('zero when nothing is left', () {
      expect(runwayMonths(liquidBalance: -5, monthlySpending: 100), 0);
    });
    test('null without a spending figure', () {
      expect(runwayMonths(liquidBalance: 100, monthlySpending: null), null);
      expect(runwayMonths(liquidBalance: 100, monthlySpending: 0), null);
    });
  });

  group('incomeEndOutlook', () {
    final reference = DateTime(2026, 12, 5);

    test('is null when nothing ends in the window', () {
      expect(
        incomeEndOutlook(
          recurrences: [_rec()],
          transactions: [],
          liquidBalance: 100,
          reference: reference,
          horizonEnd: DateTime(2027, 6, 5),
        ),
        isNull,
      );
    });

    test('pairs the ends with the runway at usual spending', () {
      final outlook = incomeEndOutlook(
        recurrences: [_rec(until: DateTime(2027, 3, 14))],
        transactions: [_tx('withdrawal', DateTime(2026, 11, 2), 90000)],
        liquidBalance: 165000,
        reference: reference,
        horizonEnd: DateTime(2027, 6, 5),
      )!;
      expect(outlook.ends.single.date, DateTime(2027, 3, 14));
      expect(outlook.runwayMonths, 5.5);
    });
  });
}
