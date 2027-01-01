import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import 'dashboard_stats_providers.dart';
import 'data_providers.dart';
import 'people_providers.dart';
import 'primary_rates_provider.dart';
import 'theme_provider.dart';

class FireSettings {
  /// Percent of the pot drawn each year once retired.
  final double withdrawalRate;

  /// Percent growth a year, after inflation.
  final double realReturn;

  const FireSettings({
    this.withdrawalRate = kFireDefaultWithdrawalRate,
    this.realReturn = kFireDefaultRealReturn,
  });
}

class FireSettingsNotifier extends Notifier<FireSettings> {
  static const _rateKey = 'fireWithdrawalRate';
  static const _returnKey = 'fireRealReturn';

  @override
  FireSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return FireSettings(
      withdrawalRate: (prefs.getDouble(_rateKey) ?? kFireDefaultWithdrawalRate)
          .clamp(kFireMinWithdrawalRate, kFireMaxWithdrawalRate)
          .toDouble(),
      realReturn: prefs.getDouble(_returnKey) ?? kFireDefaultRealReturn,
    );
  }

  void setWithdrawalRate(double percent) {
    final value = percent
        .clamp(kFireMinWithdrawalRate, kFireMaxWithdrawalRate)
        .toDouble();
    state = FireSettings(withdrawalRate: value, realReturn: state.realReturn);
    ref.read(sharedPreferencesProvider).setDouble(_rateKey, value);
  }

  void setRealReturn(double percent) {
    final value = percent.clamp(0, 10).toDouble();
    state = FireSettings(
      withdrawalRate: state.withdrawalRate,
      realReturn: value,
    );
    ref.read(sharedPreferencesProvider).setDouble(_returnKey, value);
  }
}

final fireSettingsProvider =
    NotifierProvider<FireSettingsNotifier, FireSettings>(
      FireSettingsNotifier.new,
    );

/// The FIRE figures. Assets are the active asset accounts' balances: the
/// account classification has no home or pension class to take out, so the
/// card counts all of them and says so.
final fireProvider = Provider<FireResult>((ref) {
  final now = clock.now();
  final settings = ref.watch(fireSettingsProvider);
  // The shared cache holds about a year, which stops short of twelve complete
  // months once the current one has begun.
  final ranged = ref.watch(
    rangedTransactionsProvider((
      start: DateTime(now.year, now.month - 12),
      end: null,
    )),
  );
  return computeFire(
    transactionsForTotals(
      ref,
      ranged.asData?.value ?? ref.watch(filteredTransactionsProvider),
    ),
    assets: ref.watch(netWorthBreakdownProvider).assets,
    now: now,
    withdrawalRate: settings.withdrawalRate,
    realReturn: settings.realReturn,
  );
});
