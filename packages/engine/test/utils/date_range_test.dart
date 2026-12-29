import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

void main() {
  group('calendar day arithmetic', () {
    // The clocks change in Europe/Stockholm on 2026-03-29, so a day added as a
    // Duration from the 28th lands on the 30th at 01:00 rather than midnight.
    test('addCalendarDays keeps midnight across a clock change', () {
      expect(addCalendarDays(DateTime(2026, 3, 28), 2), DateTime(2026, 3, 30));
      expect(addCalendarDays(DateTime(2026, 3, 30), -2), DateTime(2026, 3, 28));
      expect(
        addCalendarDays(DateTime(2026, 3, 28, 15), 1),
        DateTime(2026, 3, 29),
      );
    });

    test('calendarDaysBetween counts dates, not hours', () {
      expect(
        calendarDaysBetween(DateTime(2026, 3, 1), DateTime(2026, 4, 1)),
        31,
      );
      expect(
        calendarDaysBetween(DateTime(2026, 4, 1), DateTime(2026, 3, 1)),
        -31,
      );
      expect(
        calendarDaysBetween(DateTime(2026, 3, 1, 9), DateTime(2026, 3, 1, 21)),
        0,
      );
    });
  });
}
