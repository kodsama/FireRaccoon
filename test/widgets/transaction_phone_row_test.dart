import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fireraccoon/models/transaction.dart';
import 'package:fireraccoon/widgets/entity_header_actions.dart';
import 'package:fireraccoon/widgets/transaction_entity_card.dart';

import '../helpers/screen_test_app.dart';

Transaction _withdrawal() => Transaction(
  id: '1',
  type: 'withdrawal',
  date: DateTime(2026, 8, 20),
  amount: 1234.56,
  description: 'Weekly shop',
  sourceName: 'Checking',
  destinationName: 'ICA',
  categoryName: 'Groceries',
  currencySymbol: 'kr',
  currencyCode: 'SEK',
);

Future<void> _pumpAtWidth(WidgetTester tester, bool phoneLayout) async {
  await tester.pumpWidget(
    await buildScreenTestApp(
      child: Material(
        // The list is a sliver, so a row there has no height limit. A scroll
        // view gives the test the same, where a Center would cap it at the
        // test window's height and report the tall edit panel as overflow.
        child: SingleChildScrollView(
          child: SizedBox(
            width: 358,
            child: TransactionEntityCompactRow(
              transaction: _withdrawal(),
              phoneLayout: phoneLayout,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the phone row lays out in 358 pixels without overflow', (
    tester,
  ) async {
    await _pumpAtWidth(tester, true);

    expect(tester.takeException(), isNull);
    expect(find.text('Weekly shop'), findsOneWidget);
    expect(find.textContaining(' · Groceries'), findsOneWidget);
    expect(find.text('Unreconciled'), findsOneWidget);
  });

  testWidgets('the phone row keeps edit and delete under the row', (
    tester,
  ) async {
    await _pumpAtWidth(tester, true);

    expect(find.byType(EntityHeaderActions), findsNothing);
    await tester.tap(find.text('Weekly shop'));
    await tester.pumpAndSettle();

    expect(find.byType(EntityHeaderActions), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the desktop row keeps its header actions inline', (
    tester,
  ) async {
    await _pumpAtWidth(tester, false);

    expect(find.byType(EntityHeaderActions), findsOneWidget);
    expect(find.text('Unreconciled'), findsNothing);
  });
}
