import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fireraccoon/providers/selected_period_provider.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<(ProviderContainer, SharedPreferences)> _container(
  Map<String, Object> values,
) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  return (container, prefs);
}

/// A Wednesday in November, so "this month" is November and October is the
/// month before it.
final _today = DateTime(2026, 11, 18);

void main() {
  group('opening', () {
    test('opens on this month when nothing is stored', () async {
      final (container, _) = await _container({});
      expect(
        container.read(selectedPeriodProvider),
        PeriodSelection.preset(DashboardPeriod.thisMonth),
      );
    });

    test('opens on the preset that was stored', () async {
      final (container, _) = await _container({
        'defaultDashboardPeriod': 'thisQuarter',
      });
      expect(
        container.read(selectedPeriodProvider),
        PeriodSelection.preset(DashboardPeriod.thisQuarter),
      );
    });

    test('opens on the custom range that was stored', () async {
      final (container, _) = await _container({
        'periodFrom': '2026-10-03',
        'periodTo': '2026-10-09',
      });
      expect(
        container.read(selectedPeriodProvider),
        PeriodSelection.custom(
          from: DateTime(2026, 10, 3),
          to: DateTime(2026, 10, 9),
        ),
      );
    });

    test('a stored last month opens on the month before this one', () async {
      final (container, _) = await _container({
        'defaultDashboardPeriod': 'lastMonth',
      });
      expect(
        withClock(
          Clock.fixed(_today),
          () => container.read(selectedPeriodProvider),
        ),
        PeriodSelection.custom(
          from: DateTime(2026, 10, 1),
          to: DateTime(2026, 10, 31),
        ),
      );
    });

    test('a stored last week opens on the week before this one', () async {
      final (container, _) = await _container({
        'defaultDashboardPeriod': 'lastWeek',
      });
      expect(
        withClock(
          Clock.fixed(_today),
          () => container.read(selectedPeriodProvider),
        ),
        PeriodSelection.custom(
          from: DateTime(2026, 11, 9),
          to: DateTime(2026, 11, 15),
        ),
      );
    });

    test('an unreadable stored preset falls back to this month', () async {
      final (container, _) = await _container({
        'defaultDashboardPeriod': 'nonsense',
      });
      expect(
        container.read(selectedPeriodProvider),
        PeriodSelection.preset(DashboardPeriod.thisMonth),
      );
    });
  });

  group('select', () {
    test('a preset is saved by name and clears stored custom dates', () async {
      final (container, prefs) = await _container({
        'periodFrom': '2026-10-03',
        'periodTo': '2026-10-09',
      });
      await container
          .read(selectedPeriodProvider.notifier)
          .select(PeriodSelection.preset(DashboardPeriod.lastMonth));

      expect(
        container.read(selectedPeriodProvider),
        PeriodSelection.preset(DashboardPeriod.lastMonth),
      );
      expect(prefs.getString('defaultDashboardPeriod'), 'lastMonth');
      expect(prefs.containsKey('periodFrom'), isFalse);
      expect(prefs.containsKey('periodTo'), isFalse);
    });

    test(
      'a custom range is saved as dates and clears the preset name',
      () async {
        final (container, prefs) = await _container({
          'defaultDashboardPeriod': 'thisYear',
        });
        await container
            .read(selectedPeriodProvider.notifier)
            .select(
              PeriodSelection.custom(
                from: DateTime(2026, 10, 3),
                to: DateTime(2026, 10, 9),
              ),
            );

        expect(prefs.getString('periodFrom'), '2026-10-03');
        expect(prefs.getString('periodTo'), '2026-10-09');
        expect(prefs.containsKey('defaultDashboardPeriod'), isFalse);
      },
    );

    test('the selection is still there on the next launch', () async {
      final (container, prefs) = await _container({});
      await container
          .read(selectedPeriodProvider.notifier)
          .select(
            PeriodSelection.custom(
              from: DateTime(2026, 10, 3),
              to: DateTime(2026, 10, 9),
            ),
          );

      final next = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(next.dispose);
      expect(
        next.read(selectedPeriodProvider),
        PeriodSelection.custom(
          from: DateTime(2026, 10, 3),
          to: DateTime(2026, 10, 9),
        ),
      );
    });

    test('choosing the period already shown writes nothing', () async {
      final (container, prefs) = await _container({
        'defaultDashboardPeriod': 'thisMonth',
      });
      expect(
        container.read(selectedPeriodProvider),
        PeriodSelection.preset(DashboardPeriod.thisMonth),
      );
      await prefs.setString('defaultDashboardPeriod', 'lastMonth');

      await container
          .read(selectedPeriodProvider.notifier)
          .select(PeriodSelection.preset(DashboardPeriod.thisMonth));

      expect(prefs.getString('defaultDashboardPeriod'), 'lastMonth');
    });
  });

  group('step', () {
    test('moves one month back from the period shown, as of today', () async {
      final (container, prefs) = await _container({});
      await withClock(
        Clock.fixed(_today),
        () => container.read(selectedPeriodProvider.notifier).step(-1),
      );

      expect(
        container.read(selectedPeriodProvider),
        PeriodSelection.custom(
          from: DateTime(2026, 10, 1),
          to: DateTime(2026, 10, 31),
        ),
      );
      expect(prefs.getString('periodFrom'), '2026-10-01');
      expect(prefs.getString('periodTo'), '2026-10-31');
    });

    test('stepping forward from October returns to this month', () async {
      final (container, prefs) = await _container({});
      final notifier = container.read(selectedPeriodProvider.notifier);
      await withClock(Clock.fixed(_today), () => notifier.step(-1));
      await withClock(Clock.fixed(_today), () => notifier.step(1));

      expect(
        container.read(selectedPeriodProvider),
        PeriodSelection.preset(DashboardPeriod.thisMonth),
      );
      expect(prefs.getString('defaultDashboardPeriod'), 'thisMonth');
    });

    test('all time does not move', () async {
      final (container, _) = await _container({});
      final notifier = container.read(selectedPeriodProvider.notifier);
      await notifier.select(PeriodSelection.preset(DashboardPeriod.all));

      await withClock(Clock.fixed(_today), () => notifier.step(-1));

      expect(
        container.read(selectedPeriodProvider),
        PeriodSelection.preset(DashboardPeriod.all),
      );
    });
  });
}
