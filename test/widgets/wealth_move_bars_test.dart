import 'package:fireraccoon/theme/app_colors.dart';
import 'package:fireraccoon/widgets/wealth_charts.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/localized_test_app.dart';

void main() {
  testWidgets('each month is a tap target that picks it', (tester) async {
    final picked = <int>[];
    await tester.pumpWidget(
      buildLocalizedTestApp(
        child: WealthMoveBars(
          moves: [
            (
              month: DateTime(2026, 11),
              move: const MonthMove(
                start: -1187000,
                saved: 3000,
                market: -1200,
                end: -1185200,
              ),
            ),
            (
              month: DateTime(2026, 12),
              move: const MonthMove(
                start: -1185200,
                saved: -7012,
                market: 6869,
                end: -1185343,
              ),
            ),
          ],
          selected: 1,
          onSelect: picked.add,
          labelFor: (month) => 'M${month.month}',
          colors: AppColors.light(AppAccent.green),
        ),
      ),
    );

    expect(find.text('M11'), findsOneWidget);
    expect(find.text('M12'), findsOneWidget);

    await tester.tap(find.byKey(const Key('wealth-move-0')));
    expect(picked, [0]);
  });
}
