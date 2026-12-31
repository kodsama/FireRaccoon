import 'data_export_service.dart';

/// What a restore would do to one row.
enum RestoreAction {
  /// In the backup, gone from the ledger: put it back, under a new id.
  create,

  /// In both, with different fields: write the backup's values over the live
  /// ones.
  update,

  /// In the ledger, absent from the backup: added since, so undo it.
  delete,
}

/// Entity types a restore walks, references first.
///
/// A recreated category has to exist before the transaction naming it, and a
/// deletion runs the list backwards for the same reason.
const List<String> kRestoreTypes = [
  'accounts',
  'categories',
  'tags',
  'budgets',
  'bills',
  'piggy_banks',
  'recurrences',
  'transactions',
  'attachments',
];

/// Fields a restore never compares, because nothing can write them.
///
/// A balance moves when a transaction does. Comparing one would report every
/// account as changed after a single transaction was added, and then a restore
/// would claim to fix something it has no way to set.
const Map<String, List<String>> kDerivedFields = {
  'accounts': ['current_balance'],
  'piggy_banks': ['current_amount', 'accounts'],
};

/// What a backup holds that no API call can put back.
///
/// Named rather than silently skipped: a restore that quietly leaves rules
/// behind is one someone finds out about later.
const List<String> kUnrestorableTypes = ['currencies'];

/// One row a restore would touch.
class RestoreStep {
  const RestoreStep({
    required this.type,
    required this.action,
    required this.id,
    required this.label,
    this.changedFields = const [],
    this.row = const {},
  });

  final String type;
  final RestoreAction action;

  /// The row's id in the backup for a create or an update, in the ledger for a
  /// delete.
  final String id;

  /// Name or description, so a plan reads as rows rather than ids.
  final String label;

  /// Which fields differ, for an update.
  final List<String> changedFields;

  /// The backup's version of the row, empty for a delete.
  final Map<String, Object?> row;

  Map<String, Object?> toJson() => {
    'type': type,
    'action': action.name,
    'id': id,
    'label': label,
    if (changedFields.isNotEmpty) 'changed_fields': changedFields,
  };
}

/// Everything a restore would do, before any of it is done.
class RestorePlan {
  const RestorePlan({required this.steps, required this.unrestorable});

  final List<RestoreStep> steps;

  /// Types the backup carries that a restore cannot write back.
  final List<String> unrestorable;

  bool get isEmpty => steps.isEmpty;

  Map<String, int> get countsByAction => {
    for (final action in RestoreAction.values)
      action.name: steps.where((s) => s.action == action).length,
  };

  Map<String, int> get countsByType {
    final counts = <String, int>{};
    for (final step in steps) {
      counts[step.type] = (counts[step.type] ?? 0) + 1;
    }
    return counts;
  }

  Map<String, Object?> toJson() => {
    'steps': [for (final step in steps) step.toJson()],
    'counts_by_action': countsByAction,
    'counts_by_type': countsByType,
    'unrestorable': unrestorable,
  };
}

/// Works out what it would take to make [current] look like [backup].
///
/// Both are snapshots in the shape [FireflyDataExport] writes, so this compares
/// two readings of the same ledger rather than a reading against live objects:
/// the diff is arithmetic on maps, and nothing here can touch Firefly.
///
/// [types] narrows the walk. [includeDeletes] decides whether rows created since
/// the backup are removed; it is off by default because deleting someone's newer
/// work is the one step of a restore that cannot be undone by running it again.
RestorePlan planRestore({
  required Map<String, Object?> backup,
  required Map<String, Object?> current,
  Set<String>? types,
  bool includeDeletes = false,
}) {
  final wanted = types == null
      ? kRestoreTypes
      : [
          for (final type in kRestoreTypes)
            if (types.contains(type)) type,
        ];
  final steps = <RestoreStep>[];
  // Rows about to be written again, whose files went with the old ones even
  // where Firefly still lists them.
  final recreated = <String>{};
  final liveOwners = {
    if (wanted.contains('attachments'))
      for (final type in kRestoreTypes)
        for (final MapEntry(:key, :value) in _rowsById(current[type]).entries)
          ..._ownerKeys(type, key, value),
  };

  for (final type in wanted) {
    final backupRows = _rowsById(backup[type]);
    final currentRows = _rowsById(current[type]);
    final ignored = kDerivedFields[type] ?? const <String>[];

    for (final entry in backupRows.entries) {
      final live = currentRows[entry.key];
      if (type == 'attachments') {
        // A file is put back or left alone. Firefly has no use for an edit of
        // one, and its contents never change under the same id.
        final owner = attachmentOwner(entry.value);
        final needed =
            recreated.contains(owner) ||
            live == null && liveOwners.contains(owner);
        if (!needed) continue;
      }
      if (live == null || type == 'attachments') {
        recreated.addAll(_ownerKeys(type, entry.key, entry.value));
        steps.add(
          RestoreStep(
            type: type,
            action: RestoreAction.create,
            id: entry.key,
            label: _labelOf(entry.value),
            row: entry.value,
          ),
        );
        continue;
      }
      final changed = _changedFields(entry.value, live, ignored);
      if (changed.isEmpty) continue;
      if (type == 'transactions') {
        // A line that is gone is written anew, and needs its files again.
        recreated.addAll(
          _ownerKeys(
            type,
            entry.key,
            entry.value,
          ).toSet().difference(_ownerKeys(type, entry.key, live).toSet()),
        );
      }
      steps.add(
        RestoreStep(
          type: type,
          action: RestoreAction.update,
          id: entry.key,
          label: _labelOf(entry.value),
          changedFields: changed,
          row: entry.value,
        ),
      );
    }
  }

  if (includeDeletes) {
    final covers = backup['covers'];
    final coversCorrections =
        covers is List && covers.contains(kCorrectionsCovered);
    // Backwards, so a transaction goes before the account it names.
    for (final type in wanted.reversed) {
      // A backup from before files were kept says nothing about them, which is
      // no reason to delete every one there is.
      if (type == 'attachments' && backup[type] is! List) continue;
      final backupRows = _rowsById(backup[type]);
      final currentRows = _rowsById(current[type]);
      for (final entry in currentRows.entries) {
        if (backupRows.containsKey(entry.key)) continue;
        if (type == 'transactions' &&
            !coversCorrections &&
            _isCorrection(entry.value)) {
          continue;
        }
        steps.add(
          RestoreStep(
            type: type,
            action: RestoreAction.delete,
            id: entry.key,
            label: _labelOf(entry.value),
          ),
        );
      }
    }
  }

  return RestorePlan(
    steps: steps,
    unrestorable: [
      for (final type in kUnrestorableTypes)
        if (backup[type] is List && (backup[type]! as List).isNotEmpty) type,
    ],
  );
}

