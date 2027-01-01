import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data_providers.dart';
import 'main_accounts_provider.dart';
import 'people_providers.dart';
import 'primary_rates_provider.dart';
import 'prognosis_settings_provider.dart';
import 'theme_provider.dart';

const kLongTermScenariosKey = 'long_term_scenarios';

/// Ahead keeps its cushion under this key; the scenarios read it to count
/// the months that dip below it.
const kAheadCushionKey = 'aheadCushion';

const kMaxLongTermScenarios = 4;

/// Saved scenarios kept on this device. Unreadable data is set aside as
/// none rather than blocking the screen.
class LongTermScenariosNotifier extends Notifier<List<LongTermScenario>> {
  @override
  List<LongTermScenario> build() => _read(ref.watch(sharedPreferencesProvider));

  static List<LongTermScenario> _read(SharedPreferences prefs) {
    final raw = prefs.getString(kLongTermScenariosKey);
    if (raw == null) return const [];
    try {
      return [
        for (final item in jsonDecode(raw) as List)
          LongTermScenario.fromJson(Map<String, dynamic>.from(item as Map)),
      ];
    } on Object {
      return const [];
    }
  }

  bool get canAdd => state.length < kMaxLongTermScenarios;

  void add(LongTermScenario scenario) {
    if (!canAdd) return;
    _save([...state, scenario]);
  }

  void replace(LongTermScenario scenario) => _save([
    for (final existing in state)
      if (existing.id == scenario.id) scenario else existing,
  ]);

  void remove(String id) => _save([
    for (final existing in state)
      if (existing.id != id) existing,
  ]);

  void _save(List<LongTermScenario> next) {
    state = next;
    ref
        .read(sharedPreferencesProvider)
        .setString(
          kLongTermScenariosKey,
          jsonEncode([for (final s in next) s.toJson()]),
        );
  }
}

final longTermScenariosProvider =
    NotifierProvider<LongTermScenariosNotifier, List<LongTermScenario>>(
      LongTermScenariosNotifier.new,
    );

/// Today's ten-year baseline from the same inputs Ahead forecasts from.
final longTermBaselineProvider = Provider<ScenarioBaseline>((ref) {
  final now = clock.now();
  final accounts = ref.watch(ownedAccountsProvider);
  final settings = ref.watch(prognosisSettingsProvider);
  final prognosis = AccountPrognosisService.compute(
    accounts: accounts,
    transactions: ref.watch(filteredTransactionsProvider),
    bills: ref.watch(billsProvider).asData?.value ?? const [],
    recurrences: ref.watch(recurrencesProvider).asData?.value ?? const [],
    options: PrognosisOptions(
      inclusion: settings.inclusion,
      marginPercent: settings.marginPercent,
      reference: now,
      horizon: PrognosisHorizon.tenYears,
    ),
  );
  return ScenarioBaseline.fromPrognosis(
    prognosis: prognosis,
    accounts: accountsForTotals(ref, accounts),
    weigh: ref.watch(currencyWeightProvider),
    mainAccountIds: {
      for (final account in ref.watch(mainAccountsProvider)) account.id,
    },
    reference: now,
  );
});

/// The cushion Ahead saved on this device, or null when none is set.
final aheadCushionProvider = Provider<double?>(
  (ref) => ref.watch(sharedPreferencesProvider).getDouble(kAheadCushionKey),
);
