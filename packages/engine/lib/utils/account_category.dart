import 'dart:convert';

import '../models/account.dart';

/// The Firefly preference the user's own account kinds are kept under, so
/// every device and the MCP server read the same ones.
const String kAccountClassificationPreferenceKey =
    'fireraccoon_account_classifications';

enum AccountCategory {
  asset,
  savings,
  creditCard,
  investment,
  liability;

  /// Money in an account of this kind is not for day-to-day spending: savings
  /// and investments are put aside, and a card's debt already reaches the
  /// forecast as dated payments.
  bool get keptOutOfSpending =>
      this == savings || this == investment || this == creditCard;

  static AccountCategory? fromName(String? name) {
    if (name == null) return null;
    return AccountCategory.values.firstWhere(
      (c) => c.name == name,
      orElse: () => AccountCategory.asset,
    );
  }
}

AccountCategory getCategoryForAccount(
  Account account,
  Map<String, AccountCategory> customMap,
) {
  final custom = customMap[account.id];
  if (custom != null) return custom;

  final roleLower = account.role.toLowerCase();
  final typeLower = account.type.toLowerCase();
  final liabilityTypeLower = account.liabilityType?.toLowerCase() ?? '';
  final nameLower = account.name.toLowerCase();
  // Whole words, for the short names a substring would find inside others:
  // "isk" sits in "risk" and "whisky".
  final words = nameLower.split(RegExp(r'[^\p{L}\p{N}]+', unicode: true));

  if (roleLower == 'ccasset' ||
      roleLower == 'cc_asset' ||
      liabilityTypeLower == 'creditcard' ||
      liabilityTypeLower == 'credit_card' ||
      nameLower.contains('credit card') ||
      nameLower.contains('creditcard')) {
    return AccountCategory.creditCard;
  }

  if (roleLower.contains('investment') ||
      typeLower == 'investment' ||
      nameLower.contains('investment') ||
      nameLower.contains('investing') ||
      nameLower.contains('brokerage') ||
      nameLower.contains('portfolio') ||
      nameLower.contains('stocks') ||
      nameLower.contains('crypto') ||
      nameLower.contains('trading') ||
      // Swedish and Norwegian: investeringssparkonto (ISK), fond, fonder.
      nameLower.contains('investering') ||
      nameLower.contains('fond') ||
      words.contains('isk')) {
    return AccountCategory.investment;
  }

  if (roleLower == 'savingasset' ||
      roleLower == 'saving_asset' ||
      roleLower == 'savings' ||
      roleLower == 'saving' ||
      nameLower.contains('savings') ||
      nameLower.contains('saving') ||
      nameLower.contains('epargne') ||
      nameLower.contains('spara') ||
      // Scandinavian savings accounts. Not every word starting "spar":
      // Sparbanken and Sparkasse are banks, and hold current accounts too.
      nameLower.contains('sparkonto') ||
      nameLower.contains('sparekonto') ||
      nameLower.contains('opsparing') ||
      words.contains('spar')) {
    return AccountCategory.savings;
  }

  if (typeLower == 'liability') {
    return AccountCategory.liability;
  }

  return AccountCategory.asset;
}

/// The kinds kept under [kAccountClassificationPreferenceKey], by account id.
/// Firefly hands the preference back as a map, and the device copy is its JSON
/// text; anything unreadable reads as none set, so a damaged copy falls back
/// to the kinds read off each account.
Map<String, AccountCategory> accountCategoriesFrom(Object? stored) {
  Object? decoded = stored;
  if (stored is String) {
    try {
      decoded = jsonDecode(stored);
    } on FormatException {
      return {};
    }
  }
  if (decoded is! Map) return {};
  return {
    for (final MapEntry(:key, :value) in decoded.entries)
      key.toString(): ?AccountCategory.fromName(value?.toString()),
  };
}
