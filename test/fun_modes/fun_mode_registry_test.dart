import 'package:clock/clock.dart';
import 'package:fireraccoon/fun_modes/fun_mode.dart';
import 'package:fireraccoon/fun_modes/fun_mode_registry.dart';
import 'package:fireraccoon/fun_modes/fun_mode_resolver.dart';
import 'package:fireraccoon/fun_modes/fun_sticker.dart';
import 'package:flutter_test/flutter_test.dart';

const _seasonal = {
  FunMode.newYear,
  FunMode.easter,
  FunMode.midsummer,
  FunMode.valentine,
  FunMode.semla,
  FunMode.waffle,
  FunMode.earthDay,
  FunMode.valborg,
  FunMode.nationalDay,
  FunMode.pride,
  FunMode.kraftskiva,
  FunMode.autumn,
  FunMode.cinnamonBun,
  FunMode.halloween,
  FunMode.christmas,
};

FunMode _on(int year, int month, int day, [int hour = 12]) =>
    FunModeResolver.resolve(FunMode.none, DateTime(year, month, day, hour));

void main() {
  test('resolver keeps explicit user mode over seasonal default', () {
    expect(
      FunModeResolver.resolve(FunMode.raccoon, DateTime(2026, 12, 25)),
      FunMode.raccoon,
    );
  });

  test('resolver auto-applies christmas in December when mode is none', () {
    expect(
      FunModeResolver.resolve(FunMode.none, DateTime(2026, 12, 10)),
      FunMode.christmas,
    );
  });

  test('resolver stays off outside december', () {
    expect(
      FunModeResolver.resolve(FunMode.none, DateTime(2026, 7, 6)),
      FunMode.none,
    );
  });

  test('resolver reads the date from the clock when no date is passed', () {
    withClock(Clock.fixed(DateTime(2026, 2, 12, 9)), () {
      expect(FunModeResolver.resolve(FunMode.none), FunMode.valentine);
    });
  });

  test('easter sunday matches published dates', () {
    final expected = {
      2000: DateTime.utc(2000, 4, 23),
      2008: DateTime.utc(2008, 3, 23),
      2016: DateTime.utc(2016, 3, 27),
      2019: DateTime.utc(2019, 4, 21),
      2024: DateTime.utc(2024, 3, 31),
      2025: DateTime.utc(2025, 4, 20),
      2026: DateTime.utc(2026, 4, 5),
      2027: DateTime.utc(2027, 3, 28),
      2038: DateTime.utc(2038, 4, 25),
    };
    expected.forEach((year, easter) {
      expect(FunModeResolver.easterSunday(year), easter, reason: '$year');
    });
  });

  test('midsummer eve is the friday between 19 and 25 june', () {
    final expected = {
      2024: DateTime.utc(2024, 6, 21),
      2025: DateTime.utc(2025, 6, 20),
      2026: DateTime.utc(2026, 6, 19),
      2027: DateTime.utc(2027, 6, 25),
      2028: DateTime.utc(2028, 6, 23),
    };
    expected.forEach((year, eve) {
      expect(FunModeResolver.midsummerEve(year), eve, reason: '$year');
    });
  });

  test('easter weekend runs from good friday to easter monday', () {
    expect(_on(2026, 4, 2), FunMode.none);
    expect(_on(2026, 4, 3), FunMode.easter);
    expect(_on(2026, 4, 5), FunMode.easter);
    expect(_on(2026, 4, 6), FunMode.easter);
    expect(_on(2026, 4, 7), FunMode.none);
  });

  test('easter beats waffle day when good friday lands on 25 march', () {
    expect(_on(2016, 3, 25), FunMode.easter);
    expect(_on(2027, 3, 25), FunMode.waffle);
  });

  test(
    'midsummer weekend runs friday to sunday, pride holds the rest of june',
    () {
      expect(_on(2026, 6, 18), FunMode.pride);
      expect(_on(2026, 6, 19), FunMode.midsummer);
      expect(_on(2026, 6, 21), FunMode.midsummer);
      expect(_on(2026, 6, 22), FunMode.pride);
    },
  );

  test('valentine week sits inside february and beats semla', () {
    expect(_on(2026, 2, 1), FunMode.semla);
    expect(_on(2026, 2, 10), FunMode.semla);
    expect(_on(2026, 2, 11), FunMode.valentine);
    expect(_on(2026, 2, 14), FunMode.valentine);
    expect(_on(2026, 2, 17), FunMode.valentine);
    expect(_on(2026, 2, 18), FunMode.semla);
    expect(_on(2026, 2, 28), FunMode.semla);
    expect(_on(2026, 3, 1), FunMode.none);
  });

  test('single-day and month windows start and stop on their dates', () {
    expect(_on(2026, 3, 24), FunMode.none);
    expect(_on(2026, 3, 25), FunMode.waffle);
    expect(_on(2026, 3, 26), FunMode.none);
    expect(_on(2026, 4, 21), FunMode.none);
    expect(_on(2026, 4, 22), FunMode.earthDay);
    expect(_on(2026, 4, 23), FunMode.none);
    expect(_on(2026, 4, 29), FunMode.none);
    expect(_on(2026, 4, 30), FunMode.valborg);
    expect(_on(2026, 5, 1), FunMode.none);
    expect(_on(2026, 6, 5), FunMode.pride);
    expect(_on(2026, 6, 6), FunMode.nationalDay);
    expect(_on(2026, 6, 7), FunMode.pride);
    expect(_on(2026, 6, 1), FunMode.pride);
    expect(_on(2026, 6, 30), FunMode.pride);
    expect(_on(2026, 7, 1), FunMode.none);
    expect(_on(2026, 7, 31), FunMode.none);
    expect(_on(2026, 8, 1), FunMode.kraftskiva);
    expect(_on(2026, 8, 31), FunMode.kraftskiva);
    expect(_on(2026, 9, 1), FunMode.autumn);
    expect(_on(2026, 9, 30), FunMode.autumn);
    expect(_on(2026, 10, 1), FunMode.none);
    expect(_on(2026, 10, 3), FunMode.none);
    expect(_on(2026, 10, 4), FunMode.cinnamonBun);
    expect(_on(2026, 10, 5), FunMode.none);
    expect(_on(2026, 10, 24), FunMode.none);
    expect(_on(2026, 10, 25), FunMode.halloween);
    expect(_on(2026, 10, 31), FunMode.halloween);
    expect(_on(2026, 11, 1), FunMode.none);
  });

  test('new year takes new year eve and new years day from christmas', () {
    expect(_on(2026, 12, 30), FunMode.christmas);
    expect(_on(2026, 12, 31, 23), FunMode.newYear);
    expect(_on(2027, 1, 1, 0), FunMode.newYear);
    expect(_on(2027, 1, 2), FunMode.none);
  });

  test('every seasonal mode is reachable and nothing else is', () {
    final seen = <FunMode>{};
    for (
      var day = DateTime.utc(2026);
      day.year == 2026;
      day = day.add(const Duration(days: 1))
    ) {
      seen.add(FunModeResolver.resolve(FunMode.none, day));
    }
    expect(seen, {FunMode.none, ..._seasonal});
  });

  test('registry defines stickers for every non-none mode', () {
    for (final mode in FunMode.values) {
      if (mode == FunMode.none) continue;
      final definition = FunModeRegistry.get(mode);
      expect(definition.stickers, isNotEmpty);
      for (final sticker in definition.stickers) {
        expect(FunModeRegistry.painterFor(sticker), isNotNull);
      }
    }
  });

  test('registry has a painter for every logo overlay', () {
    for (final mode in [..._seasonal, FunMode.birthday]) {
      final overlay = FunModeRegistry.get(mode).logoOverlay;
      expect(overlay, isNotNull, reason: mode.name);
      expect(
        FunModeRegistry.painterFor(overlay!.sticker),
        isNotNull,
        reason: mode.name,
      );
    }
  });

  test('raccoon mode keeps the standard sidebar logo', () {
    final raccoon = FunModeRegistry.get(FunMode.raccoon);
    final none = FunModeRegistry.get(FunMode.none);

    expect(raccoon.logoAsset, none.logoAsset);
    expect(raccoon.logoSizeMultiplier, none.logoSizeMultiplier);
  });

  test('registry maps birthday stickers to painters', () {
    expect(FunModeRegistry.painterFor(FunStickerId.balloon), isNotNull);
    expect(FunModeRegistry.painterFor(FunStickerId.santaHat), isNotNull);
  });
}
