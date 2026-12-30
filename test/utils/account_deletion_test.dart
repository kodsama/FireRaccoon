import 'dart:convert';
import 'dart:math';

import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon/providers/undo_history_provider.dart';
import 'package:fireraccoon/utils/account_deletion.dart';
import 'package:fireraccoon/utils/deletion_payload.dart';
import 'package:fireraccoon/utils/history_entry_changes.dart';
import 'package:fireraccoon/widgets/transaction_entity_card.dart'
    show transactionUndoPayload;
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/mock_firefly_service.dart';

class _MemoryStore implements UndoHistoryStore {
  String? raw;

  @override
  Future<String?> read() async => raw;

  @override
  Future<void> write(String contents) async => raw = contents;
}

/// Loses with an account what Firefly loses, and numbers what is written anew.
class _Ledger extends FakeFireflyService {
  _Ledger()
    : super(
        accounts: [_account('1', 'Savings'), _account('2', 'Shop')],
        transactions: [_food('10', '100')],
        attachments: [_receipt('40', '100')],
      );

  final uploads = <(String, List<int>)>[];
  bool refuseFiles = false;
  var _next = 900;

  static Account _account(String id, String name) => Account(
    id: id,
    name: name,
    type: 'asset',
    role: 'defaultAsset',
    currentBalance: 0,
    currencySymbol: '€',
    currencyCode: 'EUR',
  );

  static Transaction _food(String id, String journal, {String from = '1'}) =>
      Transaction(
        id: id,
        journalId: journal,
        type: 'withdrawal',
        date: DateTime(2026, 3, 1),
        amount: 5,
        description: 'Food',
        sourceName: 'Savings',
        destinationName: 'Shop',
        categoryName: '',
        currencySymbol: '€',
        currencyCode: 'EUR',
        sourceId: from,
        destinationId: '2',
      );

  static Attachment _receipt(String id, String journal, {int size = 3}) =>
      Attachment(
        id: id,
        ownerType: 'TransactionJournal',
        ownerId: journal,
        filename: 'receipt.pdf',
        size: size,
      );

  @override
  Future<List<Transaction>> getAccountTransactions(
    String accountId, {
    DateTime? start,
    DateTime? end,
    String? type,
  }) async => [
    for (final row in transactions)
      if (type == null &&
          (row.sourceId == accountId || row.destinationId == accountId))
        row,
  ];

  @override
  Future<void> deleteAccount(String accountId) async {
    accounts.removeWhere((account) => account.id == accountId);
    transactions.removeWhere(
      (row) => row.sourceId == accountId || row.destinationId == accountId,
    );
  }

  @override
  Future<Account> createAccount({
    required String name,
    required String type,
    required String currencyCode,
    String? role,
    String? notes,
  }) async {
    final account = _account('${_next++}', name);
    accounts.add(account);
    return account;
  }

  @override
  Future<void> deleteTransaction(String transactionId) async =>
      transactions.removeWhere((row) => row.id == transactionId);

  @override
  Future<Transaction> createTransaction(Transaction transaction) async {
    final created = transaction.copyWith(
      id: '${_next++}',
      journalId: '${_next++}',
    );
    transactions.add(created);
    return created;
  }

  @override
  Future<List<int>> downloadAttachment(String attachmentId) async => [1, 2, 3];

  @override
  Future<String> createAttachment(
    Attachment attachment,
    List<int> bytes,
  ) async {
    if (refuseFiles) throw StateError('no room');
    uploads.add((attachment.ownerId, bytes));
    final id = '${_next++}';
    attachments.add(_receipt(id, attachment.ownerId));
    return id;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Ledger ledger;
  late _MemoryStore store;
  late ProviderContainer container;

  UndoHistoryState history() => container.read(undoHistoryProvider);
  UndoHistoryNotifier notifier() =>
      container.read(undoHistoryProvider.notifier);

  Future<ProviderContainer> open() async {
    final opened = ProviderContainer(
      overrides: [
        apiServiceProvider.overrideWithValue(ledger),
        sharedPreferencesProvider.overrideWithValue(
          await SharedPreferences.getInstance(),
        ),
        undoHistoryStoreProvider.overrideWithValue(store),
      ],
    );
    opened.read(undoHistoryProvider);
    await pumpEventQueue();
    return opened;
  }

  Future<void> delete(String id) => deleteAccountWithUndo(
    container,
    ledger.accounts.firstWhere((account) => account.id == id),
    title: 'Account deleted',
    details: 'd',
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    ledger = _Ledger();
    store = _MemoryStore();
    container = await open();
  });

  tearDown(() => container.dispose());

