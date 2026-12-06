import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import 'route_query.dart';

class ReviewRoute {
  static const path = '/review';
  static const _monthKey = 'month';

  /// [month] names the month to review, as `2026-11`. Left out, the review
  /// opens on the last month that has ended.
  static String location({DateTime? month}) {
    return RouteQuery.build(path, {
      _monthKey: month == null ? null : monthReviewKey(month),
    });
  }

  static DateTime? monthFrom(Uri uri) {
    final raw = RouteQuery.param(uri, _monthKey);
    if (raw == null) return null;
    final parts = raw.split('-');
    if (parts.length != 2) return null;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    if (year == null || month == null || month < 1 || month > 12) return null;
    return DateTime(year, month);
  }
}
