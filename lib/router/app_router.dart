import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../deployment/deployment_providers.dart';
import '../providers/people_providers.dart';
import '../providers/server_session_provider.dart';
import '../screens/app_shell.dart';
import '../screens/dashboard_screen.dart';
import '../screens/login_screen.dart';
import '../screens/server_setup_screen.dart';
import '../screens/server_unlock_screen.dart';
import '../screens/accounts_screen.dart';
import '../screens/transactions_screen.dart';
import '../screens/budgets_screen.dart';
import '../screens/subscriptions_screen.dart';
import '../screens/piggy_banks_screen.dart';
import '../screens/liabilities_screen.dart';
import '../screens/projection_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/stats_screen.dart';
import '../screens/history_screen.dart';
import '../screens/review_screen.dart';
import 'review_route.dart';
import '../screens/categories_tags_screen.dart';
import '../screens/category_detail_screen.dart';
import '../screens/payees_screen.dart';
import '../screens/wealth_screen.dart';
import 'category_detail_route.dart';
import '../screens/more_screen.dart';
import 'stats_route.dart';
import 'wealth_route.dart';

/// Decides whether a navigation to [matchedLocation] must be redirected
/// because of the people login gate. Returns the target location, or
/// `null` to proceed unredirected.
String? resolvePeopleRedirect(PeopleState people, String matchedLocation) {
  final goingToLogin = matchedLocation == '/login';
  if (people.requiresLoginGate) {
    return goingToLogin ? null : '/login';
  }
  if (goingToLogin) return '/';
  return null;
}

/// Server-mode gate: unlock store, setup wizard, then login, then app.
String? resolveServerRedirect({
  required AsyncValue<ServerSession?> session,
  required String matchedLocation,
}) {
  final goingUnlock = matchedLocation == '/unlock';
  final goingSetup = matchedLocation == '/setup';
  final goingLogin = matchedLocation == '/login';

  if (session.isLoading) return null;
  final value = session.asData?.value;

  if (value?.storeLocked == true) {
    return goingUnlock ? null : '/unlock';
  }
  if (value?.setupRequired == true && value?.isAuthenticated != true) {
    if (goingUnlock) return '/setup';
    return goingSetup ? null : '/setup';
  }
  if (value == null || !value.isAuthenticated) {
    if (goingUnlock || goingSetup) return '/login';
    return goingLogin ? null : '/login';
  }
  if (goingUnlock || goingSetup || goingLogin) return '/';
  return null;
}

/// Back-compat alias for older tests/call sites.
String? resolveAppUsersRedirect(PeopleState people, String matchedLocation) =>
    resolvePeopleRedirect(people, matchedLocation);

final routerProvider = Provider<GoRouter>((ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  final shellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'shell');
  final refresh = ValueNotifier<int>(0);
  final isServer = ref.watch(deploymentConfigProvider).isServer;

  ref.listen<PeopleState>(peopleProvider, (_, _) {
    refresh.value++;
  });
  if (isServer) {
    ref.listen<AsyncValue<ServerSession?>>(serverSessionProvider, (_, _) {
      refresh.value++;
    });
  }
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) {
      if (isServer) {
        return resolveServerRedirect(
          session: ref.read(serverSessionProvider),
          matchedLocation: state.matchedLocation,
        );
      }
      return resolvePeopleRedirect(
        ref.read(peopleProvider),
        state.matchedLocation,
      );
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/unlock',
        builder: (context, state) => const ServerUnlockScreen(),
      ),
      GoRoute(
        path: '/setup',
        builder: (context, state) => const ServerSetupScreen(),
      ),
      ShellRoute(
        navigatorKey: shellNavigatorKey,
        builder: (context, state, child) {
          return AppShell(child: child);
        },
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/accounts',
            builder: (context, state) => const AccountsScreen(),
          ),
          GoRoute(
            path: '/transactions',
            builder: (context, state) => const TransactionsScreen(),
          ),
          GoRoute(
            path: '/categories-tags',
            builder: (context, state) => const CategoriesTagsScreen(),
          ),
          GoRoute(
            path: CategoryDetailRoute.path,
            builder: (context, state) => CategoryDetailScreen(
              name: CategoryDetailRoute.nameFrom(state) ?? '',
            ),
          ),
          GoRoute(
            path: '/payees',
            builder: (context, state) => const PayeesScreen(),
          ),
          GoRoute(
            path: '/budgets',
            builder: (context, state) => const BudgetsScreen(),
          ),
          GoRoute(
            path: '/subscriptions',
            builder: (context, state) => const SubscriptionsScreen(),
          ),
          GoRoute(
            path: '/piggy-banks',
            builder: (context, state) => const PiggyBanksScreen(),
          ),
          GoRoute(
            path: '/stats',
            builder: (context, state) => const StatsScreen(),
          ),
          GoRoute(
            path: WealthRoute.path,
            builder: (context, state) => const WealthScreen(),
          ),
          GoRoute(
            path: '/liabilities',
            builder: (context, state) => const LiabilitiesScreen(),
          ),
          GoRoute(
            path: '/projection',
            builder: (context, state) => const ProjectionScreen(),
          ),
          GoRoute(
            path: '/prognosis',
            redirect: (context, state) => '/projection',
          ),
          for (final retired in StatsRoute.retiredPaths.keys)
            GoRoute(
              path: retired,
              redirect: (context, state) =>
                  StatsRoute.fromRetiredLink(state.uri),
            ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsScreen(),
          ),
          GoRoute(
            path: '/history',
            builder: (context, state) => const HistoryScreen(),
          ),
          GoRoute(
            path: ReviewRoute.path,
            builder: (context, state) =>
                ReviewScreen(month: ReviewRoute.monthFrom(state.uri)),
          ),
          GoRoute(
            path: MoreScreen.path,
            builder: (context, state) => const MoreScreen(),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
