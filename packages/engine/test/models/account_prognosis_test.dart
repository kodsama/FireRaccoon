import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

void main() {
  const snapshot = PrognosisBalanceSnapshot(
    expected: 1000,
    pessimistic: 900,
    optimistic: 1100,
  );

  group('PrognosisBalanceSnapshot', () {
    test('min and max alias pessimistic and optimistic', () {
      expect(snapshot.min, 900);
      expect(snapshot.max, 1100);
    });
  });

  group('PrognosisBalancePoint', () {
    test('min and max alias pessimistic and optimistic', () {
      final point = PrognosisBalancePoint(
        date: DateTime(2026, 7, 31),
        expected: 1000,
        pessimistic: 900,
        optimistic: 1100,
      );

      expect(point.min, 900);
      expect(point.max, 1100);
    });
  });

  group('PrognosisEvent', () {
    test('deltaForScenario picks the matching band', () {
      final event = PrognosisEvent(
        date: DateTime(2026, 7, 15),
        accountId: '1',
        expectedDelta: -100,
        pessimisticDelta: -120,
        optimisticDelta: -80,
        description: 'Rent',
        source: PrognosisEventSource.recurrence,
      );

      expect(event.deltaForScenario(PrognosisScenario.expected), -100);
      expect(event.deltaForScenario(PrognosisScenario.min), -120);
      expect(event.deltaForScenario(PrognosisScenario.max), -80);
    });
  });

  group('PrognosisMilestoneX', () {
    test('monthsAhead and display order', () {
      expect(PrognosisMilestone.endOfMonth.monthsAhead, 0);
      expect(PrognosisMilestone.endOfNextMonth.monthsAhead, 1);
      expect(PrognosisMilestone.threeMonths.monthsAhead, 3);
      expect(PrognosisMilestone.sixMonths.monthsAhead, 6);
      expect(PrognosisMilestone.oneYear.monthsAhead, 12);
      expect(prognosisDisplayMilestones, PrognosisMilestoneX.displayOrder);
    });
  });

  group('PrognosisHorizonX', () {
    test('only the picked date needs one', () {
      expect(PrognosisHorizon.customDate.needsDate, isTrue);
      for (final horizon in PrognosisHorizon.values.where(
        (value) => value != PrognosisHorizon.customDate,
      )) {
        expect(horizon.needsDate, isFalse, reason: horizon.name);
      }
    });
  });

  group('prognosisHorizonEnd', () {
    test('returns last day of target month', () {
      final end = prognosisHorizonEnd(
        DateTime(2026, 7, 7),
        PrognosisHorizon.endOfMonth,
      );
      expect(end, DateTime(2026, 7, 31));

      final next = prognosisHorizonEnd(
        DateTime(2026, 7, 7),
        PrognosisHorizon.endOfNextMonth,
      );
      expect(next, DateTime(2026, 8, 31));

      final ten = prognosisHorizonEnd(
        DateTime(2026, 7, 7),
        PrognosisHorizon.tenYears,
      );
      expect(ten, DateTime(2036, 7, 31));
    });

    test('two weeks counts days, and crosses the month with them', () {
      expect(
        prognosisHorizonEnd(DateTime(2026, 7, 7), PrognosisHorizon.twoWeeks),
        DateTime(2026, 7, 21),
      );
      expect(
        prognosisHorizonEnd(DateTime(2026, 7, 25), PrognosisHorizon.twoWeeks),
        DateTime(2026, 8, 8),
      );
    });

    test('a month and a half lands on the 15th of next month', () {
      expect(
        prognosisHorizonEnd(
          DateTime(2026, 7, 7),
          PrognosisHorizon.midNextMonth,
        ),
        DateTime(2026, 8, 15),
      );
      expect(
        prognosisHorizonEnd(
          DateTime(2026, 12, 31),
          PrognosisHorizon.midNextMonth,
        ),
        DateTime(2027, 1, 15),
      );
    });

    test('a picked date is the end, and a stale one holds at today', () {
      expect(
        prognosisHorizonEnd(
          DateTime(2026, 7, 7),
          PrognosisHorizon.customDate,
          customDate: DateTime(2026, 9, 3),
        ),
        DateTime(2026, 9, 3),
      );

      // A date picked last month is still stored when the month turns. It
      // would leave nothing ahead to forecast, so the forecast stops today
      // rather than starting after it has ended.
      expect(
        prognosisHorizonEnd(
          DateTime(2026, 7, 7),
          PrognosisHorizon.customDate,
          customDate: DateTime(2026, 6, 3),
        ),
        DateTime(2026, 7, 7),
      );

      expect(
        prognosisHorizonEnd(DateTime(2026, 7, 7), PrognosisHorizon.customDate),
        DateTime(2026, 7, 31),
      );
    });
  });

  group('prognosisMilestoneDate', () {
    test('maps milestones to horizon end dates', () {
      final threeMonths = prognosisMilestoneDate(
        DateTime(2026, 7, 7),
        PrognosisMilestone.threeMonths,
      );
      expect(threeMonths, DateTime(2026, 10, 31));
    });
  });

  group('AccountPrognosis', () {
    test('milestone falls back to endOfMonth', () {
      const prognosis = AccountPrognosis(
        accountId: '1',
        accountName: 'Checking',
        accountType: 'asset',
        currencySymbol: '€',
        currentBalance: 1000,
        endOfMonth: snapshot,
        endOfNextMonth: snapshot,
        milestones: {},
        showWarning: false,
        events: [],
        timeline: [],
      );

      expect(prognosis.milestone(PrognosisMilestone.sixMonths), snapshot);
      expect(prognosis.hasNegativeRisk, isFalse);
      expect(prognosis.projectedEndOfMonth, 1000);
      expect(prognosis.delta, 0);
      expect(prognosis.forwardSparkline, isEmpty);
    });

    test('tracks negative risk and sparkline', () {
      final prognosis = AccountPrognosis(
        accountId: '1',
        accountName: 'Checking',
        accountType: 'asset',
        currencySymbol: '€',
        currentBalance: 1000,
        endOfMonth: snapshot,
        endOfNextMonth: snapshot,
        milestones: {PrognosisMilestone.oneYear: snapshot},
        showWarning: true,
        firstNegativeDate: DateTime(2026, 7, 20),
        events: [],
        timeline: [
          PrognosisBalancePoint(
            date: DateTime(2026, 7, 20),
            expected: 900,
            pessimistic: 800,
            optimistic: 950,
          ),
        ],
      );

      expect(prognosis.hasNegativeRisk, isTrue);
      expect(prognosis.milestone(PrognosisMilestone.oneYear), snapshot);
      expect(prognosis.forwardSparkline, [900]);
    });
  });

  group('AccountPrognosis.snapshotOn', () {
    AccountPrognosis withTimeline(List<PrognosisBalancePoint> timeline) =>
        AccountPrognosis(
          accountId: '1',
          accountName: 'Checking',
          accountType: 'asset',
          currencySymbol: '€',
          currentBalance: 1000,
          endOfMonth: snapshot,
          endOfNextMonth: snapshot,
          milestones: const {},
          showWarning: false,
          events: const [],
          timeline: timeline,
        );

    PrognosisBalancePoint point(DateTime date, double expected) =>
        PrognosisBalancePoint(
          date: date,
          expected: expected,
          pessimistic: expected - 10,
          optimistic: expected + 10,
        );

    test('answers the last point on or before the date', () {
      final prognosis = withTimeline([
        point(DateTime(2026, 7, 1), 100),
        point(DateTime(2026, 7, 10), 200),
        point(DateTime(2026, 7, 20), 300),
      ]);

      expect(prognosis.snapshotOn(DateTime(2026, 6, 30)).expected, 1000);
      expect(prognosis.snapshotOn(DateTime(2026, 7, 1)).expected, 100);
      expect(prognosis.snapshotOn(DateTime(2026, 7, 9, 23)).expected, 100);
      expect(prognosis.snapshotOn(DateTime(2026, 7, 10, 15)).expected, 200);
      expect(prognosis.snapshotOn(DateTime(2026, 7, 20)).expected, 300);
      expect(prognosis.snapshotOn(DateTime(2026, 8, 5)).expected, 300);
      expect(prognosis.snapshotOn(DateTime(2026, 7, 10)).pessimistic, 190);
    });

    test('a single point and an empty timeline both answer', () {
      final single = withTimeline([point(DateTime(2026, 7, 1), 100)]);
      expect(single.snapshotOn(DateTime(2026, 6, 1)).expected, 1000);
      expect(single.snapshotOn(DateTime(2026, 7, 1)).expected, 100);
      expect(single.snapshotOn(DateTime(2026, 9, 1)).expected, 100);

      final empty = withTimeline(const []);
      expect(empty.snapshotOn(DateTime(2026, 7, 1)).expected, 1000);
    });
  });

  group('PrognosisInclusionOptions', () {
    test('copyWith toggles inclusion flags', () {
      const base = PrognosisInclusionOptions();
      final updated = base.copyWith(
        includeScheduledTransactions: false,
        includeRecurringTransactions: false,
        includeBills: false,
        includeIncome: false,
        includeExpenses: false,
        includeTransfers: false,
        includeCreditCards: false,
        includeLiabilities: false,
      );

      expect(updated.includeScheduledTransactions, isFalse);
      expect(updated.includeRecurringTransactions, isFalse);
      expect(updated.includeBills, isFalse);
      expect(updated.includeIncome, isFalse);
      expect(updated.includeExpenses, isFalse);
      expect(updated.includeTransfers, isFalse);
      expect(updated.includeCreditCards, isFalse);
      expect(updated.includeLiabilities, isFalse);
    });

    test('toJson and fromJson round-trip, missing keys include', () {
      const options = PrognosisInclusionOptions(
        includeBills: false,
        includeTransfers: false,
      );
      final back = PrognosisInclusionOptions.fromJson(options.toJson());
      expect(back.includeBills, isFalse);
      expect(back.includeTransfers, isFalse);
      expect(back.includeIncome, isTrue);

      const leaving = PrognosisInclusionOptions(
        excludedCategories: {'Housing'},
        excludedTags: {'Holiday'},
        excludedWords: 'samarkand',
      );
      final restored = PrognosisInclusionOptions.fromJson(leaving.toJson());
      expect(restored.excludedCategories, {'Housing'});
      expect(restored.excludedTags, {'Holiday'});
      expect(restored.excludedWords, 'samarkand');
      expect(leaving.copyWith(excludedTags: const {}).excludedCategories, {
        'Housing',
      });

      final empty = PrognosisInclusionOptions.fromJson(const {});
      expect(empty.excludedCategories, isEmpty);
      expect(empty.excludedWords, isEmpty);
      expect(
        empty.toJson().values.whereType<bool>().every((included) => included),
        isTrue,
      );
    });

    test('copyWith without args preserves defaults', () {
      const base = PrognosisInclusionOptions(includeBills: false);
      final clone = base.copyWith();
      expect(clone.includeBills, isFalse);
      expect(clone.includeIncome, isTrue);
    });
  });

  group('PrognosisOptions', () {
    test('deprecated includeCreditCardPayments mirrors inclusion flag', () {
      const on = PrognosisOptions(
        inclusion: PrognosisInclusionOptions(includeCreditCards: true),
      );
      const off = PrognosisOptions(
        inclusion: PrognosisInclusionOptions(includeCreditCards: false),
      );

      expect(on.includeCreditCardPayments, isTrue);
      expect(off.includeCreditCardPayments, isFalse);
    });
  });

  group('AccountPrognosisResult', () {
    test('forAccount finds prognosis and deprecated monthEnd alias', () {
      const prognosis = AccountPrognosis(
        accountId: '1',
        accountName: 'Checking',
        accountType: 'asset',
        currencySymbol: '€',
        currentBalance: 1000,
        endOfMonth: snapshot,
        endOfNextMonth: snapshot,
        milestones: {},
        showWarning: false,
        events: [],
        timeline: [],
      );
      final result = AccountPrognosisResult(
        reference: DateTime(2026, 7, 7),
        endOfThisMonth: DateTime(2026, 7, 31),
        endOfNextMonth: DateTime(2026, 8, 31),
        horizonEnd: DateTime(2026, 8, 31),
        horizon: PrognosisHorizon.endOfNextMonth,
        accounts: [prognosis],
      );

      expect(result.forAccount('1'), prognosis);
      expect(result.forAccount('missing'), isNull);
      expect(result.monthEnd, result.endOfThisMonth);
    });
  });

  group('AccountPrognosis.snapshotOn', () {
    AccountPrognosis withTimeline(List<PrognosisBalancePoint> timeline) =>
        AccountPrognosis(
          accountId: '1',
          accountName: 'Checking',
          accountType: 'asset',
          currencySymbol: '€',
          currentBalance: 1000,
          endOfMonth: snapshot,
          endOfNextMonth: snapshot,
          milestones: const {},
          showWarning: false,
          events: const [],
          timeline: timeline,
        );

    PrognosisBalancePoint point(DateTime date, double expected) =>
        PrognosisBalancePoint(
          date: date,
          expected: expected,
          pessimistic: expected - 100,
          optimistic: expected + 100,
        );

    final timeline = [
      point(DateTime(2026, 8, 10), 1100),
      point(DateTime(2026, 8, 20), 1200),
      point(DateTime(2026, 8, 31), 1300),
    ];

    test('answers with the forecast for the day asked about', () {
      expect(
        withTimeline(timeline).snapshotOn(DateTime(2026, 8, 20)).expected,
        1200,
      );
    });

    test('a date between two points takes the earlier one', () {
      // The forecast changes only where an event lands, so the balance on the
      // 15th is the one carried forward from the 10th.
      expect(
        withTimeline(timeline).snapshotOn(DateTime(2026, 8, 15)).expected,
        1100,
      );
    });

    test('a time of day does not move the answer', () {
      // The accounts view asks with the last moment of the chosen day.
      final atEndOfDay = DateTime(2026, 8, 20, 23, 59, 59);
      expect(withTimeline(timeline).snapshotOn(atEndOfDay).expected, 1200);
    });

    test('before the forecast starts the current balance stands', () {
      final before = withTimeline(timeline).snapshotOn(DateTime(2026, 8, 1));
      expect(before.expected, 1000);
      expect(before.pessimistic, 1000);
      expect(before.optimistic, 1000);
    });

    test('past the end of the forecast the last point stands', () {
      expect(
        withTimeline(timeline).snapshotOn(DateTime(2027, 3, 1)).expected,
        1300,
      );
    });

    test('no timeline is the current balance in every band', () {
      final flat = withTimeline(const []).snapshotOn(DateTime(2026, 8, 20));
      expect(flat.expected, 1000);
      expect(flat.pessimistic, 1000);
      expect(flat.optimistic, 1000);
    });

    test('reachesBeyondForecast marks a date the forecast never modelled', () {
      // Past the horizon snapshotOn keeps answering, so the caller has to be
      // told the figure is the last one it had rather than one for that day.
      final prognosis = withTimeline(timeline);
      expect(prognosis.reachesBeyondForecast(DateTime(2026, 8, 31)), isFalse);
      expect(prognosis.reachesBeyondForecast(DateTime(2026, 9, 1)), isTrue);
      expect(
        withTimeline(const []).reachesBeyondForecast(DateTime(2030, 1, 1)),
        isFalse,
      );
    });
  });
}
