import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fireraccoon/providers/phone_tab_pin_provider.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<ProviderContainer> buildContainer(Map<String, Object> values) async {
    SharedPreferences.setMockInitialValues(values);
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('the free tab slot holds Budgets when nothing is pinned', () async {
    final container = await buildContainer({});

    expect(container.read(phoneTabPinProvider), 'budgets');
  });

  test('a remembered pin is restored', () async {
    final container = await buildContainer({'phoneTabPin': 'projection'});

    expect(container.read(phoneTabPinProvider), 'projection');
  });

  test('a stored id that names no destination falls back to Budgets', () async {
    final container = await buildContainer({'phoneTabPin': 'dashboard'});

    expect(container.read(phoneTabPinProvider), 'budgets');
  });

  test('pinning updates the slot and is remembered', () async {
    final container = await buildContainer({});

    await container.read(phoneTabPinProvider.notifier).pin('liabilities');

    expect(container.read(phoneTabPinProvider), 'liabilities');
    final prefs = container.read(sharedPreferencesProvider);
    expect(prefs.getString('phoneTabPin'), 'liabilities');
  });

  test('pinning an unknown id leaves the slot as it was', () async {
    final container = await buildContainer({});

    await container.read(phoneTabPinProvider.notifier).pin('transactions');

    expect(container.read(phoneTabPinProvider), 'budgets');
    final prefs = container.read(sharedPreferencesProvider);
    expect(prefs.getString('phoneTabPin'), isNull);
  });
}
