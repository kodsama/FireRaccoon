import 'package:fireraccoon/theme/app_colors.dart';
import 'package:fireraccoon/widgets/wealth_charts.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/localized_test_app.dart';

const _move = MonthMove(start: 200000, saved: -7012, market: 6869, end: 199857);

void main() {
  test('moves that are small next to the totals keep a visible height', () {
    final rects = waterfallRects(_move, const Size(400, 180));
    expect(rects[1].height, greaterThan(20));
    expect(rects[2].height, greaterThan(20));
    expect(rects[1].height, closeTo(rects[2].height, 5));
  });

  test('start and end rise from the bottom of the plot', () {
    final rects = waterfallRects(_move, const Size(400, 180));
    expect(rects[0].bottom, 180);
    expect(rects[3].bottom, 180);
    expect(rects[0].top, lessThan(rects[1].bottom));
  });

  testWidgets('shows each amount and colours money out apart from kept', (
    tester,
  ) async {
    final colors = AppColors.light(AppAccent.green);
    await tester.pumpWidget(
      buildLocalizedTestApp(
        child: WealthWaterfall(
          move: _move,
          colors: colors,
          labels: const ['Start', 'Saved', 'Market', 'Now'],
          formatAmount: (v) => 'kr ${v.round()}',
          formatSignedAmount: (v) =>
              '${v < 0 ? '-' : '+'}kr ${v.abs().round()}',
        ),
      ),
    );

    expect(find.text('kr 200000'), findsOneWidget);
    expect(find.text('-kr 7012'), findsOneWidget);
    expect(find.text('+kr 6869'), findsOneWidget);
    expect(find.text('kr 199857'), findsOneWidget);

    final saved = tester.widget<DecoratedBox>(
      find.byKey(const Key('wealth-waterfall-bar-1')),
    );
    expect((saved.decoration as BoxDecoration).color, colors.moneyOut);
  });
}
