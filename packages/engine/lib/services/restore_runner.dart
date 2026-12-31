import '../models/attachment.dart';
import '../models/bill.dart';
import '../models/budget.dart';
import '../models/currency.dart';
import '../models/liability.dart';
import '../models/piggy_bank.dart';
import '../models/recurrence.dart';
import '../models/transaction.dart';
import '../utils/budget_period.dart';
import 'backup_service.dart';
import 'firefly_service.dart';
import 'restore_planner.dart';

/// What became of one step.
class RestoreOutcome {
  const RestoreOutcome({
    required this.step,
    required this.applied,
    this.newId,
    this.error,
  });

  final RestoreStep step;
  final bool applied;

  /// Firefly's id for a row put back, which is never the one it had.
  final String? newId;
  final String? error;

  Map<String, Object?> toJson() => {
    ...step.toJson(),
    'applied': applied,
    if (newId != null) 'new_id': newId,
    if (error != null) 'error': error,
  };
}

/// Applies a [RestorePlan] to a Firefly instance.
///
/// A row put back is a new row: Firefly assigns ids and an API client cannot ask
/// for one, so a recreated account comes back under a new id and everything
/// naming the old one is pointed at the new one as the run goes. The mapping is
/// reported, because a restore that silently renumbers someone's ledger is worse
/// than one that says what it did.
///
/// A step that fails does not stop the run. The rest of a restore is still worth
/// having, and the outcome list is where the failures are, one line each.
class RestoreRunner {
  /// [readFile] reads one part of the backup by its name, for the files that
  /// were attached to rows. [remapped] carries over what an earlier run, or a
  /// change since, already gave new ids.
  RestoreRunner(
    this._api, {
    this.readFile,
    Map<String, Map<String, String>> remapped = const {},
  }) : _remapped = {
         for (final MapEntry(:key, :value) in remapped.entries) key: {...value},
       };

  final FireflyService _api;
  final Future<List<int>?> Function(String name)? readFile;

  /// Kept per type: Firefly numbers each table on its own, so account 3 and
  /// category 3 are different rows with the same id.
  final Map<String, Map<String, String>> _remapped;

  List<FireflyCurrency>? _currencies;

  /// Old id to new id by type, for rows this run recreated.
  Map<String, Map<String, String>> get remappedIds =>
      Map.unmodifiable(_remapped);

  /// Runs [plan], reporting each step as it finishes.
  ///
  /// [onStep] is exact, unlike a backup's: a plan knows how many rows it will
  /// touch before it touches the first.
  Future<List<RestoreOutcome>> apply(
    RestorePlan plan, {
    void Function(int done, int total)? onStep,
  }) async {
    final outcomes = <RestoreOutcome>[];
    for (final step in plan.steps) {
      try {
        final newId = await _applyStep(step);
        if (newId != null) (_remapped[step.type] ??= {})[step.id] = newId;
        outcomes.add(RestoreOutcome(step: step, applied: true, newId: newId));
      } on Object catch (error) {
        outcomes.add(
          RestoreOutcome(step: step, applied: false, error: '$error'),
        );
      }
      onStep?.call(outcomes.length, plan.steps.length);
    }
    return outcomes;
  }

  Future<String?> _applyStep(RestoreStep step) => switch (step.action) {
    RestoreAction.create => _create(step),
    RestoreAction.update => _update(step),
    RestoreAction.delete => _delete(step),
  };

  Future<String?> _create(RestoreStep step) async {
    final row = step.row;
    switch (step.type) {
      case 'accounts':
        return _createAccount(row);
      case 'categories':
        final created = await _api.createCategory(
          _string(row['name']),
          notes: row['notes'] as String?,
        );
        return created.id;
      case 'tags':
        final created = await _api.createTag(
          _string(row['name']),
          description: row['description'] as String?,
        );
        return created.id;
      case 'budgets':
        final created = await _api.createBudget(await _budgetInput(row));
        return created.id;
      case 'bills':
        final created = await _api.createBill(_billInput(row));
        return created.id;
      case 'piggy_banks':
        final created = await _api.createPiggyBank(
          _piggyInput(row, withSavings: true),
        );
        return created.id;
      case 'recurrences':
        final created = await _api.createRecurrence(_recurrenceInput(row));
        _remapLines(row, created);
        return created.id;
      case 'transactions':
        final created = await _api.createTransaction(_transaction(row, null));
        _remapJournals(row, created);
        return created.id;
      case 'attachments':
        final bytes = await readFile?.call(backupAttachmentFile(step.id));
        if (bytes == null) {
          throw StateError('This backup does not hold the file itself');
        }
        final [type, owner] = attachmentOwner(row).split('/');
        return _api.createAttachment(
          Attachment.fromRow(row).movedTo(_live(type, owner)),
          bytes,
        );
      default:
        throw ArgumentError('cannot create a ${step.type} row');
    }
  }

