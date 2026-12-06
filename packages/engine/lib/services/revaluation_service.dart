import '../models/account.dart';
import '../models/transaction.dart';
import '../utils/money.dart';
import '../utils/revaluation.dart';
import 'firefly_service.dart';

/// Moves an investment or property account to a new value by posting the
/// difference against the market-changes account. Firefly is the only place
/// the value is kept, so every device and the MCP agent read the same figure.
class RevaluationService {
  const RevaluationService(this._api);

  final FireflyService _api;

  /// The journal written, or null when [account] already holds [target].
  Future<Transaction?> store({
    required Account account,
    required double target,
    required DateTime date,
    double tolerance = 0.005,
  }) async {
    final delta = roundMoney(
      target - account.currentBalance,
      decimals: account.currencyDecimalPlaces,
    );
    if (delta.abs() <= tolerance) return null;

    final market = await _marketAccount(
      marketAccountTypeFor(delta),
      currencyCode: account.currencyCode,
    );
    return _api.createTransaction(
      buildRevaluation(
        asset: account,
        market: market,
        delta: delta,
        date: date,
      ),
    );
  }

  /// Created on first use. Firefly names no counterparty it has not been
  /// asked to make, so the account is made here under the same name.
  Future<Account> _marketAccount(
    String type, {
    required String currencyCode,
  }) async {
    final existing = await _api.getAccounts(types: [type]);
    for (final account in existing) {
      if (account.name == kMarketChangesAccountName) return account;
    }
    return _api.createAccount(
      name: kMarketChangesAccountName,
      type: type,
      currencyCode: currencyCode,
    );
  }
}
