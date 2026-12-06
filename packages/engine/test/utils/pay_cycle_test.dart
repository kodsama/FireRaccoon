import 'package:test/test.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

PeriodSelection _cycle(int payday) => PeriodSelection.payCycle(payday);

void main() {
  // A Saturday in December, inside the cycle that began on Wednesday 25 Nov.
  final today = DateTime(2026, 12, 5);

  group('payCycleStart', () {
    test('a weekday payday starts on that day', () {
      // 25 November 2026 is a Wednesday.
      expect(payCycleStart(2026, 11, 25), DateTime(2026, 11, 25));
    });

    test('a Saturday payday moves back to the Friday', () {
      // 25 July 2026 is a Saturday.
      expect(payCycleStart(2026, 7, 25), DateTime(2026, 7, 24));
    });

    test('a Sunday payday moves back two days to the Friday', () {
      // 25 October 2026 is a Sunday.
      expect(payCycleStart(2026, 10, 25), DateTime(2026, 10, 23));
    });

    test('a Friday payday stays put', () {
      expect(payCycleStart(2026, 12, 25), DateTime(2026, 12, 25));
    });

    test('a payday past a short month falls on its last day', () {
      // 30 November 2026 is a Monday.
      expect(payCycleStart(2026, 11, 31), DateTime(2026, 11, 30));
    });

    test('the shifted last day of February is still moved off the weekend', () {
      // 28 February 2027 is a Sunday.
      expect(payCycleStart(2027, 2, 31), DateTime(2027, 2, 26));
    });

    test('a payday on the 1st can move into the month before', () {
      // 1 November 2026 is a Sunday.
      expect(payCycleStart(2026, 11, 1), DateTime(2026, 10, 30));
    });

    test('a month past 12 wraps into the next year', () {
      expect(payCycleStart(2026, 13, 25), DateTime(2027, 1, 25));
    });
  });

  group('payCycleContaining', () {
    test('runs from payday to the day before the next', () {
      final cycle = payCycleContaining(today, 25);
      expect(cycle.start, DateTime(2026, 11, 25));
      expect(cycle.end, DateTime(2026, 12, 25));
    });

    test('payday itself belongs to the cycle it starts', () {
      expect(
        payCycleContaining(DateTime(2026, 12, 25), 25).start,
        DateTime(2026, 12, 25),
      );
      expect(
        payCycleContaining(DateTime(2026, 12, 24), 25).start,
        DateTime(2026, 11, 25),
      );
    });

    test('a weekend payday starts the cycle on the Friday before', () {
      final cycle = payCycleContaining(DateTime(2026, 10, 23), 25);
      expect(cycle.start, DateTime(2026, 10, 23));
      expect(cycle.end, DateTime(2026, 11, 25));
      expect(
        payCycleContaining(DateTime(2026, 10, 22), 25).end,
        DateTime(2026, 10, 23),
      );
    });

    test('a January day sits in the cycle that began in December', () {
      final cycle = payCycleContaining(DateTime(2027, 1, 10), 25);
      expect(cycle.start, DateTime(2026, 12, 25));
      expect(cycle.end, DateTime(2027, 1, 25));
    });

    test('a payday on the 1st that shifted back claims the last days', () {
      final cycle = payCycleContaining(DateTime(2026, 10, 31), 1);
      expect(cycle.start, DateTime(2026, 10, 30));
      expect(cycle.end, DateTime(2026, 12, 1));
      expect(payCycleContaining(DateTime(2026, 10, 29), 1).end, cycle.start);
    });

    test('a payday of 31 follows short months', () {
      final cycle = payCycleContaining(DateTime(2027, 2, 10), 31);
      expect(cycle.start, DateTime(2027, 1, 29));
      expect(cycle.end, DateTime(2027, 2, 26));
    });

    test('the time of day is ignored', () {
      expect(
        payCycleContaining(DateTime(2026, 12, 24, 23, 59), 25).end,
        DateTime(2026, 12, 25),
      );
    });

    test('every day of a year sits in exactly one cycle', () {
      for (final payday in [1, 15, 25, 28, 31]) {
        var day = DateTime(2026);
        var cycle = payCycleContaining(day, payday);
        while (day.year == 2026) {
          final next = payCycleContaining(day, payday);
          if (next != cycle) {
            expect(next.start, cycle.end, reason: '$payday $day');
            cycle = next;
          }
          expect(day.isBefore(cycle.end) && !day.isBefore(cycle.start), isTrue);
          day = DateTime(day.year, day.month, day.day + 1);
        }
      }
    });
  });

  group('pay cycle selection', () {
    test('today reads as the cycle that holds it', () {
      final range = _cycle(25).range(reference: today);
      expect(range.start, DateTime(2026, 11, 25));
      expect(range.end, DateTime(2026, 12, 25));
    });

    test('a payday outside 1 to 31 is refused', () {
      expect(() => _cycle(0), throwsArgumentError);
      expect(() => _cycle(32), throwsArgumentError);
    });

    test('can step and has no whole-unit length', () {
      expect(_cycle(25).canStep, isTrue);
      expect(_cycle(25).length, isNull);
    });

    test('steps back to the cycle before, across a weekend payday', () {
      final back = _cycle(25).step(-1, reference: today);
      final range = back.range(reference: today);
      expect(range.start, DateTime(2026, 10, 23));
      expect(range.end, DateTime(2026, 11, 25));
      expect(back, isNot(_cycle(25)));
    });

    test('steps forward over the year end', () {
      final forward = _cycle(25).step(1, reference: today);
      final range = forward.range(reference: today);
      expect(range.start, DateTime(2026, 12, 25));
      expect(range.end, DateTime(2027, 1, 25));
    });

    test('stepping back then forward lands on today cycle again', () {
      final back = _cycle(25).step(-1, reference: today);
      expect(back.step(1, reference: today), _cycle(25));
    });

    test('stepping several cycles back wraps the year', () {
      final back = _cycle(25).step(-12, reference: today);
      final range = back.range(reference: today);
      expect(range.start, DateTime(2025, 11, 25));
      expect(range.end, DateTime(2025, 12, 25));
    });

    test('an earlier cycle keeps its days when the calendar moves on', () {
      final back = _cycle(25).step(-1, reference: today);
      final later = DateTime(2027, 3, 1);
      expect(back.range(reference: later).start, DateTime(2026, 10, 23));
    });

    test('previous is the cycle before the one shown', () {
      final previous = _cycle(25).previous(reference: today)!;
      expect(previous.start, DateTime(2026, 10, 23));
      expect(previous.end, DateTime(2026, 11, 25));
      final earlier = _cycle(25).step(-1, reference: today);
      final before = earlier.previous(reference: today)!;
      expect(before.start, DateTime(2026, 9, 25));
      expect(before.end, DateTime(2026, 10, 23));
    });

    test('toStored names today cycle and spells out an earlier one', () {
      expect(_cycle(25).toStored(), (preset: 'payCycle', from: null, to: null));
      expect(_cycle(25).step(-1, reference: today).toStored(), (
        preset: null,
        from: '2026-10-23',
        to: '2026-11-24',
      ));
    });

    test('equal cycles compare equal and print their payday', () {
      expect(_cycle(25), _cycle(25));
      expect(_cycle(25).hashCode, _cycle(25).hashCode);
      expect(_cycle(25), isNot(_cycle(20)));
      expect(_cycle(25).toString(), contains('25'));
      expect(
        _cycle(25).step(-1, reference: today).toString(),
        contains('2026-10-23..2026-11-24'),
      );
    });
  });

  group('pay cycle persistence', () {
    test('the stored name reads back as today cycle', () {
      expect(
        PeriodSelection.fromStored(preset: 'payCycle', payday: 25),
        _cycle(25),
      );
    });

    test('the name without a payday setting is unusable', () {
      expect(PeriodSelection.fromStored(preset: 'payCycle'), isNull);
    });

    test('stored days that make a cycle of the payday read as one', () {
      final stored = _cycle(25).step(-1, reference: today).toStored();
      expect(
        PeriodSelection.fromStored(
          preset: stored.preset,
          from: stored.from,
          to: stored.to,
          payday: 25,
        ),
        _cycle(25).step(-1, reference: today),
      );
    });

    test('stored days from another payday stay a plain range', () {
      final read = PeriodSelection.fromStored(
        from: '2026-10-23',
        to: '2026-11-24',
        payday: 20,
      );
      expect(read, isA<CustomPeriod>());
    });

    test('stored days that stop short of the payday stay a plain range', () {
      final read = PeriodSelection.fromStored(
        from: '2026-11-25',
        to: '2026-12-10',
        payday: 25,
      );
      expect(read, isA<CustomPeriod>());
    });
  });
}
