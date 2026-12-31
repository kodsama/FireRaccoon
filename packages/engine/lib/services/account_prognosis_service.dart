import '../models/account.dart';
import '../models/account_prognosis.dart';
import '../models/bill.dart';
import '../models/recurrence.dart';
import '../models/transaction.dart';
import '../utils/account_balance.dart';
import '../utils/card_payment_projection.dart';
import '../utils/credit_card_payback.dart';
import '../utils/date_range.dart';
import '../utils/money.dart';
import '../utils/transaction_filters.dart';
import 'recurrence_scheduler.dart';

class BillAccountTemplate {
  final String transactionType;
  final String? sourceId;
  final String? sourceName;
  final String? destinationId;
  final String? destinationName;
  final String? categoryName;
  final List<String> tags;

  const BillAccountTemplate({
    required this.transactionType,
    this.sourceId,
    this.sourceName,
    this.destinationId,
    this.destinationName,
    this.categoryName,
    this.tags = const [],
  });
}

DateTime prognosisEndOfNextMonth(DateTime reference) =>
    DateTime(reference.year, reference.month + 2, 1);

class AccountPrognosisService {
  static AccountPrognosisResult compute({
    required List<Account> accounts,
    required List<Transaction> transactions,
    required List<Bill> bills,
    required List<Recurrence> recurrences,
    PrognosisOptions options = const PrognosisOptions(),
    List<CardPaymentProjection> cardPayments = const [],
  }) {
    final reference = options.reference ?? DateTime.now();
    final endOfThisMonth = prognosisHorizonEnd(
      reference,
      PrognosisHorizon.endOfMonth,
    );
    final endOfNextMonth = prognosisHorizonEnd(
      reference,
      PrognosisHorizon.endOfNextMonth,
    );
    final horizonEnd = prognosisHorizonEnd(
      reference,
      options.horizon,
      customDate: options.customHorizonDate,
    );
    final rangeStart = addCalendarDays(reference, 1);
    final flowHorizonEnd = addCalendarDays(horizonEnd, 1);

    return _computeExpected(
      accounts: accounts,
      transactions: transactions,
      bills: bills,
      recurrences: recurrences,
      reference: reference,
      rangeStart: rangeStart,
      flowHorizonEnd: flowHorizonEnd,
      endOfThisMonth: endOfThisMonth,
      endOfNextMonth: endOfNextMonth,
      horizonEnd: horizonEnd,
      options: options,
      cardPayments: cardPayments,
    );
  }

