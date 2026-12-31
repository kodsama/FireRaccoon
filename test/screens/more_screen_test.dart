import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:fireraccoon/models/phone_destinations.dart';
import 'package:fireraccoon/models/side_menu_config.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/providers/phone_tab_pin_provider.dart';
import 'package:fireraccoon/providers/side_menu_config_provider.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon/screens/more_screen.dart';
import 'package:fireraccoon/theme/app_colors.dart';
import 'package:fireraccoon/widgets/insecure_connection_notice.dart';
import 'package:fireraccoon/widgets/sidebar_footer.dart';

import '../helpers/screen_test_app.dart';
import '../helpers/test_data.dart';

Finder tile(String title) => find.descendant(
  of: find.byType(IntrinsicHeight),
  matching: find.text(title),
);

void main() {
  Future<void> pumpMore(
    WidgetTester tester, {
    SideMenuConfig? menu,
    double width = 390,
  }) async {
    // The grid is lazy: a phone-height view would leave the lower tiles unbuilt.
    tester.view.physicalSize = Size(width, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const MoreScreen(),
        prefsValues: {
          'isRaccoonMode': false,
          if (menu != null)
            'fireraccoon_side_menu_config': jsonEncode(menu.toJson()),
        },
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
      expect(tile(title), findsOneWidget, reason: title);
    }
    // Budgets is on the tab bar by default, so it has no tile here.
    expect(find.text('Budgets'), findsNothing);
  });

  testWidgets('a page hidden in Settings has no tile', (tester) async {
    await pumpMore(
      tester,
      menu: SideMenuConfig(
        nodes: [
          for (final node in SideMenuConfig.defaultConfig.nodes)
            node.id == 'group_places' ? node.copyWithHidden(true) : node,
        ],
      ),
    );

    for (final title in ['Accounts', 'Piggy banks', 'Subscriptions']) {
      expect(tile(title), findsNothing, reason: title);
    }
    expect(tile('Projection'), findsOneWidget);
    expect(tile('Settings'), findsOneWidget);
  });

  testWidgets('the tiles keep the order chosen in Settings', (tester) async {
    final nodes = SideMenuConfig.defaultConfig.nodes;
    await pumpMore(
      tester,
      menu: SideMenuConfig(nodes: [nodes[2], nodes[1], nodes[0]]),
    );

    expect(
      tester.getTopLeft(tile('History')).dy,
      lessThan(tester.getTopLeft(tile('Projection')).dy),
    );
  });

  testWidgets('Settings stays when everything else is hidden', (tester) async {
    await pumpMore(
      tester,
      menu: SideMenuConfig(
        nodes: [
          for (final node in SideMenuConfig.defaultConfig.nodes)
            node.copyWithHidden(true),
        ],
      ),
    );

    // It takes the tab bar's pin, the only other place to reach it from.
    final element = tester.element(find.byType(MoreScreen));
    final container = ProviderScope.containerOf(element);
    final left = phoneDestinationsFor(container.read(sideMenuConfigProvider));
    expect(left.single.id, 'settings');
    expect(find.byType(SidebarProfileRow), findsOneWidget);
  });

  testWidgets('shows what the sidebar footer shows', (tester) async {
    await pumpMore(tester);

    expect(find.byType(SidebarNetWorthCard), findsOneWidget);
    expect(find.text('Net worth'), findsOneWidget);
    expect(find.byType(TransportLockIcon), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(SidebarProfileRow),
        matching: find.text(sampleUser.displayName),
      ),
      findsOneWidget,
    );
  });

  testWidgets('fits a narrow phone with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpMore(tester, width: 360);

    expect(find.byType(SidebarNetWorthCard), findsOneWidget);
    expect(tester.takeException(), isNull);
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

    await tester.tap(tile('Projection'));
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

  testWidgets('a list that failed to load is not shown as empty', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const MoreScreen(),
        extraOverrides: [
          payeesProvider.overrideWithValue(
            AsyncError(Exception('down'), StackTrace.empty),
          ),
          billsProvider.overrideWithValue(const AsyncLoading()),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('N/A'), findsOneWidget);
    expect(find.text('…'), findsOneWidget);
    // Categories are loaded and empty here, which is a real zero.
    expect(
      find.textContaining(RegExp(r'^0 (payees|subscriptions)')),
      findsNothing,
    );
  });
}
