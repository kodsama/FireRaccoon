import 'package:fireraccoon_engine/fireraccoon_engine.dart';

/// The account the household's money runs through: among the Firefly default
/// accounts, or all of [accounts] when none is, the one most income lands on
/// and most bills leave, then the busiest. Busy alone chose a prepaid card,
/// all small purchases, over the current account salary and bills go
/// through. Null when there are none.
Account? defaultForecastAccount(
  List<Account> accounts,
  List<Transaction> transactions,
) {
  final defaults = accounts.where((a) => a.role == 'defaultAsset').toList();
  final candidates = defaults.isEmpty ? accounts : defaults;
  if (candidates.isEmpty) return null;
  final runsThrough = <String, int>{};
  final counts = <String, int>{};
  void count(Map<String, int> into, String? id) {
    if (id != null) into[id] = (into[id] ?? 0) + 1;
  }

  for (final t in transactions) {
    for (final id in {t.sourceId, t.destinationId}) {
      count(counts, id);
    }
    if (t.type == 'deposit') count(runsThrough, t.destinationId);
    if (t.type == 'withdrawal' && t.billId != null) {
      count(runsThrough, t.sourceId);
    }
  }
  int rank(Account a, Account b) {
    final byIncomeAndBills = (runsThrough[a.id] ?? 0).compareTo(
      runsThrough[b.id] ?? 0,
    );
    if (byIncomeAndBills != 0) return byIncomeAndBills;
    return (counts[a.id] ?? 0).compareTo(counts[b.id] ?? 0);
  }

  return candidates.reduce((best, a) => rank(a, best) > 0 ? a : best);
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
