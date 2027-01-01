import 'package:clock/clock.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/access_speed.dart';
import 'access_speed_provider.dart';
import 'data_providers.dart';
import 'main_accounts_provider.dart';
import 'people_providers.dart';
import 'primary_rates_provider.dart';
import 'theme_provider.dart';

const String kDeviceEssentialCategoriesKey = 'emergency_essential_categories';
const String kDeviceEmergencyTargetKey = 'emergency_target_months';
const int kDefaultEmergencyTargetMonths = 6;

/// What counts as essential and how many months of it should be within reach.
class EmergencySettings {
  final Set<String> essentialCategories;
  final int targetMonths;

  const EmergencySettings({
    this.essentialCategories = const {},
    this.targetMonths = kDefaultEmergencyTargetMonths,
  });
}

/// Settings kept on this device while no people exist. Once people do, each
/// person keeps their own in [PersonPreferences].
class DeviceEmergencySettingsNotifier extends Notifier<EmergencySettings> {
  @override
  EmergencySettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return EmergencySettings(
      essentialCategories: {
        ...?prefs.getStringList(kDeviceEssentialCategoriesKey),
      },
      targetMonths:
          prefs.getInt(kDeviceEmergencyTargetKey) ??
          kDefaultEmergencyTargetMonths,
    );
  }

  void save(EmergencySettings settings) {
    state = settings;
    final prefs = ref.read(sharedPreferencesProvider);
    prefs.setStringList(
      kDeviceEssentialCategoriesKey,
      settings.essentialCategories.toList(),
    );
    prefs.setInt(kDeviceEmergencyTargetKey, settings.targetMonths);
  }
}

final deviceEmergencySettingsProvider =
    NotifierProvider<DeviceEmergencySettingsNotifier, EmergencySettings>(
      DeviceEmergencySettingsNotifier.new,
    );

/// The settings for [mainAccountOwnerProvider]'s person, else the device's.
final emergencySettingsProvider = Provider<EmergencySettings>((ref) {
  final owner = ref.watch(mainAccountOwnerProvider);
  if (owner != null) {
    return EmergencySettings(
      essentialCategories: {...?owner.preferences.essentialCategories},
      targetMonths:
          owner.preferences.emergencyTargetMonths ??
          kDefaultEmergencyTargetMonths,
    );
  }
  return ref.watch(deviceEmergencySettingsProvider);
});

/// Someone else's settings are theirs to change: a signed-in person changes
/// only their own unless they manage people.
final canEditEmergencySettingsProvider = Provider<bool>((ref) {
  final owner = ref.watch(mainAccountOwnerProvider);
  return owner == null ||
      owner.id == ref.watch(currentPersonProvider)?.id ||
      ref.watch(canManagePeopleProvider);
});

class EmergencySettingsActions {
  EmergencySettingsActions(this._ref);

  final Ref _ref;

  Future<void> _save(EmergencySettings settings) async {
    final owner = _ref.read(mainAccountOwnerProvider);
    if (owner == null) {
      _ref.read(deviceEmergencySettingsProvider.notifier).save(settings);
      return;
    }
    await _ref
        .read(peopleProvider.notifier)
        .updatePerson(
          owner.copyWith(
            preferences: owner.preferences.copyWith(
              essentialCategories: settings.essentialCategories.toList(),
              emergencyTargetMonths: settings.targetMonths,
            ),
          ),
        );
  }

  Future<void> setEssential(String category, bool essential) {
    final current = _ref.read(emergencySettingsProvider);
    final next = {...current.essentialCategories};
    if (essential) {
      next.add(category);
    } else {
      next.remove(category);
    }
    return _save(
      EmergencySettings(
        essentialCategories: next,
        targetMonths: current.targetMonths,
      ),
    );
  }

  Future<void> setTargetMonths(int months) {
    final current = _ref.read(emergencySettingsProvider);
    return _save(
      EmergencySettings(
        essentialCategories: current.essentialCategories,
        targetMonths: months,
      ),
    );
  }
}

final emergencySettingsActionsProvider = Provider<EmergencySettingsActions>(
  EmergencySettingsActions.new,
);

/// Reachable money against essential spending. Null until a category is
/// marked essential, since there is nothing to measure against.
final emergencyFundProvider = Provider<EmergencyFund?>((ref) {
  final settings = ref.watch(emergencySettingsProvider);
  if (settings.essentialCategories.isEmpty) return null;
  final totals = ref.watch(accessSpeedTotalsProvider);
  return EmergencyFund(
    reachable: totals[AccessSpeed.now]! + totals[AccessSpeed.withinDays]!,
    essentialMonthly: essentialMonthlySpend(
      transactions: transactionsForTotals(
        ref,
        ref.watch(transactionsProvider).asData?.value ?? const [],
      ),
      categories: settings.essentialCategories,
      now: clock.now(),
    ),
    targetMonths: settings.targetMonths,
  );
});