  Future<String?> _update(RestoreStep step) async {
    final row = step.row;
    // A row being updated is still in the ledger, under the id it always had.
    final id = step.id;
    switch (step.type) {
      case 'accounts':
        await _api.updateAccount(
          id,
          name: _string(row['name']),
          iban: row['iban'] as String?,
          bic: row['bic'] as String?,
          accountNumber: row['account_number'] as String?,
          notes: _emptied(row, 'notes'),
          active: row['active'] as bool?,
          role: row['role'] as String?,
          currencyCode: row['currency_code'] as String?,
          liabilityType: row['liability_type'] as String?,
          liabilityDirection: row['liability_direction'] as String?,
          includeNetWorth: row['include_net_worth'] as bool?,
          openingBalance: _double(row['opening_balance']),
          openingBalanceDate: _date(row['opening_balance_date']),
          virtualBalance: _double(row['virtual_balance']),
          interest: _double(row['interest']),
          interestPeriod: row['interest_period'] as String?,
          monthlyPaymentDate: _date(row['monthly_payment_date']),
        );
      case 'categories':
        await _api.updateCategory(
          id,
          _string(row['name']),
          notes: _emptied(row, 'notes'),
        );
      case 'tags':
        await _api.updateTag(
          id,
          _string(row['name']),
          description: _emptied(row, 'description'),
        );
      case 'budgets':
        await _api.updateBudget(id, await _budgetInput(row));
      case 'bills':
        final saved = await _api.updateBill(id, _billInput(row));
        _refuseKept(row, {
          'notes': saved.notes,
          'end_date': saved.endDate,
          'extension_date': saved.extensionDate,
        });
      case 'piggy_banks':
        final saved = await _api.updatePiggyBank(id, _piggyInput(row));
        _refuseKept(row, {'object_group_title': saved.objectGroupTitle});
      case 'recurrences':
        // Given the live rule, only a schedule that changed is sent. Firefly
        // refuses some of the schedules it holds when they are sent back.
        final live = await _api.getRecurrence(id);
        await _api.updateRecurrence(id, _recurrenceInput(row), current: live);
      case 'transactions':
        await _updateTransaction(row, id);
      default:
        throw ArgumentError('cannot update a ${step.type} row');
    }
    return null;
  }

  Future<String?> _delete(RestoreStep step) async {
    final id = step.id;
    switch (step.type) {
      case 'accounts':
        await _api.deleteAccount(id);
      case 'categories':
        await _api.deleteCategory(id);
      case 'tags':
        await _api.deleteTag(id);
      case 'budgets':
        await _api.deleteBudget(id);
      case 'bills':
        await _api.deleteBill(id);
      case 'piggy_banks':
        await _api.deletePiggyBank(id);
      case 'recurrences':
        await _api.deleteRecurrence(id);
      case 'transactions':
        await _api.deleteTransaction(id);
      case 'attachments':
        await _api.deleteAttachment(id);
      default:
        throw ArgumentError('cannot delete a ${step.type} row');
    }
    return null;
  }

  /// The same for a repeating transaction. A row says what its lines were
  /// called only when it was kept for undoing a deletion.
  void _remapLines(Map<String, Object?> row, Recurrence created) {
    final lines = [...created.transactions];
    for (final line in row['transactions'] as List? ?? const []) {
      if (line is! Map || line['id'] == null) continue;
      final index = lines.indexWhere(
        (other) =>
            other.description == line['description'] &&
            other.amount == _double(line['amount']),
      );
      if (index < 0) continue;
      final to = lines.removeAt(index).id;
      if (to != null) {
        (_remapped['recurrence_lines'] ??= {})['${line['id']}'] = to;
      }
    }
  }

