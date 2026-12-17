import '../models/account_prognosis.dart';
import '../services/recurrence_scheduler.dart';

/// How far ahead the dashboard looks for an account running short.
const int kCashForecastDays = 45;

/// One dated movement on an account, with the balance it leaves.
class CashMovement {
  final DateTime date;
  final String description;
  final double amount;
  final PrognosisEventSource source;
  final double balanceAfter;

  const CashMovement({
    required this.date,
    required this.description,
    required this.amount,
    required this.source,
    required this.balanceAfter,
  });
}

/// One account's balance over the days ahead: where it starts, what is dated
/// to move it, and how low it gets.
class CashForecast {
  final String accountId;
  final String accountName;
  final String currencySymbol;
  final double currentBalance;

  /// Today: the day [currentBalance] stands for.
  final DateTime start;

  /// Soonest first. Only what the forecast counts: a projection the user
  /// chose to leave out of the balance stays out here too.
  final List<CashMovement> movements;

  /// The lowest balance at the end of a day, today included, and the first
  /// day it is reached.
  final double lowBalance;
  final DateTime lowDate;

  const CashForecast({
    required this.accountId,
    required this.accountName,
    required this.currencySymbol,
    required this.currentBalance,
    required this.start,
    required this.movements,
    required this.lowBalance,
    required this.lowDate,
  });

  /// What has to move in so the balance never ends a day under [floor];
  /// null when it never does.
  TopUpNeed? topUp({double floor = 0}) {
    // Under a cent short is rounding, not a shortfall.
    if (lowBalance > floor - 0.005) return null;
    return TopUpNeed(
      forecast: this,
      amount: floor - lowBalance,
      shortOn: _firstDayUnder(floor),
      causes: [
        for (final movement in movements)
          if (movement.amount < 0 && !movement.date.isAfter(lowDate)) movement,
      ],
      nextInflow: movements
          .where((m) => m.amount > 0 && m.date.isAfter(lowDate))
          .firstOrNull,
    );
  }

  DateTime _firstDayUnder(double floor) {
    if (currentBalance < floor) return start;
    // Later movements of a day overwrite earlier ones, leaving its end.
    final endOfDay = {
      for (final movement in movements) movement.date: movement.balanceAfter,
    };
    for (final MapEntry(key: day, value: balance) in endOfDay.entries) {
      if (balance < floor) return day;
    }
    return lowDate;
  }
}

/// An account the forecast takes under the floor, and what fixes it.
class TopUpNeed {
  final CashForecast forecast;

  /// What to move in to keep the lowest day at the floor.
  final double amount;

  /// The first day the balance ends under the floor: the money has to be
  /// there before that day's payments leave. Today when it already is.
  final DateTime shortOn;

  /// The payments out, soonest first, up to the lowest day.
  final List<CashMovement> causes;

  /// The first money dated in after the lowest day, which the account is
  /// waiting on; null when none is dated inside the forecast.
  final CashMovement? nextInflow;

  const TopUpNeed({
    required this.forecast,
    required this.amount,
    required this.shortOn,
    required this.causes,
    required this.nextInflow,
  });
}

/// The next [days] of each account in [accountIds] the [prognosis] holds,
/// in the order the prognosis lists them.
List<CashForecast> cashForecasts(
  AccountPrognosisResult prognosis, {
  required Set<String> accountIds,
  required DateTime reference,
  int days = kCashForecastDays,
}) {
  final today = prognosisStartOfDay(reference);
  final end = DateTime(today.year, today.month, today.day + days);
  return [
    for (final account in prognosis.accounts)
      if (accountIds.contains(account.accountId))
        _forecastFor(account, today: today, end: end),
  ];
}

CashForecast _forecastFor(
  AccountPrognosis account, {
  required DateTime today,
  required DateTime end,
}) {
  final events = [
    for (final event in account.events)
      if (event.counted &&
          event.expectedDelta != 0 &&
          !prognosisStartOfDay(event.date).isBefore(today) &&
          !prognosisStartOfDay(event.date).isAfter(end))
        event,
  ]..sort((a, b) => a.date.compareTo(b.date));

  var balance = account.currentBalance;
  var low = balance;
  var lowDate = today;
  final movements = <CashMovement>[];
  for (var i = 0; i < events.length; i++) {
    final event = events[i];
    final day = prognosisStartOfDay(event.date);
    balance += event.expectedDelta;
    movements.add(
      CashMovement(
        date: day,
        description: event.description,
        amount: event.expectedDelta,
        source: event.source,
        balanceAfter: balance,
      ),
    );
    final lastOfDay =
        i == events.length - 1 ||
        prognosisStartOfDay(events[i + 1].date) != day;
    if (lastOfDay && balance < low) {
      low = balance;
      lowDate = day;
    }
  }
  return CashForecast(
    accountId: account.accountId,
    accountName: account.accountName,
    currencySymbol: account.currencySymbol,
    currentBalance: account.currentBalance,
    start: today,
    movements: movements,
    lowBalance: low,
    lowDate: lowDate,
  );
}