  static AccountPrognosisResult _computeExpected({
    required List<Account> accounts,
    required List<Transaction> transactions,
    required List<Bill> bills,
    required List<Recurrence> recurrences,
    required DateTime reference,
    required DateTime rangeStart,
    required DateTime flowHorizonEnd,
    required DateTime endOfThisMonth,
    required DateTime endOfNextMonth,
    required DateTime horizonEnd,
    required PrognosisOptions options,
    required List<CardPaymentProjection> cardPayments,
  }) {
    final accountsById = {for (final account in accounts) account.id: account};
    final accountsByName = {
      for (final account in accounts) account.name: account,
    };
    final billTemplates = _inferBillTemplates(transactions, accounts);
    final lastDrawn = _lastDrawn(transactions, reference);

    final flows = <ScheduledCashFlow>[
      ..._scheduledTransactionFlows(
        transactions: transactions,
        rangeStart: rangeStart,
        rangeEnd: flowHorizonEnd,
        accountsById: accountsById,
        accountsByName: accountsByName,
      ),
      ..._recurrenceFlows(
        recurrences: recurrences,
        lastDrawn: lastDrawn.byRecurrence,
        transactions: transactions,
        rangeStart: rangeStart,
        rangeEnd: flowHorizonEnd,
      ),
      ..._billFlows(
        bills: bills,
        billTemplates: billTemplates,
        lastDrawn: lastDrawn.byBill,
        transactions: transactions,
        rangeStart: rangeStart,
        rangeEnd: flowHorizonEnd,
      ),
      ..._cardPaymentFlows(cardPayments),
    ];

    final dedupedFlows = _dedupeFlows(flows);
    final eventsByAccount = <String, List<PrognosisEvent>>{};
    final balances = resolvedAccountBalances(
      accounts,
      transactions,
      reference: reference,
    );
    for (final account in accounts) {
      eventsByAccount[account.id] = [];
    }

    for (final flow in dedupedFlows) {
      if (!_shouldIncludeFlow(
        flow,
        options.inclusion,
        accountsById,
        accountsByName,
      )) {
        continue;
      }

      final isCcRelated = _isCreditCardRelated(
        flow,
        accountsById,
        accountsByName,
      );
      final scenarioDeltas = _flowScenarioDeltas(
        flow: flow,
        accountsById: accountsById,
        accountsByName: accountsByName,
        marginPercent: options.marginPercent,
      );

      for (final entry in scenarioDeltas.entries) {
        eventsByAccount
            .putIfAbsent(entry.key, () => [])
            .add(
              PrognosisEvent(
                date: flow.date,
                accountId: entry.key,
                expectedDelta: entry.value.expected,
                pessimisticDelta: entry.value.pessimistic,
                optimisticDelta: entry.value.optimistic,
                description: flow.description,
                source: _flowSource(flow),
                isCreditCardRelated: isCcRelated,
                counted: flow.countedInForecast,
              ),
            );
      }
    }

    final prognoses = accounts
        .where(
          (account) => account.type == 'asset' || account.type == 'liability',
        )
        .map((account) {
          final currentBalance = balances[account.id] ?? account.currentBalance;
          final events = eventsByAccount[account.id] ?? const [];
          final sorted = [...events]..sort((a, b) => a.date.compareTo(b.date));
          final timeline = _buildTimelineRaw(
            startBalance: currentBalance,
            events: [
              for (final event in sorted)
                if (event.counted) event,
            ],
            rangeStart: prognosisStartOfDay(reference),
            rangeEnd: horizonEnd,
          );
          final milestones = _buildMilestones(
            timeline: timeline,
            reference: reference,
            fallback: currentBalance,
          );
          final endOfMonthSnapshot = milestones[PrognosisMilestone.endOfMonth]!;
          final endOfNextMonthSnapshot =
              milestones[PrognosisMilestone.endOfNextMonth]!;
          final firstNegativeDate = _firstNegativeDate(
            timeline: timeline,
            accountType: account.type,
          );
          final showWarning = account.type == 'asset'
              ? firstNegativeDate != null
              : endOfMonthSnapshot.optimistic > currentBalance &&
                    endOfMonthSnapshot.optimistic > 0;

          return AccountPrognosis(
            accountId: account.id,
            accountName: account.name,
            accountType: account.type,
            currencySymbol: account.currencySymbol,
            currentBalance: currentBalance,
            endOfMonth: endOfMonthSnapshot,
            endOfNextMonth: endOfNextMonthSnapshot,
            milestones: milestones,
            showWarning: showWarning,
            firstNegativeDate: firstNegativeDate,
            events: sorted,
            timeline: timeline,
          );
        })
        .toList();

    return AccountPrognosisResult(
      reference: reference,
      endOfThisMonth: endOfThisMonth,
      endOfNextMonth: endOfNextMonth,
      horizonEnd: horizonEnd,
      horizon: options.horizon,
      accounts: prognoses,
    );
  }
}

class _ScenarioDelta {
  final double expected;
  final double pessimistic;
  final double optimistic;

  const _ScenarioDelta({
    required this.expected,
    required this.pessimistic,
    required this.optimistic,
  });
}

