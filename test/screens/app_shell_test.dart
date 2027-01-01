import 'dart:convert';

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fireraccoon/l10n/app_localizations.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/providers/locale_provider.dart';
import 'package:fireraccoon/providers/suggestion_providers.dart';
import 'package:fireraccoon/providers/firefly_connection_provider.dart';
import 'package:fireraccoon/providers/auth_provider.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon/models/account.dart';
import 'package:fireraccoon/models/side_menu_config.dart';
import 'package:fireraccoon/screens/app_shell.dart';
import 'package:fireraccoon/widgets/firefly_refresh_button.dart';
import 'package:fireraccoon/widgets/view_mode_switch.dart';
import 'package:fireraccoon/theme/app_theme.dart';
import 'package:fireraccoon/theme/app_colors.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../helpers/static_auth_notifier.dart';
import '../helpers/fixed_accounts_notifier.dart';
import '../helpers/test_data.dart';

class _StaticFireflyConnectionNotifier extends FireflyConnectionNotifier {
  @override
  FireflyConnectionStatus build() => FireflyConnectionStatus.disconnected;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  Future<Widget> buildTestApp([
    Map<String, Object> stored = const {},
    String location = '/',
  ]) async {
    SharedPreferences.setMockInitialValues(stored);
    final prefs = await SharedPreferences.getInstance();

    final router = GoRouter(
      initialLocation: location,
      routes: [
        ShellRoute(
          builder: (context, state, child) => AppShell(child: child),
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const Text('Dashboard Content'),
            ),
            GoRoute(
              path: '/accounts',
              builder: (context, state) => const Text('Accounts Content'),
            ),
            GoRoute(
              path: '/settings',
              builder: (context, state) => const Text('Settings Content'),
            ),
            GoRoute(
              path: '/stats',
              builder: (context, state) => const Text('Stats Content'),
            ),
            GoRoute(
              path: '/transactions',
              builder: (context, state) => const Text('Transactions Content'),
            ),
            GoRoute(
              path: '/budgets',
              builder: (context, state) => const Text('Budgets Content'),
            ),
            GoRoute(
              path: '/projection',
              builder: (context, state) => const Text('Projection Content'),
            ),
            GoRoute(
              path: '/more',
              builder: (context, state) => const Text('More Content'),
            ),
          ],
        ),
      ],
    );

    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authProvider.overrideWith(() => StaticAuthNotifier(AuthSettings())),
        fireflyConnectionProvider.overrideWith(
          _StaticFireflyConnectionNotifier.new,
        ),
        accountsProvider.overrideWith(
          () => FixedAccountsNotifier(sampleAccounts),
        ),
        primaryCurrencyProvider.overrideWith((ref) async => sampleCurrency),
        currentUserProvider.overrideWith((ref) async => sampleUser),
      ],
      child: Consumer(
        builder: (context, ref, _) {
          final themeSettings = ref.watch(themeProvider);
          return MaterialApp.router(
            locale: const Locale('en'),
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocale.supported,
            theme: AppTheme.buildTheme(
              false,
              AppAccent.fromType(themeSettings.accentType),
            ),
            routerConfig: router,
          );
        },
      ),
    );
  }

  void expectHeaderTitleWhole(WidgetTester tester) {
    final title = find.byWidgetPredicate(
      (w) =>
          w is Text &&
          w.data == 'Dashboard' &&
          w.maxLines == 1 &&
          w.overflow == TextOverflow.ellipsis &&
          (w.style?.fontSize ?? 0) >= 20,
    );
    expect(title, findsOneWidget);
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(of: title, matching: find.byType(RichText)),
    );
    expect(paragraph.didExceedMaxLines, isFalse);
  }

  testWidgets(
    'a narrow header keeps the title whole and folds search to an icon',
    (tester) async {
      tester.view.physicalSize = const Size(834, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(await buildTestApp());
      await tester.pumpAndSettle();

      expectHeaderTitleWhole(tester);
      expect(find.byType(TextField), findsNothing);
      expect(find.byIcon(LucideIcons.search), findsOneWidget);

      await tester.tap(find.byIcon(LucideIcons.search));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);

      await tester.tap(find.byIcon(LucideIcons.x));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
    },
  );

  testWidgets('a wide header keeps the full search field', (tester) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();

    expectHeaderTitleWhole(tester);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('AppShell renders sidebar and header', (tester) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();

    expect(find.text('Dashboard Content'), findsOneWidget);
    expect(find.text('Dashboard'), findsWidgets);
  });

  testWidgets('the header carries refresh on every page it heads', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();

    // It used to live on three pages out of a dozen, so whether it was there
    // depended on where you happened to be.
    expect(find.byType(FireflyRefreshButton), findsOneWidget);

    await tester.tap(find.text('Accounts').last);
    await tester.pumpAndSettle();
    expect(find.text('Accounts Content'), findsOneWidget);
    expect(find.byType(FireflyRefreshButton), findsOneWidget);

    await tester.tap(find.byIcon(LucideIcons.settings).first);
    await tester.pumpAndSettle();
    expect(find.text('Settings Content'), findsOneWidget);
    expect(find.byType(FireflyRefreshButton), findsOneWidget);
  });

  testWidgets('the header refresh sits left of the view-mode control', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(await buildTestApp(const {}, '/transactions'));
    await tester.pumpAndSettle();

    final refresh = tester.getTopLeft(find.byType(FireflyRefreshButton));
    final viewMode = tester.getTopLeft(find.byType(ViewModeSwitcher));
    expect(refresh.dx, lessThan(viewMode.dx));
  });

  testWidgets('a sidebar section folds by its heading and stays folded', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();
    expect(find.byTooltip('Open Liabilities.'), findsOneWidget);

    await tester.tap(find.text('Where it lives'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Open Liabilities.'), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('foldedSidebarSections'), ['group_places']);

    await tester.tap(find.text('Where it lives'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Open Liabilities.'), findsOneWidget);
  });

  testWidgets('a right click hides a sidebar entry, with an undo', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(
      find.byTooltip('Open Liabilities.'),
      buttons: kSecondaryButton,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hide'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Open Liabilities.'), findsNothing);
    expect(find.text('Liabilities hidden'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Open Liabilities.'), findsOneWidget);
  });

  testWidgets('a right click moves a sidebar entry down past its neighbour', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();

    double top(String label) =>
        tester.getTopLeft(find.byTooltip('Open $label.')).dy;
    expect(top('Liabilities'), lessThan(top('Piggy banks')));

    await tester.tap(
      find.byTooltip('Open Liabilities.'),
      buttons: kSecondaryButton,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move down'));
    await tester.pumpAndSettle();
    expect(top('Liabilities'), greaterThan(top('Piggy banks')));
  });

  testWidgets('a page hidden in Settings leaves the phone tab bar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    final menu = SideMenuConfig(
      nodes: [
        SideMenuNode.item(SideMenuConfig.defaultItems['accounts']!),
        SideMenuNode.item(
          SideMenuConfig.defaultItems['budgets']!.copyWith(isHidden: true),
        ),
      ],
    );

    await tester.pumpWidget(
      await buildTestApp({
        'fireraccoon_side_menu_config': jsonEncode(menu.toJson()),
      }),
    );
    await tester.pumpAndSettle();

    expect(find.text('Budgets'), findsNothing);
    await tester.tap(find.text('Accounts'));
    await tester.pumpAndSettle();
    expect(find.text('Accounts Content'), findsOneWidget);
  });

  testWidgets('the view-mode control shows only where it changes a list', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();
    expect(find.byType(ViewModeSwitcher), findsNothing);

    await tester.pumpWidget(await buildTestApp(const {}, '/transactions'));
    await tester.pumpAndSettle();
    expect(find.byType(ViewModeSwitcher), findsOneWidget);
  });

  testWidgets('the header refresh takes its account from the route', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<FireflyRefreshButton>(find.byType(FireflyRefreshButton))
          .focusAccount,
      isNull,
    );

    // Refreshing the all-accounts list does not touch a single account's own
    // paginated instance, which is why the filtered view has to say which one
    // it is looking at. Pull-to-refresh reads the same query parameter.
    final context = tester.element(find.byType(AppShell));
    GoRouter.of(context).go('/accounts?account=5');
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<FireflyRefreshButton>(find.byType(FireflyRefreshButton))
          .focusAccount,
      '5',
    );
  });

  testWidgets('AppShell navigation interactions', (tester) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();

    // Tap Accounts child in sidebar (since accounts group is expanded by default)
    await tester.tap(find.text('Accounts').last);
    await tester.pumpAndSettle();

    expect(find.text('Accounts Content'), findsOneWidget);

    // Tap Settings icon in sidebar profile row
    await tester.tap(find.byIcon(LucideIcons.settings).first);
    await tester.pumpAndSettle();

    expect(find.text('Settings Content'), findsOneWidget);
  });

  testWidgets('the menu opens Stats where it was last left', (tester) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(
      await buildTestApp({
        'statsLastChoice': '/stats?types=expense&period=lastYear&chart=bars',
      }),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Stats').last);
    await tester.pumpAndSettle();

    expect(find.text('Stats Content'), findsOneWidget);
    final context = tester.element(find.byType(AppShell));
    expect(
      GoRouterState.of(context).uri.toString(),
      '/stats?types=expense&period=lastYear&chart=bars',
    );
  });

  testWidgets('AppShell sidebar net worth subtracts negative liabilities', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;

    final accounts = [
      Account(
        id: '1',
        name: 'Checking',
        type: 'asset',
        role: 'defaultAsset',
        currentBalance: 187_008.05,
        currencySymbol: '€',
        currencyCode: 'EUR',
      ),
      Account(
        id: '2',
        name: 'Mortgage',
        type: 'liability',
        role: 'defaultAsset',
        currentBalance: -2_629_887,
        currencySymbol: '€',
        currencyCode: 'EUR',
      ),
    ];

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        ShellRoute(
          builder: (context, state, child) => AppShell(child: child),
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const Text('Dashboard Content'),
            ),
          ],
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authProvider.overrideWith(() => StaticAuthNotifier(AuthSettings())),
          fireflyConnectionProvider.overrideWith(
            _StaticFireflyConnectionNotifier.new,
          ),
          accountsProvider.overrideWith(() => FixedAccountsNotifier(accounts)),
          primaryCurrencyProvider.overrideWith((ref) async => sampleCurrency),
          currentUserProvider.overrideWith((ref) async => sampleUser),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            final themeSettings = ref.watch(themeProvider);
            return MaterialApp.router(
              locale: const Locale('en'),
              localizationsDelegates: [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: AppLocale.supported,
              theme: AppTheme.buildTheme(
                false,
                AppAccent.fromType(themeSettings.accentType),
              ),
              routerConfig: router,
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('-€'), findsOneWidget);
    expect(find.textContaining('2,816,895'), findsNothing);
  });

  testWidgets('AppShell search updates URL query', (tester) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'savings');
    await tester.pumpAndSettle(const Duration(milliseconds: 350));

    final context = tester.element(find.byType(AppShell));
    expect(GoRouterState.of(context).uri.queryParameters['q'], 'savings');
  });

  testWidgets('a pause while searching keeps what was typed', (tester) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();
    final text = tester.widget<TextField>(find.byType(TextField)).controller!;
    String? query() =>
        GoRouterState.of(tester.element(find.byType(AppShell)))
            .uri
            .queryParameters['q'];

    // The space is not part of the query, but the next word needs it.
    await tester.enterText(find.byType(TextField), 'blue ');
    await tester.pumpAndSettle(const Duration(milliseconds: 350));
    expect(query(), 'blue');
    expect(text.text, 'blue ');

    // Rebuilt before the pause is over.
    await tester.enterText(find.byType(TextField), 'blue shoes');
    tester.view.physicalSize = const Size(1210, 1000);
    await tester.pump();
    expect(text.text, 'blue shoes');
    await tester.pumpAndSettle(const Duration(milliseconds: 350));
    expect(query(), 'blue shoes');

    // A query from elsewhere still shows.
    GoRouter.of(tester.element(find.byType(AppShell)))
        .go('/transactions?q=rent');
    await tester.pumpAndSettle();
    expect(text.text, 'rent');
  });

  testWidgets('More opens the More page instead of the drawer on phones', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(500, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();

    expect(find.text('Accounts'), findsNothing);

    await tester.tap(find.byIcon(LucideIcons.menu));
    await tester.pumpAndSettle();
    expect(find.text('More Content'), findsOneWidget);
    expect(find.text('Accounts'), findsNothing);
  });

  testWidgets('a page pinned to the tab bar takes the free slot', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(await buildTestApp({'phoneTabPin': 'projection'}));
    await tester.pumpAndSettle();

    expect(find.text('Budgets'), findsNothing);
    await tester.tap(find.text('Projection'));
    await tester.pumpAndSettle();
    expect(find.text('Projection Content'), findsOneWidget);
  });

  testWidgets('the sidebar groups pages into three named sections', (
    tester,
  ) async {
    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();

    final money = tester.getTopLeft(find.text('Your money'));
    final places = tester.getTopLeft(find.text('Where it lives'));
    final tidy = tester.getTopLeft(find.text('Keep it tidy'));
    expect(money.dy, lessThan(places.dy));
    expect(places.dy, lessThan(tidy.dy));
    // Sections stay open: their pages show without a tap.
    expect(find.text('Payees'), findsOneWidget);
  });

  testWidgets('a phone gets a bottom bar under the thumb', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();

    for (final label in ['Home', 'Activity', 'Budgets', 'More']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.byTooltip('Add a transaction'), findsOneWidget);

    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();
    expect(find.text('Transactions Content'), findsOneWidget);

    await tester.tap(find.text('Budgets'));
    await tester.pumpAndSettle();
    expect(find.text('Budgets Content'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Dashboard Content'), findsOneWidget);
  });

  testWidgets('wide screens keep the sidebar and no bottom bar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();

    expect(find.byTooltip('Add a transaction'), findsNothing);
    expect(find.text('Your money'), findsOneWidget);
  });

  testWidgets('the header clears the status bar', (tester) async {
    // The shell draws its own header instead of an AppBar, and a Scaffold body
    // fills the window, so on a phone the menu, the search and the people
    // selector sat underneath the status bar and the system took their taps.
    tester.view.physicalSize = const Size(500, 900);
    tester.view.devicePixelRatio = 1.0;
    tester.view.padding = const FakeViewPadding(top: 48);
    tester.view.viewPadding = const FakeViewPadding(top: 48);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.byIcon(LucideIcons.menu)).dy,
      greaterThanOrEqualTo(48.0),
    );
  });

  testWidgets('a typed query does not add a suggestion corpus', (tester) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildTestApp(const {}, '/transactions?q=rent'),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(AppShell)),
    );
    expect(
      container.read(contextualSearchTermsProvider('/transactions').exists),
      isTrue,
    );
    expect(
      container.read(
        contextualSearchTermsProvider('/transactions?q=rent').exists,
      ),
      isFalse,
    );
  });
}
