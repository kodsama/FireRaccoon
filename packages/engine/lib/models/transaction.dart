import '../utils/money.dart';
import 'firefly_date.dart';

class Transaction {
  final String id;

  /// Firefly's per-leg journal id. [id] is the enclosing group's id, which
  /// every leg of a split shares, so this is the only handle on one leg.
  /// On a group object it is the first leg's.
  final String? journalId;
  final String type; // 'withdrawal', 'deposit', 'transfer'
  final DateTime date;
  final double amount;
  final String description;
  final String sourceName;
  final String destinationName;
  final String categoryName;
  final String currencySymbol;
  final String currencyCode;
  final double? foreignAmount;
  final String? foreignCurrencySymbol;
  final String? foreignCurrencyCode;

  /// [amount] converted by Firefly into the primary currency, at the rate it
  /// holds for the day. Only sent when the server converts to a native
  /// currency, so null means unknown rather than equal.
  final double? nativeAmount;
  final String? nativeCurrencyCode;
  final String? sourceId;

  /// Firefly's kind of account the money came from, such as `Mortgage`. Null
  /// on a transaction not read from Firefly.
  final String? sourceType;
  final String? destinationId;
  final String? categoryId;
  final String? budgetId;
  final String? budgetName;
  final String? notes;
  final List<String> tags;
  final String? billId;
  final String? billName;

  /// The recurring rule that wrote this row, as Firefly records it.
  final String? recurrenceId;
  final String? piggyBankId;
  final String? piggyBankName;
  final DateTime? interestDate;
  final String? groupTitle;
  final List<Transaction> splits;
  final bool reconciled;

  /// When Firefly recorded the journal. Null on a transaction not yet saved.
  final DateTime? createdAt;

  /// Fields the caller means to erase, by their API name.
  ///
  /// [toSplitJson] leaves an empty value out, so omitting a field and emptying
  /// one looked identical on the wire and Firefly kept what it already had.
  /// There was no way to remove a note or a category once set. Naming the
  /// intent keeps omission meaning "leave alone" for every existing caller.
  final Set<String> clearedFields;

  /// Legs of the group this edit takes out, by journal id.
  ///
  /// A row can hold part of its group: Firefly pages and searches by leg, so a
  /// list filtered on a payee answers with the matching leg alone. A leg that
  /// is merely absent is therefore left as it is, and one that is meant to go
  /// is named here.
  final Set<String> removedJournalIds;

  /// What an import or another app put on the journal, by API name. Nothing
  /// here shows or edits these: they are carried so that a row written again,
  /// after a delete or from a backup, is the row it was.
  final Map<String, String> otherFields;

  static const _otherTexts = [
    'recurrence_id',
    'internal_reference',
    'external_id',
    'external_url',
    'bunq_payment_id',
    'sepa_cc',
    'sepa_ct_op',
    'sepa_ct_id',
    'sepa_db',
    'sepa_country',
    'sepa_ep',
    'sepa_ci',
    'sepa_batch_id',
    'latitude',
    'longitude',
    'zoom_level',
  ];

  static const _otherDates = [
    'book_date',
    'process_date',
    'due_date',
    'payment_date',
    'invoice_date',
  ];

  Transaction({
    required this.id,
    this.journalId,
    required this.type,
    required this.date,
    required this.amount,
    required this.description,
    required this.sourceName,
    required this.destinationName,
    required this.categoryName,
    required this.currencySymbol,
    required this.currencyCode,
    this.foreignAmount,
    this.foreignCurrencySymbol,
    this.foreignCurrencyCode,
    this.nativeAmount,
    this.nativeCurrencyCode,
    this.sourceId,
    this.sourceType,
    this.destinationId,
    this.categoryId,
    this.budgetId,
    this.budgetName,
    this.notes,
    this.tags = const [],
    this.billId,
    this.billName,
    this.recurrenceId,
    this.piggyBankId,
    this.piggyBankName,
    this.interestDate,
    this.groupTitle,
    this.splits = const [],
    this.reconciled = false,
    this.createdAt,
    this.clearedFields = const {},
    this.removedJournalIds = const {},
    this.otherFields = const {},
  });

  bool get isSplitGroup => splits.length > 1;

  /// This transaction as the start of a new one, which was neither imported nor
  /// booked by a bank whatever the one it is copied from was.
  Transaction withoutOtherFields() => copyWith(
    otherFields: const {},
    splits: [for (final leg in splits) leg.copyWith(otherFields: const {})],
  );

