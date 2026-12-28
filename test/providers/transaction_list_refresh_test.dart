import 'package:fireraccoon/providers/auth_provider.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/providers/paginated_transactions_provider.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon/providers/transaction_list_refresh.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fixed_accounts_notifier.dart';
import '../helpers/fixed_transactions_notifier.dart';
import '../helpers/mock_firefly_service.dart';
import '../helpers/static_auth_notifier.dart';
import '../helpers/test_data.dart';

class _CountingService extends FakeFireflyService {
  _CountingService()
    : super(accounts: sampleAccounts, transactions: sampleTransactions);

  int accountReads = 0;

  @override
  Future<List<Account>> getAccounts({
    List<String> types = const ['asset', 'liabilities'],
  }) {
    accountReads++;
    return super.getAccounts(types: types);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('refresh patches removals and refreshes live filtered lists', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'transactionPageSize': 50});
    final prefs = await SharedPreferences.getInstance();
    final fake = FakeFireflyService(
      accounts: sampleAccounts,
      transactions: sampleTransactions,
    );
    late WidgetRef ref;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authProvider.overrideWith(
            () => StaticAuthNotifier(
              AuthSettings(
                serverUrl: 'https://firefly.test',
                apiToken: 'token',
              ),
            ),
          ),
          apiServiceProvider.overrideWithValue(fake),
          accountsProvider.overrideWith(
            () => FixedAccountsNotifier(sampleAccounts),
          ),
          transactionsProvider.overrideWith(
            () => FixedTransactionsNotifier(sampleTransactions),
          ),
        ],
        child: MaterialApp(
          home: Consumer(
            builder: (context, widgetRef, _) {
              ref = widgetRef;
              widgetRef.watch(paginatedTransactionsProvider(null));
              widgetRef.watch(paginatedTransactionsProvider('Checking'));
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await ref.read(accountsProvider.future);
    await ref.read(transactionsProvider.future);

    await refreshTransactionLists(
      ref,
      'Checking',
      remove: sampleTransactions.first,
    );

    expect(
      ref
          .read(transactionsProvider)
          .value!
          .map((transaction) => transaction.id),
      isNot(contains(sampleTransactions.first.id)),
    );

    await refreshTransactionLists(ref, 'Checking');
    expect(ref.read(paginatedTransactionsProvider('Checking')).error, isNull);
  });

  test('a batch patches every row and reads the accounts once', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final fake = _CountingService();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authProvider.overrideWith(
          () => StaticAuthNotifier(
            AuthSettings(serverUrl: 'https://firefly.test', apiToken: 'token'),
          ),
        ),
        apiServiceProvider.overrideWithValue(fake),
      ],
    );
    addTearDown(container.dispose);
    container.listen(accountsProvider, (_, _) {});
    container.listen(transactionsProvider, (_, _) {});
    await container.read(accountsProvider.future);
    await container.read(transactionsProvider.future);
    final before = fake.accountReads;

    final rows = [
      for (var i = 0; i < 20; i++)
        sampleTransactions.first.copyWith(id: 'imported-$i'),
    ];
    await refreshTransactionListsIn(container, null, upserts: rows);
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(fake.accountReads - before, 1);
    expect(
      container.read(transactionsProvider).value!.map((t) => t.id),
      containsAll(rows.map((t) => t.id)),
    );
  });
}
