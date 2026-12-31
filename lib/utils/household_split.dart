import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import '../models/people_models.dart';

/// Tag on a transfer that pays back an amount the household owes.
const String kSettlementTag = 'settlement';

/// Whole kr. Shares are cut in whole kr so nobody is asked to pay öre.
int wholeKr(double amount) => amount.round();

/// Divides [total] whole kr between the keys of [weights] in proportion to
/// their weights, so the shares add to exactly [total].
///
/// Each key first gets the whole kr under its exact share. The kr left over go
/// one each to the keys with the largest fractions, ties to the smaller key,
/// so the same expense always splits the same way.
Map<String, int> splitWholeKr(int total, Map<String, double> weights) {
  final result = {for (final key in weights.keys) key: 0};
  final positive = {
    for (final entry in weights.entries)
      if (entry.value > 0) entry.key: entry.value,
  };
  final weightSum = positive.values.fold(0.0, (sum, w) => sum + w);
  if (total <= 0 || weightSum <= 0) return result;

  final exact = {
    for (final entry in positive.entries)
      entry.key: total * entry.value / weightSum,
  };
  final floors = {
    for (final entry in exact.entries) entry.key: entry.value.floor(),
  };
  var remaining = total - floors.values.fold(0, (sum, kr) => sum + kr);

  final byFraction = exact.keys.toList()
    ..sort((a, b) {
      final byFraction = (exact[b]! - floors[b]!).compareTo(
        exact[a]! - floors[a]!,
      );
      return byFraction != 0 ? byFraction : a.compareTo(b);
    });
  for (final key in byFraction) {
    if (remaining == 0) break;
    floors[key] = floors[key]! + 1;
    remaining--;
  }

  for (final entry in floors.entries) {
    result[entry.key] = entry.value;
  }
  return result;
}

/// Ratio weight of every person in the household. With no configured ratio
/// everyone weighs the same; once one is set, a person without an entry
/// carries no share.
Map<String, double> householdWeights(AccountOwnershipConfig config) {
  final configured = config.household.weights;
  return {
    for (final person in config.people)
      person.id: configured.isEmpty ? 1.0 : (configured[person.id] ?? 0.0),
  };
}

/// Weights as they are stored. Weights that all agree mean the same as no
/// ratio at all, so they are stored as none and stay equal as people join.
Map<String, double> normalizeHouseholdWeights(Map<String, double> weights) {
  if (weights.isEmpty) return const {};
  final first = weights.values.first;
  final allEqual = weights.values.every((w) => w == first);
  return allEqual && first > 0 ? const {} : weights;
}

/// Ownership of [accountId] restricted to people in the household.
Map<String, double> _householdOwners(
  String? accountId,
  AccountOwnershipConfig config,
) {
  if (accountId == null) return const {};
  final ownership = config.accountOwnerships[accountId];
  if (ownership == null) return const {};
  final householdIds = {for (final person in config.people) person.id};
  return {
    for (final entry in ownership.personShares.entries)
      if (householdIds.contains(entry.key)) entry.key: entry.value,
  };
}

/// One withdrawal the household shares, with its kr per payer and per share.
class SharedExpense {
  final String id;
  final DateTime date;
  final String description;
  final int amountKr;
  final String? sourceAccountId;

  /// Kr paid by each person, from the paying account's shares. Empty when the
  /// expense is tagged shared but its account has no owner in the household.
  final Map<String, int> paidBy;

  /// Kr each person owes for this expense.
  final Map<String, int> shareOf;

  const SharedExpense({
    required this.id,
    required this.date,
    required this.description,
    required this.amountKr,
    required this.sourceAccountId,
    required this.paidBy,
    required this.shareOf,
  });

  bool get hasPayer => paidBy.isNotEmpty;
}

/// A payment between two people that settles part of what they owe.
class Settlement {
  final String id;
  final DateTime date;
  final String fromId;
  final String toId;
  final int amountKr;

  const Settlement({
    required this.id,
    required this.date,
    required this.fromId,
    required this.toId,
    required this.amountKr,
  });
}

/// [fromId] still owes [toId] [amountKr].
class Transfer {
  final String fromId;
  final String toId;
  final int amountKr;

  const Transfer({
    required this.fromId,
    required this.toId,
    required this.amountKr,
  });

  @override
  bool operator ==(Object other) =>
      other is Transfer &&
      other.fromId == fromId &&
      other.toId == toId &&
      other.amountKr == amountKr;

  @override
  int get hashCode => Object.hash(fromId, toId, amountKr);
}

bool _isTagged(Transaction transaction, String tag) {
  final wanted = tag.trim().toLowerCase();
  return transaction.tags.any((t) => t.trim().toLowerCase() == wanted);
}

