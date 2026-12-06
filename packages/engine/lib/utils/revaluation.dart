import '../models/account.dart';
import '../models/transaction.dart';
import 'money.dart';
import 'transaction_filters.dart';

/// Firefly keeps gains and losses in one revenue and one expense account, so
/// the same name serves both and the type picks which one a posting uses.
const kMarketChangesAccountName = 'Market changes';

/// The Firefly account type a revaluation of [delta] posts against: revenue
/// for a gain, expense for a loss.
String marketAccountTypeFor(double delta) => delta > 0 ? 'revenue' : 'expense';

/// The journal that brings [asset] from its balance to a new value. A gain
/// arrives from [market] as a deposit, a loss leaves for it as a withdrawal,
/// and the journal is tagged so the flow figures can leave it out.
Transaction buildRevaluation({
  required Account asset,
  required Account market,
  required double delta,
  required DateTime date,
}) {
  final gain = delta > 0;
  return Transaction(
    id: '',
    type: gain ? 'deposit' : 'withdrawal',
    date: date,
    amount: roundMoney(delta.abs(), decimals: asset.currencyDecimalPlaces),
    description: 'Revaluation of ${asset.name}',
    sourceName: gain ? market.name : asset.name,
    destinationName: gain ? asset.name : market.name,
    categoryName: '',
    currencySymbol: asset.currencySymbol,
    currencyCode: asset.currencyCode,
    sourceId: gain ? market.id : asset.id,
    destinationId: gain ? asset.id : market.id,
    tags: const [kRevaluationTag],
  );
}
