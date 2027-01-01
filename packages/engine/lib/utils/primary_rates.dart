import '../models/account.dart';
import '../models/currency.dart';
import '../models/transaction.dart';
import '../services/firefly_service.dart';

/// What money in other currencies is worth in the primary one.
///
/// A hundred dollars and a hundred kronor added up as two hundred is no amount
/// of anything, so whatever is added up across accounts goes through here
/// first. Money with no known rate is left out rather than counted one to one.
///
/// For figures only. What [transactions] and [accounts] answer are restated
/// copies, and must never be shown for editing or written back.
class PrimaryRates {
  /// Reads the rates off the balances Firefly valued in [accounts], and takes
  /// [lookedUp] for the currencies it valued none in.
  PrimaryRates(
    this.primary, {
    Iterable<Account> accounts = const [],
    Map<String, double> lookedUp = const {},
  }) : _rates = {
         ...lookedUp,
         for (final account in accounts)
           // Firefly values money it has no rate for at exactly one to one.
           if (account.primaryCurrencyRate case final rate? when rate != 1)
             account.currencyCode: rate,
         primary.code: 1,
       };

  final FireflyCurrency primary;
  final Map<String, double> _rates;

  /// Primary units per unit of [code], or null when unknown. Firefly leaves
  /// the currency off a figure that is in the primary one.
  double? rateOf(String? code) => code == null ? 1 : _rates[code];

  /// [amount] of [code] in the primary currency, null without a rate.
  double? inPrimary(double amount, String? code) {
    final rate = rateOf(code);
    return rate == null ? null : amount * rate;
  }

  /// What one leg came to: the amount the ledger itself states in the primary
  /// currency where it does, else its amount at the known rate.
  double? valueOf(Transaction leg) {
    final amount = leg.amount;
    if (leg.currencyCode == primary.code) return amount;
    double signed(double value) => amount < 0 ? -value.abs() : value.abs();
    final foreign = leg.foreignAmount;
    if (foreign != null && leg.foreignCurrencyCode == primary.code) {
      return signed(foreign);
    }
    final converted = leg.nativeAmount;
    if (converted != null &&
        leg.nativeCurrencyCode == primary.code &&
        converted.abs() != amount.abs()) {
      return signed(converted);
    }
    return inPrimary(amount, leg.currencyCode);
  }

  /// [all] with every balance in the primary currency.
  List<Account> accounts(List<Account> all) {
    if (all.every((account) => account.currencyCode == primary.code)) {
      return all;
    }
    return [
      for (final account in all)
        if (rateOf(account.currencyCode) case final rate?)
          account.copyWith(
            currentBalance: account.currentBalance * rate,
            currencyCode: primary.code,
            currencySymbol: primary.symbol,
            currencyDecimalPlaces: primary.decimalPlaces,
            primaryCurrencyRate: 1,
          ),
    ];
  }

  /// [all] with every leg in the primary currency. A leg with no known value
  /// is left out, and so is a transaction with none left.
  List<Transaction> transactions(List<Transaction> all) => all.every(_isPrimary)
      ? all
      : [for (final transaction in all) ?this.transaction(transaction)];

  /// One transaction as [transactions] restates it, null when it has no value.
  Transaction? transaction(Transaction transaction) =>
      _isPrimary(transaction) ? transaction : _restated(transaction);

  /// [all] ready to be added up, and the symbol their sum is in. Payments that
  /// share a currency keep it: a list of one euro account reads in euro. What
  /// a leg came to in yet another currency is dropped, so nothing adds it in.
  ({List<Transaction> transactions, String symbol}) addable(
    List<Transaction> all,
  ) {
    final codes = {
      for (final transaction in all)
        for (final leg in transaction.resolvedSplits()) leg.currencyCode,
    };
    return codes.length == 1
        ? (
            transactions: [for (final t in all) _inOwnCurrency(t)],
            symbol: all.first.currencySymbol,
          )
        : (transactions: transactions(all), symbol: primary.symbol);
  }