/// What [transaction] comes to in [currencyCode], or null when it does not say.
/// Without a [currencyCode] the amount stands as it is.
double? _amountIn(String? currencyCode, Transaction transaction) =>
    currencyCode == null || transaction.currencyCode == currencyCode
    ? transaction.amount
    : transaction.foreignCurrencyCode == currencyCode
    ? transaction.foreignAmount
    : null;

/// Withdrawals tagged with the household's shared tag or paid from an account
/// that two or more people own. Transfers are never expenses: moving money
/// between accounts costs nothing.
///
/// One with no amount in [currencyCode] is left out and handed to [onOther].
List<SharedExpense> sharedExpenses({
  required Iterable<Transaction> transactions,
  required AccountOwnershipConfig config,
  String? currencyCode,
  void Function(Transaction transaction)? onOther,
}) {
  final weights = householdWeights(config);
  final expenses = <SharedExpense>[];
  for (final transaction in transactions) {
    if (transaction.type != 'withdrawal') continue;
    final owners = _householdOwners(transaction.sourceId, config);
    final sharedAccount = owners.length > 1;
    if (!sharedAccount && !_isTagged(transaction, config.household.sharedTag)) {
      continue;
    }
    final amount = _amountIn(currencyCode, transaction);
    if (amount == null) {
      onOther?.call(transaction);
      continue;
    }
    final amountKr = wholeKr(amount);
    expenses.add(
      SharedExpense(
        id: transaction.id,
        date: transaction.date,
        description: transaction.description,
        amountKr: amountKr,
        sourceAccountId: transaction.sourceId,
        paidBy: owners.isEmpty ? const {} : splitWholeKr(amountKr, owners),
        shareOf: splitWholeKr(amountKr, weights),
      ),
    );
  }
  return expenses;
}

/// The household member who owns the largest share of [accountId], or null
/// when no household member owns it.
String? _primaryOwner(String? accountId, AccountOwnershipConfig config) {
  final owners = _householdOwners(accountId, config);
  String? best;
  for (final entry in owners.entries) {
    if (entry.value <= 0) continue;
    if (best == null || entry.value > owners[best]!) best = entry.key;
  }
  return best;
}

/// Transfers tagged [kSettlementTag] between accounts of two household members.
List<Settlement> settlements({
  required Iterable<Transaction> transactions,
  required AccountOwnershipConfig config,
  String? currencyCode,
}) {
  final result = <Settlement>[];
  for (final transaction in transactions) {
    if (transaction.type != 'transfer' ||
        !_isTagged(transaction, kSettlementTag)) {
      continue;
    }
    final from = _primaryOwner(transaction.sourceId, config);
    final to = _primaryOwner(transaction.destinationId, config);
    if (from == null || to == null || from == to) continue;
    final amount = _amountIn(currencyCode, transaction);
    if (amount == null) continue;
    result.add(
      Settlement(
        id: transaction.id,
        date: transaction.date,
        fromId: from,
        toId: to,
        amountKr: wholeKr(amount),
      ),
    );
  }
  return result;
}

/// Kr each person is owed (positive) or owes (negative) once every expense is
/// paid and every settlement made. Expenses without a payer are left out, so
/// the positions sum to zero.
Map<String, int> netPositions({
  required Iterable<SharedExpense> expenses,
  required Iterable<Settlement> settled,
  required Iterable<String> personIds,
}) {
  final ids = personIds.toList();
  final net = {for (final id in ids) id: 0};
  for (final expense in expenses) {
    if (!expense.hasPayer) continue;
    for (final id in ids) {
      net[id] =
          net[id]! + (expense.paidBy[id] ?? 0) - (expense.shareOf[id] ?? 0);
    }
  }
  for (final payment in settled) {
    if (!net.containsKey(payment.fromId) || !net.containsKey(payment.toId)) {
      continue;
    }
    net[payment.fromId] = net[payment.fromId]! + payment.amountKr;
    net[payment.toId] = net[payment.toId]! - payment.amountKr;
  }
  return net;
}

