import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import '../providers/account_classification_provider.dart';

/// How quickly the money in an account can be put to use.
enum AccessSpeed {
  now,
  withinDays,
  locked;

  static AccessSpeed? fromName(String? name) {
    for (final speed in values) {
      if (speed.name == name) return speed;
    }
    return null;
  }
}

/// Firefly has no role for a pension or a home, so the name is the only hint.
final RegExp _lockedName = RegExp(
  r'pension|retire|property|real estate|house|bostad|fastighet|villa',
  caseSensitive: false,
);

/// Where [account] sits: a per-account [overrides] entry first, then the
/// classification the Accounts page already uses (investment accounts take
/// days to sell), then the name for what Firefly cannot express. Null for an
/// account that is not money in hand (cards and loans).
AccessSpeed? accessSpeedFor(
  Account account,
  Map<String, AccountCategory> classifications,
  Map<String, AccessSpeed> overrides,
) {
  final category = getCategoryForAccount(account, classifications);
  if (category == AccountCategory.creditCard ||
      category == AccountCategory.liability) {
    return null;
  }
  final override = overrides[account.id];
  if (override != null) return override;
  if (_lockedName.hasMatch(account.name)) return AccessSpeed.locked;
  if (category == AccountCategory.investment) return AccessSpeed.withinDays;
  return AccessSpeed.now;
}

/// Balance held in each speed across [accounts].
Map<AccessSpeed, double> balanceBySpeed(
  List<Account> accounts,
  Map<String, AccountCategory> classifications,
  Map<String, AccessSpeed> overrides,
) {
  final totals = {for (final speed in AccessSpeed.values) speed: 0.0};
  for (final account in accounts) {
    final speed = accessSpeedFor(account, classifications, overrides);
    if (speed == null) continue;
    totals[speed] = totals[speed]! + account.currentBalance;
  }
  return totals;
}
