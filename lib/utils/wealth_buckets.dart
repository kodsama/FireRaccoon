import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import '../providers/account_classification_provider.dart';

/// Classification has no home or pension category, so an asset is read as one
/// from its name. Firefly itself says nothing about either.
const _homeWords = ['home', 'house', 'property', 'bostad', 'fastighet'];
const _pensionWords = [
  'pension',
  'pensjon',
  'pensão',
  'pensione',
  'retirement',
];

WealthBucket wealthBucketFor(Account account, AccountCategory category) {
  if (account.type == 'liability') return WealthBucket.debts;
  if (category == AccountCategory.creditCard) return WealthBucket.debts;

  final name = account.name.toLowerCase();
  if (_pensionWords.any(name.contains)) return WealthBucket.pension;
  if (_homeWords.any(name.contains)) return WealthBucket.home;
  if (category == AccountCategory.investment) return WealthBucket.investments;
  return WealthBucket.cash;
}

/// What the balance counts for in net worth. A liability is owed whatever
/// sign Firefly reports it with, so it always counts negative. A credit card
/// keeps its sign: a positive one is money owed to the holder.
double wealthValueFor(Account account, double balance) {
  return account.type == 'liability' ? -balance.abs() : balance;
}