/// Greedy payments that clear [net]: the largest debtor pays the largest
/// creditor until one side is square.
List<Transfer> settlementPlan(Map<String, int> net) {
  int byAmountThenId(MapEntry<String, int> a, MapEntry<String, int> b) {
    final byAmount = b.value.abs().compareTo(a.value.abs());
    return byAmount != 0 ? byAmount : a.key.compareTo(b.key);
  }

  final debtors = net.entries.where((e) => e.value < 0).toList()
    ..sort(byAmountThenId);
  final creditors = net.entries.where((e) => e.value > 0).toList()
    ..sort(byAmountThenId);
  final owed = {for (final e in debtors) e.key: -e.value};
  final due = {for (final e in creditors) e.key: e.value};

  final plan = <Transfer>[];
  var d = 0;
  var c = 0;
  while (d < debtors.length && c < creditors.length) {
    final from = debtors[d].key;
    final to = creditors[c].key;
    final amount = owed[from]! < due[to]! ? owed[from]! : due[to]!;
    plan.add(Transfer(fromId: from, toId: to, amountKr: amount));
    owed[from] = owed[from]! - amount;
    due[to] = due[to]! - amount;
    if (owed[from] == 0) d++;
    if (due[to] == 0) c++;
  }
  return plan;
}

/// Whether [viewerId] may see [expense]: the paying account must be one they
/// hold a share of, or one nobody owns. A null viewer sees everything.
bool canViewExpense({
  required SharedExpense expense,
  required AccountOwnershipConfig config,
  required String? viewerId,
}) {
  final accountId = expense.sourceAccountId;
  if (accountId == null) return true;
  return config.getOwnershipRatio(accountId, viewerId) > 0;
}

/// The household's split as seen by one viewer for one month.
class HouseholdSplit {
  /// Shared expenses of the month the viewer may see, newest first.
  final List<SharedExpense> monthExpenses;

  /// Kr paid and owed per person across every shared expense of the month.
  /// Totals are shared by the whole household, so no viewer filter applies.
  final Map<String, int> monthPaidKr;
  final Map<String, int> monthShareKr;

  /// What is still owed across all time, after every settlement.
  final List<Transfer> outstanding;

  /// Shared expenses of the month that count for nothing here, for want of an
  /// amount in the household's currency.
  final int monthOtherCurrency;

  const HouseholdSplit({
    required this.monthExpenses,
    required this.monthPaidKr,
    required this.monthShareKr,
    required this.outstanding,
    this.monthOtherCurrency = 0,
  });
}

HouseholdSplit householdSplitFor({
  required Iterable<Transaction> transactions,
  required AccountOwnershipConfig config,
  required int year,
  required int month,
  required String? viewerId,
  String? currencyCode,
}) {
  var otherCurrency = 0;
  final all = sharedExpenses(
    transactions: transactions,
    config: config,
    currencyCode: currencyCode,
    onOther: (row) {
      if (row.date.year == year && row.date.month == month) otherCurrency++;
    },
  );
  final ids = [for (final person in config.people) person.id];
  final outstanding = settlementPlan(
    netPositions(
      expenses: all,
      settled: settlements(
        transactions: transactions,
        config: config,
        currencyCode: currencyCode,
      ),
      personIds: ids,
    ),
  );

  final inMonth = all
      .where((e) => e.date.year == year && e.date.month == month)
      .toList();
  final paid = {for (final id in ids) id: 0};
  final share = {for (final id in ids) id: 0};
  for (final expense in inMonth) {
    for (final id in ids) {
      paid[id] = paid[id]! + (expense.paidBy[id] ?? 0);
      share[id] = share[id]! + (expense.shareOf[id] ?? 0);
    }
  }

  final visible =
      inMonth
          .where(
            (e) =>
                canViewExpense(expense: e, config: config, viewerId: viewerId),
          )
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  return HouseholdSplit(
    monthOtherCurrency: otherCurrency,
    monthExpenses: visible,
    monthPaidKr: paid,
    monthShareKr: share,
    outstanding: outstanding,
  );
}

/// The account a settlement moves money out of or into for [personId]: the
/// asset account they hold the largest share of.
Account? settlementAccountFor({
  required String personId,
  required AccountOwnershipConfig config,
  required Iterable<Account> accounts,
}) {
  Account? best;
  var bestShare = 0.0;
  for (final account in accounts) {
    if (account.type != 'asset') continue;
    final share = _householdOwners(account.id, config)[personId] ?? 0;
    if (share > bestShare) {
      best = account;
      bestShare = share;
    }
  }
  return best;
}

/// A settlement transfer of [transfer] kr from [from] to [to] on [date].
Transaction settlementTransaction({
  required Transfer transfer,
  required Account from,
  required Account to,
  required DateTime date,
  required String description,
}) {
  return Transaction(
    id: '',
    type: 'transfer',
    date: date,
    amount: transfer.amountKr.toDouble(),
    description: description,
    sourceName: from.name,
    sourceId: from.id,
    destinationName: to.name,
    destinationId: to.id,
    categoryName: '',
    currencySymbol: from.currencySymbol,
    currencyCode: from.currencyCode,
    tags: const [kSettlementTag],
  );
}
