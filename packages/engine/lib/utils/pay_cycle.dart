/// The range a pay cycle covers: inclusive start, exclusive end.
typedef PayCycleRange = ({DateTime start, DateTime end});

/// The day a cycle begins in [month] of [year].
///
/// A [payday] past the end of a short month falls on the month's last day.
/// Swedish salaries are paid the last banking day before a weekend payday, so
/// a payday on a Saturday or Sunday starts the cycle on the Friday before.
DateTime payCycleStart(int year, int month, int payday) {
  final lastDay = DateTime(year, month + 1, 0).day;
  final nominal = DateTime(year, month, payday < lastDay ? payday : lastDay);
  return switch (nominal.weekday) {
    DateTime.saturday => DateTime(nominal.year, nominal.month, nominal.day - 1),
    DateTime.sunday => DateTime(nominal.year, nominal.month, nominal.day - 2),
    _ => nominal,
  };
}

/// The cycle that holds [day]. A cycle runs from one start to the day before
/// the next, so the cycles of consecutive months tile the calendar.
PayCycleRange payCycleContaining(DateTime day, int payday) {
  final date = DateTime(day.year, day.month, day.day);
  // Next month first: a payday shifted back across a month end (the 1st on a
  // weekend) starts that cycle in this month. The previous month always holds
  // the day otherwise, so it needs no check of its own.
  var offset = 1;
  while (offset > -1 &&
      date.isBefore(payCycleStart(date.year, date.month + offset, payday))) {
    offset--;
  }
  return (
    start: payCycleStart(date.year, date.month + offset, payday),
    end: payCycleStart(date.year, date.month + offset + 1, payday),
  );
}