  /// Whether Firefly may hold more legs than this row does. Only a group that
  /// was split has a title, so an ordinary transaction answers no.
  bool get mayMissLegs => isSplitGroup || (groupTitle ?? '').isNotEmpty;

  /// This transaction as an edit of [before]: what [before] has and this has
  /// not is named as cleared or removed, because on the wire leaving a thing
  /// out means leaving it alone.
  Transaction asEditOf(Transaction before) {
    final priorLegs = before.resolvedSplits();
    final prior = {for (final leg in priorLegs) ?leg.journalId: leg};
    final single = priorLegs.length == 1 && !isSplitGroup;
    Transaction edited(Transaction leg) {
      final was = prior[leg.journalId] ?? (single ? priorLegs.single : null);
      return was == null
          ? leg
          : leg.copyWith(clearedFields: leg._emptiedSince(was));
    }

    final legs = [for (final leg in resolvedSplits()) edited(leg)];
    final kept = {for (final leg in legs) ?leg.journalId};
    return copyWith(
      clearedFields: legs.first.clearedFields,
      splits: splits.isEmpty ? null : legs,
      removedJournalIds: single
          ? const {}
          : prior.keys.toSet().difference(kept),
    );
  }

  /// The fields [was] carries and this does not, by their API name. Both halves
  /// of a name and id pair, since Firefly resolves whichever still has a value.
  Set<String> _emptiedSince(Transaction was) {
    bool has(String? value) => value != null && value.isNotEmpty;
    return {
      if ((has(was.categoryName) || has(was.categoryId)) &&
          !has(categoryName) &&
          !has(categoryId)) ...[
        'category_id',
        'category_name',
      ],
      if ((has(was.budgetName) || has(was.budgetId)) &&
          !has(budgetName) &&
          !has(budgetId)) ...[
        'budget_id',
        'budget_name',
      ],
      if (has(was.notes) && !has(notes)) 'notes',
      if (has(was.billId) && !has(billId)) 'bill_id',
      if (has(was.piggyBankId) && !has(piggyBankId)) 'piggy_bank_id',
      if (was.tags.isNotEmpty && tags.isEmpty) 'tags',
      if (was.foreignAmount != null && foreignAmount == null) 'foreign_amount',
      if (was.interestDate != null && interestDate == null) 'interest_date',
    };
  }

  /// Sum of all split amounts (equals [amount] for a single-line journal).
  /// Memoized: the model is immutable and this is read in tight loops.
  ///
  /// Rounded, because adding ten legs of a payback that come to 5522.18 in
  /// cents leaves 5522.1799999999985 in binary floats, and that is the figure
  /// that reaches a caller and a report.
  late final double totalAmount = roundMoney(
    resolvedSplits().fold(0.0, (sum, split) => sum + split.amount),
  );

  /// True when every split in the journal is reconciled.
  bool get isReconciled => resolvedSplits().every((split) => split.reconciled);

  /// True when at least one split is not reconciled.
  bool get hasUnreconciledSplits =>
      resolvedSplits().any((split) => !split.reconciled);

  /// True when some but not all splits are reconciled.
  bool get isPartiallyReconciled =>
      !isReconciled && resolvedSplits().any((split) => split.reconciled);

  /// Returns a copy with [value] applied to every split in the journal.
  Transaction withReconciled(bool value) {
    final updatedSplits = splits.isNotEmpty
        ? splits.map((split) => split.copyWith(reconciled: value)).toList()
        : const <Transaction>[];
    return copyWith(reconciled: value, splits: updatedSplits);
  }

  /// A copy with each leg carrying the flag the same leg has on [before],
  /// matched by journal id, or by position for a leg that has none.
  Transaction withReconciledFrom(Transaction before) {
    final priorLegs = before.resolvedSplits();
    final byJournal = {
      for (final leg in priorLegs) ?leg.journalId: leg.reconciled,
    };
    bool flagOf(int index, Transaction leg) {
      final known = byJournal[leg.journalId];
      if (known != null) return known;
      if (index >= priorLegs.length) return leg.reconciled;
      // Position only speaks where a side had no id to go by. A leg with one
      // that [before] never held keeps its own flag.
      final unnamed =
          (leg.journalId ?? '').isEmpty || priorLegs[index].journalId == null;
      return unnamed ? priorLegs[index].reconciled : leg.reconciled;
    }

    final legs = [
      for (final (index, leg) in resolvedSplits().indexed)
        leg.copyWith(reconciled: flagOf(index, leg)),
    ];
    return copyWith(
      reconciled: legs.first.reconciled,
      splits: splits.isEmpty ? null : legs,
    );
  }

