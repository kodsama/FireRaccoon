import 'dart:convert';
import 'dart:math';

import 'package:fireraccoon/l10n/app_localizations.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon/providers/undo_history_provider.dart';
import 'package:fireraccoon/theme/app_colors.dart';
import 'package:fireraccoon/theme/app_theme.dart';
import 'package:fireraccoon/utils/account_deletion.dart';
import 'package:fireraccoon/utils/deletion_payload.dart';
import 'package:fireraccoon/utils/history_entry_changes.dart';
import 'package:fireraccoon/widgets/transaction_entity_card.dart'
    show transactionUndoPayload;
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide UndoHistoryState;
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/dialog_test_helpers.dart';
import '../helpers/mock_firefly_service.dart';

class _MemoryStore implements UndoHistoryStore {
  @override
  Future<void> setAside() async {}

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
        recurrences: [],
      );

  static Recurrence _rent(String id, String line, String from) => Recurrence(
    id: id,
    type: RecurrenceTransactionType.withdrawal,
    title: 'Rent',
    firstDate: DateTime(2026),
    transactions: [
      RecurrenceTransactionLine(
        id: line,
        description: 'Rent',
        amount: 9,
        currencyCode: 'EUR',
        sourceId: from,
        destinationId: '2',
      ),
    ],
  );

  @override
  Future<Recurrence> createRecurrence(RecurrenceInput input) async {
    final rule = _rent(
      '${_next++}',
      '${_next++}',
      input.transactions.single.sourceId,
    );
    recurrences.add(rule);
    return rule;
  }

  final uploads = <(String, List<int>)>[];
  bool refuseFiles = false;
  bool fileGone = false;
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
    recurrences.removeWhere(
      (rule) => rule.transactions.single.sourceId == accountId,
    );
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
    DateTime? monthlyPaymentDate,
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
  Future<List<int>> downloadAttachment(String attachmentId) async =>
      fileGone ? throw FireflyApiException('gone', statusCode: 500) : [1, 2, 3];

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

  Future<bool> delete(
    String id, {
    Future<bool> Function(String message)? accept,
  }) => deleteAccountWithUndo(
    container,
    ledger.accounts.firstWhere((account) => account.id == id),
    title: 'Account deleted',
    details: 'd',
    accept: accept ?? (_) async => fail('nothing is lost here'),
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
      2: {'name': 'old', 'rowsLeftOut': 0},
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
    expect(entries.first.undoPayload, {'name': 'account 0', 'rowsLeftOut': 0});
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

  test('what cannot come back is asked about before it goes', () async {
    ledger.attachments
      ..clear()
      ..add(_Ledger._receipt('41', '100', size: kDeletionPayloadLimit + 1));
    String? asked;
    final refused = await delete(
      '1',
      accept: (message) async {
        asked = message;
        return false;
      },
    );
    expect(refused, isFalse);
    expect(asked, contains('receipt.pdf'));
    expect(ledger.accounts, hasLength(2));
    expect(history().entries, isEmpty);

    expect(await delete('1', accept: (_) async => true), isTrue);
    await expectLater(
      notifier().undo(),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'text',
          contains('receipt.pdf'),
        ),
      ),
    );
    // Said once, and nothing is left that could be tried again.
    expect(ledger.transactions, hasLength(1));
    expect(history().entries.single.undoPayload['left'], isNull);
  });

  test('a file Firefly no longer has does not stop a deletion', () async {
    ledger.fileGone = true;
    final payload = await transactionFilesPayload(ledger, '10');
    expect(filesLeftOut(payload), ['receipt.pdf']);
  });

  test('undoing a deletion the history thinned says so', () async {
    notifier().record(
      title: 'Account deleted',
      details: 'd',
      type: UndoActionType.accountDelete,
      undoPayload: {
        'name': 'Old',
        'type': 'asset',
        'currencyCode': 'EUR',
        'rowsLeftOut': 4,
      },
      redoPayload: {'accountId': '1'},
    );
    await expectLater(
      notifier().undo(),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'text',
          contains('its transactions are not'),
        ),
      ),
    );
    expect(ledger.accounts.last.name, 'Old');
  });

  test('a thinned transaction still names the files it lost', () {
    final lighter = withoutHeavyPayloads([
      {
        'description': 'Food',
        'fileRows': [
          {'file': '1', 'name': 'receipt.pdf'},
        ],
        'files': {'1': 'x' * 20},
      },
    ], 10);
    expect(lighter[0], {
      'description': 'Food',
      'filesLeftOut': ['receipt.pdf'],
    });
  });

  test('nothing is deleted or taken back without a connection', () async {
    final offline = ProviderContainer(
      overrides: [
        apiServiceProvider.overrideWithValue(null),
        sharedPreferencesProvider.overrideWithValue(
          await SharedPreferences.getInstance(),
        ),
        undoHistoryStoreProvider.overrideWithValue(store),
      ],
    );
    addTearDown(offline.dispose);
    await expectLater(
      deleteAccountWithUndo(
        offline,
        ledger.accounts.first,
        title: 't',
        details: 'd',
        accept: (_) async => true,
      ),
      throwsStateError,
    );
    final undo = offline.read(undoHistoryProvider.notifier);
    await pumpEventQueue();
    undo.record(
      title: 't',
      details: 'd',
      type: UndoActionType.transactionCreate,
      undoPayload: {'transactionId': '10'},
      redoPayload: const {},
    );
    await expectLater(undo.undo(), throwsStateError);
    expect(offline.read(undoHistoryProvider).canUndo, isTrue);
  });

  test('an edit of a repeating transaction follows it back', () async {
    final rule = _Ledger._rent('20', '21', '1');
    ledger.recurrences.add(rule);
    Map<String, Object?> payload(double amount) => {
      'recurrenceId': '20',
      'transactionLineId': '21',
      'title': 'Rent',
      'amount': amount,
    };
    notifier().record(
      title: 'Edited',
      details: 'd',
      type: UndoActionType.recurrenceUpdate,
      undoPayload: payload(8),
      redoPayload: payload(9),
    );
    await delete('1');
    expect(ledger.recurrences, isEmpty);
    await notifier().undo();

    // Firefly refuses an update that names a line the rule does not have.
    final back = ledger.recurrences.single;
    final edit = history().entries.first.undoPayload;
    expect(edit['recurrenceId'], back.id);
    expect(edit['transactionLineId'], back.transactions.single.id);
  });

  testWidgets('the question names what goes, and no answer is a no', (
    tester,
  ) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.buildTheme(false, AppAccent.green),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (inner) {
            context = inner;
            return const SizedBox();
          },
        ),
      ),
    );
    final l10n = AppLocalizations.of(context);
    final loss = deletionLoss({'rowsLeftOut': 4000}, l10n)!;
    expect(loss, contains('4000'));
    expect(deletionLoss({'name': 'Savings'}, l10n), isNull);

    final ask = askToLose(context);
    final yes = ask(loss);
    await tester.pumpAndSettle();
    expect(find.textContaining('4000', findRichText: true), findsOneWidget);
    await confirmDialogWithChallenge(tester);
    expect(await yes, isTrue);

    await tester.pumpWidget(const SizedBox());
    expect(await ask(loss), isFalse);
  });
}
