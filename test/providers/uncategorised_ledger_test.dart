import 'package:fireraccoon/providers/auth_provider.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/providers/firefly_live_refresh_provider.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/mock_firefly_service.dart';
import '../helpers/static_auth_notifier.dart';

Transaction _spend(String id, {String category = ''}) => Transaction(
  id: id,
  type: 'withdrawal',
  date: DateTime(2026, 3, int.parse(id)),
  amount: 10,
  description: 'Row $id',
  sourceName: 'Checking',
  destinationName: 'Store',
  categoryName: category,
  currencySymbol: '€',
  currencyCode: 'EUR',
);

class _LedgerCountingService extends FakeFireflyService {
  _LedgerCountingService({required super.transactions});

  int ledgerDownloads = 0;

  @override
  Future<List<Transaction>> getTransactions({
    DateTime? start,
    DateTime? end,
    String? type,
    void Function(List<Transaction> firstPage)? onFirstPage,
    void Function(int loadedPages, int totalPages)? onPageProgress,
  }) {
    if (start == kFireflyLedgerStart) ledgerDownloads++;
    return super.getTransactions(start: start, end: end, type: type);
  }
}

/// Serves search results one row per page, as a long result set arrives.
class _OneRowPerPageService extends FakeFireflyService {
  _OneRowPerPageService({required super.transactions});

  @override
  Future<TransactionPageResult> searchTransactionsPage(
    String query, {
    required int page,
    required int limit,
  }) async {
    final all = await super.searchTransactionsPage(
      query,
      page: 1,
      limit: limit,
    );
    return TransactionPageResult(
      transactions: [all.transactions[page - 1]],
      currentPage: page,
      totalPages: all.total,
      total: all.total,
    );
  }
}

Future<ProviderContainer> _container(FakeFireflyService service) async {
  SharedPreferences.setMockInitialValues({});
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(
        await SharedPreferences.getInstance(),
      ),
      authProvider.overrideWith(
        () => StaticAuthNotifier(
          AuthSettings(serverUrl: 'https://firefly.test', apiToken: 'token'),
        ),
      ),
      apiServiceProvider.overrideWithValue(service),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Future<List<String>> _ids(ProviderContainer container) async => [
  for (final t in await container.read(uncategorisedLedgerProvider.future))
    t.id,
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('edits and periodic refreshes never download the ledger', () async {
    final rows = [_spend('1'), _spend('2'), _spend('3', category: 'Food')];
    final service = _LedgerCountingService(transactions: rows);
    final container = await _container(service);
    container.listen(uncategorisedLedgerProvider, (_, _) {});

    expect(await _ids(container), ['2', '1']);

    rows[0] = _spend('1', category: 'Food');
    await container.read(fireflyRefreshActionProvider)();

    expect(await _ids(container), ['2']);
    expect(service.ledgerDownloads, 0);
  });

  test('every page of the search is read', () async {
    final container = await _container(
      _OneRowPerPageService(transactions: [_spend('1'), _spend('2')]),
    );

    expect(await _ids(container), ['2', '1']);
  });

  test('a split cut across two pages is one row', () async {
    final container = await _container(
      _OneRowPerPageService(
        transactions: [
          _spend('1').copyWith(journalId: '10', groupTitle: 'Trip'),
          _spend('1').copyWith(journalId: '11', groupTitle: 'Trip'),
        ],
      ),
    );

    final rows = await container.read(uncategorisedLedgerProvider.future);
    expect(rows.single.totalAmount, 20);
  });
}
