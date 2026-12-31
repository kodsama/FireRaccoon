import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../deployment/deployment_providers.dart';
import '../fun_modes/fun_mode.dart';
import '../theme/app_colors.dart';
import '../theme/theme_palette.dart';
import '../l10n/app_localizations.dart';
import '../providers/locale_provider.dart';
import '../providers/prognosis_settings_provider.dart';
import '../providers/server_session_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/transaction_page_size_provider.dart';
import '../providers/view_mode_provider.dart';
import '../utils/recurrence_payload.dart';
import '../utils/json_file_store.dart';
import '../utils/deletion_payload.dart';
import '../utils/undo_payload.dart';
import 'data_providers.dart';
import 'firefly_data_refresh.dart';
import 'transaction_list_refresh.dart';

const kUndoHistoryMinLimit = 10;
const kUndoHistoryDefaultLimit = 10000;
const kUndoHistoryMaxLimit = 100000;
const _undoHistoryLimitPrefsKey = 'undoHistoryLimit';
const _undoHistoryFileName = 'undo_history_v1.json';

/// Where the history lives on the web, which has no file to write to.
const _undoHistoryPrefsKey = 'undoHistoryV1';

final _log = AppLogger.scoped('providers.undoHistory');

/// A row that was written again and so has another id. [kind] is the key the
/// history keeps that id under.
typedef _Renamed = ({String kind, String from, String to});

/// Where local-mode history is kept between runs.
///
/// Two of them, because the platforms differ in what they have: a file on
/// anything with a disk, and preferences on the web, where the JSON store
/// answers every read with null and drops every write, so history existed only
/// until the tab was reloaded.
abstract class UndoHistoryStore {
  Future<String?> read();
  Future<void> write(String contents);

  /// Moves what could not be read out of the way of the next [write].
  Future<void> setAside();
}

class FileUndoHistoryStore implements UndoHistoryStore {
  String? _cachedPath;

  Future<String> _path() async {
    return _cachedPath ??= await jsonStoreSupportPath(_undoHistoryFileName);
  }

  @override
  Future<String?> read() async {
    final path = await _path();
    if (!await jsonStoreExists(path)) return null;
    return jsonStoreRead(path);
  }

  @override
  Future<void> write(String contents) async {
    await jsonStoreWrite(await _path(), contents);
  }

  @override
  Future<void> setAside() async {
    final path = await _path();
    if (await jsonStoreExists(path)) {
      await jsonStoreRename(path, '$path.unreadable');
    }
  }
}

class PrefsUndoHistoryStore implements UndoHistoryStore {
  PrefsUndoHistoryStore(this._prefs);

  final SharedPreferences _prefs;

  @override
  Future<String?> read() async => _prefs.getString(_undoHistoryPrefsKey);

  @override
  Future<void> write(String contents) =>
      _prefs.setString(_undoHistoryPrefsKey, contents);

  @override
  Future<void> setAside() async {
    final unread = _prefs.getString(_undoHistoryPrefsKey);
    if (unread == null) return;
    await _prefs.setString('$_undoHistoryPrefsKey.unreadable', unread);
  }
}

final undoHistoryStoreProvider = Provider<UndoHistoryStore>((ref) {
  if (kIsWeb) {
    return PrefsUndoHistoryStore(ref.watch(sharedPreferencesProvider));
  }
  return FileUndoHistoryStore();
});

enum UndoActionType {
  themeMode,
  themePalette,
  themeAccent,
  themeFunMode,
  locale,
  viewMode,
  transactionPageSize,
  prognosisHorizon,
  prognosisInclusion,
  prognosisMarginPercent,
  accountCreate,
  accountUpdate,
  accountDelete,
  budgetCreate,
  budgetUpdate,
  budgetDelete,
  transactionCreate,
  transactionUpdate,
  transactionDelete,
  billCreate,
  billUpdate,
  billDelete,
  recurrenceCreate,
  recurrenceUpdate,
  recurrenceDelete,
  piggyBankCreate,
  piggyBankUpdate,
  piggyBankDelete,
  liabilityCreate,
}

int normalizeUndoHistoryLimit(int value) {
  return value.clamp(kUndoHistoryMinLimit, kUndoHistoryMaxLimit);
}

class UndoEntry {
  const UndoEntry({
    required this.id,
    required this.timestampUtc,
    required this.title,
    required this.details,
    required this.type,
    required this.undoPayload,
    required this.redoPayload,
  });

  final String id;
  final DateTime timestampUtc;
  final String title;
  final String details;
  final UndoActionType type;
  final Map<String, Object?> undoPayload;
  final Map<String, Object?> redoPayload;

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'timestampUtc': timestampUtc.toIso8601String(),
      'title': title,
      'details': details,
      'type': type.name,
      'undoPayload': undoPayload,
      'redoPayload': redoPayload,
    };
  }

  static UndoEntry? fromJson(Map<String, Object?> json) {
    final typeRaw = json['type'] as String?;
    final type = UndoActionType.values
        .where((e) => e.name == typeRaw)
        .firstOrNull;
    final id = json['id'] as String?;
    final timestamp = json['timestampUtc'] as String?;
    final title = json['title'] as String?;
    final details = json['details'] as String?;
    final undoPayload = json['undoPayload'] as Map<String, Object?>?;
    final redoPayload = json['redoPayload'] as Map<String, Object?>?;
    if (type == null ||
        id == null ||
        timestamp == null ||
        title == null ||
        details == null ||
        undoPayload == null ||
        redoPayload == null) {
      return null;
    }
    return UndoEntry(
      id: id,
      timestampUtc:
          DateTime.tryParse(timestamp)?.toUtc() ?? DateTime.now().toUtc(),
      title: title,
      details: details,
      type: type,
      undoPayload: undoPayload,
      redoPayload: redoPayload,
    );
  }
}

class UndoHistoryState {
  const UndoHistoryState({
    this.entries = const [],
    this.cursor = -1,
    this.isHydrated = false,
    this.limit = kUndoHistoryDefaultLimit,
  });

  final List<UndoEntry> entries;
  final int cursor;
  final bool isHydrated;
  final int limit;

  bool get canUndo => cursor >= 0 && entries.isNotEmpty;
  bool get canRedo => cursor < entries.length - 1;

  UndoHistoryState copyWith({
    List<UndoEntry>? entries,
    int? cursor,
    bool? isHydrated,
    int? limit,
  }) {
    return UndoHistoryState(
      entries: entries ?? this.entries,
      cursor: cursor ?? this.cursor,
      isHydrated: isHydrated ?? this.isHydrated,
      limit: limit ?? this.limit,
    );
  }
}

class UndoHistoryNotifier extends Notifier<UndoHistoryState> {
  late SharedPreferences _prefs;
  bool _replaying = false;

