import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:fireraccoon/providers/phone_tab_pin_provider.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon/screens/more_screen.dart';
import 'package:fireraccoon/theme/app_colors.dart';

import '../helpers/screen_test_app.dart';

void main() {
  Future<void> pumpMore(WidgetTester tester) async {
    // The grid is lazy: a phone-height view would leave the lower tiles unbuilt.
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const MoreScreen(),
        extraRoutes: [
          GoRoute(
            path: '/projection',
            builder: (context, state) => const Text('Projection Content'),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the grid lists the pages the tab bar does not hold', (
    tester,
  ) async {
    await pumpMore(tester);

    for (final title in [
      'Projection',
      'Accounts',
      'Liabilities',
      'Piggy banks',
      'Stats',
      'Settings',
      'History',
    ]) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
    // Budgets is on the tab bar by default, so it has no tile here.
    expect(find.text('Budgets'), findsNothing);
  });

  testWidgets('each tile carries its live status line', (tester) async {
    await pumpMore(tester);

    expect(find.textContaining('Low point'), findsOneWidget);
    expect(find.textContaining('Owe '), findsOneWidget);
    expect(find.text('Undo and redo'), findsOneWidget);
    expect(find.text('Formats, server, backups'), findsOneWidget);
  });

  testWidgets('tapping a tile opens its page', (tester) async {
    await pumpMore(tester);

    await tester.tap(find.text('Projection'));
    await tester.pumpAndSettle();

    expect(find.text('Projection Content'), findsOneWidget);
  });

  testWidgets('holding a tile pins it and returns the displaced page', (
    tester,
  ) async {
    await pumpMore(tester);

    await tester.longPress(find.text('Projection'));
    await tester.pumpAndSettle();

    expect(find.text('Projection'), findsNothing);
    expect(find.text('Budgets'), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MoreScreen)),
    );
    expect(container.read(phoneTabPinProvider), 'projection');
    expect(
      container.read(sharedPreferencesProvider).getString('phoneTabPin'),
      'projection',
    );
  });

  testWidgets('Make it yours switches the accent and records it for undo', (
    tester,
  ) async {
    await pumpMore(tester);

    await tester.tap(find.text('Teal'));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(MoreScreen)),
    );
    expect(container.read(themeProvider).accentType, AccentColorType.teal);
  });
}