  /// Notes which new line stands for which old one, so the files on it follow.
  /// Paired by what they say, since Firefly need not answer in the order asked.
  void _remapJournals(Map<String, Object?> row, Transaction created) {
    final legs = [
      for (final leg in (row['splits'] as List? ?? const []))
        if (leg is Map) leg,
    ];
    final known = {for (final leg in legs) '${leg['journal_id']}'};
    final written = created.resolvedSplits();
    final kept = known.intersection({
      for (final line in written) '${line.journalId}',
    });
    final lines = [
      for (final line in written)
        if (!kept.contains(line.journalId)) line,
    ];
    for (final leg in legs) {
      if (kept.contains('${leg['journal_id']}')) continue;
      final index = lines.indexWhere(
        (line) =>
            line.description == leg['description'] &&
            (line.amount - (_double(leg['amount']) ?? 0)).abs() < 1e-9,
      );
      if (index < 0) continue;
      final to = lines.removeAt(index).journalId;
      final from = leg['journal_id'];
      if (from != null && to != null) {
        (_remapped['journals'] ??= {})['$from'] = to;
      }
    }
  }

  /// The backup is the whole of what the group should be, so a leg added since
  /// goes.
  ///
  /// A reconciled leg is written open and closed again afterwards. Firefly will
  /// not take an amount or an account on one that stays reconciled, so sent as
  /// it was, the figures stayed wrong and the step still counted as applied.
  Future<void> _updateTransaction(Map<String, Object?> row, String id) async {
    final live = await _api.getTransaction(id);
    final wanted = _transaction(
      row,
      id,
      liveLines: {for (final leg in live.resolvedSplits()) ?leg.journalId},
    );
    var edit = wanted.withReconciled(false).asEditOf(live);
    // Backups from before interest dates were kept say nothing about them, and
    // that is no reason to take one off.
    final saysInterest = (row['splits']! as List).any(
      (leg) => leg is Map && leg.containsKey('interest_date'),
    );
    if (!saysInterest) {
      edit = edit.copyWith(
        clearedFields: edit.clearedFields.difference({'interest_date'}),
      );
    }
    final written = await _api.updateTransaction(edit);
    _remapJournals(row, written);
    final closed = [
      for (final leg in wanted.resolvedSplits())
        if (leg.reconciled) leg,
    ];
    if (closed.isEmpty) return;
    // Matched on what the leg says, since Firefly gave each a new journal and
    // need not answer in the order it was asked. Two lines may share a text and
    // an amount, so the ones that agree on everything are taken first.
    bool alike(Transaction a, Transaction b) =>
        a.description == b.description && (a.amount - b.amount).abs() < 0.005;
    bool same(Transaction a, Transaction b) =>
        alike(a, b) &&
        a.sourceId == b.sourceId &&
        a.destinationId == b.destinationId &&
        a.categoryName == b.categoryName;
    final legs = [...written.resolvedSplits()];
    for (final matches in [same, alike]) {
      for (var i = 0; i < legs.length; i++) {
        if (legs[i].reconciled) continue;
        final index = closed.indexWhere((other) => matches(other, legs[i]));
        if (index < 0) continue;
        closed.removeAt(index);
        legs[i] = legs[i].copyWith(reconciled: true);
      }
    }
    if (closed.isNotEmpty) {
      throw StateError('restored, but could not be marked reconciled again');
    }
    await _api.updateTransaction(
      written.isSplitGroup
          ? written.copyWith(splits: legs)
          : written.withReconciled(true),
    );
  }

