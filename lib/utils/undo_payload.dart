import 'dart:convert';

/// [node] with every id in [renames] replaced, wherever its key holds one, as a
/// value, in a list, or as the key of a map. [renames] goes by that key, then
/// by the old id.
///
/// Hands back [node] itself when nothing in it changed, so a long history is
/// not copied for the one entry that names the row.
Object? renameIds(Object? node, Map<String, Map<String, String>> renames) {
  Object? renamed(Object? value, Map<String, String> to) => switch (value) {
    String() => to[value] ?? value,
    List() when value.any(to.containsKey) => [
      for (final item in value) to[item] ?? item,
    ],
    Map() when value.keys.any(to.containsKey) => <String, Object?>{
      for (final item in value.entries)
        to[item.key] ?? '${item.key}': item.value,
    },
    _ => value,
  };

  if (node is List) {
    final next = [for (final item in node) renameIds(item, renames)];
    for (var i = 0; i < next.length; i++) {
      if (!identical(next[i], node[i])) return next;
    }
    return node;
  }
  if (node is! Map) return node;
  Map<String, Object?>? next;
  for (final item in node.entries) {
    final to = renames[item.key];
    final value = to == null
        ? renameIds(item.value, renames)
        : renamed(item.value, to);
    if (identical(value, item.value)) continue;
    (next ??= Map<String, Object?>.from(node))['${item.key}'] = value;
  }
  return next ?? node;
}

/// The row to write to take one change back and leave later ones in place.
///
/// [before] and [after] are what that change replaced and what it wrote, and
/// [now] is what the last change to the same row left. Writing [before] whole
/// also took back everything done to the row since. [onLinesChanged] is called
/// when lines came or went since, and has to throw.
Map<String, Object?> payloadWithout({
  required Map<String, Object?> before,
  required Map<String, Object?> after,
  required Map<String, Object?> now,
  required Never Function() onLinesChanged,
}) => _without(before, after, now, onLinesChanged)! as Map<String, Object?>;

Object? _without(
  Object? before,
  Object? after,
  Object? now,
  Never Function() onLinesChanged,
) {
  final written = jsonEncode(after);
  if (jsonEncode(before) == written) return now;
  if (jsonEncode(now) == written) return before;
  if (before is Map && after is Map && now is Map) {
    return <String, Object?>{
      for (final key in {...now.keys, ...before.keys})
        '$key': _without(before[key], after[key], now[key], onLinesChanged),
    };
  }
  if (before is List || after is List || now is List) {
    final was = _linesById(before);
    final wrote = _linesById(after);
    final has = _linesById(now);
    if (was == null || wrote == null || has == null) return before;
    if (was.length != has.length ||
        wrote.length != has.length ||
        !has.keys.every((id) => was.containsKey(id) && wrote.containsKey(id))) {
      onLinesChanged();
    }
    return [
      for (final MapEntry(key: id, value: line) in has.entries)
        _without(was[id], wrote[id], line, onLinesChanged),
    ];
  }
  // Both touched it, and this is the one being taken back.
  return before;
}

/// The lines of a split or a repeating transaction by what tells them apart,
/// or null for a list of anything else. A row with one line keeps no list.
Map<Object, Object?>? _linesById(Object? lines) {
  final byId = <Object, Object?>{};
  for (final line in lines as List? ?? const []) {
    final id = line is Map
        ? line['journalId'] ?? line['transactionLineId'] ?? line['id']
        : null;
    if (id == null) return null;
    byId[id] = line;
  }
  return byId;
}

/// What Firefly III (6.6.6) has no way to empty through its API, by the keys
/// the history keeps them under. It refuses the bills' and recurrences' ones
/// outright, and leaves an automatic budget as it was.
const kBillKeeps = {'notes', 'endDate', 'extensionDate'};
const kPiggyBankKeeps = {'objectGroupTitle'};
const kBudgetKeeps = {'autoBudgetType'};
const kRecurrenceKeeps = {'description'};

/// Which of [keys] had something in [before] and nothing in [after].
List<String> emptiedFields(
  Set<String> keys,
  Map<String, Object?> before,
  Map<String, Object?> after,
) {
  bool isEmpty(Object? value) =>
      const {'', 'none'}.contains('${value ?? ''}'.trim());
  return [
    for (final key in keys)
      if (!isEmpty(before[key]) && isEmpty(after[key])) key,
  ];
}