  // Read when an entry is written, so it is stored in the language in use then.
  AppLocalizations get _l10n => ref.l10n;

  @override
  UndoHistoryState build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    // A server keeps a history for each person, so somebody else signing in
    // starts from theirs. What was here would be saved as their own.
    if (ref.watch(deploymentConfigProvider).isServer) {
      ref.watch(serverSessionProvider.select((s) => s.value?.person?['id']));
      _serverUnread = false;
    }
    final limit = normalizeUndoHistoryLimit(
      _prefs.getInt(_undoHistoryLimitPrefsKey) ?? kUndoHistoryDefaultLimit,
    );
    _hydrate();
    return UndoHistoryState(limit: limit);
  }

  // The load finishes with [state.limit] rather than the limit build read:
  // a change to the limit while the history was still loading is the one
  // that stands.
  Future<void> _hydrate() async {
    if (ref.read(deploymentConfigProvider).isServer) {
      await _hydrateFromServer();
      return;
    }
    // Reading the file is three async gaps wide, and whoever asked for this
    // notifier can be gone by the end of any of them. Touching [state] then
    // throws, which is how a disposed container turned into a failure in a
    // test that had already finished. The server path above already guards
    // every gap; this one did not guard any.
    try {
      final raw = await ref.read(undoHistoryStoreProvider).read();
      if (!ref.mounted) return;
      if (raw == null || raw.trim().isEmpty) {
        _hydrated();
        return;
      }
      final decoded = jsonDecode(raw) as Map;
      await _applyDecodedHistory(Map<String, Object?>.from(decoded));
    } on Object catch (error, stackTrace) {
      _log.warning('Could not read the undo history', error, stackTrace);
      if (!ref.mounted) return;
      // The next change writes over it, and somebody may still get it back.
      try {
        await ref.read(undoHistoryStoreProvider).setAside();
      } on Object catch (error, stackTrace) {
        _log.warning('Could not set the undo history aside', error, stackTrace);
      }
      if (ref.mounted) _hydrated();
    }
  }

  /// Lets writing start, with what was recorded while the history loaded.
  void _hydrated() {
    state = state.copyWith(isHydrated: true);
    if (_writeQueued) unawaited(_persist());
  }

  /// Whether the server's history is still to be read. What is here would
  /// otherwise take its place.
  bool _serverUnread = false;

  Future<void> _hydrateFromServer() async {
    // The one of this build: an answer that comes after somebody else signed
    // in is not theirs.
    final ref = this.ref;
    try {
      // Yield so Notifier.build can finish before we touch [state].
      await Future<void>.value();
      if (!ref.mounted) return;
      final client = ref.read(serverSessionProvider.notifier).client;
      if (client == null || client.sessionToken == null) {
        _serverUnread = true;
        _hydrated();
        return;
      }
      final snap = await client.fetchState();
      if (!ref.mounted) return;
      _serverUnread = false;
      final undo = snap['undo'];
      if (undo is Map) {
        await _applyDecodedHistory(
          Map<String, Object?>.from(undo),
          persistAfter: false,
        );
        return;
      }
      _hydrated();
    } on Object {
      if (!ref.mounted) return;
      _serverUnread = true;
      _hydrated();
    }
  }

  /// Lays the loaded history under whatever was recorded while it loaded.
  ///
  /// A change made in that window is newer than anything saved, so it goes
  /// last, and the saved changes past the saved cursor are dropped the way
  /// recording drops a redo. Swapping the loaded list in wholesale lost the
  /// first change made after launch.
  Future<void> _applyDecodedHistory(
    Map<String, Object?> map, {
    bool persistAfter = true,
  }) async {
    final cursor = map['cursor'] is int
        ? map['cursor'] as int
        : (map['index'] is int ? map['index'] as int : -1);
    final items = map['entries'] as List<Object?>? ?? const [];
    final entries = items
        .whereType<Map>()
        .map((item) => UndoEntry.fromJson(Map<String, Object?>.from(item)))
        .whereType<UndoEntry>()
        .toList();
    if (!ref.mounted) return;
    final limit = state.limit;
    final recorded = state.entries;
    final loadedCursor = entries.isEmpty
        ? -1
        : cursor.clamp(-1, entries.length - 1);
    final combined = recorded.isEmpty
        ? entries
        : [...entries.sublist(0, loadedCursor + 1), ...recorded];
    final combinedCursor = recorded.isEmpty
        ? loadedCursor
        : loadedCursor + 1 + state.cursor;
    final trimCount = combined.length > limit ? combined.length - limit : 0;
    final trimmed = combined.sublist(trimCount);
    state = state.copyWith(
      entries: trimmed,
      cursor: trimmed.isEmpty
          ? -1
          : (combinedCursor - trimCount).clamp(-1, trimmed.length - 1),
      isHydrated: true,
    );
    if (persistAfter || _writeQueued) await _persist();
  }

  Future<void> setLimit(int value) async {
    final normalized = normalizeUndoHistoryLimit(value);
    await _prefs.setInt(_undoHistoryLimitPrefsKey, normalized);
    var entries = state.entries;
    var cursor = state.cursor;
    if (entries.length > normalized) {
      final trimCount = entries.length - normalized;
      entries = entries.sublist(trimCount);
      cursor = entries.isEmpty
          ? -1
          : (cursor - trimCount).clamp(-1, entries.length - 1);
    }
    state = state.copyWith(entries: entries, cursor: cursor, limit: normalized);
    await _persist();
  }

  Future<void> clearHistory() async {
    _serverUnread = false;
    state = state.copyWith(entries: const [], cursor: -1);
    await _persist();
  }

  void record({
    required String title,
    required String details,
    required UndoActionType type,
    required Map<String, Object?> undoPayload,
    required Map<String, Object?> redoPayload,
  }) {
    final entry = UndoEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      timestampUtc: DateTime.now().toUtc(),
      title: title,
      details: details,
      type: type,
      undoPayload: undoPayload,
      redoPayload: redoPayload,
    );
    if (_replaying) {
      _waiting.add(entry);
      return;
    }
    _append(entry);
    unawaited(_persist());
  }

  void _append(UndoEntry entry) {
    final active = [...state.entries.take(state.cursor + 1), entry];
    final trimmed = active.length > state.limit
        ? active.sublist(active.length - state.limit)
        : active;
    state = state.copyWith(
      entries: _withinBudget(trimmed),
      cursor: trimmed.length - 1,
    );
  }

  /// Changes made while a replay was waiting for Firefly. They come after it,
  /// so they are laid on once it is done.
  final List<UndoEntry> _waiting = [];

  /// Runs [step] unless one is already running. A second tap while Firefly was
  /// still answering took the same change back twice, and a deleted row came
  /// back as two.
  Future<void> _replay(Future<void> Function() step) async {
    if (_replaying) return;
    _replaying = true;
    _unfinished = null;
    try {
      await step();
    } finally {
      _replaying = false;
      final waiting = List.of(_waiting);
      _waiting.clear();
      if (ref.mounted && waiting.isNotEmpty) {
        waiting.forEach(_append);
        // Also when the step failed, which skips the write below.
        unawaited(_persist());
      }
    }
    if (ref.mounted) await _persist();
    // Said last, since what did go through stands and has to be kept.
    if (_unfinished case final message?) throw StateError(message);
  }

  /// What a replay that went through could not do, if anything.
  String? _unfinished;

  Future<void> undo() => _replay(() async {
    if (!state.canUndo) return;
    final entry = state.entries[state.cursor];
    final renamed = await _apply(
      entry.type,
      entry.undoPayload,
      replacing: entry.redoPayload,
    );
    if (!ref.mounted) return;
    state = state.copyWith(
      entries: _withRenamed(renamed),
      cursor: max(-1, state.cursor - 1),
    );
  });

  /// Takes one change back wherever it sits in the list, and records the
  /// taking-back as a change of its own.
  ///
  /// [undo] walks the cursor back a step at a time, so reaching something from
  /// last week means undoing everything done since. This leaves the rest
  /// alone, which is why it is recorded rather than erased: the list stays a
  /// record of what happened, in the order it happened, and the revert can
  /// itself be undone.
  Future<void> revert(String entryId) => _replay(() async {
    final index = state.entries.indexWhere((entry) => entry.id == entryId);
    if (index < 0) return;
    final entry = state.entries[index];
    final latest = _latestChangeAfter(index);
    final wanted = latest == null
        ? entry.undoPayload
        : payloadWithout(
            before: entry.undoPayload,
            after: entry.redoPayload,
            now: latest.redoPayload,
            onLinesChanged: () => throw StateError(_l10n.undoLinesChanged),
          );
    final renamed = await _apply(
      entry.type,
      wanted,
      replacing: latest?.redoPayload ?? entry.redoPayload,
    );
    if (!ref.mounted) return;
    state = state.copyWith(entries: _withRenamed(renamed));

    // Recreating a row gives it a new id, so what is recorded comes from the
    // entry as it now reads.
    final reverted = state.entries.firstWhere((entry) => entry.id == entryId);
    _append(
      UndoEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        timestampUtc: DateTime.now().toUtc(),
        title: _l10n.historyRevertedText(reverted.title),
        details: _l10n.historyRevertedText(reverted.details),
        type: reverted.type,
        // Undoing a revert is doing the thing again, so the two sides swap.
        undoPayload: latest?.redoPayload ?? reverted.redoPayload,
        redoPayload: latest == null ? reverted.undoPayload : wanted,
      ),
    );
  });

  /// The last change made to the same row after the one at [index], if any.
  UndoEntry? _latestChangeAfter(int index) {
    final entry = state.entries[index];
    final key = switch (entry.type) {
      UndoActionType.transactionUpdate => 'id',
      UndoActionType.accountUpdate => 'accountId',
      UndoActionType.budgetUpdate => 'budgetId',
      UndoActionType.billUpdate => 'billId',
      UndoActionType.recurrenceUpdate => 'recurrenceId',
      UndoActionType.piggyBankUpdate => 'piggyBankId',
      _ => null,
    };
    if (key == null) return null;
    return state.entries
        .take(state.cursor + 1)
        .skip(index + 1)
        .where(
          (later) =>
              later.type == entry.type &&
              later.redoPayload[key] == entry.redoPayload[key],
        )
        .lastOrNull;
  }

  Future<void> redo() => _replay(() async {
    if (!state.canRedo) return;
    final target = state.cursor + 1;
    final entry = state.entries[target];
    final renamed = await _apply(
      entry.type,
      entry.redoPayload,
      replacing: entry.undoPayload,
    );
    if (!ref.mounted) return;
    final entries = _withRenamed(renamed);
    state = state.copyWith(
      entries: entries,
      cursor: min(target, entries.length - 1),
    );
  });

  /// The history with every mention of a row that was written again pointing
  /// at the row that now exists. An edit made before a deletion names it too,
  /// so following only the entry replayed left the ones around it stuck.
  List<UndoEntry> _withRenamed(List<_Renamed> renames) {
    if (renames.isEmpty) return state.entries;
    final byKey = <String, Map<String, String>>{};
    final byType = <String, Map<String, String>>{};
    for (final (:kind, :from, :to) in renames) {
      for (final key in _idKeys[kind] ?? {kind}) {
        (byKey[key] ??= {})[from] = to;
      }
      final type = _capturedTypes[kind];
      if (type != null) (byType[type] ??= {})[from] = to;
    }
    // Inside anything else a bare `id` is some other table's.
    final inTransactions = {...byKey, 'id': ?byKey['transactionId']};
    return [
      for (final entry in state.entries)
        _withPayloads(entry, (payload) {
          final next =
              renameIds(
                    payload,
                    _transactionTypes.contains(entry.type)
                        ? inTransactions
                        : byKey,
                  )!
                  as Map<String, Object?>;
          return next['rows'] == null ? next : _remapped(next, byType);
        }),
    ];
  }

  /// The rows an account took with it are packed, so what they are called now
  /// is kept beside them.
  Map<String, Object?> _remapped(
    Map<String, Object?> payload,
    Map<String, Map<String, String>> renames,
  ) {
    final remap = payloadRemap(payload);
    for (final MapEntry(key: type, value: ids) in renames.entries) {
      final known = remap[type] ??= {};
      final moved = {
        for (final MapEntry(:key, :value) in known.entries)
          if (ids.containsKey(value)) key: ids[value]!,
      };
      final renamedAgain = {for (final old in moved.keys) known[old]};
      known.addAll(moved);
      for (final MapEntry(:key, :value) in ids.entries) {
        if (!renamedAgain.contains(key)) known[key] = value;
      }
    }
    return {...payload, 'remap': remap};
  }

  UndoEntry _withPayloads(
    UndoEntry entry,
    Map<String, Object?> Function(Map<String, Object?> payload) change,
  ) {
    final undoPayload = change(entry.undoPayload);
    final redoPayload = change(entry.redoPayload);
    if (identical(undoPayload, entry.undoPayload) &&
        identical(redoPayload, entry.redoPayload)) {
      return entry;
    }
    return UndoEntry(
      id: entry.id,
      timestampUtc: entry.timestampUtc,
      title: entry.title,
      details: entry.details,
      type: entry.type,
      undoPayload: undoPayload,
      redoPayload: redoPayload,
    );
  }

  /// Puts [next] where the history holds [payload].
  void _replacePayload(
    Map<String, Object?> payload,
    Map<String, Object?> next,
  ) {
    if (!ref.mounted) return;
    state = state.copyWith(
      entries: _withinBudget([
        for (final entry in state.entries)
          _withPayloads(
            entry,
            (held) => identical(held, payload) ? next : held,
          ),
      ]),
    );
  }

  /// [entries] without the files and rows the oldest deletions kept, once all
  /// of them together are more than this device or the server takes.
  List<UndoEntry> _withinBudget(List<UndoEntry> entries) {
    final inBrowser = kIsWeb && !ref.read(deploymentConfigProvider).isServer;
    final lighter = withoutHeavyPayloads([
      for (final entry in entries.reversed) ...[
        entry.undoPayload,
        entry.redoPayload,
      ],
    ], inBrowser ? kDeletionPayloadLimit : 4 * kDeletionPayloadLimit);
    if (lighter.isEmpty) return entries;
    final next = [...entries];
    for (final MapEntry(key: index, value: payload) in lighter.entries) {
      final at = entries.length - 1 - index ~/ 2;
      final held = index.isEven ? next[at].undoPayload : next[at].redoPayload;
      next[at] = _withPayloads(
        next[at],
        (other) => identical(other, held) ? payload : other,
      );
    }
    return next;
  }

  /// What a snapshot calls the rows of each kind.
  static const _capturedTypes = {
    'accountId': 'accounts',
    'budgetId': 'budgets',
    'billId': 'bills',
    'recurrenceId': 'recurrences',
    'transactionLineId': 'recurrence_lines',
    'piggyBankId': 'piggy_banks',
    'transactionId': 'transactions',
    'journalId': 'journals',
  };

  /// Changes to the app itself, which Firefly has no part in.
  static const _settingTypes = {
    UndoActionType.themeMode,
    UndoActionType.themePalette,
    UndoActionType.themeAccent,
    UndoActionType.themeFunMode,
    UndoActionType.locale,
    UndoActionType.viewMode,
    UndoActionType.transactionPageSize,
    UndoActionType.prognosisHorizon,
    UndoActionType.prognosisInclusion,
    UndoActionType.prognosisMarginPercent,
  };

  static const _transactionTypes = {
    UndoActionType.transactionCreate,
    UndoActionType.transactionUpdate,
    UndoActionType.transactionDelete,
  };

  /// Every key an id of a kind is kept under. A kind not listed has the one.
  static const _idKeys = {
    'accountId': {
      'accountId',
      'sourceId',
      'destinationId',
      'accountIds',
      'currentAmounts',
    },
  };

  /// What a row written again is called now, for [_withRenamed].
  List<_Renamed> _renamed(
    String kind,
    Map<String, Object?> replacing,
    String? to,
  ) {
    final from = replacing[kind];
    return from is String && from.isNotEmpty && to != null
        ? [(kind: kind, from: from, to: to)]
        : [];
  }

  /// The same for a repeating transaction. Firefly refuses an update that names
  /// a line the rule does not have.
  List<_Renamed> _renamedRecurrence(
    RecurrenceInput written,
    Recurrence? created,
    Map<String, Object?> replacing,
  ) {
    if (created == null) return const [];
    final lines = [...created.transactions];
    final renames = _renamed('recurrenceId', replacing, created.id);
    for (final line in written.transactions) {
      final index = lines.indexWhere(
        (other) =>
            other.description == line.description &&
            other.amount == line.amount,
      );
      if (index < 0) continue;
      final to = lines.removeAt(index).id;
      final from = line.id;
      if (from == null || to == null) continue;
      renames.add((kind: 'transactionLineId', from: from, to: to));
    }
    return renames;
  }

  /// The same for a transaction, whose lines are new as well. Paired by what
  /// they say, since Firefly need not answer in the order it was asked.
  List<_Renamed> _renamedTransaction(
    Transaction written,
    Transaction? created,
    Map<String, Object?> replacing,
  ) {
    if (created == null) return const [];
    final lines = [...created.resolvedSplits()];
    final renames = _renamed('transactionId', replacing, created.id);
    for (final line in written.resolvedSplits()) {
      final index = lines.indexWhere(
        (other) =>
            other.description == line.description &&
            other.amount == line.amount,
      );
      if (index < 0) continue;
      final to = lines.removeAt(index).journalId;
      final from = line.journalId;
      if (from == null || to == null) continue;
      renames.add((kind: 'journalId', from: from, to: to));
    }
    return renames;
  }

  /// Refreshes the transaction caches after an undo/redo mutation through the
  /// same path a screen's edit takes, so accounts and balances follow too.
  Future<void> _refreshTransactionCaches({
    Transaction? upsert,
    String? removeId,
  }) {
    // For removals only the id survives in the payload; recover the row from
    // the shared cache to learn which account-filtered lists it touches.
    final removed = removeId == null
        ? null
        : ref
              .read(transactionsProvider)
              .value
              ?.where((t) => t.id == removeId)
              .firstOrNull;
    return refreshTransactionListsIn(
      ref.container,
      null,
      upsert: upsert,
      remove: upsert == null ? removed : null,
    );
  }

  /// Applies an undo/redo action. Answers what now goes by another id, which is
  /// the row itself when the action wrote a deleted one again.
  /// [replacing] is the other side of the entry, the state [payload] takes the
  /// place of. It says what an update has to clear or take out again.
  Future<List<_Renamed>> _apply(
    UndoActionType type,
    Map<String, Object?> payload, {
    required Map<String, Object?> replacing,
  }) async {
    // Without a connection every branch below did nothing, and the change was
    // still counted as taken back.
    if (!_settingTypes.contains(type) && ref.read(apiServiceProvider) == null) {
      throw StateError(_l10n.undoNotConnected);
    }
    var renamed = const <_Renamed>[];
    switch (type) {
      case UndoActionType.themeMode:
        final value = payload['mode'] as String? ?? ThemeMode.system.name;
        final mode = ThemeMode.values.firstWhere(
          (m) => m.name == value,
          orElse: () => ThemeMode.system,
        );
        ref.read(themeProvider.notifier).setThemeMode(mode);
        break;
      case UndoActionType.themePalette:
        final value = payload['palette'] as String?;
        final palette = ThemePaletteType.values.firstWhere(
          (p) => p.name == value,
          orElse: () => ThemePaletteType.classic,
        );
        ref.read(themeProvider.notifier).setPalette(palette);
        break;
      case UndoActionType.themeAccent:
        final value = payload['accent'] as String?;
        final accent = AccentColorType.values.firstWhere(
          (a) => a.name == value,
          orElse: () => AccentColorType.blue,
        );
        ref.read(themeProvider.notifier).setAccent(accent);
        break;
      case UndoActionType.themeFunMode:
        final value = payload['funMode'] as String?;
        final mode = FunMode.values.firstWhere(
          (m) => m.name == value,
          orElse: () => FunMode.none,
        );
        ref.read(themeProvider.notifier).setFunMode(mode);
        break;
      case UndoActionType.locale:
        final value = payload['locale'] as String?;
        await ref
            .read(localeProvider.notifier)
            .setLocale(AppLocale.fromCode(value));
        break;
      case UndoActionType.viewMode:
        final value = payload['viewMode'] as String?;
        final mode = ViewMode.values.firstWhere(
          (m) => m.name == value,
          orElse: () => ViewMode.standard,
        );
        await ref.read(viewModeProvider.notifier).setMode(mode);
        break;
      case UndoActionType.transactionPageSize:
        final raw = payload['pageSize'] as int? ?? kDefaultTransactionPageSize;
        await ref.read(transactionPageSizeProvider.notifier).setPageSize(raw);
        break;
      case UndoActionType.prognosisHorizon:
        final value = payload['horizon'] as String?;
        final horizon = PrognosisHorizon.values.firstWhere(
          (h) => h.name == value,
          orElse: () => PrognosisHorizon.endOfNextMonth,
        );
        final notifier = ref.read(prognosisSettingsProvider.notifier);
        final customDate = DateTime.tryParse(
          payload['customHorizonDate'] as String? ?? '',
        );
        if (customDate != null) notifier.setCustomHorizonDate(customDate);
        notifier.setHorizon(horizon);
        break;
      case UndoActionType.prognosisInclusion:
        final options = PrognosisInclusionOptions.fromJson(payload);
        ref.read(prognosisSettingsProvider.notifier).setInclusion(options);
        break;
      case UndoActionType.prognosisMarginPercent:
        final value = (payload['marginPercent'] as num? ?? 15).toDouble();
        ref.read(prognosisSettingsProvider.notifier).setMarginPercent(value);
        break;
      case UndoActionType.accountCreate:
        final service = ref.read(apiServiceProvider);
        final accountId = payload['accountId'] as String?;
        if (accountId != null && accountId.isNotEmpty) {
          await _deleteUnusedAccount(service, accountId);
        } else {
          final name = payload['name'] as String?;
          final accountType = payload['type'] as String?;
          final currencyCode = payload['currencyCode'] as String?;
          if (name != null && accountType != null && currencyCode != null) {
            final created = await service?.createAccount(
              name: name,
              type: accountType,
              currencyCode: currencyCode,
            );
            renamed = _renamed('accountId', replacing, created?.id);
          }
        }
        ref.invalidate(accountsProvider);
        break;
      case UndoActionType.accountUpdate:
        final service = ref.read(apiServiceProvider);
        final accountId = payload['accountId'] as String?;
        final name = payload['name'] as String?;
        if (accountId != null && name != null) {
          await service?.updateAccount(accountId, name: name);
          ref.invalidate(accountsProvider);
        }
        break;
      case UndoActionType.accountDelete:
        final service = ref.read(apiServiceProvider);
        final accountId = payload['accountId'] as String?;
        if (accountId != null && accountId.isNotEmpty) {
          if (service != null) {
            // Read again: it may hold more by now than when it first went.
            final kept = await accountDeletionPayload(service, accountId);
            await service.deleteAccount(accountId);
            _replacePayload(replacing, kept);
          }
        } else if (payload['rows'] != null) {
          if (service != null) {
            renamed = await _restoreAccount(service, payload);
          }
        } else {
          final name = payload['name'] as String?;
          final accountType = payload['type'] as String?;
          final currencyCode = payload['currencyCode'] as String?;
          if (name != null && accountType != null && currencyCode != null) {
            final created = await service?.createAccount(
              name: name,
              type: accountType,
              currencyCode: currencyCode,
            );
            renamed = _renamed('accountId', replacing, created?.id);
            if (payload['rowsLeftOut'] != null) {
              _unfinished = _l10n.undoOnlyTheAccount;
            }
          }
        }
        refreshFireflyData(ref.container).ignore();
        break;
      case UndoActionType.budgetCreate:
        final service = ref.read(apiServiceProvider);
        final budgetId = payload['budgetId'] as String?;
        if (budgetId != null && budgetId.isNotEmpty) {
          await service?.deleteBudget(budgetId);
        } else {
          final input = _budgetInputFromPayload(payload);
          if (input != null) {
            final created = await service?.createBudget(input);
            renamed = _renamed('budgetId', replacing, created?.id);
          }
        }
        ref.invalidate(budgetsProvider);
        break;
      case UndoActionType.budgetUpdate:
        final service = ref.read(apiServiceProvider);
        final budgetId = payload['budgetId'] as String?;
        final input = _budgetInputFromPayload(payload);
        if (budgetId != null && input != null) {
          _refuseEmptying(kBudgetKeeps, replacing, payload);
          await service?.updateBudget(budgetId, input);
          ref.invalidate(budgetsProvider);
        }
        break;
      case UndoActionType.budgetDelete:
        final service = ref.read(apiServiceProvider);
        final budgetId = payload['budgetId'] as String?;
        if (budgetId != null && budgetId.isNotEmpty) {
          await service?.deleteBudget(budgetId);
        } else {
          final input = _budgetInputFromPayload(payload);
          if (input != null) {
            final created = await service?.createBudget(input);
            renamed = _renamed('budgetId', replacing, created?.id);
          }
        }
        ref.invalidate(budgetsProvider);
        break;
      case UndoActionType.transactionCreate:
        final service = ref.read(apiServiceProvider);
        final transactionId = payload['transactionId'] as String?;
        if (transactionId != null && transactionId.isNotEmpty) {
          await _deleteTransaction(service, transactionId, replacing);
          await _refreshTransactionCaches(removeId: transactionId);
        } else {
          final transaction = _transactionFromPayload(payload);
          if (transaction != null) {
            final created = await service?.createTransaction(transaction);
            await _refreshTransactionCaches(upsert: created);
            renamed = _renamedTransaction(transaction, created, replacing);
            await _restoreFiles(service, payload, renamed);
          }
        }
        break;
      case UndoActionType.transactionUpdate:
        final service = ref.read(apiServiceProvider);
        final transaction = _transactionFromPayload(payload);
        if (transaction != null) {
          final replaced = _transactionFromPayload(replacing);
          final saved = await service?.updateTransaction(
            replaced == null ? transaction : transaction.asEditOf(replaced),
          );
          await _refreshTransactionCaches(upsert: saved);
        }
        break;
      case UndoActionType.transactionDelete:
        final service = ref.read(apiServiceProvider);
        // Redo carries only the id (delete again); undo carries the full
        // payload (recreate).
        final transactionId = payload['transactionId'] as String?;
        if (transactionId != null && transactionId.isNotEmpty) {
          await _deleteTransaction(service, transactionId, replacing);
          await _refreshTransactionCaches(removeId: transactionId);
        } else {
          final transaction = _transactionFromPayload(payload);
          if (transaction != null) {
            final created = await service?.createTransaction(transaction);
            await _refreshTransactionCaches(upsert: created);
            renamed = _renamedTransaction(transaction, created, replacing);
            await _restoreFiles(service, payload, renamed);
          }
        }
        break;
      case UndoActionType.billCreate:
        final service = ref.read(apiServiceProvider);
        final billId = payload['billId'] as String?;
        if (billId != null && billId.isNotEmpty) {
          await service?.deleteBill(billId);
        } else {
          final input = _billInputFromPayload(payload);
          if (input != null) {
            final created = await service?.createBill(input);
            renamed = _renamed('billId', replacing, created?.id);
          }
        }
        ref.invalidate(billsProvider);
        break;
      case UndoActionType.billUpdate:
        final service = ref.read(apiServiceProvider);
        final billId = payload['billId'] as String?;
        final input = _billInputFromPayload(payload);
        if (billId != null && input != null) {
          _refuseEmptying(kBillKeeps, replacing, payload);
          await service?.updateBill(billId, input);
          ref.invalidate(billsProvider);
        }
        break;
      case UndoActionType.billDelete:
        final service = ref.read(apiServiceProvider);
        final billId = payload['billId'] as String?;
        if (billId != null && billId.isNotEmpty) {
          await service?.deleteBill(billId);
        } else {
          final input = _billInputFromPayload(payload);
          if (input != null) {
            final created = await service?.createBill(input);
            renamed = _renamed('billId', replacing, created?.id);
          }
        }
        ref.invalidate(billsProvider);
        break;
      case UndoActionType.recurrenceCreate:
        final service = ref.read(apiServiceProvider);
        final recurrenceId = payload['recurrenceId'] as String?;
        if (recurrenceId != null && recurrenceId.isNotEmpty) {
          await service?.deleteRecurrence(recurrenceId);
        } else {
          final input = recurrenceInputFromPayload(payload);
          if (input != null) {
            final created = await service?.createRecurrence(input);
            renamed = _renamedRecurrence(input, created, replacing);
          }
        }
        ref.invalidate(recurrencesProvider);
        break;
      case UndoActionType.recurrenceUpdate:
        final service = ref.read(apiServiceProvider);
        final recurrenceId = payload['recurrenceId'] as String?;
        final input = recurrenceInputFromPayload(payload);
        if (recurrenceId != null && input != null) {
          _refuseEmptying(kRecurrenceKeeps, replacing, payload);
          final live = await service?.getRecurrence(recurrenceId);
          // An entry from before every line was kept knows only the first, and
          // sending that alone would delete the others.
          if (live != null &&
              live.transactions.length > input.transactions.length) {
            throw StateError(_l10n.undoRepeatingMoreLines);
          }
          await service?.updateRecurrence(recurrenceId, input, current: live);
          ref.invalidate(recurrencesProvider);
        }
        break;
      case UndoActionType.recurrenceDelete:
        final service = ref.read(apiServiceProvider);
        final recurrenceId = payload['recurrenceId'] as String?;
        if (recurrenceId != null && recurrenceId.isNotEmpty) {
          await service?.deleteRecurrence(recurrenceId);
        } else {
          final input = recurrenceInputFromPayload(payload);
          if (input != null) {
            final created = await service?.createRecurrence(input);
            renamed = _renamedRecurrence(input, created, replacing);
          }
        }
        ref.invalidate(recurrencesProvider);
        break;
      case UndoActionType.piggyBankCreate:
        final service = ref.read(apiServiceProvider);
        final piggyBankId = payload['piggyBankId'] as String?;
        if (piggyBankId != null && piggyBankId.isNotEmpty) {
          await service?.deletePiggyBank(piggyBankId);
        } else {
          final input = _piggyBankInputFromPayload(payload);
          if (input != null) {
            final created = await service?.createPiggyBank(input);
            renamed = _renamed('piggyBankId', replacing, created?.id);
          }
        }
        ref.invalidate(piggyBanksProvider);
        ref.invalidate(piggyBankEventsProvider);
        break;
      case UndoActionType.piggyBankUpdate:
        final service = ref.read(apiServiceProvider);
        final piggyBankId = payload['piggyBankId'] as String?;
        final input = _piggyBankInputFromPayload(payload);
        if (piggyBankId != null && input != null) {
          _refuseEmptying(kPiggyBankKeeps, replacing, payload);
          await service?.updatePiggyBank(piggyBankId, input);
          ref.invalidate(piggyBanksProvider);
          ref.invalidate(piggyBankEventsProvider);
        }
        break;
      case UndoActionType.piggyBankDelete:
        final service = ref.read(apiServiceProvider);
        final piggyBankId = payload['piggyBankId'] as String?;
        if (piggyBankId != null && piggyBankId.isNotEmpty) {
          await service?.deletePiggyBank(piggyBankId);
        } else {
          final input = _piggyBankInputFromPayload(payload);
          if (input != null) {
            final created = await service?.createPiggyBank(input);
            renamed = _renamed('piggyBankId', replacing, created?.id);
          }
        }
        ref.invalidate(piggyBanksProvider);
        ref.invalidate(piggyBankEventsProvider);
        break;
      case UndoActionType.liabilityCreate:
        final service = ref.read(apiServiceProvider);
        final accountId = payload['accountId'] as String?;
        if (accountId != null && accountId.isNotEmpty) {
          await _deleteUnusedAccount(service, accountId);
        } else {
          final input = _liabilityInputFromPayload(payload);
          if (input != null) {
            final created = await service?.createLiability(input);
            renamed = _renamed('accountId', replacing, created?.id);
          }
        }
        ref.invalidate(accountsProvider);
        break;
    }
    return renamed;
  }

  /// Keeps the files on it in [replacing], which is what brings it back.
  Future<void> _deleteTransaction(
    FireflyService? service,
    String id,
    Map<String, Object?> replacing,
  ) async {
    if (service == null) return;
    final files = await transactionFilesPayload(service, id);
    await service.deleteTransaction(id);
    const kept = {'fileRows', 'files', 'filesLeftOut'};
    if (files.isEmpty && !replacing.keys.any(kept.contains)) return;
    _replacePayload(replacing, {
      for (final MapEntry(:key, :value) in replacing.entries)
        if (!kept.contains(key)) key: value,
      ...files,
    });
  }

  Future<void> _restoreFiles(
    FireflyService? service,
    Map<String, Object?> payload,
    List<_Renamed> renamed,
  ) async {
    if (service == null) return;
    final errors = await restoreTransactionFiles(service, payload, {
      for (final (:kind, :from, :to) in renamed)
        if (kind == 'journalId') from: to,
    });
    if (errors.isNotEmpty) {
      _unfinished = _l10n.undoFilesNotRestored(errors.length, errors.first);
      return;
    }
    _sayWhatWasNotKept(payload);
  }

  void _sayWhatWasNotKept(Map<String, Object?> payload) {
    final names = filesLeftOut(payload);
    if (names.isEmpty) return;
    _unfinished = _l10n.undoFilesNotKept(names.join(', '));
  }

  /// Puts an account back with what went along. What Firefly refuses stays in
  /// the entry, for another try from the history.
  Future<List<_Renamed>> _restoreAccount(
    FireflyService service,
    Map<String, Object?> payload,
  ) async {
    final before = payloadRemap(payload);
    final back = await restoreDeletedAccount(service, payload);
    _sayWhatWasNotKept(payload);
    if (back.left.isNotEmpty) {
      _unfinished = _l10n.undoPartlyRestored(
        back.left.length,
        back.errors.first,
      );
    }
    if (back.left.isNotEmpty || payload['left'] != null) {
      _replacePayload(payload, {
        ...payload,
        'remap': back.remapped,
        'left': [...back.left],
      });
    }
    return [
      for (final MapEntry(key: kind, value: type) in _capturedTypes.entries)
        for (final MapEntry(key: old, value: to)
            in (back.remapped[type] ?? const {}).entries)
          if (before[type]?[old] != to)
            (kind: kind, from: before[type]?[old] ?? old, to: to),
    ];
  }

  /// Firefly deletes every transaction of an account along with it, and those
  /// may have come from an import or an agent the history knows nothing about.
  Future<void> _deleteUnusedAccount(FireflyService? service, String id) async {
    if (service == null) return;
    // An account can bring its own opening balance, and that one goes with it.
    const own = {'opening balance', 'liability credit'};
    final page = await service.getAccountTransactionsPage(
      id,
      page: 1,
      limit: own.length + 1,
    );
    // Firefly leaves these out of the list unless they are asked for.
    final corrections = await service.getAccountTransactions(
      id,
      type: 'reconciliation',
    );
    if (corrections.isNotEmpty ||
        page.transactions.any((row) => !own.contains(row.type))) {
      throw StateError(_l10n.undoAccountHoldsTransactions);
    }
    await service.deleteAccount(id);
  }

  /// Undoing such a change would answer as if it had been taken back.
  void _refuseEmptying(
    Set<String> keys,
    Map<String, Object?> replacing,
    Map<String, Object?> payload,
  ) {
    final fields = emptiedFields(keys, replacing, payload);
    if (fields.isEmpty) return;
    throw StateError(_l10n.undoCannotEmptyFields(fields.join(', ')));
  }

  /// What the entry says of [key], with nothing there as empty rather than
  /// null, which an update takes as not mentioned.
  String? _emptied(Map<String, Object?> payload, String key) =>
      payload.containsKey(key) ? payload[key] as String? ?? '' : null;

  DateTime _readDate(
    Map<String, Object?> payload,
    String key,
    DateTime fallback,
  ) {
    final raw = payload[key] as String?;
    return DateTime.tryParse(raw ?? '') ?? fallback;
  }

  DateTime? _readNullableDate(Map<String, Object?> payload, String key) {
    final raw = payload[key] as String?;
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  BudgetInput? _budgetInputFromPayload(Map<String, Object?> payload) {
    final name = payload['name'] as String?;
    if (name == null) return null;

    final legacyAmount = (payload['amount'] as num?)?.toDouble();
    final autoBudgetAmount =
        (payload['autoBudgetAmount'] as num?)?.toDouble() ?? legacyAmount;
    final currencyCode =
        payload['currencyCode'] as String? ??
        payload['auto_budget_currency_code'] as String? ??
        'EUR';

    return BudgetInput(
      name: name,
      active: payload['active'] as bool? ?? true,
      notes: _emptied(payload, 'notes'),
      autoBudgetType: AutoBudgetType.parse(
        payload['autoBudgetType'] as String?,
      ),
      autoBudgetAmount: autoBudgetAmount,
      autoBudgetPeriod: AutoBudgetPeriod.parse(
        payload['autoBudgetPeriod'] as String?,
      ),
      currencyCode: currencyCode,
    );
  }

  BillInput? _billInputFromPayload(Map<String, Object?> payload) {
    final name = payload['name'] as String?;
    final amountMin = (payload['amountMin'] as num?)?.toDouble();
    final amountMax = (payload['amountMax'] as num?)?.toDouble();
    final currencyCode = payload['currencyCode'] as String?;
    if (name == null ||
        amountMin == null ||
        amountMax == null ||
        currencyCode == null) {
      return null;
    }
    final repeat = BillRepeatFrequency.values.firstWhere(
      (item) => item.name == (payload['repeatFrequency'] as String?),
      orElse: () => BillRepeatFrequency.monthly,
    );
    return BillInput(
      name: name,
      amountMin: amountMin,
      amountMax: amountMax,
      currencyCode: currencyCode,
      date: _readDate(payload, 'date', DateTime.now()),
      repeatFrequency: repeat,
      skip: payload['skip'] as int? ?? 0,
      active: payload['active'] as bool? ?? true,
      endDate: _readNullableDate(payload, 'endDate'),
      extensionDate: _readNullableDate(payload, 'extensionDate'),
      notes: _emptied(payload, 'notes'),
      objectGroupTitle: _emptied(payload, 'objectGroupTitle'),
    );
  }

  PiggyBankInput? _piggyBankInputFromPayload(Map<String, Object?> payload) {
    final name = payload['name'] as String?;
    final targetAmount = (payload['targetAmount'] as num?)?.toDouble();
    final currencyCode = payload['currencyCode'] as String?;
    final accountIds = (payload['accountIds'] as List<Object?>?)
        ?.whereType<String>()
        .toList();
    if (name == null ||
        targetAmount == null ||
        currencyCode == null ||
        accountIds == null ||
        accountIds.isEmpty) {
      return null;
    }
    return PiggyBankInput(
      name: name,
      targetAmount: targetAmount,
      currencyCode: currencyCode,
      accountIds: accountIds,
      startDate: _readDate(payload, 'startDate', DateTime.now()),
      targetDate: _readNullableDate(payload, 'targetDate'),
      notes: _emptied(payload, 'notes'),
      objectGroupTitle: _emptied(payload, 'objectGroupTitle'),
      currentAmounts: (payload['currentAmounts'] as Map<String, Object?>?)?.map(
        (id, v) => MapEntry(id, (v as num).toDouble()),
      ),
    );
  }

  /// Payloads saved before legs were kept carry no `splits`, and load as the
  /// single line they always did.
  Transaction? _transactionFromPayload(Map<String, Object?> payload) {
    final head = _legFromPayload(payload);
    if (head == null) return null;
    final rawLegs = payload['splits'] as List<Object?>?;
    if (rawLegs == null || rawLegs.length < 2) return head;
    final legs = <Transaction>[];
    for (final raw in rawLegs) {
      final leg = raw is Map
          ? _legFromPayload(Map<String, Object?>.from(raw))
          : null;
      // A leg that cannot be read is not sent at all, and Firefly deletes a
      // leg it was not sent, so the whole undo is refused instead.
      if (leg == null) return null;
      legs.add(leg);
    }
    return head.copyWith(splits: legs);
  }

  Transaction? _legFromPayload(Map<String, Object?> payload) {
    final type = payload['type'] as String?;
    final amount = (payload['amount'] as num?)?.toDouble();
    final description = payload['description'] as String?;
    final sourceName = payload['sourceName'] as String?;
    final destinationName = payload['destinationName'] as String?;
    final currencySymbol = payload['currencySymbol'] as String?;
    final currencyCode = payload['currencyCode'] as String?;
    if (type == null ||
        amount == null ||
        description == null ||
        sourceName == null ||
        destinationName == null ||
        currencySymbol == null ||
        currencyCode == null) {
      return null;
    }
    return Transaction(
      id: payload['id'] as String? ?? '',
      journalId: payload['journalId'] as String?,
      type: type,
      date: _readDate(payload, 'date', DateTime.now()),
      amount: amount,
      description: description,
      sourceName: sourceName,
      destinationName: destinationName,
      categoryName: payload['categoryName'] as String? ?? '',
      currencySymbol: currencySymbol,
      currencyCode: currencyCode,
      foreignAmount: (payload['foreignAmount'] as num?)?.toDouble(),
      foreignCurrencySymbol: payload['foreignCurrencySymbol'] as String?,
      foreignCurrencyCode: payload['foreignCurrencyCode'] as String?,
      sourceId: payload['sourceId'] as String?,
      destinationId: payload['destinationId'] as String?,
      categoryId: payload['categoryId'] as String?,
      budgetId: payload['budgetId'] as String?,
      budgetName: payload['budgetName'] as String?,
      notes: payload['notes'] as String?,
      tags:
          (payload['tags'] as List<Object?>?)?.whereType<String>().toList() ??
          const [],
      billId: payload['billId'] as String?,
      billName: payload['billName'] as String?,
      piggyBankId: payload['piggyBankId'] as String?,
      piggyBankName: payload['piggyBankName'] as String?,
      interestDate: _readNullableDate(payload, 'interestDate'),
      groupTitle: payload['groupTitle'] as String?,
      reconciled: payload['reconciled'] as bool? ?? false,
      otherFields: {
        for (final field
            in (payload['otherFields'] as Map<Object?, Object?>? ?? const {})
                .entries)
          '${field.key}': '${field.value}',
      },
    );
  }

  LiabilityInput? _liabilityInputFromPayload(Map<String, Object?> payload) {
    final name = payload['name'] as String?;
    final currencyCode = payload['currencyCode'] as String?;
    if (name == null || currencyCode == null) return null;
    final liabilityType = LiabilityType.values.firstWhere(
      (item) => item.name == (payload['liabilityType'] as String?),
      orElse: () => LiabilityType.debt,
    );
    final liabilityDirection = LiabilityDirection.values.firstWhere(
      (item) => item.name == (payload['liabilityDirection'] as String?),
      orElse: () => LiabilityDirection.credit,
    );
    final periodName = payload['interestPeriod'] as String?;
    final period = InterestPeriod.values.where(
      (item) => item.name == periodName,
    );
    return LiabilityInput(
      name: name,
      currencyCode: currencyCode,
      liabilityType: liabilityType,
      liabilityDirection: liabilityDirection,
      amountOwed: (payload['amountOwed'] as num?)?.toDouble(),
      startDate: _readNullableDate(payload, 'startDate'),
      interest: (payload['interest'] as num?)?.toDouble(),
      interestPeriod: period.isEmpty ? null : period.first,
      includeNetWorth: payload['includeNetWorth'] as bool? ?? true,
      iban: payload['iban'] as String?,
      bic: payload['bic'] as String?,
      accountNumber: payload['accountNumber'] as String?,
      notes: payload['notes'] as String?,
    );
  }

  /// One write runs at a time. A change made while one runs asks for another,
  /// which is built from the state as it stands when it starts, so the last
  /// change always lands and two writes never race on the same file.
  Future<void>? _writing;
  var _writeQueued = false;

  Future<void> _persist() {
    _writeQueued = true;
    // Written before the saved history is read, one change would replace it.
    if (!state.isHydrated) return Future.value();
    return _writing ??= _drainWrites();
  }

  Future<void> _drainWrites() async {
    try {
      while (_writeQueued && ref.mounted) {
        _writeQueued = false;
        await _writeSnapshot();
      }
    } finally {
      _writing = null;
    }
  }

  /// Entries never change once made, and a history holds up to 100 000 of them.
  /// Encoding every one again on each change stalled the app.
  static final _encodedEntries = Expando<String>();

  /// Characters of history a server is sent. It refuses more than 16 MB, and
  /// refused, it kept an old history that came back at the next launch.
  static const _serverHistoryLimit = 5 * 1024 * 1024;

  /// The history as it is stored, without its oldest entries where all of it
  /// takes more than [atMost] characters.
  String _encodeSnapshot({int? atMost}) {
    final encoded = [
      for (final entry in state.entries)
        _encodedEntries[entry] ??= jsonEncode(entry.toJson()),
    ];
    var first = 0;
    if (atMost != null) {
      var length = 0;
      first = encoded.length;
      while (first > 0 && length + encoded[first - 1].length <= atMost) {
        length += encoded[--first].length;
      }
    }
    final cursor = max(-1, state.cursor - first);
    return '{"cursor":$cursor,"index":$cursor,'
        '"limit":${state.limit},"entries":[${encoded.skip(first).join(',')}]}';
  }

  Future<void> _writeSnapshot() async {
    if (ref.read(deploymentConfigProvider).isServer) {
      final client = ref.read(serverSessionProvider.notifier).client;
      if (client != null && client.sessionToken != null) {
        if (_serverUnread) await _hydrateFromServer();
        if (_serverUnread || !ref.mounted) return;
        try {
          await client.putUndo(_encodeSnapshot(atMost: _serverHistoryLimit));
        } on Object catch (error, stackTrace) {
          // Keep in-memory history; next successful persist will sync.
          _log.warning('Could not save the undo history', error, stackTrace);
        }
      }
      return;
    }
    try {
      await ref.read(undoHistoryStoreProvider).write(_encodeSnapshot());
    } on Object catch (error, stackTrace) {
      // A full disk is no reason to report a change that did go through as
      // failed. The next change writes the whole history again.
      _log.warning('Could not save the undo history', error, stackTrace);
    }
  }
}

final undoHistoryProvider =
    NotifierProvider<UndoHistoryNotifier, UndoHistoryState>(
      UndoHistoryNotifier.new,
    );
