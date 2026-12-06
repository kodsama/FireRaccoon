import 'package:fireraccoon/utils/jar_projection.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 12, 5);

PiggyBank _jar({
  String id = 'jar',
  double target = 4000,
  double saved = 1000,
  DateTime? start,
  DateTime? targetDate,
}) {
  return PiggyBank(
    id: id,
    name: 'Jar $id',
    targetAmount: target,
    currentAmount: saved,
    currencyCode: 'EUR',
    currencySymbol: '€',
    startDate: start ?? DateTime(2026, 1, 5),
    targetDate: targetDate,
  );
}

PiggyBankEvent _move(DateTime date, double amount) =>
    PiggyBankEvent(createdAt: date, amount: amount);

void main() {
  group('jarProjection', () {
    test('recent net moves set the pace and the filled month', () {
      final result = jarProjection(
        jar: _jar(),
        events: [
          _move(DateTime(2026, 9, 10), 500),
          _move(DateTime(2026, 11, 1), 400),
        ],
        now: _now,
      );

      // 900 over three months is 300 a month; 3000 left takes ten months.
      expect(result.monthlyPace, 300);
      expect(result.filledMonth, DateTime(2027, 10));
    });

    test('moves older than the pace window are ignored', () {
      final result = jarProjection(
        jar: _jar(),
        events: [_move(DateTime(2026, 1, 20), 5000)],
        now: _now,
      );

      // No recent moves, so pace is the average since the jar opened.
      expect(result.monthlyPace, closeTo(91.14, 0.01));
      expect(result.filledMonth, DateTime(2029, 9));
    });

    test(
      'net withdrawals in the window fall back to the average since start',
      () {
        final result = jarProjection(
          jar: _jar(),
          events: [_move(DateTime(2026, 11, 1), -200)],
          now: _now,
        );

        expect(result.monthlyPace, closeTo(91.14, 0.01));
        expect(result.filledMonth, DateTime(2029, 9));
      },
    );

    test('a jar with no money in it falls back to its target date', () {
      final result = jarProjection(
        jar: _jar(saved: 0, targetDate: DateTime(2027, 3, 15)),
        events: const [],
        now: _now,
      );

      expect(result.monthlyPace, isNull);
      expect(result.filledMonth, DateTime(2027, 3));
    });

    test('no pace and no target date gives no projection', () {
      final result = jarProjection(
        jar: _jar(saved: 0),
        events: const [],
        now: _now,
      );

      expect(result.filledMonth, isNull);
      expect(result.monthlyPace, isNull);
    });

    test('a full jar has no filled month still to come', () {
      final result = jarProjection(
        jar: _jar(saved: 4000),
        events: [_move(DateTime(2026, 11, 1), 400)],
        now: _now,
      );

      expect(result.filledMonth, isNull);
      expect(result.monthlyPace, isNotNull);
    });
  });

  group('jarNearestFull', () {
    test('picks the open jar with the highest share and skips full ones', () {
      final nearest = jarNearestFull([
        _jar(id: 'half', target: 4000, saved: 2000),
        _jar(id: 'full', target: 1000, saved: 1000),
        _jar(id: 'close', target: 60000, saved: 52000),
      ], _now);

      expect(nearest?.jar.id, 'close');
      expect(nearest?.percent, 87);
    });

    test('counts the months left at the average pace', () {
      final nearest = jarNearestFull([
        _jar(id: 'close', target: 60000, saved: 52000),
      ], _now);

      final pace = nearest!.monthlyPace;
      expect(nearest.months, (8000 / pace).ceil());
    });

    test(
      'ignores jars with no money yet, and returns null when none is left',
      () {
        expect(jarNearestFull([_jar(id: 'empty', saved: 0)], _now), isNull);
      },
    );
  });

  group('jarGoalPlan', () {
    // 4000 target, 1000 saved, due 2027-03-05: 3000 over 90 days, ~1015 a month.
    final due = DateTime(2027, 3, 5);
    JarGoalPlan plan(double moved, {DateTime? targetDate}) => jarGoalPlan(
      jar: _jar(targetDate: targetDate ?? due),
      events: [_move(DateTime(2026, 11, 1), moved)],
      now: _now,
    );

    test('needed per month spreads what is left over the months to go', () {
      expect(plan(0).neededMonthly, closeTo(3000 / (90 / 30.4375), 0.001));
    });

    test('actual is the last three months of moves averaged', () {
      final result = jarGoalPlan(
        jar: _jar(targetDate: due),
        events: [
          _move(DateTime(2026, 9, 10), 600),
          _move(DateTime(2026, 11, 1), -300),
          _move(DateTime(2026, 5, 1), 9000),
        ],
        now: _now,
      );
      expect(result.actualMonthly, 100);
    });

    test('behind below 95 percent of the need', () {
      expect(plan(2800).status, JarGoalStatus.behind);
    });

    test('on track from 95 percent of the need up to 125 percent', () {
      expect(plan(3000).status, JarGoalStatus.onTrack);
      expect(plan(3600).status, JarGoalStatus.onTrack);
    });

    test('ahead at 125 percent of the need or more', () {
      expect(plan(4000).status, JarGoalStatus.ahead);
    });

    test('zero contributions is behind with a zero pace', () {
      final result = jarGoalPlan(
        jar: _jar(targetDate: due),
        events: [],
        now: _now,
      );
      expect(result.status, JarGoalStatus.behind);
      expect(result.actualMonthly, 0);
    });

    test('net withdrawals never make the pace negative', () {
      expect(plan(-500).actualMonthly, 0);
    });

    test('a target date in the past is passed with no monthly need', () {
      final result = plan(900, targetDate: DateTime(2026, 12, 4));
      expect(result.status, JarGoalStatus.passed);
      expect(result.neededMonthly, isNull);
    });

    test('a target date today still counts as a month to save', () {
      expect(plan(0, targetDate: DateTime(2026, 12, 5)).neededMonthly, 3000);
    });

    test('a full jar is full whatever its date', () {
      final result = jarGoalPlan(
        jar: _jar(saved: 4000, targetDate: DateTime(2026, 1, 1)),
        events: [],
        now: _now,
      );
      expect(result.status, JarGoalStatus.full);
    });

    test('no target date gives no monthly need', () {
      final result = jarGoalPlan(jar: _jar(), events: [], now: _now);
      expect(result.status, JarGoalStatus.noDate);
      expect(result.neededMonthly, isNull);
    });
  });
}
