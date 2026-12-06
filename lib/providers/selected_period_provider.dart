import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'payday_provider.dart';
import 'theme_provider.dart';

/// What the app shows until a period has been chosen.
const kDefaultDashboardPeriod = DashboardPeriod.thisMonth;

/// The period every date-dependent view shows. It is kept on the device, so
/// the app opens on the period it was last left on.
class SelectedPeriodNotifier extends Notifier<PeriodSelection> {
  static const _presetKey = 'defaultDashboardPeriod';
  static const _fromKey = 'periodFrom';
  static const _toKey = 'periodTo';

  @override
  PeriodSelection build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    // Watched so a changed payday re-reads a stored pay cycle against it.
    final payday = ref.watch(paydayProvider);
    return PeriodSelection.fromStored(
          preset: prefs.getString(_presetKey),
          from: prefs.getString(_fromKey),
          to: prefs.getString(_toKey),
          payday: payday,
          reference: clock.now(),
        ) ??
        PeriodSelection.preset(kDefaultDashboardPeriod);
  }

  Future<void> select(PeriodSelection selection) async {
    if (selection == state) return;
    state = selection;
    final prefs = ref.read(sharedPreferencesProvider);
    final stored = selection.toStored();
    await _write(prefs, _presetKey, stored.preset);
    await _write(prefs, _fromKey, stored.from);
    await _write(prefs, _toKey, stored.to);
  }

  /// Steps from the current period as of today. The arrows call this.
  Future<void> step(int delta) =>
      select(state.step(delta, reference: clock.now()));

  static Future<void> _write(
    SharedPreferences prefs,
    String key,
    String? value,
  ) async {
    if (value == null) {
      await prefs.remove(key);
    } else {
      await prefs.setString(key, value);
    }
  }
}

final selectedPeriodProvider =
    NotifierProvider<SelectedPeriodNotifier, PeriodSelection>(
      SelectedPeriodNotifier.new,
    );
