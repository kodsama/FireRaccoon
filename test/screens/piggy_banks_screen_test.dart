import 'package:material_ui/material_ui.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:fireraccoon/screens/piggy_banks_screen.dart';

import '../helpers/dialog_test_helpers.dart';
import '../helpers/screen_test_app.dart';
import '../helpers/ui_test_data.dart';

void main() {
  setUp(allowDialogLayoutOverflow);

  testWidgets('PiggyBanksScreen lists piggy banks and opens create dialog', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final fake = buildDialogFireflyService(piggyBanks: [samplePiggyBank]);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const PiggyBanksScreen(),
        initialLocation: '/piggy-banks',
        extraRoutes: [
          GoRoute(
            path: '/piggy-banks',
            builder: (context, state) => const PiggyBanksScreen(),
          ),
        ],
        fireflyService: fake,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Vacation Fund'), findsWidgets);

    await tester.tap(find.text('New piggy bank'));
    await settleIgnoringOverflow(tester);

    expect(find.text('Create piggy bank'), findsOneWidget);
  });

  testWidgets('PiggyBanksScreen opens edit dialog from card actions', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final fake = buildDialogFireflyService(piggyBanks: [samplePiggyBank]);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const PiggyBanksScreen(),
        initialLocation: '/piggy-banks',
        extraRoutes: [
          GoRoute(
            path: '/piggy-banks',
            builder: (context, state) => const PiggyBanksScreen(),
          ),
        ],
        fireflyService: fake,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Edit'));
    await settleIgnoringOverflow(tester);

    expect(find.text('Edit piggy bank'), findsOneWidget);
  });

  testWidgets(
    'PiggyBanksScreen opens the jar panel beside the grid on wide windows',
    (tester) async {
      configureLargeScreen(tester);
      addTearDown(tester.view.resetPhysicalSize);

      final fake = buildDialogFireflyService(
        piggyBanks: [samplePiggyBank],
        piggyBankEvents: {
          'piggy-1': [
            PiggyBankEvent(createdAt: DateTime(2026, 11, 1), amount: 300),
          ],
        },
      );

      await tester.pumpWidget(
        await buildScreenTestApp(
          child: const PiggyBanksScreen(),
          initialLocation: '/piggy-banks',
          extraRoutes: [
            GoRoute(
              path: '/piggy-banks',
              builder: (context, state) => const PiggyBanksScreen(),
            ),
          ],
          fireflyService: fake,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Show transactions'), findsNothing);

      await tester.tap(find.text('Vacation Fund').first);
      await tester.pumpAndSettle();

      expect(find.text('Show transactions'), findsOneWidget);
      expect(find.text('Into the jar'), findsOneWidget);
      expect(find.textContaining('Filled in'), findsOneWidget);
    },
  );

  testWidgets('PiggyBanksScreen opens the jar panel as a sheet on a phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final fake = buildDialogFireflyService(piggyBanks: [samplePiggyBank]);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const PiggyBanksScreen(),
        initialLocation: '/piggy-banks',
        extraRoutes: [
          GoRoute(
            path: '/piggy-banks',
            builder: (context, state) => const PiggyBanksScreen(),
          ),
        ],
        fireflyService: fake,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Vacation Fund').first);
    await settleIgnoringOverflow(tester);

    expect(find.text('Show transactions'), findsOneWidget);
  });

  testWidgets(
    'PiggyBanksScreen names the jar nearest full in the raccoon note',
    (tester) async {
      configureLargeScreen(tester);
      addTearDown(tester.view.resetPhysicalSize);

      final fake = buildDialogFireflyService(piggyBanks: [samplePiggyBank]);

      await tester.pumpWidget(
        await buildScreenTestApp(
          child: const PiggyBanksScreen(),
          initialLocation: '/piggy-banks',
          extraRoutes: [
            GoRoute(
              path: '/piggy-banks',
              builder: (context, state) => const PiggyBanksScreen(),
            ),
          ],
          fireflyService: fake,
        ),
      );
      await tester.pumpAndSettle();

      // 1200 of 5000 is 24 percent.
      expect(find.textContaining('Vacation Fund is 24% full.'), findsOneWidget);
    },
  );
}
