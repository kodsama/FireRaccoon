import 'package:go_router/go_router.dart';

import 'route_query.dart';

enum DashboardTab { insights, accounts, focus }

class DashboardRouteFilters {
  final DashboardTab tab;

  const DashboardRouteFilters({this.tab = DashboardTab.insights});
}

class DashboardRoute {
  static const path = '/';

  static String location({DashboardTab tab = DashboardTab.insights}) {
    return RouteQuery.build(path, {
      if (tab != DashboardTab.insights) 'tab': tab.name,
    });
  }

  static DashboardTab tabFrom(GoRouterState state) => filtersFrom(state).tab;

  static DashboardTab tabFromUri(Uri uri) => filtersFromUri(uri).tab;

  static DashboardRouteFilters filtersFrom(GoRouterState state) =>
      filtersFromUri(state.uri);

  static DashboardRouteFilters filtersFromUri(Uri uri) {
    return DashboardRouteFilters(
      tab: RouteQuery.enumFrom(
        uri,
        'tab',
        DashboardTab.values,
        DashboardTab.insights,
      ),
    );
  }
}