bool _shouldIncludeFlow(
  ScheduledCashFlow flow,
  PrognosisInclusionOptions inclusion,
  Map<String, Account> accountsById,
  Map<String, Account> accountsByName,
) {
  final isCcPayment = _isCreditCardPayment(flow, accountsById, accountsByName);
  final ends = _flowEnds(flow, accountsById, accountsByName);

  // A card is an account with the card role, whatever its type. Every other
  // liability is a loan, debt or mortgage, which has its own switch, so
  // leaving cards out no longer drops a loan repayment with them.
  if (!inclusion.includeCreditCards && ends.any(isCreditCardAccount)) {
    return false;
  }
  if (!inclusion.includeLiabilities &&
      ends.any((end) => end.type == 'liability' && !isCreditCardAccount(end))) {
    return false;
  }
  if (_isLeftOut(flow, inclusion)) return false;

  if (flow.source == ScheduledFlowSource.recurrence &&
      !inclusion.includeRecurringTransactions) {
    return false;
  }
  if (flow.source == ScheduledFlowSource.bill && !inclusion.includeBills) {
    return false;
  }
  if (flow.source == ScheduledFlowSource.transaction &&
      !inclusion.includeScheduledTransactions) {
    return false;
  }

  if (!inclusion.includeIncome && flow.transactionType == 'deposit') {
    return false;
  }
  if (!inclusion.includeExpenses && flow.transactionType == 'withdrawal') {
    return false;
  }
  if (!inclusion.includeTransfers &&
      flow.transactionType == 'transfer' &&
      !isCcPayment) {
    return false;
  }

  return true;
}

bool _isLeftOut(ScheduledCashFlow flow, PrognosisInclusionOptions inclusion) {
  final category = categoryGroupKey(flow.categoryName);
  if (inclusion.excludedCategories.any(
    (excluded) => categoryGroupKey(excluded) == category,
  )) {
    return true;
  }
  if (flow.tags.any(inclusion.excludedTags.contains)) return true;
  final words = inclusion.excludedWords
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .toList();
  if (words.isEmpty) return false;
  final fields = [
    flow.description,
    ?flow.categoryName,
    ?flow.notes,
    ...flow.tags,
  ].map((field) => field.toLowerCase()).toList();
  return words.every((word) => fields.any((field) => field.contains(word)));
}

Map<String, _ScenarioDelta> _flowScenarioDeltas({
  required ScheduledCashFlow flow,
  required Map<String, Account> accountsById,
  required Map<String, Account> accountsByName,
  required double marginPercent,
}) {
  final margin = marginPercent.clamp(0, 100) / 100;
  final amounts = _flowAmounts(flow, margin);
  final result = <String, _ScenarioDelta>{};

  void applyAccountDelta(
    String? accountId,
    Account? account,
    double expectedAmount,
    double pessimisticAmount,
    double optimisticAmount, {
    required bool isSource,
    required bool isDestination,
  }) {
    if (accountId == null || account == null) return;

    final expectedSigned = _signedDelta(
      account: account,
      transactionType: flow.transactionType,
      amount: expectedAmount,
      isSource: isSource,
      isDestination: isDestination,
    );
    final altPessimisticSigned = _signedDelta(
      account: account,
      transactionType: flow.transactionType,
      amount: pessimisticAmount,
      isSource: isSource,
      isDestination: isDestination,
    );
    final altOptimisticSigned = _signedDelta(
      account: account,
      transactionType: flow.transactionType,
      amount: optimisticAmount,
      isSource: isSource,
      isDestination: isDestination,
    );

    final pessimisticSigned = account.isLiability
        ? [
            expectedSigned,
            altPessimisticSigned,
            altOptimisticSigned,
          ].reduce((a, b) => a > b ? a : b)
        : [
            expectedSigned,
            altPessimisticSigned,
            altOptimisticSigned,
          ].reduce((a, b) => a < b ? a : b);
    final optimisticSigned = account.isLiability
        ? [
            expectedSigned,
            altPessimisticSigned,
            altOptimisticSigned,
          ].reduce((a, b) => a < b ? a : b)
        : [
            expectedSigned,
            altPessimisticSigned,
            altOptimisticSigned,
          ].reduce((a, b) => a > b ? a : b);

    final existing = result[accountId];
    result[accountId] = _ScenarioDelta(
      expected: (existing?.expected ?? 0) + expectedSigned,
      pessimistic: (existing?.pessimistic ?? 0) + pessimisticSigned,
      optimistic: (existing?.optimistic ?? 0) + optimisticSigned,
    );
  }

  String? resolveId(String? id, String? name) {
    if (id != null && accountsById.containsKey(id)) return id;
    return accountsByName[name]?.id;
  }

  final sourceId = resolveId(flow.sourceId, flow.sourceName);
  final destinationId = resolveId(flow.destinationId, flow.destinationName);
  final sourceAccount = sourceId != null ? accountsById[sourceId] : null;
  final destinationAccount = destinationId != null
      ? accountsById[destinationId]
      : null;

  switch (flow.transactionType) {
    case 'deposit':
      applyAccountDelta(
        destinationId,
        destinationAccount,
        amounts.expected,
        amounts.pessimistic,
        amounts.optimistic,
        isSource: false,
        isDestination: true,
      );
    case 'withdrawal':
      applyAccountDelta(
        sourceId,
        sourceAccount,
        amounts.expected,
        amounts.pessimistic,
        amounts.optimistic,
        isSource: true,
        isDestination: false,
      );
    case 'transfer':
      applyAccountDelta(
        sourceId,
        sourceAccount,
        amounts.expected,
        amounts.pessimistic,
        amounts.optimistic,
        isSource: true,
        isDestination: false,
      );
      applyAccountDelta(
        destinationId,
        destinationAccount,
        amounts.expected * flow.receivedPerUnit,
        amounts.pessimistic * flow.receivedPerUnit,
        amounts.optimistic * flow.receivedPerUnit,
        isSource: false,
        isDestination: true,
      );
  }

  return result;
}

