import 'package:clock/clock.dart';

import 'fun_mode.dart';

/// Picks the active fun mode: explicit user choice wins over seasonal defaults.
class FunModeResolver {
  const FunModeResolver._();

  static FunMode resolve(FunMode userMode, [DateTime? now]) {
    if (userMode != FunMode.none) return userMode;

    final date = now ?? clock.now();
    return _seasonal(DateTime.utc(date.year, date.month, date.day));
  }

  /// Anonymous Gregorian algorithm (Meeus/Jones/Butcher).
  static DateTime easterSunday(int year) {
    final a = year % 19;
    final b = year ~/ 100;
    final c = year % 100;
    final d = b ~/ 4;
    final e = b % 4;
    final f = (b + 8) ~/ 25;
    final g = (b - f + 1) ~/ 3;
    final h = (19 * a + b - d - g + 15) % 30;
    final i = c ~/ 4;
    final k = c % 4;
    final l = (32 + 2 * e + 2 * i - h - k) % 7;
    final m = (a + 11 * h + 22 * l) ~/ 451;
    final month = (h + l - 7 * m + 114) ~/ 31;
    final day = (h + l - 7 * m + 114) % 31 + 1;
    return DateTime.utc(year, month, day);
  }

  /// Midsummer Eve is the Friday that falls on 19 to 25 June.
  static DateTime midsummerEve(int year) {
    final june19 = DateTime.utc(year, 6, 19);
    return june19.add(Duration(days: (DateTime.friday - june19.weekday) % 7));
  }

  /// Windows are checked in order and the first match wins. Specific days and
  /// Easter sit above the month-long windows they fall inside, and Christmas
  /// is last so New Year's Eve belongs to New Year.
  static FunMode _seasonal(DateTime day) {
    final easter = easterSunday(day.year);
    final midsummer = midsummerEve(day.year);

    if (_isDay(day, 12, 31) || _isDay(day, 1, 1)) return FunMode.newYear;
    if (_within(
      day,
      easter.subtract(const Duration(days: 2)),
      easter.add(const Duration(days: 1)),
    )) {
      return FunMode.easter;
    }
    if (_within(day, midsummer, midsummer.add(const Duration(days: 2)))) {
      return FunMode.midsummer;
    }
    if (_within(
      day,
      DateTime.utc(day.year, 2, 11),
      DateTime.utc(day.year, 2, 17),
    )) {
      return FunMode.valentine;
    }
    if (day.month == 2) return FunMode.semla;
    if (_isDay(day, 3, 25)) return FunMode.waffle;
    if (_isDay(day, 4, 22)) return FunMode.earthDay;
    if (_isDay(day, 4, 30)) return FunMode.valborg;
    if (_isDay(day, 6, 6)) return FunMode.nationalDay;
    if (day.month == 6) return FunMode.pride;
    if (day.month == 8) return FunMode.kraftskiva;
    if (day.month == 9) return FunMode.autumn;
    if (_isDay(day, 10, 4)) return FunMode.cinnamonBun;
    if (_within(
      day,
      DateTime.utc(day.year, 10, 25),
      DateTime.utc(day.year, 10, 31),
    )) {
      return FunMode.halloween;
    }
    if (day.month == 12) return FunMode.christmas;
    return FunMode.none;
  }

  static bool _isDay(DateTime day, int month, int dayOfMonth) =>
      day.month == month && day.day == dayOfMonth;

  static bool _within(DateTime day, DateTime first, DateTime last) =>
      !day.isBefore(first) && !day.isAfter(last);
}