  /// A liability carries fields `createAccount` has nowhere to put, so it goes
  /// back as one. Everything else is created and then filled in, because the
  /// create call takes a name, a type and a currency and nothing else.
  Future<String> _createAccount(Map<String, Object?> row) async {
    final type = _string(row['type']);
    if (type.startsWith('liabilit')) {
      final created = await _api.createLiability(
        LiabilityInput(
          name: _string(row['name']),
          currencyCode: _string(row['currency_code'], fallback: 'EUR'),
          liabilityType: LiabilityType.values.firstWhere(
            (value) => value.apiValue == row['liability_type'],
            orElse: () => LiabilityType.debt,
          ),
          liabilityDirection: LiabilityDirection.values.firstWhere(
            (value) => value.apiValue == row['liability_direction'],
            orElse: () => LiabilityDirection.credit,
          ),
          amountOwed: _double(row['opening_balance']),
          startDate: _date(row['opening_balance_date']),
          interest: _double(row['interest']),
          interestPeriod: InterestPeriod.values
              .where((value) => value.apiValue == row['interest_period'])
              .firstOrNull,
          includeNetWorth: row['include_net_worth'] as bool? ?? true,
          iban: row['iban'] as String?,
          bic: row['bic'] as String?,
          accountNumber: row['account_number'] as String?,
          notes: _emptied(row, 'notes'),
        ),
      );
      return created.id;
    }
    final created = await _api.createAccount(
      name: _string(row['name']),
      type: type,
      currencyCode: _string(row['currency_code'], fallback: 'EUR'),
      role: row['role'] as String?,
      monthlyPaymentDate: _date(row['monthly_payment_date']),
    );
    try {
      await _api.updateAccount(
        created.id,
        iban: row['iban'] as String?,
        bic: row['bic'] as String?,
        accountNumber: row['account_number'] as String?,
        notes: _emptied(row, 'notes'),
        active: row['active'] as bool?,
        includeNetWorth: row['include_net_worth'] as bool?,
        openingBalance: _double(row['opening_balance']),
        openingBalanceDate: _date(row['opening_balance_date']),
        virtualBalance: _double(row['virtual_balance']),
      );
    } on Object {
      // Left behind, each new try would add another account of this name.
      await _api.deleteAccount(created.id);
      rethrow;
    }
    return created.id;
  }

  /// Firefly reads an auto-budget's currency by id and ignores the code.
  Future<String?> _currencyId(String? code) async {
    if (code == null || code.isEmpty) return null;
    final currencies = _currencies ??= await _api.getCurrencies();
    final id = currencies.where((c) => c.code == code).firstOrNull?.id;
    // Left out, the budget would count in whatever currency Firefly defaults to.
    if (id == null) throw StateError('Firefly has no currency $code');
    return id;
  }

  Future<BudgetInput> _budgetInput(Map<String, Object?> row) async =>
      BudgetInput(
        currencyId: row['auto_budget_type'] == null
            ? null
            : await _currencyId(row['currency_code'] as String?),
        name: _string(row['name']),
        active: row['active'] as bool? ?? true,
        notes: _emptied(row, 'notes'),
        autoBudgetType: AutoBudgetType.values.firstWhere(
          (type) => type.apiValue == row['auto_budget_type'],
          orElse: () => AutoBudgetType.none,
        ),
        autoBudgetAmount: _double(row['auto_budget_amount']),
        autoBudgetPeriod: AutoBudgetPeriod.values
            .where((period) => period.apiValue == row['auto_budget_period'])
            .firstOrNull,
        currencyCode: _string(row['currency_code'], fallback: 'EUR'),
      );

  /// Firefly (6.6.6) has no way to empty these, so a row that had none and has
  /// one now is not back to what the backup says.
  void _refuseKept(Map<String, Object?> row, Map<String, Object?> saved) {
    final kept = [
      for (final MapEntry(:key, :value) in saved.entries)
        if ('${value ?? ''}'.trim().isNotEmpty && _emptied(row, key) == '') key,
    ];
    if (kept.isEmpty) return;
    throw StateError(
      'Firefly III cannot empty ${kept.join(', ')} through its API. '
      'Everything else on this row was restored.',
    );
  }

  /// What the backup says of [key], with nothing there as empty rather than
  /// null, which an update takes as not mentioned. Null when the backup is from
  /// a version that did not keep the field.
  String? _emptied(Map<String, Object?> row, String key) =>
      row.containsKey(key) ? row[key] as String? ?? '' : null;