class _FlowAmounts {
  final double expected;
  final double pessimistic;
  final double optimistic;

  const _FlowAmounts({
    required this.expected,
    required this.pessimistic,
    required this.optimistic,
  });
}

_FlowAmounts _flowAmounts(ScheduledCashFlow flow, double margin) {
  final expected = flow.amount;
  if (flow.amountMin != null && flow.amountMax != null) {
    return _FlowAmounts(
      expected: expected,
      pessimistic: flow.amountMax!,
      optimistic: flow.amountMin!,
    );
  }

  return switch (flow.transactionType) {
    'deposit' => _FlowAmounts(
      expected: expected,
      pessimistic: expected * (1 - margin),
      optimistic: expected * (1 + margin),
    ),
    'withdrawal' => _FlowAmounts(
      expected: expected,
      pessimistic: expected * (1 + margin),
      optimistic: expected * (1 - margin),
    ),
    'transfer' => _FlowAmounts(
      expected: expected,
      pessimistic: expected * (1 + margin),
      optimistic: expected * (1 - margin),
    ),
    _ => _FlowAmounts(
      expected: expected,
      pessimistic: expected * (1 - margin),
      optimistic: expected * (1 + margin),
    ),
  };
}

double _signedDelta({
  required Account account,
  required String transactionType,
  required double amount,
  required bool isSource,
  required bool isDestination,
}) {
  return switch (transactionType) {
    'deposit' when isDestination => account.isLiability ? -amount : amount,
    'withdrawal' when isSource => account.isLiability ? amount : -amount,
    'transfer' when isSource => account.isLiability ? amount : -amount,
    'transfer' when isDestination => account.isLiability ? -amount : amount,
    _ => 0,
  };
}

List<PrognosisBalancePoint> _buildTimelineRaw({
  required double startBalance,
  required List<PrognosisEvent> events,
  required DateTime rangeStart,
  required DateTime rangeEnd,
}) {
  final points = <PrognosisBalancePoint>[];
  var expected = startBalance;
  var pessimistic = startBalance;
  var optimistic = startBalance;
  var eventIndex = 0;
  var day = prognosisStartOfDay(rangeStart);

  while (!day.isAfter(rangeEnd)) {
    while (eventIndex < events.length &&
        prognosisStartOfDay(events[eventIndex].date).isAtSameMomentAs(day)) {
      final event = events[eventIndex];
      expected += event.expectedDelta;
      pessimistic += event.pessimisticDelta;
      optimistic += event.optimisticDelta;
      eventIndex++;
    }

    points.add(
      PrognosisBalancePoint(
        date: day,
        expected: expected,
        pessimistic: pessimistic,
        optimistic: optimistic,
      ),
    );
    day = addCalendarDays(day, 1);
  }

  return points;
}