  /// Whether a leg's amount, currency or accounts differ from [before].
  ///
  /// These are what Firefly will not change on a reconciled journal, and what
  /// [toSplitJson] leaves off an update of one.
  bool movesMoneyFrom(Transaction before) {
    final legs = resolvedSplits();
    final priorLegs = before.resolvedSplits();
    if (legs.length != priorLegs.length) return true;
    for (final (index, leg) in legs.indexed) {
      final prior = priorLegs[index];
      if (amountText(leg.amount) != amountText(prior.amount) ||
          leg.currencyCode != prior.currencyCode ||
          leg.sourceId != prior.sourceId ||
          leg.sourceName != prior.sourceName ||
          leg.destinationId != prior.destinationId ||
          leg.destinationName != prior.destinationName ||
          _foreignText(leg) != _foreignText(prior)) {
        return true;
      }
    }
    return false;
  }

  static String? _foreignText(Transaction leg) =>
      leg.foreignAmount == null ? null : amountText(leg.foreignAmount!);

  factory Transaction.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] as Map<String, dynamic>;
    final txs = attrs['transactions'] as List<dynamic>? ?? [];
    final groupTitle = attrs['group_title'] as String?;
    final groupId = json['id'] as String;

    if (txs.isEmpty) {
      return Transaction(
        id: groupId,
        type: 'withdrawal',
        date: DateTime.now(),
        amount: 0,
        description: 'No Description',
        sourceName: 'Unknown',
        destinationName: 'Unknown',
        categoryName: 'Uncategorized',
        currencySymbol: '€',
        currencyCode: 'EUR',
        groupTitle: groupTitle,
      );
    }

    final parsed = txs
        .map(
          (tx) => _fromSplitMap(
            groupId: groupId,
            groupTitle: groupTitle,
            tx: tx as Map<String, dynamic>,
          ),
        )
        .toList();

    if (parsed.length == 1) {
      return parsed.first;
    }

    return parsed.first.copyWith(splits: parsed, groupTitle: groupTitle);
  }

  static Transaction _fromSplitMap({
    required String groupId,
    required String? groupTitle,
    required Map<String, dynamic> tx,
  }) {
    final rawTags = tx['tags'];
    final tags = rawTags is List
        ? rawTags.map((e) => e.toString()).where((e) => e.isNotEmpty).toList()
        : <String>[];

    return Transaction(
      id: groupId,
      journalId: tx['transaction_journal_id']?.toString(),
      type: tx['type'] as String? ?? 'withdrawal',
      date: parseFireflyDate(tx['date']) ?? DateTime.now(),
      amount: double.tryParse(tx['amount']?.toString() ?? '0') ?? 0.0,
      description: tx['description'] as String? ?? 'No Description',
      sourceName: tx['source_name'] as String? ?? 'Unknown',
      destinationName: tx['destination_name'] as String? ?? 'Unknown',
      categoryName: (tx['category_name'] as String? ?? '').trim(),
      currencySymbol: tx['currency_symbol'] as String? ?? '€',
      currencyCode: tx['currency_code'] as String? ?? 'EUR',
      foreignAmount: tx['foreign_amount'] != null
          ? double.tryParse(tx['foreign_amount'].toString())
          : null,
      foreignCurrencySymbol: tx['foreign_currency_symbol'] as String?,
      foreignCurrencyCode: tx['foreign_currency_code'] as String?,
      nativeAmount: double.tryParse(tx['pc_amount']?.toString() ?? ''),
      nativeCurrencyCode: tx['primary_currency_code'] as String?,
      sourceId: tx['source_id']?.toString(),
      sourceType: tx['source_type'] as String?,
      destinationId: tx['destination_id']?.toString(),
      categoryId: tx['category_id']?.toString(),
      budgetId: tx['budget_id']?.toString(),
      budgetName: tx['budget_name'] as String?,
      notes: tx['notes'] as String?,
      tags: tags,
      billId: (tx['bill_id'] ?? tx['subscription_id'])?.toString(),
      billName: (tx['bill_name'] ?? tx['subscription_name']) as String?,
      recurrenceId: tx['recurrence_id']?.toString(),
      piggyBankId: tx['piggy_bank_id']?.toString(),
      piggyBankName: tx['piggy_bank_name'] as String?,
      interestDate: parseFireflyDate(tx['interest_date']),
      groupTitle: groupTitle,
      reconciled: _parseBool(tx['reconciled']),
      createdAt: parseFireflyDate(tx['created_at']),
      otherFields: {
        for (final key in _otherTexts)
          if ('${tx[key] ?? ''}'.isNotEmpty) key: '${tx[key]}',
        for (final key in _otherDates)
          if (parseFireflyDate(tx[key]) case final date?) key: _day(date),
      },
    );
  }

  static bool _parseBool(Object? value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.toLowerCase();
      return normalized == 'true' || normalized == '1';
    }
    return false;
  }

  Transaction copyWith({
    String? id,
    String? journalId,
    String? type,
    DateTime? date,
    double? amount,
    String? description,
    String? sourceName,
    String? destinationName,
    String? categoryName,
    String? currencySymbol,
    String? currencyCode,
    double? foreignAmount,
    String? foreignCurrencySymbol,
    String? foreignCurrencyCode,
    double? nativeAmount,
    String? nativeCurrencyCode,
    String? sourceId,
    String? sourceType,
    String? destinationId,
    String? categoryId,
    String? budgetId,
    String? budgetName,
    String? notes,
    List<String>? tags,
    String? billId,
    String? billName,
    String? piggyBankId,
    String? piggyBankName,
    DateTime? interestDate,
    String? groupTitle,
    List<Transaction>? splits,
    bool? reconciled,
    DateTime? createdAt,
    Set<String>? clearedFields,
    Set<String>? removedJournalIds,
    Map<String, String>? otherFields,
    bool clearForeignAmount = false,
    bool clearBudget = false,
    bool clearBill = false,
    bool clearPiggyBank = false,
    bool clearInterestDate = false,
  }) {
    return Transaction(
      id: id ?? this.id,
      journalId: journalId ?? this.journalId,
      type: type ?? this.type,
      date: date ?? this.date,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      sourceName: sourceName ?? this.sourceName,
      destinationName: destinationName ?? this.destinationName,
      categoryName: categoryName ?? this.categoryName,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      currencyCode: currencyCode ?? this.currencyCode,
      foreignAmount: clearForeignAmount
          ? null
          : (foreignAmount ?? this.foreignAmount),
      foreignCurrencySymbol: clearForeignAmount
          ? null
          : (foreignCurrencySymbol ?? this.foreignCurrencySymbol),
      foreignCurrencyCode: clearForeignAmount
          ? null
          : (foreignCurrencyCode ?? this.foreignCurrencyCode),
      nativeAmount: nativeAmount ?? this.nativeAmount,
      nativeCurrencyCode: nativeCurrencyCode ?? this.nativeCurrencyCode,
      sourceId: sourceId ?? this.sourceId,
      // The kind belongs to the account, so another account drops it.
      sourceType:
          sourceType ??
          (sourceId == null || sourceId == this.sourceId
              ? this.sourceType
              : null),
      destinationId: destinationId ?? this.destinationId,
      categoryId: categoryId ?? this.categoryId,
      budgetId: clearBudget ? null : (budgetId ?? this.budgetId),
      budgetName: clearBudget ? null : (budgetName ?? this.budgetName),
      notes: notes ?? this.notes,
      tags: tags ?? this.tags,
      billId: clearBill ? null : (billId ?? this.billId),
      billName: clearBill ? null : (billName ?? this.billName),
      recurrenceId: recurrenceId,
      piggyBankId: clearPiggyBank ? null : (piggyBankId ?? this.piggyBankId),
      piggyBankName: clearPiggyBank
          ? null
          : (piggyBankName ?? this.piggyBankName),
      interestDate: clearInterestDate
          ? null
          : (interestDate ?? this.interestDate),
      groupTitle: groupTitle ?? this.groupTitle,
      splits: splits ?? this.splits,
      reconciled: reconciled ?? this.reconciled,
      createdAt: createdAt ?? this.createdAt,
      clearedFields: clearedFields ?? this.clearedFields,
      removedJournalIds: removedJournalIds ?? this.removedJournalIds,
      otherFields: otherFields ?? this.otherFields,
    );
  }

  /// The journal lines: [splits] for a split group, otherwise the
  /// transaction itself. Memoized to avoid allocating in hot loops.
  late final List<Transaction> _resolvedSplits = splits.isNotEmpty
      ? splits
      : List.unmodifiable(<Transaction>[this]);

  List<Transaction> resolvedSplits() => _resolvedSplits;

  Map<String, dynamic> toApiPayload({
    bool isUpdate = false,
    AmountFormat format = centsFormat,
  }) {
    final items = resolvedSplits()
        .map((split) => split.toSplitJson(isUpdate: isUpdate, format: format))
        .toList();
    final payload = <String, dynamic>{'transactions': items};
    if (items.length > 1) {
      payload['group_title'] = groupTitle ?? description;
    }
    return payload;
  }

  /// ISO-8601 with no offset, which is how Firefly reads a wall-clock date.
  ///
  /// Firefly stores an instant and renders the date in the server's own zone.
  /// An explicit offset used to be appended here so the server could not
  /// reinterpret the timestamp, and that is precisely what moved the date:
  /// `2026-09-02T00:00:00+02:00` is 22:00 on the 1st in UTC and comes back as
  /// the 1st. Every write from a client east of the server landed a day early,
  /// and an edit that never mentioned the date moved it too, because the day
  /// it had just read was re-sent the same way.
  ///
  /// Sending no offset is the other half of what [parseFireflyDate] already
  /// does on the way in, where the offset is dropped and the wall clock kept.
  /// Read and write agree now, so a date survives any number of round trips
  /// whatever zone either end is in, and a time of day survives with it. A
  /// stamped midday would have covered the common case only, since Firefly
  /// writes 00:00 and the shift needs an hour smaller than the offset.
  static String formatApiDateTime(DateTime date) =>
      (date.isUtc ? date.toLocal() : date).toIso8601String();

  static String _day(DateTime date) => date.toIso8601String().split('T').first;

  Map<String, dynamic> toSplitJson({
    bool isUpdate = false,
    AmountFormat format = centsFormat,
  }) {
    final omitFinancials = isUpdate && reconciled;
    final split = <String, dynamic>{
      // Firefly reads "opening balance" back but only accepts the hyphenated
      // spelling on a write.
      'type': type.replaceAll(' ', '-'),
      'date': formatApiDateTime(date),
      'description': description,
    };

    // Firefly matches a submitted leg to an existing journal by this id.
    // Absent, it reads as 0, which its validator accepts as a *new* split: the
    // group then creates a replacement for every leg and destroys the ones it
    // was asked to change. That is why a split group read as immutable, why
    // marking one reconciled never stuck, and why a category move reported
    // every row moved and left thirteen behind.
    //
    // Only on an update. A create or a duplicate carries legs copied from
    // another group, and claiming their ids would rewrite that group instead.
    if (isUpdate && (journalId?.isNotEmpty ?? false)) {
      split['transaction_journal_id'] = journalId;
    }

    if (!omitFinancials) {
      split['amount'] = format(amount, currencyCode);
      split['currency_code'] = currencyCode;
      if (sourceId != null && sourceId!.isNotEmpty) {
        split['source_id'] = sourceId;
      }
      if (sourceName.isNotEmpty) split['source_name'] = sourceName;
      if (destinationId != null && destinationId!.isNotEmpty) {
        split['destination_id'] = destinationId;
      }
      if (destinationName.isNotEmpty) {
        split['destination_name'] = destinationName;
      }
      if (foreignAmount != null) {
        split['foreign_amount'] = format(foreignAmount!, foreignCurrencyCode);
        if (foreignCurrencyCode != null && foreignCurrencyCode!.isNotEmpty) {
          split['foreign_currency_code'] = foreignCurrencyCode;
        }
      } else if (clearedFields.contains('foreign_amount')) {
        // Zero is how Firefly is told to drop it; an empty one is refused.
        split['foreign_amount'] = '0';
      }
    }

    // A cleared field is sent as an explicit empty, which is the only way to
    // tell Firefly to remove what is there.
    void put(String key, Object? value, {required bool has}) {
      if (clearedFields.contains(key)) {
        split[key] = key == 'tags' ? const <String>[] : '';
      } else if (has) {
        split[key] = value;
      }
    }

    put(
      'category_id',
      categoryId,
      has: categoryId != null && categoryId!.isNotEmpty,
    );
    put('category_name', categoryName, has: categoryName.isNotEmpty);
    put('budget_id', budgetId, has: budgetId != null && budgetId!.isNotEmpty);
    put(
      'budget_name',
      budgetName,
      has: budgetName != null && budgetName!.isNotEmpty,
    );
    put('notes', notes, has: notes != null && notes!.isNotEmpty);
    put('tags', tags, has: tags.isNotEmpty);
    put('bill_id', billId, has: billId != null && billId!.isNotEmpty);
    put(
      'piggy_bank_id',
      piggyBankId,
      has: piggyBankId != null && piggyBankId!.isNotEmpty,
    );
    put(
      'interest_date',
      interestDate == null ? null : _day(interestDate!),
      has: interestDate != null,
    );
    // A leg that names its journal is still there, with all of these on it.
    if (!split.containsKey('transaction_journal_id')) {
      split.addAll(otherFields);
    }
    split['reconciled'] = reconciled;

    return split;
  }
}
