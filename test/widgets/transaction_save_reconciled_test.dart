import 'dart:convert';

import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon/providers/undo_history_provider.dart';
import 'package:fireraccoon/widgets/transaction_entity_card.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/localized_test_app.dart';
import '../helpers/mock_firefly_service.dart';

class _MemoryStore implements UndoHistoryStore {
  @override
  Future<void> setAside() async {}

  String? _raw;

  @override
  Future<String?> read() async => _raw;

  @override
  Future<void> write(String contents) async => _raw = contents;
}

final _reconciled = Transaction(
  id: '4711',
  journalId: '9001',
  type: 'withdrawal',
  date: DateTime(2026, 9, 1),
  amount: 120,
  description: 'Hotel',
  sourceName: 'Checking',
  destinationName: 'Payee A',
  categoryName: '',
  currencySymbol: 'kr',
  currencyCode: 'SEK',
  sourceId: '1',
  destinationId: 'A',
  reconciled: true,
);

/// Takes the change and then refuses to mark the row reconciled again.
class _RefusesToClose extends FakeFireflyService {
  @override
  Future<Transaction> updateTransaction(Transaction transaction) async {
    if (updatedTransactions.isNotEmpty) throw Exception('no');
    return super.updateTransaction(transaction);
  }
}

Future<void> _save(
  WidgetTester tester,
  FakeFireflyService api,
  Transaction updated, {
  Transaction? previous,
  _MemoryStore? history,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        apiServiceProvider.overrideWithValue(api),
        sharedPreferencesProvider.overrideWithValue(prefs),
        undoHistoryStoreProvider.overrideWithValue(history ?? _MemoryStore()),
      ],
      child: buildLocalizedTestApp(
        child: Consumer(
          builder: (context, ref, _) => TextButton(
            onPressed: () => saveTransactionEntity(
              context,
              ref,
              null,
              previous ?? _reconciled,
              updated,
            ),
            child: const Text('Save'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Save'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a new payee on a reconciled row is stored and reconciled', (
    tester,
  ) async {
    final api = FakeFireflyService();
    await _save(
      tester,
      api,
      _reconciled.copyWith(
        description: 'Hotel, two nights',
        destinationName: 'Payee B',
        destinationId: 'B',
      ),
    );

    expect(api.updatedTransactions, hasLength(2));
    final change = api.updatedTransactions.first;
    final split = change.toApiPayload(isUpdate: true)['transactions'][0] as Map;
    expect(split['destination_id'], 'B');
    expect(change.reconciled, isFalse);
    expect(api.updatedTransactions.last.reconciled, isTrue);
  });

  testWidgets('a change left open can still be undone', (tester) async {
    final history = _MemoryStore();
    final api = _RefusesToClose();
    await _save(
      tester,
      api,
      _reconciled.copyWith(destinationName: 'Payee B', destinationId: 'B'),
      history: history,
    );

    expect(api.updatedTransactions, hasLength(1));
    final entry =
        ((jsonDecode((await history.read())!) as Map)['entries'] as List).single
            as Map;
    expect((entry['undoPayload'] as Map)['destinationName'], 'Payee A');
    expect((entry['redoPayload'] as Map)['destinationName'], 'Payee B');
  });

  testWidgets('a description edit on a reconciled row stays one write', (
    tester,
  ) async {
    final api = FakeFireflyService();
    await _save(tester, api, _reconciled.copyWith(description: 'Hotel stay'));

    expect(api.updatedTransactions, hasLength(1));
    expect(api.updatedTransactions.single.reconciled, isTrue);
  });

  testWidgets('emptied fields are told to Firefly, not left out', (
    tester,
  ) async {
    final api = FakeFireflyService();
    final noted = _reconciled.copyWith(
      notes: 'ask for the receipt',
      categoryName: 'Travel',
      tags: const ['trip'],
    );
    await _save(
      tester,
      api,
      noted.copyWith(notes: '', categoryName: '', tags: const []),
      previous: noted,
    );

    final leg =
        api.updatedTransactions.single.toApiPayload(
              isUpdate: true,
            )['transactions'][0]
            as Map;
    expect(leg['notes'], '');
    expect(leg['category_name'], '');
    expect(leg['tags'], isEmpty);
  });

  testWidgets('the undo of a row holding part of a split knows every leg', (
    tester,
  ) async {
    // A list filtered on a payee holds the leg that names it and no other.
    Transaction leg(String journal) => _reconciled.copyWith(
      journalId: journal,
      reconciled: false,
      groupTitle: 'Trip',
    );
    final whole = leg('1').copyWith(splits: [leg('1'), leg('2')]);
    final api = FakeFireflyService(transactions: [whole]);
    final history = _MemoryStore();

    await _save(
      tester,
      api,
      leg('2').copyWith(description: 'Hotel stay'),
      previous: leg('2'),
      history: history,
    );

    final entry =
        ((jsonDecode((await history.read())!) as Map)['entries'] as List).single
            as Map;
    final legs = (entry['undoPayload'] as Map)['splits'] as List;
    expect(legs.map((leg) => (leg as Map)['journalId']), ['1', '2']);
    expect(api.updatedTransactions.single.removedJournalIds, isEmpty);
  });
}