Map<PrognosisMilestone, PrognosisBalanceSnapshot> _buildMilestones({
  required List<PrognosisBalancePoint> timeline,
  required DateTime reference,
  required double fallback,
}) {
  return {
    for (final milestone in prognosisDisplayMilestones)
      milestone: prognosisSnapshotOn(
        timeline,
        prognosisMilestoneDate(reference, milestone),
        fallback,
      ),
  };
}

DateTime? _firstNegativeDate({
  required List<PrognosisBalancePoint> timeline,
  required String accountType,
}) {
  if (accountType != 'asset') return null;
  for (final point in timeline) {
    if (point.expected <= 0) {
      return point.date;
    }
  }
  return null;
}

List<ScheduledCashFlow> _scheduledTransactionFlows({
  required List<Transaction> transactions,
  required DateTime rangeStart,
  required DateTime rangeEnd,
  required Map<String, Account> accountsById,
  required Map<String, Account> accountsByName,
}) {
  final flows = <ScheduledCashFlow>[];
  // Making a day out of a date is the dear part, and nearly every row of a long
  // ledger is nowhere near the range. Two days leave room for any time zone.
  final earliest = rangeStart.subtract(const Duration(days: 2));
  final latest = rangeEnd.add(const Duration(days: 2));
  for (final transaction in transactions) {
    if (transaction.date.isBefore(earliest) ||
        transaction.date.isAfter(latest)) {
      continue;
    }
    final day = prognosisStartOfDay(transaction.date);
    if (day.isBefore(rangeStart) || !day.isBefore(rangeEnd)) continue;
    if (!transaction.resolvedSplits().any(
      (leg) =>
          _transactionTouchesKnownAccount(leg, accountsById, accountsByName),
    )) {
      continue;
    }
    for (final leg in transaction.resolvedSplits()) {
      flows.add(
        ScheduledCashFlow(
          date: day,
          description: leg.description,
          transactionType: leg.type,
          sourceId: leg.sourceId,
          sourceName: leg.sourceName,
          destinationId: leg.destinationId,
          destinationName: leg.destinationName,
          amount: leg.amount,
          receivedPerUnit: receivedPerUnit(leg.amount, leg.foreignAmount),
          billId: leg.billId,
          source: ScheduledFlowSource.transaction,
          categoryName: leg.categoryName,
          tags: leg.tags,
          notes: leg.notes,
        ),
      );
    }
  }
  return flows;
}

/// What each recurring rule and bill last took, from the latest row on or
/// before [reference] that names it. A stored amount drifts from what the bank
/// actually draws as prices change, so the forecast goes by the last real one.
({Map<String, double> byRecurrence, Map<String, double> byBill}) _lastDrawn(
  List<Transaction> transactions,
  DateTime reference,
) {
  final latest = prognosisStartOfDay(reference);
  final byRecurrence = <String, Transaction>{};
  final byBill = <String, Transaction>{};
  void keep(Map<String, Transaction> into, String? id, Transaction row) {
    if (id == null || id.isEmpty) return;
    final kept = into[id];
    if (kept == null || row.date.isAfter(kept.date)) into[id] = row;
  }

  for (final row in transactions) {
    if (row.recurrenceId == null && row.billId == null) continue;
    if (prognosisStartOfDay(row.date).isAfter(latest)) continue;
    keep(byRecurrence, row.recurrenceId, row);
    keep(byBill, row.billId, row);
  }
  // The rule wrote the whole group, however it was split up since. A bill may
  // share one with other spending, so only its own lines are its price.
  double billed(String id, Transaction row) => roundMoney(
    row
        .resolvedSplits()
        .where((leg) => leg.billId == id)
        .fold(0, (sum, leg) => sum + leg.amount),
  );
  return (
    byRecurrence: {
      for (final e in byRecurrence.entries) e.key: e.value.totalAmount,
    },
    byBill: {for (final e in byBill.entries) e.key: billed(e.key, e.value)},
  );
}

