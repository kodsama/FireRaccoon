import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'theme_provider.dart';

/// The day of the month the salary arrives, unless the user says otherwise.
const kDefaultPayday = 25;

/// The day of the month pay cycles start on. Where a weekend or a short month
/// moves it is the engine's `payCycleStart` rule.
class PaydayNotifier extends Notifier<int> {
  static const _prefsKey = 'paydayDay';

  @override
  int build() {
    final value = ref.watch(sharedPreferencesProvider).getInt(_prefsKey);
    return value != null && value >= 1 && value <= 31 ? value : kDefaultPayday;
  }

  Future<void> setDay(int value) async {
    if (value < 1 || value > 31 || value == state) return;
    state = value;
    await ref.read(sharedPreferencesProvider).setInt(_prefsKey, value);
  }
}

final paydayProvider = NotifierProvider<PaydayNotifier, int>(
  PaydayNotifier.new,
);
