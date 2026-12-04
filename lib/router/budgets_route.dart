import 'package:go_router/go_router.dart';

import 'route_query.dart';

class BudgetsRoute {
  static const path = '/budgets';

  static String location({String? budget}) {
    return RouteQuery.build(path, {'budget': budget});
  }

  static String? budgetFrom(GoRouterState state) => budgetFromUri(state.uri);

  static String? budgetFromUri(Uri uri) => RouteQuery.param(uri, 'budget');
}
