import 'package:fireraccoon_engine/fireraccoon_engine.dart';

/// The account money is most often seen moving through: the Firefly default
/// account with the most transactions. Without a default account, the busiest
/// of [accounts]. Null when there are none.
Account? defaultForecastAccount(
  List<Account> accounts,
  List<Transaction> transactions,
) {
  final defaults = accounts.where((a) => a.role == 'defaultAsset').toList();
  final candidates = defaults.isEmpty ? accounts : defaults;
  if (candidates.isEmpty) return null;
  final counts = <String, int>{};
  for (final t in transactions) {
    for (final id in {t.sourceId, t.destinationId}) {
      if (id != null) counts[id] = (counts[id] ?? 0) + 1;
    }
  }
  return candidates.reduce(
    (best, a) => (counts[a.id] ?? 0) > (counts[best.id] ?? 0) ? a : best,
  );
}

/// The accounts a single figure is drawn from, in the order of [candidates].
///
/// Nothing picked, or picks that are no longer among [candidates] (closed,
/// deleted or not visible to the viewer), fall back to the default account.
List<Account> resolveMainAccounts({
  required List<Account> candidates,
  required List<String>? pickedIds,
  required List<Transaction> transactions,
}) {
  final picked = {...?pickedIds};
  final chosen = [
    for (final account in candidates)
      if (picked.contains(account.id)) account,
  ];
  if (chosen.isNotEmpty) return chosen;
  final fallback = defaultForecastAccount(candidates, transactions);
  return fallback == null ? const [] : [fallback];
}

/// Where Ahead opens before an account has been remembered: the first main
/// account it can forecast, else the default.
Account? aheadOpeningAccount({
  required List<Account> forecastable,
  required List<Account> mainAccounts,
  required List<Transaction> transactions,
}) {
  for (final main in mainAccounts) {
    for (final account in forecastable) {
      if (account.id == main.id) return account;
    }
  }
  return defaultForecastAccount(forecastable, transactions);
}
