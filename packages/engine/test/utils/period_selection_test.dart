import 'package:test/test.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

PeriodSelection _custom(DateTime from, DateTime to) =>
    PeriodSelection.custom(from: from, to: to);

PeriodSelection _preset(DashboardPeriod period) =>
    PeriodSelection.preset(period);

void main() {
  // A Wednesday, so the week runs Monday 16 November to Sunday 22 November and
  // "this week" is still running.
  final reference = DateTime(2026, 11, 18);

  group('construction', () {
    test('a custom range keeps whole days and drops the time of day', () {
      expect(
        _custom(DateTime(2026, 10, 3, 15, 30), DateTime(2026, 10, 9, 8)),
        _custom(DateTime(2026, 10, 3), DateTime(2026, 10, 9)),
      );
    });

    test('a single day is a valid custom range', () {
      final day = _custom(DateTime(2026, 10, 3), DateTime(2026, 10, 3));
      expect(day.range().start, DateTime(2026, 10, 3));
      expect(day.range().end, DateTime(2026, 10, 4));
    });

    test('a range that ends before it starts is refused', () {
      expect(
        () => _custom(DateTime(2026, 10, 9), DateTime(2026, 10, 3)),
        throwsArgumentError,
      );
    });
  });

  group('equality', () {
    test('presets are equal by period', () {
      expect(
        _preset(DashboardPeriod.thisMonth),
        _preset(DashboardPeriod.thisMonth),
      );
      expect(
        _preset(DashboardPeriod.thisMonth).hashCode,
        _preset(DashboardPeriod.thisMonth).hashCode,
      );
      expect(
        _preset(DashboardPeriod.thisMonth),
        isNot(_preset(DashboardPeriod.lastMonth)),
      );
    });

    test('custom ranges are equal by their days', () {
      final a = _custom(DateTime(2026, 10, 1), DateTime(2026, 10, 31));
      final b = _custom(DateTime(2026, 10, 1), DateTime(2026, 10, 31));
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(_custom(DateTime(2026, 10, 1), DateTime(2026, 10, 30))));
    });

    test('a preset and a custom range are never equal', () {
      expect(
        _preset(DashboardPeriod.thisMonth),
        isNot(_custom(DateTime(2026, 11, 1), DateTime(2026, 11, 30))),
      );
      expect(
        _custom(DateTime(2026, 11, 1), DateTime(2026, 11, 30)),
        isNot(_preset(DashboardPeriod.thisMonth)),
      );
    });

    test('toString names the preset or the days', () {
      expect(
        _preset(DashboardPeriod.thisMonth).toString(),
        'PeriodSelection.preset(thisMonth)',
      );
      expect(
        _custom(DateTime(2026, 10, 1), DateTime(2026, 10, 31)).toString(),
        'PeriodSelection.custom(2026-10-01..2026-10-31)',
      );
    });
  });

  group('range and previous', () {
    test('a preset resolves as the dashboard period does', () {
      final range = _preset(DashboardPeriod.thisMonth)
          .range(reference: reference);
      expect(range.start, DateTime(2026, 11, 1));
      expect(range.end, DateTime(2026, 12, 1));
    });

    test('a custom range is inclusive of its last day', () {
      final range = _custom(
        DateTime(2026, 10, 1),
        DateTime(2026, 10, 31),
      ).range();
      expect(range.start, DateTime(2026, 10, 1));
      expect(range.end, DateTime(2026, 11, 1));
    });

    test('the previous period of a preset is the one before it', () {
      final previous = _preset(DashboardPeriod.thisMonth)
          .previous(reference: reference);
      expect(previous?.start, DateTime(2026, 10, 1));
      expect(previous?.end, DateTime(2026, 11, 1));
    });

    test('the previous period of a custom range has the same length', () {
      final previous = _custom(
        DateTime(2026, 11, 1),
        DateTime(2026, 11, 10),
      ).previous(reference: reference);
      expect(previous?.start, DateTime(2026, 10, 22));
      expect(previous?.end, DateTime(2026, 11, 1));
    });

    test('a single day has the day before it as its previous period', () {
      final previous = _custom(
        DateTime(2026, 11, 5),
        DateTime(2026, 11, 5),
      ).previous(reference: reference);
      expect(previous?.start, DateTime(2026, 11, 4));
      expect(previous?.end, DateTime(2026, 11, 5));
    });

    test('all time has no bounds and no previous period', () {
      final all = _preset(DashboardPeriod.all);
      expect(all.range(reference: reference).start, isNull);
      expect(all.range(reference: reference).end, isNull);
      expect(all.previous(reference: reference), isNull);
    });
  });

  group('canStep', () {
    test('all time cannot step, every other period can', () {
      expect(_preset(DashboardPeriod.all).canStep, isFalse);
      expect(_preset(DashboardPeriod.thisMonth).canStep, isTrue);
      expect(_preset(DashboardPeriod.last10Years).canStep, isTrue);
      expect(
        _custom(DateTime(2026, 10, 1), DateTime(2026, 10, 1)).canStep,
        isTrue,
      );
    });
  });

  group('step', () {
    test('a month back is the whole month before, as a custom range', () {
      final october = _custom(DateTime(2026, 10, 1), DateTime(2026, 10, 31));
      final stepped = _preset(DashboardPeriod.thisMonth)
          .step(-1, reference: reference);
      expect(stepped, october);
      expect(stepped, isA<CustomPeriod>());
      expect((stepped as CustomPeriod).wholeUnit, CalendarUnit.month);
      // Last month resolves to the same days at this reference, yet the step
      // keeps October by its name.
      expect(
        _preset(DashboardPeriod.lastMonth).range(reference: reference).start,
        october.range().start,
      );
      expect(stepped, isNot(_preset(DashboardPeriod.lastMonth)));
    });

    test('stepping forward from October lands back on this month', () {
      final october = _custom(DateTime(2026, 10, 1), DateTime(2026, 10, 31));
      expect(
        october.step(1, reference: reference),
        _preset(DashboardPeriod.thisMonth),
      );
    });

    test('two months back is September', () {
      expect(
        _preset(DashboardPeriod.thisMonth).step(-2, reference: reference),
        _custom(DateTime(2026, 9, 1), DateTime(2026, 9, 30)),
      );
    });

    test('several months back is reached in one call', () {
      expect(
        _preset(DashboardPeriod.thisMonth).step(-3, reference: reference),
        _custom(DateTime(2026, 8, 1), DateTime(2026, 8, 31)),
      );
    });

    test('a step of zero keeps the selection', () {
      expect(
        _preset(DashboardPeriod.thisMonth).step(0, reference: reference),
        _preset(DashboardPeriod.thisMonth),
      );
    });

    test('last month steps to September and forward again to this month', () {
      expect(
        _preset(DashboardPeriod.lastMonth).step(-1, reference: reference),
        _custom(DateTime(2026, 9, 1), DateTime(2026, 9, 30)),
      );
      expect(
        _preset(DashboardPeriod.lastMonth).step(1, reference: reference),
        _preset(DashboardPeriod.thisMonth),
      );
    });

    test('a whole month steps by a month, not by its length in days', () {
      final february = _custom(DateTime(2026, 2, 1), DateTime(2026, 2, 28));
      expect(
        february.step(-1, reference: reference),
        _custom(DateTime(2026, 1, 1), DateTime(2026, 1, 31)),
      );
    });

    test('a quarter steps by quarters', () {
      final lastQuarter = _preset(DashboardPeriod.thisQuarter)
          .step(-1, reference: reference);
      expect(lastQuarter, _custom(DateTime(2026, 7, 1), DateTime(2026, 9, 30)));
      expect((lastQuarter as CustomPeriod).wholeUnit, CalendarUnit.quarter);
      expect(
        _preset(DashboardPeriod.thisQuarter).step(1, reference: reference),
        _custom(DateTime(2027, 1, 1), DateTime(2027, 3, 31)),
      );
      expect(
        _preset(DashboardPeriod.lastQuarter).step(1, reference: reference),
        _preset(DashboardPeriod.thisQuarter),
      );
    });

    test('a year steps by years, and forward again to this year', () {
      final twentyTwentyFive = _preset(DashboardPeriod.thisYear)
          .step(-1, reference: reference);
      expect(
        twentyTwentyFive,
        _custom(DateTime(2025, 1, 1), DateTime(2025, 12, 31)),
      );
      expect((twentyTwentyFive as CustomPeriod).wholeUnit, CalendarUnit.year);
      expect(
        twentyTwentyFive.step(1, reference: reference),
        _preset(DashboardPeriod.thisYear),
      );
      expect(
        _preset(DashboardPeriod.lastYear).step(-1, reference: reference),
        _custom(DateTime(2024, 1, 1), DateTime(2024, 12, 31)),
      );
      expect(
        _preset(DashboardPeriod.thisYear).step(1, reference: reference),
        _custom(DateTime(2027, 1, 1), DateTime(2027, 12, 31)),
      );
    });

    test('a week steps by seven days, reading the whole week', () {
      expect(
        _preset(DashboardPeriod.thisWeek).step(-1, reference: reference),
        _custom(DateTime(2026, 11, 9), DateTime(2026, 11, 15)),
      );
      expect(
        _preset(DashboardPeriod.lastWeek).step(-1, reference: reference),
        _custom(DateTime(2026, 11, 2), DateTime(2026, 11, 8)),
      );
      expect(
        _preset(DashboardPeriod.lastWeek).step(1, reference: reference),
        _preset(DashboardPeriod.thisWeek),
      );
      expect(
        _preset(DashboardPeriod.thisWeek).step(1, reference: reference),
        _custom(DateTime(2026, 11, 23), DateTime(2026, 11, 29)),
      );
    });

    test('a custom run steps by its own length in days', () {
      final run = _custom(DateTime(2026, 1, 10), DateTime(2026, 1, 14));
      expect(
        run.step(-1, reference: reference),
        _custom(DateTime(2026, 1, 5), DateTime(2026, 1, 9)),
      );
      expect(
        run.step(1, reference: reference),
        _custom(DateTime(2026, 1, 15), DateTime(2026, 1, 19)),
      );
    });

    test('the last two years step by two years, without overlap', () {
      final last2 = _preset(DashboardPeriod.last2Years);
      expect(
        last2.step(-1, reference: reference),
        _custom(DateTime(2022, 11, 18), DateTime(2024, 11, 17)),
      );
      expect(
        last2.step(1, reference: reference),
        _custom(DateTime(2026, 11, 19), DateTime(2028, 11, 18)),
      );
    });

    test('the last five and ten years step by their own span', () {
      expect(
        _preset(DashboardPeriod.last5Years).step(-1, reference: reference),
        _custom(DateTime(2016, 11, 18), DateTime(2021, 11, 17)),
      );
      expect(
        _preset(DashboardPeriod.last10Years).step(-1, reference: reference),
        _custom(DateTime(2006, 11, 18), DateTime(2016, 11, 17)),
      );
    });

    test('all time cannot step in either direction', () {
      final all = _preset(DashboardPeriod.all);
      expect(all.step(-1, reference: reference), all);
      expect(all.step(1, reference: reference), all);
    });

    test('a step without a reference is taken from today', () {
      expect(
        _preset(DashboardPeriod.all).step(-1),
        _preset(DashboardPeriod.all),
      );
    });
  });

  group('wholeUnit', () {
    CalendarUnit? unitOf(DateTime from, DateTime to) =>
        (_custom(from, to) as CustomPeriod).wholeUnit;

    test('a range that is exactly a month, quarter or year names it', () {
      expect(
        unitOf(DateTime(2026, 2, 1), DateTime(2026, 2, 28)),
        CalendarUnit.month,
      );
      expect(
        unitOf(DateTime(2026, 4, 1), DateTime(2026, 6, 30)),
        CalendarUnit.quarter,
      );
      expect(
        unitOf(DateTime(2026, 1, 1), DateTime(2026, 12, 31)),
        CalendarUnit.year,
      );
    });

    test('a range that only nearly fits a unit names none', () {
      expect(unitOf(DateTime(2026, 2, 1), DateTime(2026, 3, 31)), isNull);
      expect(unitOf(DateTime(2026, 10, 2), DateTime(2026, 10, 31)), isNull);
      expect(unitOf(DateTime(2026, 2, 1), DateTime(2026, 4, 30)), isNull);
    });
  });

  group('stored form', () {
    test('a preset is stored as its name alone', () {
      expect(_preset(DashboardPeriod.lastQuarter).toStored(), (
        preset: 'lastQuarter',
        from: null,
        to: null,
      ));
    });

    test('a custom range is stored as two ISO days, padded', () {
      expect(_custom(DateTime(2026, 1, 2), DateTime(2026, 3, 4)).toStored(), (
        preset: null,
        from: '2026-01-02',
        to: '2026-03-04',
      ));
    });

    test('a stored preset reads back as the preset', () {
      final stored = _preset(DashboardPeriod.last5Years).toStored();
      expect(
        PeriodSelection.fromStored(
          preset: stored.preset,
          from: stored.from,
          to: stored.to,
        ),
        _preset(DashboardPeriod.last5Years),
      );
    });

    test('stored days read back as the same custom range', () {
      final range = _custom(DateTime(2026, 10, 3), DateTime(2026, 10, 9));
      final stored = range.toStored();
      expect(
        PeriodSelection.fromStored(
          preset: stored.preset,
          from: stored.from,
          to: stored.to,
        ),
        range,
      );
    });

    test('usable days win over a preset name left beside them', () {
      expect(
        PeriodSelection.fromStored(
          preset: 'thisYear',
          from: '2026-10-03',
          to: '2026-10-09',
        ),
        _custom(DateTime(2026, 10, 3), DateTime(2026, 10, 9)),
      );
    });

    test('a range that ends before it starts falls back to the preset', () {
      expect(
        PeriodSelection.fromStored(
          preset: 'thisYear',
          from: '2026-10-09',
          to: '2026-10-03',
        ),
        _preset(DashboardPeriod.thisYear),
      );
    });

    test('nothing usable reads as null for the caller to default', () {
      expect(PeriodSelection.fromStored(), isNull);
      expect(PeriodSelection.fromStored(preset: 'nonsense'), isNull);
      expect(
        PeriodSelection.fromStored(from: '2026-10-03', to: '2026-10-09'),
        _custom(DateTime(2026, 10, 3), DateTime(2026, 10, 9)),
      );
      expect(
        PeriodSelection.fromStored(from: '2026-10-09', to: '2026-10-03'),
        isNull,
      );
    });

    test('a day that does not exist is not read', () {
      expect(
        PeriodSelection.fromStored(from: '2026-02-31', to: '2026-03-02'),
        isNull,
      );
      expect(
        PeriodSelection.fromStored(from: 'not a day', to: '2026-03-02'),
        isNull,
      );
      expect(
        PeriodSelection.fromStored(
          preset: 'thisMonth',
          from: '2026-10-03',
          to: null,
        ),
        _preset(DashboardPeriod.thisMonth),
      );
    });
  });

  group('stored last presets', () {
    test('a stored last month reads as the month before this one', () {
      expect(
        PeriodSelection.fromStored(preset: 'lastMonth', reference: reference),
        _custom(DateTime(2026, 10, 1), DateTime(2026, 10, 31)),
      );
    });

    test('a stored last quarter reads as the quarter before this one', () {
      expect(
        PeriodSelection.fromStored(preset: 'lastQuarter', reference: reference),
        _custom(DateTime(2026, 7, 1), DateTime(2026, 9, 30)),
      );
    });

    test('a stored last week reads as the week before this one', () {
      expect(
        PeriodSelection.fromStored(preset: 'lastWeek', reference: reference),
        _custom(DateTime(2026, 11, 9), DateTime(2026, 11, 15)),
      );
    });

    test('a stored last year reads as the year before this one', () {
      expect(
        PeriodSelection.fromStored(preset: 'lastYear', reference: reference),
        _custom(DateTime(2025, 1, 1), DateTime(2025, 12, 31)),
      );
    });

    test('a stored current period and a span are kept as they are', () {
      expect(
        PeriodSelection.fromStored(preset: 'thisMonth', reference: reference),
        _preset(DashboardPeriod.thisMonth),
      );
      expect(
        PeriodSelection.fromStored(preset: 'last5Years', reference: reference),
        _preset(DashboardPeriod.last5Years),
      );
    });

    test('a stored last month still steps by the month', () {
      final stored = PeriodSelection.fromStored(
        preset: 'lastMonth',
        reference: reference,
      )!;
      expect(
        stored.step(-1, reference: reference),
        _custom(DateTime(2026, 9, 1), DateTime(2026, 9, 30)),
      );
    });
  });

  group('length', () {
    test('a current period is its own length', () {
      for (final period in [
        DashboardPeriod.thisWeek,
        DashboardPeriod.thisMonth,
        DashboardPeriod.thisQuarter,
        DashboardPeriod.thisYear,
        DashboardPeriod.last2Years,
        DashboardPeriod.all,
      ]) {
        expect(_preset(period).length, period);
      }
    });

    test('a month, quarter or year stepped back keeps its length', () {
      expect(
        _preset(DashboardPeriod.thisMonth)
            .step(-2, reference: reference)
            .length,
        DashboardPeriod.thisMonth,
      );
      expect(
        _preset(DashboardPeriod.thisQuarter)
            .step(-1, reference: reference)
            .length,
        DashboardPeriod.thisQuarter,
      );
      expect(
        _preset(DashboardPeriod.thisYear).step(-1, reference: reference).length,
        DashboardPeriod.thisYear,
      );
    });

    test('a week stepped back keeps the week length', () {
      final stepped = _preset(DashboardPeriod.thisWeek)
          .step(-3, reference: reference);
      expect(stepped, _custom(DateTime(2026, 10, 26), DateTime(2026, 11, 1)));
      expect(stepped.length, DashboardPeriod.thisWeek);
    });

    test('a run of days that is no whole unit has no length', () {
      expect(
        _custom(DateTime(2026, 10, 3), DateTime(2026, 10, 9)).length,
        isNull,
      );
      expect(
        _custom(DateTime(2026, 10, 1), DateTime(2026, 10, 30)).length,
        isNull,
      );
    });

    test('a week must start on a Monday to be a week', () {
      expect(
        (_custom(
          DateTime(2026, 11, 10),
          DateTime(2026, 11, 16),
        ) as CustomPeriod).isWholeWeek,
        isFalse,
      );
    });
  });
}