List<ScheduledCashFlow> _recurrenceFlows({
  required List<Recurrence> recurrences,
  required Map<String, double> lastDrawn,
  required List<Transaction> transactions,
  required DateTime rangeStart,
  required DateTime rangeEnd,
}) {
  final flows = <ScheduledCashFlow>[];
  // The row a rule wrote stands for it that day, at whatever amount and in
  // however many lines it has been given since.
  final written = {
    for (final row in transactions)
      if (row.recurrenceId case final id?)
        '$id|${prognosisStartOfDay(row.date)}',
  };
  for (final recurrence in recurrences) {
    final expanded = expandRecurrenceCashFlows(
      recurrence: recurrence,
      rangeStart: rangeStart,
      rangeEnd: rangeEnd,
    ).where((flow) => !written.contains('${recurrence.id}|${flow.date}'));
    // A rule of several lines writes a group, and which leg of it a row's
    // amount belongs to is not recorded, so only a single line takes it.
    final drawn = recurrence.transactions.length == 1
        ? lastDrawn[recurrence.id]
        : null;
    flows.addAll(
      drawn == null
          ? expanded.toList()
          : [for (final flow in expanded) _withAmount(flow, drawn)],
    );
  }
  return flows;
}

ScheduledCashFlow _withAmount(ScheduledCashFlow flow, double amount) =>
    ScheduledCashFlow(
      date: flow.date,
      description: flow.description,
      transactionType: flow.transactionType,
      sourceId: flow.sourceId,
      sourceName: flow.sourceName,
      destinationId: flow.destinationId,
      destinationName: flow.destinationName,
      amount: amount,
      amountMin: flow.amountMin,
      amountMax: flow.amountMax,
      billId: flow.billId,
      recurrenceId: flow.recurrenceId,
      source: flow.source,
      categoryName: flow.categoryName,
      tags: flow.tags,
      notes: flow.notes,
      countedInForecast: flow.countedInForecast,
      receivedPerUnit: flow.receivedPerUnit,
    );

List<ScheduledCashFlow> _billFlows({
  required List<Bill> bills,
  required Map<String, BillAccountTemplate> billTemplates,
  required Map<String, double> lastDrawn,
  required List<Transaction> transactions,
  required DateTime rangeStart,
  required DateTime rangeEnd,
}) {
  final flows = <ScheduledCashFlow>[];
  // One O(n) pass replaces a full-list scan per bill occurrence.
  final billTransactionDays = <String>{};
  for (final transaction in transactions) {
    final billId = transaction.billId;
    if (billId == null || billId.isEmpty) continue;
    final day = transaction.date;
    billTransactionDays.add('$billId|${day.year}-${day.month}-${day.day}');
  }
  for (final bill in bills) {
    final template = billTemplates[bill.id];
    if (template == null) continue;

    final billDates = expandBillOccurrences(
      bill: bill,
      rangeStart: rangeStart,
      rangeEnd: rangeEnd,
    );
    for (final date in billDates) {
      if (billTransactionDays.contains(
        '${bill.id}|${date.year}-${date.month}-${date.day}',
      )) {
        continue;
      }
      flows.add(
        ScheduledCashFlow(
          date: date,
          description: bill.name,
          transactionType: template.transactionType,
          sourceId: template.sourceId,
          sourceName: template.sourceName,
          destinationId: template.destinationId,
          destinationName: template.destinationName,
          amount: lastDrawn[bill.id] ?? bill.amountAvg,
          amountMin: bill.amountMin,
          amountMax: bill.amountMax,
          billId: bill.id,
          source: ScheduledFlowSource.bill,
          categoryName: template.categoryName,
          tags: template.tags,
        ),
      );
    }
  }
  return flows;
}

