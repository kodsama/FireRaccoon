import 'package:fireraccoon_engine/fireraccoon_engine.dart';

/// What the undo history keeps of a repeating transaction.
///
/// The first line and schedule are flat, as entries saved by earlier versions
/// are. The rest go in lists beside them: Firefly deletes any line an update
/// leaves out, so an undo has to be able to send them all.
Map<String, Object?> recurrenceInputPayload(RecurrenceInput input) => {
  'title': input.title,
  'type': input.type.name,
  'description': input.description,
  'firstDate': input.firstDate.toIso8601String(),
  'repeatUntil': input.repeatUntil?.toIso8601String(),
  'nrOfRepetitions': input.nrOfRepetitions,
  'applyRules': input.applyRules,
  'active': input.active,
  'notes': input.notes,
  if (input.repetitions.firstOrNull case final repetition?)
    ..._repetitionPayload(repetition),
  if (input.transactions.firstOrNull case final line?) ..._linePayload(line),
  if (input.repetitions.length > 1)
    'moreRepetitions': [
      for (final repetition in input.repetitions.skip(1))
        _repetitionPayload(repetition),
    ],
  if (input.transactions.length > 1)
    'moreTransactions': [
      for (final line in input.transactions.skip(1)) _linePayload(line),
    ],
};

/// The rule [payload] holds, or null when any part of it cannot be read.
RecurrenceInput? recurrenceInputFromPayload(Map<String, Object?> payload) {
  final title = payload['title'] as String?;
  if (title == null) return null;
  final lines = [
    for (final raw in [payload, ..._maps(payload['moreTransactions'])])
      _lineFrom(raw),
  ];
  if (lines.contains(null)) return null;
  return RecurrenceInput(
    type: _named(
      RecurrenceTransactionType.values,
      payload['type'],
      RecurrenceTransactionType.withdrawal,
    ),
    title: title,
    description: payload['description'] as String?,
    firstDate: _date(payload['firstDate']) ?? DateTime.now(),
    repeatUntil: _date(payload['repeatUntil']),
    nrOfRepetitions: payload['nrOfRepetitions'] as int?,
    applyRules: payload['applyRules'] as bool? ?? true,
    active: payload['active'] as bool? ?? true,
    // Empty rather than null, which an update takes as not mentioned.
    notes: payload.containsKey('notes')
        ? payload['notes'] as String? ?? ''
        : null,
    repetitions: [
      for (final raw in [payload, ..._maps(payload['moreRepetitions'])])
        RecurrenceRepetitionInput(
          type: _named(
            RecurrenceRepetitionType.values,
            raw['repetitionType'],
            RecurrenceRepetitionType.monthly,
          ),
          moment: raw['moment'] as String? ?? '',
          skip: raw['skip'] as int? ?? 0,
          weekend: _named(
            RecurrenceWeekendMode.values,
            raw['weekendMode'],
            RecurrenceWeekendMode.createAnyway,
          ),
        ),
    ],
    transactions: lines.nonNulls.toList(),
  );
}

Map<String, Object?> _repetitionPayload(RecurrenceRepetitionInput repetition) =>
    {
      'repetitionType': repetition.type.name,
      'moment': repetition.moment,
      'skip': repetition.skip,
      'weekendMode': repetition.weekend.name,
    };

Map<String, Object?> _linePayload(RecurrenceTransactionInput line) => {
  'transactionLineId': line.id,
  'transactionDescription': line.description,
  'amount': line.amount,
  'currencyCode': line.currencyCode,
  'foreignAmount': line.foreignAmount,
  'foreignCurrencyCode': line.foreignCurrencyCode,
  'sourceId': line.sourceId,
  'destinationId': line.destinationId,
  'budgetId': line.budgetId,
  'categoryId': line.categoryId,
  'billId': line.billId,
  'tags': line.tags,
};

RecurrenceTransactionInput? _lineFrom(Map<String, Object?> raw) {
  final sourceId = raw['sourceId'] as String?;
  final destinationId = raw['destinationId'] as String?;
  final amount = (raw['amount'] as num?)?.toDouble();
  final currencyCode = raw['currencyCode'] as String?;
  final description = raw['transactionDescription'] as String?;
  if (sourceId == null ||
      destinationId == null ||
      amount == null ||
      currencyCode == null ||
      description == null) {
    return null;
  }
  return RecurrenceTransactionInput(
    id: raw['transactionLineId'] as String?,
    description: description,
    amount: amount,
    currencyCode: currencyCode,
    foreignAmount: (raw['foreignAmount'] as num?)?.toDouble(),
    foreignCurrencyCode: raw['foreignCurrencyCode'] as String?,
    sourceId: sourceId,
    destinationId: destinationId,
    budgetId: raw['budgetId'] as String?,
    categoryId: raw['categoryId'] as String?,
    billId: raw['billId'] as String?,
    tags:
        (raw['tags'] as List<Object?>?)?.whereType<String>().toList() ??
        const [],
  );
}

List<Map<String, Object?>> _maps(Object? raw) => [
  if (raw is List)
    for (final item in raw)
      if (item is Map) Map<String, Object?>.from(item),
];

T _named<T extends Enum>(List<T> values, Object? name, T fallback) =>
    values.where((value) => value.name == name).firstOrNull ?? fallback;

DateTime? _date(Object? raw) => raw is String ? DateTime.tryParse(raw) : null;
