import 'package:fireraccoon/screens/transactions_screen.dart';
import 'package:fireraccoon/providers/view_mode_provider.dart';
import 'package:fireraccoon/widgets/transaction_month_header.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/mock_firefly_service.dart';
import '../helpers/screen_test_app.dart';
import '../helpers/test_data.dart';

/// The row lists handed to the month groups. Grouping builds new ones, so the
/// same instances after a rebuild mean nothing was grouped again.
List<List<Transaction>> _groupRows(WidgetTester tester) => [
  for (final group in tester.widgetList<SliverCollapsibleTransactionGroup>(
    find.byType(SliverCollapsibleTransactionGroup, skipOffstage: false),
  ))
    group.transactions,
];

void _expectSameInstances(
  List<List<Transaction>> after,
  List<List<Transaction>> before,
) {
  expect(before, isNotEmpty);
  expect(after, hasLength(before.length));
  for (var i = 0; i < before.length; i++) {
    expect(after[i], same(before[i]));
  }
}

void main() {
  testWidgets('ticking a row does not regroup a reconciled-filtered list', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const TransactionsScreen(),
        initialLocation:
            '/transactions?account=Checking&reconcile=1'
            '&reconciled_filter=unreconciled',
        fireflyService: FakeFireflyService(
          accounts: sampleAccounts,
          accountTransactionPages: {
            '1': {
              1: TransactionPageResult(
                transactions: sampleTransactions,
                currentPage: 1,
                totalPages: 1,
                total: sampleTransactions.length,
              ),
            },
          },
        ),
        viewMode: ViewMode.compact,
      ),
    );
    await tester.pumpAndSettle();
    final before = _groupRows(tester);
    final group = tester.widget<SliverCollapsibleTransactionGroup>(
      find.byType(SliverCollapsibleTransactionGroup).first,
    );

    group.balanceCheckSelection!.onToggle(group.transactions.first);
    await tester.pumpAndSettle();

    _expectSameInstances(_groupRows(tester), before);
  });

  testWidgets('a filtered list is not regrouped when only the view rebuilds', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const TransactionsScreen(),
        initialLocation: '/transactions?missing=category',
        fireflyService: FakeFireflyService(
          accounts: sampleAccounts,
          transactions: [sampleTransactions.first.copyWith(categoryName: '')],
        ),
        viewMode: ViewMode.compact,
      ),
    );
    await tester.pumpAndSettle();
    final before = _groupRows(tester);
    final group = tester.widget<SliverCollapsibleTransactionGroup>(
      find.byType(SliverCollapsibleTransactionGroup).first,
    );

    group.onToggle();
    await tester.pumpAndSettle();

    _expectSameInstances(_groupRows(tester), before);
  });
}
