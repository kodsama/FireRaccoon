import 'package:clock/clock.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data_providers.dart';
import 'people_providers.dart';

/// The rates Firefly's own figures give: each balance it valued.
final _statedRatesProvider = Provider<PrimaryRates?>((ref) {
  final primary = ref.watch(primaryCurrencyProvider).asData?.value;
  if (primary == null) return null;
  return PrimaryRates(
    primary,
    accounts: ref.watch(accountsProvider).asData?.value ?? const [],
  );
});

/// Currencies in use that nothing states a value for, as one text so that a
/// reload finding the same ones asks for nothing again.
final _codesToLookUpProvider = Provider<String>((ref) {
  final rates = ref.watch(_statedRatesProvider);
  if (rates == null) return '';
  final codes = {
    ...currenciesWithoutValue(
      rates,
      accounts: ref.watch(accountsProvider).asData?.value ?? const [],
      transactions: ref.watch(transactionsProvider).asData?.value ?? const [],
    ),
    for (final bill in ref.watch(billsProvider).asData?.value ?? const <Bill>[])
      if (rates.rateOf(bill.currencyCode) == null) bill.currencyCode,
    for (final budget
        in ref.watch(budgetsProvider).asData?.value ?? const <Budget>[])
      if (rates.rateOf(budget.currencyCode) == null) ?budget.currencyCode,
    for (final jar
        in ref.watch(piggyBanksProvider).asData?.value ?? const <PiggyBank>[])
      if (rates.rateOf(jar.currencyCode) == null) jar.currencyCode,
  };
  return (codes.toList()..sort()).join(' ');
});

final _lookedUpRatesProvider = FutureProvider<Map<String, double>>((ref) async {
  final codes = ref.watch(_codesToLookUpProvider);
  if (codes.isEmpty) return const {};
  final service = await requireFireflyService(ref, 'primaryRatesProvider');
  final primary = await ref.watch(primaryCurrencyProvider.future);
  return lookUpRates(
    service,
    codes: codes.split(' '),
    primaryCode: primary.code,
    day: clock.now(),
  );
});

/// What money in other currencies is worth in the primary one. Null until the
/// primary currency is known.
final primaryRatesProvider = Provider<PrimaryRates?>((ref) {
  final stated = ref.watch(_statedRatesProvider);
  final lookedUp = ref.watch(_lookedUpRatesProvider).asData?.value;
  if (stated == null || lookedUp == null || lookedUp.isEmpty) return stated;
  return PrimaryRates(
    stated.primary,
    accounts: ref.watch(accountsProvider).asData?.value ?? const [],
    lookedUp: lookedUp,
  );
});

/// The currencies the shown accounts hold money in that no total counts, for
/// want of a rate. Empty while the rates are still being looked up.
final uncountedCurrenciesProvider = Provider<List<String>>((ref) {
  final rates = ref.watch(primaryRatesProvider);
  if (rates == null || ref.watch(_lookedUpRatesProvider).isLoading) {
    return const [];
  }
  return rates.uncounted(ref.watch(ownedAccountsProvider)).toList()..sort();
});

/// [accounts] in the primary currency, ready to be added up.
List<Account> accountsForTotals(Ref ref, List<Account> accounts) =>
    ref.watch(primaryRatesProvider)?.accounts(accounts) ?? accounts;

/// [transactions] in the primary currency, ready to be added up. Never for a
/// list that opens an editor: what it holds is not what the ledger holds.
List<Transaction> transactionsForTotals(
  Ref ref,
  List<Transaction> transactions,
) =>
    ref.watch(primaryRatesProvider)?.transactions(transactions) ?? transactions;

/// What a unit in each shown account counts for in a forecast added up over
/// accounts. Null until the primary currency is known.
final currencyWeightProvider = Provider<AccountWeight?>((ref) {
  final rates = ref.watch(primaryRatesProvider);
  return rates == null
      ? null
      : accountWeight(ref.watch(ownedAccountsProvider), rates: rates);
});