  test('an account comes back whole, again and again', () async {
    // An edit made before the deletion, which has to follow the row.
    notifier().record(
      title: 'Edited',
      details: 'd',
      type: UndoActionType.transactionUpdate,
      undoPayload: transactionUndoPayload(ledger.transactions.single),
      redoPayload: transactionUndoPayload(ledger.transactions.single),
    );
    await delete('1');
    expect(ledger.transactions, isEmpty);

    // Also after the app was closed in between.
    await pumpEventQueue();
    container.dispose();
    container = await open();
    await notifier().undo();

    var account = ledger.accounts.last;
    var row = ledger.transactions.single;
    expect((account.name, account.id), ('Savings', '900'));
    expect((row.sourceId, row.amount), ('900', 5));
    expect(ledger.uploads.single.$1, row.journalId);
    expect(ledger.uploads.single.$2, [1, 2, 3]);
    final edited = history().entries.first.undoPayload;
    expect(edited['id'], row.id);
    expect(edited['journalId'], row.journalId);
    expect(edited['sourceId'], account.id);

    await notifier().redo();
    expect(ledger.accounts.single.name, 'Shop');
    expect(ledger.transactions, isEmpty);
    await notifier().undo();
    account = ledger.accounts.last;
    row = ledger.transactions.single;
    expect(row.sourceId, account.id);
    expect(history().entries.first.undoPayload['id'], row.id);
    expect(ledger.uploads.last.$1, row.journalId);
  });

  test('two accounts sharing a payment come back joined', () async {
    await delete('1');
    await delete('2');
    expect(ledger.accounts, isEmpty);

    await notifier().undo();
    await notifier().undo();

    final shop = ledger.accounts.firstWhere((a) => a.name == 'Shop');
    final savings = ledger.accounts.firstWhere((a) => a.name == 'Savings');
    final row = ledger.transactions.single;
    expect((row.sourceId, row.destinationId), (savings.id, shop.id));
  });

  test('what Firefly refuses is said, kept and can be tried again', () async {
    await delete('1');
    ledger.refuseFiles = true;

    await expectLater(
      notifier().undo(),
      throwsA(
        isA<StateError>().having((e) => e.message, 'text', contains('no room')),
      ),
    );
    expect(history().canUndo, isFalse);
    expect(ledger.transactions, hasLength(1));

    ledger.refuseFiles = false;
    await notifier().revert(history().entries.single.id);
    expect(ledger.transactions, hasLength(1));
    expect(ledger.uploads.single.$1, ledger.transactions.single.journalId);
  });

  test('an undone transaction delete puts its files back', () async {
    final row = ledger.transactions.single;
    final files = await transactionFilesPayload(ledger, row.id);
    await ledger.deleteTransaction(row.id);
    notifier().record(
      title: 'Transaction deleted',
      details: 'd',
      type: UndoActionType.transactionDelete,
      undoPayload: {...transactionUndoPayload(row), ...files},
      redoPayload: {'transactionId': row.id},
    );

    await notifier().undo();
    expect(ledger.uploads.single.$1, ledger.transactions.single.journalId);

    await notifier().redo();
    ledger.refuseFiles = true;
    await expectLater(notifier().undo(), throwsStateError);
    expect(ledger.transactions, hasLength(1));
  });

  test('only what a person changed is listed', () async {
    await delete('1');
    final fields = [
      for (final change in historyEntryChanges(history().entries.single))
        change.field,
    ];
    expect(fields, containsAll(['name', 'transactions', 'attachments']));
    expect(fields.toSet().intersection(kHiddenPayloadKeys), isEmpty);
  });

  test('a file too large to keep is named instead', () async {
    ledger.attachments
      ..clear()
      ..add(_Ledger._receipt('41', '100', size: kDeletionPayloadLimit + 1));
    final payload = await transactionFilesPayload(ledger, '10');
    expect(payload['files'], isNull);
    expect(payload['filesLeftOut'], ['receipt.pdf']);
  });

  test('the oldest deletions let go of their rows first', () {
    Map<String, Object?> kept(String name) => {
      'name': name,
      'rows': 'x' * 6,
      'files': {
        '1': base64Encode([1, 2, 3]),
      },
    };
    final lighter = withoutHeavyPayloads([
      kept('new'),
      {'name': 'an edit'},
      kept('old'),
    ], 15);
    expect(lighter, {
      2: {'name': 'old'},
    });
  });

  test('a full history thins its oldest deletion and no other', () {
    for (var i = 0; i < 5; i++) {
      notifier().record(
        title: 'Account deleted',
        details: 'd',
        type: UndoActionType.accountDelete,
        undoPayload: {
          'name': 'account $i',
          'rows': 'x' * kDeletionPayloadLimit,
        },
        redoPayload: {'accountId': '$i'},
      );
    }

    final entries = history().entries;
    expect(
      [for (final entry in entries) entry.undoPayload.containsKey('rows')],
      [false, true, true, true, true],
    );
    expect(entries.first.undoPayload, {'name': 'account 0'});
    expect(entries.first.redoPayload, {'accountId': '0'});
  });

  test('an account with too many rows to keep says how many', () async {
    final random = Random(1);
    final noise = base64Encode([
      for (var i = 0; i < kDeletionPayloadLimit; i++) random.nextInt(256),
    ]);
    ledger.transactions[0] = ledger.transactions.single.copyWith(
      description: noise,
    );

    final payload = await accountDeletionPayload(ledger, '1');
    expect(payload['rowsLeftOut'], 1);
    expect(payload['name'], 'Savings');
    expect(payload.keys.toSet().intersection(kHiddenPayloadKeys), isEmpty);
  });
}
