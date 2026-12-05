import 'package:go_router/go_router.dart';

import 'route_query.dart';

class CategoryDetailRoute {
  static const path = '/categories-tags/category';

  static String location({required String name}) {
    return RouteQuery.build(path, {'name': name});
  }

  static String? nameFrom(GoRouterState state) =>
      RouteQuery.param(state.uri, 'name');
}
