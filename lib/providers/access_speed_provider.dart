import 'dart:convert';

import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/access_speed.dart';
import 'account_classification_provider.dart';
import 'people_providers.dart';
import 'primary_rates_provider.dart';
import 'theme_provider.dart';

const String kAccessSpeedOverridesKey = 'fireraccoon_access_speed_overrides';

/// Per-account choices that beat the guess [accessSpeedFor] makes. Kept on the
/// device: the classification they refine is a view preference too.
class AccessSpeedOverridesNotifier extends Notifier<Map<String, AccessSpeed>> {
  @override
  Map<String, AccessSpeed> build() {
    final raw = ref
        .watch(sharedPreferencesProvider)
        .getString(kAccessSpeedOverridesKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return {
        for (final entry in decoded.entries)
          entry.key: ?AccessSpeed.fromName(entry.value?.toString()),
      };
    } on FormatException {
      return {};
    }
  }

  /// A null [speed] drops the override so the guess applies again.
  Future<void> set(String accountId, AccessSpeed? speed) async {
    final next = Map<String, AccessSpeed>.from(state);
    if (speed == null) {
      next.remove(accountId);
    } else {
      next[accountId] = speed;
    }
    state = next;
    await ref
        .read(sharedPreferencesProvider)
        .setString(
          kAccessSpeedOverridesKey,
          jsonEncode({for (final e in next.entries) e.key: e.value.name}),
        );
  }
}

final accessSpeedOverridesProvider =
    NotifierProvider<AccessSpeedOverridesNotifier, Map<String, AccessSpeed>>(
      AccessSpeedOverridesNotifier.new,
    );

/// Balance per speed over the accounts the page is showing.
final accessSpeedTotalsProvider = Provider<Map<AccessSpeed, double>>((ref) {
  return balanceBySpeed(
    accountsForTotals(ref, assetAccounts(ref.watch(ownedAccountsProvider))),
    ref.watch(accountClassificationProvider),
    ref.watch(accessSpeedOverridesProvider),
  );
});
