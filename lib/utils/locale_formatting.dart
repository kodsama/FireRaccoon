import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../providers/locale_provider.dart';

/// Locale-aware formatting for numbers, currency, and dates.
///
/// Numbers and dates carry their own locale because the conventions are chosen
/// separately from the interface language: reading the app in English while
/// writing amounts the French way and dates the American way is a combination
/// no single locale expresses.
class LocaleFormatting {
  /// One locale for everything, which is what a caller wants when it has no
  /// preference to honour.
  LocaleFormatting(Locale locale) : numberLocale = locale, dateLocale = locale;

  LocaleFormatting.split({
    required this.numberLocale,
    required this.dateLocale,
  });

  final Locale numberLocale;
  final Locale dateLocale;

  // ICU pattern parsing is expensive (notably on web); formatters are cached
  // per instance, which is safe because localeFormattingProvider creates one
  // instance per pair of locales and formatting happens on the UI thread.
  final Map<int, NumberFormat> _decimalFormats = {};
  final Map<String, DateFormat> _dateFormats = {};

  String get _numberTag => numberLocale.toString();
  String get _dateTag => dateLocale.toString();

  NumberFormat _decimal({required int decimalDigits}) {
    return _decimalFormats.putIfAbsent(decimalDigits, () {
      return NumberFormat.decimalPatternDigits(
        locale: _numberTag,
        decimalDigits: decimalDigits,
      );
    });
  }

  DateFormat _date(String key, DateFormat Function() create) =>
      _dateFormats.putIfAbsent(key, create);

  /// A short figure for a chart axis, such as 12K, in the number locale.
  String formatCompactNumber(double value) =>
      (_compact ??= NumberFormat.compact(locale: _numberTag)).format(value);

  NumberFormat? _compact;

  String formatNumber(double value, {int decimalDigits = 2}) {
    return _decimal(decimalDigits: decimalDigits).format(value);
  }

  String formatPercent(double value, {int decimalDigits = 1}) {
    return _decimal(decimalDigits: decimalDigits).format(value);
  }

  /// Separates an alphabetic symbol from the amount it prefixes.
  ///
  /// `kr16,880.00` runs together and reads as one token, so a symbol made of
  /// letters takes a space. A punctuation symbol needs none and is worse with
  /// one: nobody writes `€ 12.00`.
  static String _symbolGap(String symbol) =>
      _endsInALetter.hasMatch(symbol) ? ' ' : '';

  static final _endsInALetter = RegExp(r'\p{L}$', unicode: true);

  /// Formats a monetary amount with the given symbol prefix (app convention).
  String formatMoney(double amount, String symbol, {int decimalDigits = 2}) {
    final formatted = formatNumber(amount.abs(), decimalDigits: decimalDigits);
    final sign = amount < 0 ? '-' : '';
    return '$sign$symbol${_symbolGap(symbol)}$formatted';
  }

  String formatSignedMoney(
    double amount,
    String symbol, {
    int decimalDigits = 2,
  }) {
    final sign = amount >= 0 ? '+' : '-';
    final formatted = formatNumber(amount.abs(), decimalDigits: decimalDigits);
    return '$sign$symbol${_symbolGap(symbol)}$formatted';
  }

  String formatMonth(DateTime date) {
    return _date('MMMM', () => DateFormat.MMMM(_dateTag)).format(date);
  }

  String formatShortMonth(DateTime date) {
    return _date('MMM', () => DateFormat.MMM(_dateTag)).format(date);
  }

  /// A month and its year in short, for axis labels that cross a year.
  String formatShortMonthYear(DateTime date) {
    return _date('yMMM', () => DateFormat.yMMM(_dateTag)).format(date);
  }

  String formatMonthYear(DateTime date) {
    return _date('yMMMM', () => DateFormat.yMMMM(_dateTag)).format(date);
  }

  /// The name of a `DateTime.monday`-style weekday.
  ///
  /// Any week will do: 5 January 2026 was a Monday, so adding the weekday
  /// number lands on that weekday without a calendar lookup.
  String formatWeekdayName(int weekday) {
    return _date(
      'EEEE',
      () => DateFormat.EEEE(_dateTag),
    ).format(DateTime(2026, 1, 4 + weekday));
  }

  /// A day and its month, for lists of dates inside one season.
  String formatDayMonth(DateTime date) {
    return _date('MMMd', () => DateFormat.MMMd(_dateTag)).format(date);
  }

  String formatMediumDate(DateTime date) {
    return _date('yMMMd', () => DateFormat.yMMMd(_dateTag)).format(date);
  }

  String formatDateTime(DateTime date) {
    return _date(
      'yMMMd_jm',
      () => DateFormat.yMMMd(_dateTag).add_jm(),
    ).format(date);
  }

  String formatClockTime(DateTime date) {
    return _date('Hm', () => DateFormat.Hm(_dateTag)).format(date);
  }

  String formatIsoDate(DateTime date) {
    return _date(
      'yyyy-MM-dd',
      () => DateFormat('yyyy-MM-dd', _dateTag),
    ).format(date);
  }

  String formatDateRange(
    DateTime? from,
    DateTime? to, {
    required String ellipsis,
    required String separator,
  }) {
    final fromLabel = from != null ? formatIsoDate(from) : ellipsis;
    final toLabel = to != null ? formatIsoDate(to) : ellipsis;
    return '$fromLabel $separator $toLabel';
  }
}

final localeFormattingProvider = Provider<LocaleFormatting>((ref) {
  return LocaleFormatting.split(
    numberLocale: ref.watch(effectiveNumberLocaleProvider),
    dateLocale: ref.watch(effectiveDateLocaleProvider),
  );
});