  BillInput _billInput(Map<String, Object?> row) => BillInput(
    name: _string(row['name']),
    amountMin: _double(row['amount_min']) ?? 0,
    amountMax: _double(row['amount_max']) ?? 0,
    currencyCode: _string(row['currency_code'], fallback: 'EUR'),
    date: _date(row['date']) ?? DateTime.now(),
    repeatFrequency: BillRepeatFrequency.values.firstWhere(
      (frequency) => frequency.apiValue == row['repeat_freq'],
      orElse: () => BillRepeatFrequency.monthly,
    ),
    skip: (row['skip'] as num?)?.toInt() ?? 0,
    active: row['active'] as bool? ?? true,
    endDate: _date(row['end_date']),
    extensionDate: _date(row['extension_date']),
    notes: _emptied(row, 'notes'),
    objectGroupTitle: _emptied(row, 'object_group_title'),
  );

  /// [withSavings] puts back what each account held for the piggy bank, which
  /// only a recreated one has lost. An existing one keeps its own.
  PiggyBankInput _piggyInput(
    Map<String, Object?> row, {
    bool withSavings = false,
  }) => PiggyBankInput(
    currentAmounts: withSavings
        ? {
            for (final link in (row['accounts'] as List? ?? const []))
              if (link is Map && link['account_id'] != null)
                _live('accounts', '${link['account_id']}'):
                    _double(link['current_amount']) ?? 0,
          }
        : null,
    name: _string(row['name']),
    targetAmount: _double(row['target_amount']) ?? 0,
    currencyCode: _string(row['currency_code'], fallback: 'EUR'),
    accountIds: [
      for (final link in (row['accounts'] as List? ?? const []))
        if (link is Map && link['account_id'] != null)
          _live('accounts', '${link['account_id']}'),
    ],
    startDate: _date(row['start_date']) ?? DateTime.now(),
    targetDate: _date(row['target_date']),
    notes: _emptied(row, 'notes'),
    objectGroupTitle: _emptied(row, 'object_group_title'),
  );

  RecurrenceInput _recurrenceInput(Map<String, Object?> row) => RecurrenceInput(
    type: RecurrenceTransactionType.fromApi(row['type'] as String?),
    title: _string(row['title']),
    description: row['description'] as String?,
    firstDate: _date(row['first_date']) ?? DateTime.now(),
    repeatUntil: _date(row['repeat_until']),
    nrOfRepetitions: (row['nr_of_repetitions'] as num?)?.toInt(),
    applyRules: row['apply_rules'] as bool? ?? true,
    active: row['active'] as bool? ?? true,
    notes: _emptied(row, 'notes'),
    repetitions: [
      for (final repetition in (row['repetitions'] as List? ?? const []))
        if (repetition is Map)
          RecurrenceRepetitionInput(
            type: RecurrenceRepetitionType.fromApi(
              repetition['type'] as String?,
            ),
            moment: '${repetition['moment'] ?? ''}',
            skip: (repetition['skip'] as num?)?.toInt() ?? 0,
            weekend: RecurrenceWeekendMode.fromApi(
              (repetition['weekend'] as num?)?.toInt(),
            ),
          ),
    ],
    transactions: [
      for (final line in (row['transactions'] as List? ?? const []))
        if (line is Map)
          RecurrenceTransactionInput(
            description: '${line['description'] ?? ''}',
            amount: _double(line['amount']) ?? 0,
            currencyCode: '${line['currency_code'] ?? 'EUR'}',
            foreignAmount: _double(line['foreign_amount']),
            foreignCurrencyCode: line['foreign_currency_code'] as String?,
            sourceId: _liveOrNull('accounts', line['source_id']) ?? '',
            destinationId:
                _liveOrNull('accounts', line['destination_id']) ?? '',
            budgetId: _liveOrNull('budgets', line['budget_id']),
            categoryId: _liveOrNull('categories', line['category_id']),
            billId: _liveOrNull('bills', line['bill_id']),
            tags: [
              for (final tag in (line['tags'] as List? ?? const [])) '$tag',
            ],
          ),
    ],
  );

