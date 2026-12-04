import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:fireraccoon/screens/payees_screen.dart';

import '../helpers/screen_test_app.dart';
import '../helpers/ui_test_data.dart';

void main() {
  testWidgets('PayeesScreen lists payees and opens create dialog', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final fake = buildDialogFireflyService(accounts: dialogAccounts);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const PayeesScreen(),
        initialLocation: '/payees',
        extraRoutes: [
          GoRoute(
            path: '/payees',
            builder: (context, state) => const PayeesScreen(),
          ),
        ],
        fireflyService: fake,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Store'), findsWidgets);

    await tester.tap(find.text('New Payee'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsWidgets);
  });

  testWidgets('PayeesScreen opens entity linking from payee card', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final fake = buildDialogFireflyService(accounts: dialogAccounts);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const PayeesScreen(),
        initialLocation: '/payees',
        extraRoutes: [
          GoRoute(
            path: '/payees',
            builder: (context, state) => const PayeesScreen(),
          ),
        ],
        fireflyService: fake,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Link / Auto-Assign...').first);
    await tester.pumpAndSettle();

    expect(find.textContaining('Link Payee: "Store"'), findsOneWidget);
  });

  testWidgets('PayeesScreen side panel shows spend, category and payments', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const PayeesScreen(),
        initialLocation: '/payees',
        extraRoutes: [
          GoRoute(
            path: '/payees',
            builder: (context, state) => const PayeesScreen(),
          ),
        ],
        fireflyService: buildDialogFireflyService(accounts: dialogAccounts),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 payment'), findsWidgets);
    expect(find.text('Usually filed under'), findsOneWidget);
    expect(find.text('Food'), findsWidgets);
    expect(find.text('Recent payments'), findsOneWidget);
    expect(find.text('See transactions'), findsOneWidget);
    expect(find.text('Groceries'), findsOneWidget);
  });

  testWidgets('PayeesScreen on a phone opens the panel from a row', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const PayeesScreen(),
        initialLocation: '/payees',
        extraRoutes: [
          GoRoute(
            path: '/payees',
            builder: (context, state) => const PayeesScreen(),
          ),
        ],
        fireflyService: buildDialogFireflyService(accounts: dialogAccounts),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('See transactions'), findsNothing);
    await tester.tap(find.text('Store'));
    await tester.pumpAndSettle();

    expect(find.text('See transactions'), findsOneWidget);
    expect(find.byTooltip('Link / Auto-Assign...'), findsOneWidget);
  });
}
