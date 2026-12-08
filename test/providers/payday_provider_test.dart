import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fireraccoon/providers/payday_provider.dart';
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

void main() {
  group('payday', () {
    test('defaults to the 25th', () async {
      final (container, _) = await _container({});
      expect(container.read(paydayProvider), 25);
    });

    test('reads the stored day', () async {
      final (container, _) = await _container({'paydayDay': 28});
      expect(container.read(paydayProvider), 28);
    });

    test('an out-of-range stored day falls back to the default', () async {
      final (container, _) = await _container({'paydayDay': 40});
      expect(container.read(paydayProvider), kDefaultPayday);
    });

    test('setting a day saves it', () async {
      final (container, prefs) = await _container({});
      await container.read(paydayProvider.notifier).setDay(1);
      expect(container.read(paydayProvider), 1);
      expect(prefs.getInt('paydayDay'), 1);
    });

    test('a day outside 1 to 31 is ignored', () async {
      final (container, prefs) = await _container({});
      final notifier = container.read(paydayProvider.notifier);
      await notifier.setDay(0);
      await notifier.setDay(32);
      expect(container.read(paydayProvider), 25);
      expect(prefs.containsKey('paydayDay'), isFalse);
    });

    test('setting the same day writes nothing', () async {
      final (container, prefs) = await _container({});
      await container.read(paydayProvider.notifier).setDay(25);
      expect(prefs.containsKey('paydayDay'), isFalse);
    });
  });

  group('pay cycle selection', () {
    test('a stored pay cycle opens as a cycle of the payday setting', () async {
      final (container, _) = await _container({
        'defaultDashboardPeriod': 'payCycle',
        'paydayDay': 20,
      });
      expect(
        container.read(selectedPeriodProvider),
        PeriodSelection.payCycle(20),
      );
    });

    test('an earlier cycle is saved as its days and read back', () async {
      final (container, prefs) = await _container({});
      final notifier = container.read(selectedPeriodProvider.notifier);
      await notifier.select(PeriodSelection.payCycle(25));
      expect(prefs.getString('defaultDashboardPeriod'), 'payCycle');

      await notifier.select(
        PeriodSelection.payCycle(25).step(-1, reference: DateTime(2026, 12, 5)),
      );
      expect(prefs.containsKey('defaultDashboardPeriod'), isFalse);
      expect(prefs.getString('periodFrom'), '2026-10-23');
      expect(prefs.getString('periodTo'), '2026-11-24');

      final (reopened, _) = await _container({
        'periodFrom': '2026-10-23',
        'periodTo': '2026-11-24',
      });
      expect(reopened.read(selectedPeriodProvider), isA<PayCyclePeriod>());
    });

    test(
      'changing the payday turns a stored cycle into a plain range',
      () async {
        final (container, _) = await _container({
          'periodFrom': '2026-10-23',
          'periodTo': '2026-11-24',
        });
        expect(container.read(selectedPeriodProvider), isA<PayCyclePeriod>());

        await container.read(paydayProvider.notifier).setDay(20);
        expect(container.read(selectedPeriodProvider), isA<CustomPeriod>());
      },
    );
  });
}
