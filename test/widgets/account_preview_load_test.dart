import 'dart:async';

import 'package:fireraccoon/utils/locale_formatting.dart';
import 'package:fireraccoon/widgets/account_list_panel.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/mock_firefly_service.dart';
import '../helpers/screen_test_app.dart';

/// Answers each page request only when the test says so.
class _PendingFireflyService extends FakeFireflyService {
  final requests = <Completer<TransactionPageResult>>[];
  final accountIds = <String>[];

  @override
  Future<TransactionPageResult> getAccountTransactionsPage(
    String accountId, {
    required int page,
    required int limit,
    DateTime? start,
    DateTime? end,
  }) {
    accountIds.add(accountId);
    final request = Completer<TransactionPageResult>();
    requests.add(request);
    return request.future;
  }
}

Account _account(String id) => Account(
  id: id,
  name: 'Account $id',
  type: 'expense',
  role: '',
  currentBalance: 10,
  currencySymbol: '€',
  currencyCode: 'EUR',
);

TransactionPageResult _page(String? description) => TransactionPageResult(
  transactions: [
    if (description != null)
      Transaction(
        id: description,
        type: 'withdrawal',
        date: DateTime(2020, 1, 1),
        amount: 1,
        description: description,
        sourceName: 'Account 1',
        destinationName: 'Shop',
        categoryName: 'Food',
        currencySymbol: '€',
        currencyCode: 'EUR',
      ),
  ],
  currentPage: 1,
  totalPages: 1,
  total: description == null ? 0 : 1,
);

typedef _Panel = ({bool expanded, String accountId});

void main() {
  Future<ValueNotifier<_Panel>> pumpCard(
    WidgetTester tester,
    _PendingFireflyService service,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    final panel = ValueNotifier<_Panel>((expanded: true, accountId: '1'));
    addTearDown(panel.dispose);
    await tester.pumpWidget(
      await buildScreenTestApp(
        fireflyService: service,
        child: SingleChildScrollView(
          child: ValueListenableBuilder(
            valueListenable: panel,
            builder: (context, value, _) => AccountEntityCard(
              account: _account(value.accountId),
              prognosis: null,
              isExpanded: value.expanded,
              format: LocaleFormatting(const Locale('en')),
              emptyTransactionsLabel: 'Nothing',
              onToggleExpand: () {},
              onEdit: () {},
              onDelete: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    return panel;
  }

  testWidgets('a failed preview is not retried by a parent rebuild', (
    tester,
  ) async {
    final service = _PendingFireflyService();
    final panel = await pumpCard(tester, service);
    for (final request in service.requests) {
      request.completeError(Exception('offline'));
    }
    await tester.pumpAndSettle();
    expect(service.requests, hasLength(2));

    // A new record with equal fields still rebuilds the card.
    panel.value = (expanded: true, accountId: '${1}');
    panel.notifyListeners();
    await tester.pump();
    expect(service.requests, hasLength(2));

    panel.value = (expanded: false, accountId: '1');
    await tester.pumpAndSettle();
    panel.value = (expanded: true, accountId: '1');
    await tester.pump();
    expect(service.requests, hasLength(4));
  });

  testWidgets('another account does not inherit the failed preview', (
    tester,
  ) async {
    final service = _PendingFireflyService();
    final panel = await pumpCard(tester, service);
    for (final request in service.requests) {
      request.completeError(Exception('offline'));
    }
    await tester.pumpAndSettle();

    panel.value = (expanded: true, accountId: '2');
    await tester.pump();
    expect(service.accountIds, ['1', '1', '2', '2']);
  });

  testWidgets('an older answer landing late is dropped', (tester) async {
    final service = _PendingFireflyService();
    final panel = await pumpCard(tester, service);

    panel.value = (expanded: false, accountId: '1');
    await tester.pump();
    panel.value = (expanded: true, accountId: '1');
    await tester.pump();
    expect(service.requests, hasLength(4));

    service.requests[2].complete(_page('Newer row'));
    service.requests[3].complete(_page(null));
    await tester.pumpAndSettle();
    service.requests[0].complete(_page('Older row'));
    service.requests[1].complete(_page(null));
    await tester.pumpAndSettle();

    expect(find.text('Newer row'), findsOneWidget);
    expect(find.text('Older row'), findsNothing);
  });
}