bool _isCorrection(Map<String, Object?> row) => (row['splits'] as List? ?? [])
    .any((leg) => leg is Map && leg['type'] == 'reconciliation');

/// What each type of row an attachment can sit on is called in a snapshot.
const Map<String, String> _attachableTypes = {
  'TransactionJournal': 'journals',
  'Account': 'accounts',
  'Bill': 'bills',
  'Budget': 'budgets',
  'Category': 'categories',
  'PiggyBank': 'piggy_banks',
  'Recurrence': 'recurrences',
  'Tag': 'tags',
};

/// The row an attachment sits on, as `type/id` with the types a restore uses
/// and `journals` for a line of a transaction.
String attachmentOwner(Map<String, Object?> row) =>
    '${_attachableTypes[row['attachable_type']] ?? row['attachable_type']}'
    '/${row['attachable_id']}';

/// The names [attachmentOwner] would give this row, one per line for a
/// transaction.
Iterable<String> _ownerKeys(String type, String id, Map<String, Object?> row) =>
    type == 'transactions'
    ? [
        for (final leg in (row['splits'] as List? ?? const []))
          if (leg is Map && leg['journal_id'] != null)
            'journals/${leg['journal_id']}',
      ]
    : ['$type/$id'];

Map<String, Map<String, Object?>> _rowsById(Object? rows) {
  if (rows is! List) return const {};
  return {
    for (final row in rows)
      if (row is Map && row['id'] != null)
        '${row['id']}': row.cast<String, Object?>(),
  };
}

String _labelOf(Map<String, Object?> row) {
  for (final key in ['name', 'title', 'group_title', 'tag']) {
    final value = row[key];
    if (value is String && value.isNotEmpty) return value;
  }
  // A transaction group carries its description on the legs rather than above
  // them, and an untitled group is the common case.
  final splits = row['splits'];
  if (splits is List && splits.isNotEmpty) {
    final first = splits.first;
    if (first is Map && first['description'] is String) {
      return first['description'] as String;
    }
  }
  return '${row['id']}';
}

List<String> _changedFields(
  Map<String, Object?> backup,
  Map<String, Object?> live,
  List<String> ignored,
) {
  final fields = <String>[];
  // A field only the live row has came with a later version of the app. The
  // backup says nothing about it, so there is nothing to put back.
  for (final key in backup.keys) {
    if (key == 'id' || ignored.contains(key)) continue;
    final same = key == 'splits'
        ? _sameLegs(backup[key], live[key])
        : _sameValue(backup[key], live[key]);
    if (!same) fields.add(key);
  }
  fields.sort();
  return fields;
}

/// Whether the legs agree on everything the backup says of them and an update
/// can write back. `other_fields` only go on a leg that is written new.
bool _sameLegs(Object? backup, Object? live) {
  if (backup is! List || live is! List || backup.length != live.length) {
    return false;
  }
  for (final (index, leg) in backup.indexed) {
    final now = live[index];
    if (leg is! Map || now is! Map) return false;
    final changed = _changedFields(leg.cast(), now.cast(), const [
      'other_fields',
    ]);
    if (changed.isNotEmpty) return false;
  }
  return true;
}

/// Compares two snapshot values structurally.
///
/// Lists compare in order, since a split group's legs and a recurrence's
/// repetitions are ordered, and maps compare key by key.
bool _sameValue(Object? a, Object? b) {
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!_sameValue(a[i], b[i])) return false;
    }
    return true;
  }
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    for (final key in a.keys) {
      if (!b.containsKey(key)) return false;
      if (!_sameValue(a[key], b[key])) return false;
    }
    return true;
  }
  if (a is num && b is num) return a == b;
  return a == b;
}
