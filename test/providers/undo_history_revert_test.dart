import 'dart:async';

import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon/providers/undo_history_provider.dart';
import 'package:fireraccoon/utils/recurrence_payload.dart';
import 'package:fireraccoon/widgets/transaction_entity_card.dart'
    show transactionUndoPayload;
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/mock_firefly_service.dart';

/// A history that keeps nothing between containers, which is all these need:
/// the file store writes to the real filesystem.
class _MemoryStore implements UndoHistoryStore {
  @override
  Future<void> setAside() async {}

  String? _raw;

  @override
  Future<String?> read() async => _raw;

  @override
  Future<void> write(String contents) async => _raw = contents;
}

class _SlowAccounts extends FakeFireflyService {
  _SlowAccounts() : super(accounts: const []);

  final List<String> deleted = [];
  Future<void>? answer;

  @override
  Future<void> deleteAccount(String accountId) async {
    await answer;
    deleted.add(accountId);
  }
}

/// Gives a rule written again new line ids, as Firefly does.
class _Rules extends FakeFireflyService {
  RecurrenceInput? updated;
  late Recurrence live;

  @override
  Future<Recurrence> createRecurrence(RecurrenceInput input) async =>
      live = _rent('r9', firstLine: 90);

  @override
  Future<Recurrence> getRecurrence(String recurrenceId) async => live;

  @override
  Future<Recurrence> updateRecurrence(
    String recurrenceId,
    RecurrenceInput input, {
    Recurrence? current,
  }) async {
    updated = input;
    return live;
  }
}

Recurrence _rent(String id, {required int firstLine}) => Recurrence(
  id: id,
  type: RecurrenceTransactionType.withdrawal,
  title: 'Rent',
  firstDate: DateTime(2026, 1, 1),
  repetitions: const [
    RecurrenceRepetition(type: RecurrenceRepetitionType.monthly, moment: '1'),
  ],
  transactions: [
    for (final (index, name) in ['Rent', 'Parking'].indexed)
      RecurrenceTransactionLine(
        id: '${firstLine + index}',
        description: name,
        amount: 10,
        currencyCode: 'EUR',
        sourceId: '1',
        destinationId: '2',
      ),
  ],
);

