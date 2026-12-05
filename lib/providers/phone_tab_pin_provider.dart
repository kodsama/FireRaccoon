import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/phone_destinations.dart';
import 'theme_provider.dart';

/// The page that takes the phone tab bar's free slot, remembered on this device.
///
/// The displaced page goes back to the More grid, so pinning never removes a
/// page from the phone. A stored id that no longer names a destination falls
/// back to Budgets, the slot's first occupant.
class PhoneTabPinNotifier extends Notifier<String> {
  static const _prefsKey = 'phoneTabPin';
  static const defaultPin = 'budgets';

  @override
  String build() {
    final stored = ref.watch(sharedPreferencesProvider).getString(_prefsKey);
    if (stored == null || phoneDestinationById(stored) == null) {
      return defaultPin;
    }
    return stored;
  }

  Future<void> pin(String destinationId) async {
    if (phoneDestinationById(destinationId) == null) return;
    state = destinationId;
    await ref.read(sharedPreferencesProvider).setString(_prefsKey, state);
  }
}

final phoneTabPinProvider = NotifierProvider<PhoneTabPinNotifier, String>(
  PhoneTabPinNotifier.new,
);
