import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme_provider.dart';

const kInvestmentHoldingsPreferenceKey = 'fireraccoon_investment_holdings';
const kHomeAccountsPreferenceKey = 'fireraccoon_home_accounts';

/// The last holdings export imported for an investment account. Only the
/// device that imported it has it: the value itself lives in Firefly, so this
/// is the breakdown behind the number rather than the number.
class InvestmentSnapshot {
  const InvestmentSnapshot({required this.importedAt, required this.holdings});

  final DateTime importedAt;
  final AvanzaHoldings holdings;

  Map<String, dynamic> toJson() => {
    'importedAt': importedAt.toIso8601String(),
    'holdings': [
      for (final h in holdings.holdings)
        {'name': h.name, 'value': h.value, 'paidIn': h.paidIn},
    ],
  };

  static InvestmentSnapshot fromJson(Map<String, dynamic> json) {
    final rows = (json['holdings'] as List).cast<Map<String, dynamic>>();
    return InvestmentSnapshot(
      importedAt: DateTime.parse(json['importedAt'] as String),
      holdings: AvanzaHoldings([
        for (final row in rows)
          AvanzaHolding(
            name: row['name'] as String,
            value: (row['value'] as num).toDouble(),
            paidIn: (row['paidIn'] as num?)?.toDouble(),
          ),
      ]),
    );
  }
}

class InvestmentHoldingsNotifier
    extends Notifier<Map<String, InvestmentSnapshot>> {
  late SharedPreferences _prefs;

  @override
  Map<String, InvestmentSnapshot> build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    return _read();
  }

  Map<String, InvestmentSnapshot> _read() {
    final raw = _prefs.getString(kInvestmentHoldingsPreferenceKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return {
        for (final entry in decoded.entries)
          entry.key: InvestmentSnapshot.fromJson(
            entry.value as Map<String, dynamic>,
          ),
      };
    } catch (_) {
      return {};
    }
  }

  Future<void> save(String accountId, AvanzaHoldings holdings) async {
    state = {
      ...state,
      accountId: InvestmentSnapshot(
        importedAt: clock.now(),
        holdings: holdings,
      ),
    };
    await _prefs.setString(
      kInvestmentHoldingsPreferenceKey,
      jsonEncode({
        for (final entry in state.entries) entry.key: entry.value.toJson(),
      }),
    );
  }
}

final investmentHoldingsProvider =
    NotifierProvider<
      InvestmentHoldingsNotifier,
      Map<String, InvestmentSnapshot>
    >(InvestmentHoldingsNotifier.new);

/// What the user set for a home: which mortgage is on it and the association's
/// share of the debt. An account is a home for as long as it has one of these.
class HomeSettings {
  const HomeSettings({this.loanId, this.associationDebt = 0});

  final String? loanId;
  final double associationDebt;

  Map<String, dynamic> toJson() => {
    'loanId': loanId,
    'associationDebt': associationDebt,
  };

  static HomeSettings fromJson(Map<String, dynamic> json) => HomeSettings(
    loanId: json['loanId'] as String?,
    associationDebt: (json['associationDebt'] as num?)?.toDouble() ?? 0,
  );
}

class HomeSettingsNotifier extends Notifier<Map<String, HomeSettings>> {
  late SharedPreferences _prefs;

  @override
  Map<String, HomeSettings> build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    return _read();
  }

  Map<String, HomeSettings> _read() {
    final raw = _prefs.getString(kHomeAccountsPreferenceKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return {
        for (final entry in decoded.entries)
          entry.key: HomeSettings.fromJson(entry.value as Map<String, dynamic>),
      };
    } catch (_) {
      return {};
    }
  }

  Future<void> save(String accountId, HomeSettings settings) async {
    state = {...state, accountId: settings};
    await _write();
  }

  Future<void> stopTracking(String accountId) async {
    state = {...state}..remove(accountId);
    await _write();
  }

  Future<void> _write() => _prefs.setString(
    kHomeAccountsPreferenceKey,
    jsonEncode({
      for (final entry in state.entries) entry.key: entry.value.toJson(),
    }),
  );
}

final homeSettingsProvider =
    NotifierProvider<HomeSettingsNotifier, Map<String, HomeSettings>>(
      HomeSettingsNotifier.new,
    );
