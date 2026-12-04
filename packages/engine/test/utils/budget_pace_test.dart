import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

final _december = DateRangeBounds(
  start: DateTime(2026, 12, 1),
  end: DateTime(2027, 1, 1),
);

void main() {
  test('early in the month there is no landing to project', () {
    final pace = budgetPace(
      spent: 860,
      limit: 2500,
      range: _december,
      now: DateTime(2026, 12, 3, 18),
    );
    expect(pace.elapsed, closeTo(2 / 31, 1e-9));
    expect(pace.projected, isNull);
    expect(pace.daysLeft, 29);
    expect(pace.status, BudgetPaceStatus.onTrack);
  });

  test('spending ahead of time is flagged before the limit is reached', () {
    final pace = budgetPace(
      spent: 1500,
      limit: 2500,
      range: _december,
      now: DateTime(2026, 12, 11),
    );
    expect(pace.projected, closeTo(1500 / (10 / 31), 1e-6));
    expect(pace.status, BudgetPaceStatus.ahead);
  });

  test('on pace stays on track, over the limit is over', () {
    final mid = DateTime(2026, 12, 16);
    expect(
      budgetPace(spent: 1000, limit: 2500, range: _december, now: mid).status,
      BudgetPaceStatus.onTrack,
    );
    expect(
      budgetPace(spent: 2600, limit: 2500, range: _december, now: mid).status,
      BudgetPaceStatus.over,
    );
  });

  test('a period that is over projects nothing and has no days left', () {
    final pace = budgetPace(
      spent: 2000,
      limit: 2500,
      range: _december,
      now: DateTime(2027, 2, 1),
    );
    expect(pace.elapsed, isNull);
    expect(pace.projected, isNull);
    expect(pace.daysLeft, 0);
  });

  test('a period still to come has no pace, only its figures', () {
    final pace = budgetPace(
      spent: 0,
      limit: 2500,
      range: _december,
      now: DateTime(2026, 11, 20),
    );
    expect(pace.elapsed, isNull);
    expect(pace.projected, isNull);
    expect(pace.daysLeft, 0);
    expect(pace.status, BudgetPaceStatus.onTrack);
  });

  test('an open-ended range has no pace, only over or not', () {
    final pace = budgetPace(
      spent: 30,
      limit: 20,
      range: const DateRangeBounds(),
      now: DateTime(2026, 12, 3),
    );
    expect(pace.elapsed, isNull);
    expect(pace.status, BudgetPaceStatus.over);
    expect(
      budgetPace(
        spent: 10,
        limit: 20,
        range: const DateRangeBounds(),
        now: DateTime(2026, 12, 3),
      ).status,
      BudgetPaceStatus.onTrack,
    );
  });

  test('a one-day range counts as fully gone', () {
    final day = DateTime(2026, 12, 3);
    final pace = budgetPace(
      spent: 5,
      limit: 10,
      range: DateRangeBounds(
        start: day,
        end: day.add(const Duration(hours: 1)),
      ),
      now: day,
    );
    expect(pace.elapsed, 1);
  });
}
