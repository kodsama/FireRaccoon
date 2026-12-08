import 'package:fireraccoon/router/review_route.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the month travels in the query as year and month', () {
    final location = ReviewRoute.location(month: DateTime(2026, 11, 20));

    expect(location, '/review?month=2026-11');
    expect(ReviewRoute.monthFrom(Uri.parse(location)), DateTime(2026, 11));
  });

  test('left out, the route names no month', () {
    expect(ReviewRoute.location(), '/review');
    expect(ReviewRoute.monthFrom(Uri.parse('/review')), isNull);
  });

  test('a month that is not a month reads as none', () {
    expect(ReviewRoute.monthFrom(Uri.parse('/review?month=2026')), isNull);
    expect(ReviewRoute.monthFrom(Uri.parse('/review?month=x-11')), isNull);
    expect(ReviewRoute.monthFrom(Uri.parse('/review?month=2026-13')), isNull);
    expect(ReviewRoute.monthFrom(Uri.parse('/review?month=2026-0')), isNull);
  });

  test('a month key round-trips through the engine key', () {
    final month = DateTime(2026, 3);
    final uri = Uri.parse(ReviewRoute.location(month: month));

    expect(uri.queryParameters['month'], monthReviewKey(month));
    expect(ReviewRoute.monthFrom(uri), month);
  });
}
