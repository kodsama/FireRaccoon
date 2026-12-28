import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:fireraccoon/screens/transactions_screen.dart';
import 'package:fireraccoon/widgets/transaction_phone_list.dart';
import 'package:fireraccoon/widgets/transaction_month_header.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:fireraccoon/providers/view_mode_provider.dart';
import 'package:fireraccoon/utils/locale_formatting.dart';
import 'package:fireraccoon/widgets/transaction_entity_card.dart';

import '../helpers/mock_firefly_service.dart';
import '../helpers/screen_test_app.dart';
import '../helpers/test_data.dart';

void usePhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
}

FakeFireflyService phoneFake() => FakeFireflyService(
  accounts: sampleAccounts,
  transactionPages: {
    1: TransactionPageResult(
      transactions: sampleTransactions,
      currentPage: 1,
      totalPages: 1,
      total: sampleTransactions.length,
    ),
  },
);

Future<void> pumpTransactions(WidgetTester tester) async {
  await tester.pumpWidget(
    await buildScreenTestApp(
      child: const TransactionsScreen(),
      fireflyService: phoneFake(),
      viewMode: ViewMode.compact,
    ),
  );
  await pumpScreen(tester);
}

void main() {
  testWidgets('the phone title stays on one line with no overflow', (
    tester,
  ) async {
    usePhoneSize(tester);
    await pumpTransactions(tester);

    expect(find.text('Activity'), findsOneWidget);
    expect(find.byType(TransactionTallyRow), findsOneWidget);
    expect(find.byType(TransactionFilterChips), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the phone search button opens the search field', (tester) async {
    usePhoneSize(tester);
    await pumpTransactions(tester);

    expect(find.byType(PhoneSearchField), findsNothing);
    await tester.tap(find.byTooltip('Search...'));
    await tester.pump();

    expect(find.byType(PhoneSearchField), findsOneWidget);
  });

  testWidgets('the phone filter button reveals the filter controls', (
    tester,
  ) async {
    usePhoneSize(tester);
    await pumpTransactions(tester);

    expect(find.text('Tag'), findsNothing);
    await tester.tap(find.byTooltip('Filters'));
    await tester.pump();

    expect(find.text('Tag'), findsOneWidget);
  });

  testWidgets('a quick filter narrows the list to money in', (tester) async {
    usePhoneSize(tester);
    await pumpTransactions(tester);

    expect(find.text('Groceries'), findsWidgets);
    final incomeChip = find.descendant(
      of: find.byType(TransactionFilterChips),
      matching: find.text('Income'),
    );
    await tester.ensureVisible(incomeChip);
    await tester.tap(incomeChip);
    await pumpScreen(tester);

    final context = tester.element(find.byType(TransactionsScreen));
    expect(GoRouterState.of(context).uri.queryParameters['type'], 'income');
    expect(find.text('Groceries'), findsNothing);
  });

  testWidgets('the phone list keeps its month sections', (tester) async {
    usePhoneSize(tester);
    await pumpTransactions(tester);

    expect(find.byType(SliverCollapsibleTransactionGroup), findsWidgets);
    final group = tester.widget<SliverCollapsibleTransactionGroup>(
      find.byType(SliverCollapsibleTransactionGroup).first,
    );
    expect(group.phoneLayout, isTrue);
  });

  testWidgets('a phone row shows its date before it is opened', (tester) async {
    usePhoneSize(tester);
    await pumpTransactions(tester);

    final day = LocaleFormatting(const Locale('en'))
        .formatDayMonth(sampleDayInCurrentMonth(8));
    expect(find.text('$day · Food'), findsOneWidget);
  });

  testWidgets('a phone row from another year says which', (tester) async {
    usePhoneSize(tester);
    tester.view.physicalSize = const Size(360, 640);
    final old = DateTime(DateTime.now().year - 2, 3, 14);
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: TransactionEntityCompactRow(
          phoneLayout: true,
          transaction: Transaction(
            id: '7',
            type: 'withdrawal',
            date: old,
            amount: 12,
            description: 'Lunch',
            sourceName: 'Checking',
            destinationName: 'Cafe',
            categoryName: 'Food',
            currencySymbol: '€',
            currencyCode: 'EUR',
          ),
        ),
      ),
    );
    await pumpScreen(tester);

    final date = LocaleFormatting(const Locale('en')).formatMediumDate(old);
    expect(find.text('$date · Food'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the desktop list keeps the table and grid layouts', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const TransactionsScreen(),
        fireflyService: phoneFake(),
        viewMode: ViewMode.compact,
      ),
    );
    await pumpScreen(tester);

    expect(find.byType(TransactionTallyRow), findsOneWidget);
    expect(find.byType(PhoneSearchField), findsNothing);
    final group = tester.widget<SliverCollapsibleTransactionGroup>(
      find.byType(SliverCollapsibleTransactionGroup).first,
    );
    expect(group.phoneLayout, isFalse);
  });
}