/// One flow per projected card payment, dated on its statement's payment day.
///
/// The description is the card's name: the screen words the row, because it
/// is the only one that knows the language.
List<ScheduledCashFlow> _cardPaymentFlows(
  List<CardPaymentProjection> projections,
) => [
  for (final projection in projections)
    ScheduledCashFlow(
      date: projection.paymentDate,
      description: projection.cardName,
      transactionType: 'transfer',
      sourceId: projection.paybackAccountId,
      sourceName: projection.paybackAccountName,
      destinationName: projection.cardName,
      destinationId: projection.cardId,
      amount: projection.amount,
      source: ScheduledFlowSource.cardPayment,
      countedInForecast: projection.countedInForecast,
    ),
];

Map<String, BillAccountTemplate> _inferBillTemplates(
  List<Transaction> transactions,
  List<Account> accounts,
) {
  final accountIds = accounts.map((account) => account.id).toSet();
  final templates = <String, BillAccountTemplate>{};
  final grouped = <String, List<Transaction>>{};

  for (final transaction in transactions) {
    final billId = transaction.billId;
    if (billId == null || billId.isEmpty) continue;
    grouped.putIfAbsent(billId, () => []).add(transaction);
  }

  for (final entry in grouped.entries) {
    final counts = <String, int>{};
    BillAccountTemplate? best;
    var bestCount = 0;

    for (final transaction in entry.value) {
      final template = BillAccountTemplate(
        transactionType: transaction.type,
        sourceId: transaction.sourceId,
        sourceName: transaction.sourceName,
        destinationId: transaction.destinationId,
        destinationName: transaction.destinationName,
        categoryName: transaction.categoryName,
        tags: transaction.tags,
      );
      final key = _templateKey(template);
      final count = (counts[key] ?? 0) + 1;
      counts[key] = count;
      if (count > bestCount) {
        bestCount = count;
        best = template;
      }
    }

    if (best != null &&
        _templateUsesKnownAccounts(best, accountIds, accounts)) {
      templates[entry.key] = best;
    }
  }

  return templates;
}

bool _templateUsesKnownAccounts(
  BillAccountTemplate template,
  Set<String> accountIds,
  List<Account> accounts,
) {
  final names = accounts.map((account) => account.name).toSet();
  return switch (template.transactionType) {
    'withdrawal' =>
      (template.sourceId != null && accountIds.contains(template.sourceId)) ||
          names.contains(template.sourceName),
    'deposit' =>
      (template.destinationId != null &&
              accountIds.contains(template.destinationId)) ||
          names.contains(template.destinationName),
    'transfer' =>
      ((template.sourceId != null && accountIds.contains(template.sourceId)) ||
              names.contains(template.sourceName)) &&
          ((template.destinationId != null &&
                  accountIds.contains(template.destinationId)) ||
              names.contains(template.destinationName)),
    _ => false,
  };
}

String _templateKey(BillAccountTemplate template) {
  return '${template.transactionType}|${template.sourceId}|${template.sourceName}|'
      '${template.destinationId}|${template.destinationName}';
}

List<ScheduledCashFlow> _dedupeFlows(List<ScheduledCashFlow> flows) {
  final sorted = [...flows]
    ..sort((a, b) {
      final priority = _flowPriority(a).compareTo(_flowPriority(b));
      if (priority != 0) return priority;
      return a.date.compareTo(b.date);
    });

  // Two flows are one payment only when they come from different places: two
  // equal rows on one day are two payments.
  final result = <ScheduledCashFlow>[];
  final kept = <String, int>{};
  var matched = <String, int>{};
  var added = <String>[];
  int? priority;
  for (final flow in sorted) {
    if (_flowPriority(flow) != priority) {
      priority = _flowPriority(flow);
      for (final key in added) {
        kept[key] = (kept[key] ?? 0) + 1;
      }
      added = [];
      matched = {};
    }
    final key = _flowKey(flow);
    final already = matched[key] ?? 0;
    if (already < (kept[key] ?? 0)) {
      matched[key] = already + 1;
      continue;
    }
    added.add(key);
    result.add(flow);
  }
  return result;
}