  Transaction _inOwnCurrency(Transaction transaction) => transaction.copyWith(
    clearForeignAmount: true,
    splits: [
      for (final leg in transaction.splits)
        leg.copyWith(clearForeignAmount: true),
    ],
  );

  bool _isPrimary(Transaction transaction) => transaction
      .resolvedSplits()
      .every((leg) => leg.currencyCode == primary.code);

  Transaction? _restated(Transaction transaction) {
    final legs = [
      for (final leg in transaction.resolvedSplits())
        if (valueOf(leg) case final value?) _inPrimary(leg, value),
    ];
    if (legs.isEmpty) return null;
    if (transaction.splits.isEmpty) return legs.single;
    return _inPrimary(transaction, legs.first.amount).copyWith(splits: legs);
  }

  Transaction _inPrimary(Transaction leg, double value) => leg.copyWith(
    amount: value,
    currencyCode: primary.code,
    currencySymbol: primary.symbol,
    clearForeignAmount: true,
  );

  /// The currencies of [accounts] holding money that no total can count.
  Set<String> uncounted(Iterable<Account> accounts) => {
    for (final account in accounts)
      if (account.active &&
          (account.type == 'asset' || account.type == 'liability') &&
          account.currentBalance != 0 &&
          rateOf(account.currencyCode) == null)
        account.currencyCode,
  };
}

/// What one unit of an account's own money counts for in a figure added up
/// across accounts: the person's share of the account, in the primary
/// currency. Null leaves the account out, for a currency with no known rate.
typedef AccountWeight = double? Function(String accountId);

/// [AccountWeight] over [accounts], counting [shareOf] each one, or all of it
/// when [shareOf] is left out.
AccountWeight accountWeight(
  List<Account> accounts, {
  required PrimaryRates rates,
  double Function(String accountId)? shareOf,
}) {
  final currencies = {
    for (final account in accounts) account.id: account.currencyCode,
  };
  return (accountId) {
    final code = currencies[accountId];
    final rate = code == null ? null : rates.rateOf(code);
    if (rate == null) return null;
    return rate * (shareOf?.call(accountId) ?? 1);
  };
}

/// The currencies [accounts] and [transactions] hold that no balance and no
/// leg puts a value on.
Set<String> currenciesWithoutValue(
  PrimaryRates rates, {
  required Iterable<Account> accounts,
  Iterable<Transaction> transactions = const [],
}) => {
  ...rates.uncounted(accounts),
  for (final transaction in transactions)
    for (final leg in transaction.resolvedSplits())
      if (rates.valueOf(leg) == null) leg.currencyCode,
};

/// Asks Firefly for the rate of each of [codes] on [day]. One it has none for,
/// or fails to answer, is missing from the result.
Future<Map<String, double>> lookUpRates(
  FireflyService service, {
  required Iterable<String> codes,
  required String primaryCode,
  required DateTime day,
}) async {
  final found = await Future.wait([
    for (final code in codes)
      service
          .getExchangeRate(code, primaryCode, day)
          .then<(String, double?)>((rate) => (code, rate))
          .catchError((Object _) => (code, null)),
  ]);
  return {
    for (final (code, rate) in found)
      if (rate != null && rate > 0) code: rate,
  };
}

/// [PrimaryRates] over [accounts], [transactions] and money in [codes], looking
/// up what they do not say themselves.
Future<PrimaryRates> loadPrimaryRates(
  FireflyService service, {
  required FireflyCurrency primary,
  required List<Account> accounts,
  Iterable<Transaction> transactions = const [],
  Iterable<String> codes = const [],
  required DateTime day,
}) async {
  final known = PrimaryRates(primary, accounts: accounts);
  final missing = {
    ...currenciesWithoutValue(
      known,
      accounts: accounts,
      transactions: transactions,
    ),
    for (final code in codes)
      if (known.rateOf(code) == null) code,
  };
  if (missing.isEmpty) return known;
  return PrimaryRates(
    primary,
    accounts: accounts,
    lookedUp: await lookUpRates(
      service,
      codes: missing,
      primaryCode: primary.code,
      day: day,
    ),
  );
}