  /// Rebuilds a transaction group, legs and all.
  ///
  /// Every id inside goes through the remap, so a group naming an account this
  /// run recreated points at the account that now exists rather than the one
  /// that does not.
  ///
  /// A line in [liveLines] keeps its id. Without it Firefly deletes that line
  /// and writes another, and the files on it go with the old one.
  Transaction _transaction(
    Map<String, Object?> row,
    String? id, {
    Set<String> liveLines = const {},
  }) {
    final splits = [
      for (final leg in (row['splits'] as List? ?? const []))
        if (leg is Map) _leg(leg.cast<String, Object?>(), id ?? '', liveLines),
    ];
    if (splits.isEmpty) {
      throw ArgumentError('a transaction with no legs cannot be written back');
    }
    final first = splits.first;
    return Transaction(
      id: id ?? '',
      journalId: first.journalId,
      type: first.type,
      date: first.date,
      amount: first.amount,
      description: first.description,
      sourceName: first.sourceName,
      destinationName: first.destinationName,
      categoryName: first.categoryName,
      currencySymbol: '',
      currencyCode: first.currencyCode,
      foreignAmount: first.foreignAmount,
      foreignCurrencyCode: first.foreignCurrencyCode,
      sourceId: first.sourceId,
      destinationId: first.destinationId,
      categoryId: first.categoryId,
      budgetId: first.budgetId,
      budgetName: first.budgetName,
      billId: first.billId,
      billName: first.billName,
      piggyBankId: first.piggyBankId,
      notes: first.notes,
      tags: first.tags,
      reconciled: first.reconciled,
      interestDate: first.interestDate,
      otherFields: first.otherFields,
      groupTitle: row['group_title'] as String?,
      // A single leg is the group itself; more than one and the legs are what
      // carry it, which is what a split group needs to come back as one.
      splits: splits.length > 1 ? splits : const [],
    );
  }

  Transaction _leg(
    Map<String, Object?> leg,
    String groupId,
    Set<String> liveLines,
  ) => Transaction(
    id: groupId,
    // Only one this group still has. Claiming a line that is gone is a 422, and
    // claiming one that sits elsewhere would rewrite somebody else's.
    journalId: liveLines.contains('${leg['journal_id']}')
        ? '${leg['journal_id']}'
        : null,
    type: _string(leg['type'], fallback: 'withdrawal'),
    date: _date(leg['date']) ?? DateTime.now(),
    amount: _double(leg['amount']) ?? 0,
    description: _string(leg['description']),
    sourceName: _string(leg['source_name']),
    destinationName: _string(leg['destination_name']),
    categoryName: _string(leg['category_name']),
    currencySymbol: '',
    currencyCode: _string(leg['currency_code'], fallback: 'EUR'),
    foreignAmount: _double(leg['foreign_amount']),
    foreignCurrencyCode: leg['foreign_currency_code'] as String?,
    sourceId: _liveOrNull('accounts', leg['source_id']),
    destinationId: _liveOrNull('accounts', leg['destination_id']),
    categoryId: _liveOrNull('categories', leg['category_id']),
    budgetId: _liveOrNull('budgets', leg['budget_id']),
    budgetName: leg['budget_name'] as String?,
    billId: _liveOrNull('bills', leg['bill_id']),
    billName: leg['bill_name'] as String?,
    piggyBankId: _liveOrNull('piggy_banks', leg['piggy_bank_id']),
    notes: leg['notes'] as String?,
    tags: [for (final tag in (leg['tags'] as List? ?? const [])) '$tag'],
    reconciled: leg['reconciled'] as bool? ?? false,
    interestDate: _date(leg['interest_date']),
    otherFields: {
      for (final field in (leg['other_fields'] as Map? ?? const {}).entries)
        '${field.key}': field.key == 'recurrence_id'
            ? _live('recurrences', '${field.value}')
            : '${field.value}',
    },
  );

  /// The id this row has now, which is the recreated one when this run made it.
  String _live(String type, String id) => _remapped[type]?[id] ?? id;

  String? _liveOrNull(String type, Object? id) {
    if (id == null) return null;
    final text = '$id';
    return text.isEmpty ? null : _live(type, text);
  }

  String _string(Object? value, {String fallback = ''}) =>
      value is String && value.isNotEmpty ? value : fallback;

  double? _double(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  DateTime? _date(Object? value) {
    if (value is! String || value.isEmpty) return null;
    return DateTime.tryParse(value);
  }
}