int _flowPriority(ScheduledCashFlow flow) {
  if (flow.source == ScheduledFlowSource.transaction) return 0;
  if (flow.source == ScheduledFlowSource.recurrence) return 1;
  if (flow.source == ScheduledFlowSource.bill) return 2;
  return 3;
}

String _flowKey(ScheduledCashFlow flow) {
  final date = prognosisStartOfDay(flow.date).toIso8601String();
  final amount = flow.amount.toStringAsFixed(2);
  return switch (flow.transactionType) {
    'withdrawal' =>
      '$date|withdrawal|${flow.sourceId}|${flow.sourceName}|$amount',
    'deposit' =>
      '$date|deposit|${flow.destinationId}|${flow.destinationName}|$amount',
    'transfer' =>
      '$date|transfer|${flow.sourceId}|${flow.sourceName}|'
          '${flow.destinationId}|${flow.destinationName}|$amount',
    _ =>
      '$date|${flow.transactionType}|${flow.sourceId}|${flow.sourceName}|'
          '${flow.destinationId}|${flow.destinationName}|$amount',
  };
}

bool _transactionTouchesKnownAccount(
  Transaction transaction,
  Map<String, Account> accountsById,
  Map<String, Account> accountsByName,
) {
  final sourceKnown =
      (transaction.sourceId != null &&
          accountsById.containsKey(transaction.sourceId)) ||
      accountsByName.containsKey(transaction.sourceName);
  final destinationKnown =
      (transaction.destinationId != null &&
          accountsById.containsKey(transaction.destinationId)) ||
      accountsByName.containsKey(transaction.destinationName);
  return sourceKnown || destinationKnown;
}

List<Account> _flowEnds(
  ScheduledCashFlow flow,
  Map<String, Account> accountsById,
  Map<String, Account> accountsByName,
) => [
  ?(accountsById[flow.sourceId] ?? accountsByName[flow.sourceName]),
  ?(accountsById[flow.destinationId] ?? accountsByName[flow.destinationName]),
];

bool _isCreditCardPayment(
  ScheduledCashFlow flow,
  Map<String, Account> accountsById,
  Map<String, Account> accountsByName,
) {
  if (flow.transactionType != 'transfer') return false;

  Account? destination;
  if (flow.destinationId != null) {
    destination = accountsById[flow.destinationId];
  }
  destination ??= accountsByName[flow.destinationName];
  if (destination == null) return false;

  return destination.type == 'liability' || destination.role == 'ccAsset';
}

bool _isCreditCardRelated(
  ScheduledCashFlow flow,
  Map<String, Account> accountsById,
  Map<String, Account> accountsByName,
) {
  if (_isCreditCardPayment(flow, accountsById, accountsByName)) return true;

  Account? source;
  if (flow.sourceId != null) {
    source = accountsById[flow.sourceId];
  }
  source ??= accountsByName[flow.sourceName];
  if (source != null &&
      (source.type == 'liability' || source.role == 'ccAsset')) {
    return true;
  }

  Account? destination;
  if (flow.destinationId != null) {
    destination = accountsById[flow.destinationId];
  }
  destination ??= accountsByName[flow.destinationName];
  if (destination != null &&
      (destination.type == 'liability' || destination.role == 'ccAsset')) {
    return true;
  }

  return false;
}

PrognosisEventSource _flowSource(ScheduledCashFlow flow) {
  return switch (flow.source) {
    ScheduledFlowSource.recurrence => PrognosisEventSource.recurrence,
    ScheduledFlowSource.bill => PrognosisEventSource.bill,
    ScheduledFlowSource.cardPayment => PrognosisEventSource.cardPayment,
    ScheduledFlowSource.transaction =>
      PrognosisEventSource.scheduledTransaction,
  };
}

List<double> forwardAccountBalanceSparkline(AccountPrognosis prognosis) {
  return prognosis.forwardSparkline;
}