Future<ProviderContainer> _container(
  FireflyService api, {
  UndoHistoryStore? store,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      apiServiceProvider.overrideWithValue(api),
      sharedPreferencesProvider.overrideWithValue(prefs),
      undoHistoryStoreProvider.overrideWithValue(store ?? _MemoryStore()),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Transaction _transaction() => Transaction(
  id: '4711',
  type: 'withdrawal',
  date: DateTime(2026, 9, 1),
  amount: 120,
  description: 'Hotel',
  sourceName: 'Checking',
  destinationName: 'Trip.com',
  categoryName: 'Holiday > Housing',
  currencySymbol: 'kr',
  currencyCode: 'SEK',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'reverting a deletion points the entry at the row that now exists',
    () async {
      final api = FakeFireflyService(transactions: [_transaction()]);
      final container = await _container(api);

      final notifier = container.read(undoHistoryProvider.notifier);
      notifier.record(
        title: 'Transaction deleted',
        details: 'Deleted transaction "Hotel"',
        type: UndoActionType.transactionDelete,
        // No transactionId on the undo side: undoing a deletion writes the row
        // again rather than deleting it twice.
        undoPayload: transactionUndoPayload(_transaction()),
        redoPayload: const {'transactionId': '4711'},
      );
      final deleted = container.read(undoHistoryProvider).entries.single.id;
      notifier.record(
        title: 'Theme changed',
        details: 'Switched to light',
        type: UndoActionType.themeMode,
        undoPayload: const {'mode': 'dark'},
        redoPayload: const {'mode': 'light'},
      );

      await notifier.revert(deleted);

      // Recreating gives the row a new id, so the entry has to follow it or the
      // next thing done to that entry reaches for a row that is gone.
      final entries = container.read(undoHistoryProvider).entries;
      final rewritten = entries.firstWhere((entry) => entry.id == deleted);
      expect(rewritten.undoPayload['id'], 'new-2');
      expect(entries.last.details, 'Reverted: Deleted transaction "Hotel"');
      // Undoing the revert deletes the row that now exists, not the id the
      // row had before it was written again.
      expect(entries.last.undoPayload['transactionId'], 'new-2');
    },
  );

  test('reverting an older edit keeps what was changed after it', () async {
    final api = FakeFireflyService(transactions: [_transaction()]);
    final container = await _container(api);
    final notifier = container.read(undoHistoryProvider.notifier);
    final first = _transaction();
    final noted = first.copyWith(notes: 'two nights');
    final dearer = noted.copyWith(amount: 180);
    void edit(Transaction from, Transaction to) => notifier.record(
      title: 'Transaction updated',
      details: 'Updated',
      type: UndoActionType.transactionUpdate,
      undoPayload: transactionUndoPayload(from),
      redoPayload: transactionUndoPayload(to),
    );
    edit(first, noted);
    final older = container.read(undoHistoryProvider).entries.single.id;
    edit(noted, dearer);

    await notifier.revert(older);

    expect(api.updatedTransactions.single.amount, 180);
    expect(api.updatedTransactions.single.notes, isNull);

    // And taking the revert back brings the note back, at the later price.
    await notifier.undo();
    expect(api.updatedTransactions.last.amount, 180);
    expect(api.updatedTransactions.last.notes, 'two nights');
  });

  test('every entry follows a row that was written again', () async {
    final api = FakeFireflyService(transactions: [_transaction()]);
    final container = await _container(api);
    final notifier = container.read(undoHistoryProvider.notifier);
    final before = _transaction();
    final after = before.copyWith(notes: 'two nights');
    notifier.record(
      title: 'Transaction updated',
      details: 'Updated',
      type: UndoActionType.transactionUpdate,
      undoPayload: transactionUndoPayload(before),
      redoPayload: transactionUndoPayload(after),
    );
    notifier.record(
      title: 'Transaction deleted',
      details: 'Deleted',
      type: UndoActionType.transactionDelete,
      undoPayload: transactionUndoPayload(after),
      redoPayload: const {'transactionId': '4711'},
    );

    await notifier.undo();
    await notifier.undo();

    // The edit was made to a row that is gone, and is undone on the new one.
    expect(api.updatedTransactions.single.id, 'new-2');
  });

  test('an account made, undone and redone can be undone again', () async {
    final api = _SlowAccounts();
    final container = await _container(api);
    final notifier = container.read(undoHistoryProvider.notifier);
    notifier.record(
      title: 'Account created',
      details: 'Created',
      type: UndoActionType.accountCreate,
      undoPayload: const {'accountId': 'a1'},
      redoPayload: const {
        'name': 'Savings',
        'type': 'asset',
        'currencyCode': 'EUR',
      },
    );

    await notifier.undo();
    await notifier.redo();
    await notifier.undo();

    expect(api.deleted, ['a1', 'new-1']);
  });

  test('the lines of a repeating transaction are followed too', () async {
    final api = _Rules();
    final container = await _container(api);
    final notifier = container.read(undoHistoryProvider.notifier);
    final payload = recurrenceInputPayload(_rent('r1', firstLine: 1).toInput());
    notifier.record(
      title: 'Recurring transaction updated',
      details: 'Updated',
      type: UndoActionType.recurrenceUpdate,
      undoPayload: {'recurrenceId': 'r1', ...payload},
      redoPayload: {'recurrenceId': 'r1', ...payload},
    );
    notifier.record(
      title: 'Recurring transaction deleted',
      details: 'Deleted',
      type: UndoActionType.recurrenceDelete,
      undoPayload: payload,
      redoPayload: const {'recurrenceId': 'r1'},
    );

    await notifier.undo();
    await notifier.undo();

    // Firefly refuses an update naming a line the rule does not have.
    expect(
      [for (final line in api.updated!.transactions) line.id],
      ['90', '91'],
    );
  });

  test('a change made during an undo that fails is still kept', () async {
    final api = _SlowAccounts();
    final store = _MemoryStore();
    final container = await _container(api, store: store);
    final notifier = container.read(undoHistoryProvider.notifier);
    void created(String id) => notifier.record(
      title: 'Account created',
      details: id,
      type: UndoActionType.accountCreate,
      undoPayload: {'accountId': id},
      redoPayload: const {},
    );
    created('a1');
    await pumpEventQueue();

    final answer = Completer<void>();
    api.answer = answer.future;
    final undoing = expectLater(notifier.undo(), throwsStateError);
    created('a2');
    await pumpEventQueue();
    answer.completeError(StateError('Firefly is away'));
    await undoing;
    await pumpEventQueue();

    expect(await store.read(), contains('"a2"'));
  });

  test('undoing what Firefly cannot empty is refused, not faked', () async {
    final container = await _container(FakeFireflyService());
    final notifier = container.read(undoHistoryProvider.notifier);
    Map<String, Object?> bill(String? notes) => {
      'billId': 'b1',
      'name': 'Rent',
      'amountMin': 1.0,
      'amountMax': 1.0,
      'currencyCode': 'EUR',
      'date': '2026-01-01',
      'notes': notes,
    };
    notifier.record(
      title: 'Subscription updated',
      details: 'Added a note',
      type: UndoActionType.billUpdate,
      undoPayload: bill(null),
      redoPayload: bill('landlord moved'),
    );

    await expectLater(notifier.undo(), throwsStateError);
    // Still there to be seen, and to be tried again.
    expect(container.read(undoHistoryProvider).cursor, 0);
  });

  test('a second tap waits for nothing and does nothing', () async {
    final api = _SlowAccounts();
    final container = await _container(api);
    final notifier = container.read(undoHistoryProvider.notifier);
    void created(String id) => notifier.record(
      title: 'Account created',
      details: id,
      type: UndoActionType.accountCreate,
      undoPayload: {'accountId': id},
      redoPayload: const {},
    );
    created('a1');
    created('a2');

    final answer = Completer<void>();
    api.answer = answer.future;
    final first = notifier.undo();
    final second = notifier.undo();
    // Saved while the undo is still waiting for Firefly.
    created('a3');
    answer.complete();
    await Future.wait([first, second]);

    expect(api.deleted, ['a2']);
    final history = container.read(undoHistoryProvider);
    expect([for (final e in history.entries) e.details], ['a1', 'a3']);
    expect(history.cursor, 1);
  });

  test('reverting something that is not there does nothing', () async {
    final container = await _container(FakeFireflyService());

    final notifier = container.read(undoHistoryProvider.notifier);
    notifier.record(
      title: 'Theme changed',
      details: 'Switched to light',
      type: UndoActionType.themeMode,
      undoPayload: const {'mode': 'dark'},
      redoPayload: const {'mode': 'light'},
    );

    await notifier.revert('an id nothing here carries');

    expect(container.read(undoHistoryProvider).entries, hasLength(1));
  });

  test('an edit under lines added since is refused', () async {
    final container = await _container(FakeFireflyService());
    final notifier = container.read(undoHistoryProvider.notifier);
    Map<String, Object?> split(List<String> lines) => {
      'id': '1',
      'splits': [
        for (final id in lines) {'journalId': id, 'amount': 1.0},
      ],
    };
    for (final (before, after) in [
      (split(['1']), split(['1', '2'])),
      (split(['1', '2']), split(['1', '2', '3'])),
    ]) {
      notifier.record(
        title: 'Edited',
        details: 'd',
        type: UndoActionType.transactionUpdate,
        undoPayload: before,
        redoPayload: after,
      );
    }
    final first = container.read(undoHistoryProvider).entries.first.id;
    await expectLater(notifier.revert(first), throwsStateError);
    expect(container.read(undoHistoryProvider).entries, hasLength(2));
  });
}
