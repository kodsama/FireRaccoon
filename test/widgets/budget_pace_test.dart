import 'package:fireraccoon/widgets/budget_pace.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/localized_test_app.dart';

BudgetPace _pace({
  double? elapsed = 0.5,
  double? projected,
  int daysLeft = 15,
  BudgetPaceStatus status = BudgetPaceStatus.onTrack,
}) => BudgetPace(
  elapsed: elapsed,
  projected: projected,
  daysLeft: daysLeft,
  status: status,
);

void main() {
  Future<void> pump(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(
      buildLocalizedTestApp(
        child: Center(child: SizedBox(width: 400, child: child)),
      ),
    );
  }

  testWidgets('the today mark sits where the period has got to', (
    tester,
  ) async {
    await pump(
      tester,
      BudgetPaceBar(progress: 0.2, pace: _pace(elapsed: 0.25), todayLabel: 't'),
    );
    final bar = tester.getTopLeft(find.byType(BudgetPaceBar));
    final mark = tester.getTopLeft(
      find.byKey(const ValueKey('budget-today-mark')),
    );
    expect(mark.dx - bar.dx, closeTo(400 * 0.25 - 1.5, 0.5));
  });

  testWidgets('no mark before the period starts or after it ends', (
    tester,
  ) async {
    for (final elapsed in [null, 0.0, 1.0]) {
      await pump(
        tester,
        BudgetPaceBar(
          progress: 0.2,
          pace: _pace(elapsed: elapsed),
          todayLabel: 't',
        ),
      );
      expect(find.byKey(const ValueKey('budget-today-mark')), findsNothing);
    }
  });

  testWidgets('too early to project: what is left per day', (tester) async {
    await pump(
      tester,
      BudgetPaceNote(
        pace: _pace(elapsed: 0.1, daysLeft: 10),
        isOver: false,
        remaining: 500,
        format: (v) => '${v.round()} kr',
      ),
    );
    expect(find.text('50 kr a day left'), findsOneWidget);
  });

  testWidgets('running ahead says so in words, not colour alone', (
    tester,
  ) async {
    await pump(
      tester,
      BudgetPaceNote(
        pace: _pace(projected: 3333, status: BudgetPaceStatus.ahead),
        isOver: false,
        remaining: 1000,
        format: (v) => '${v.round()} kr',
      ),
    );
    expect(find.text('Ahead of pace · Lands near 3333 kr'), findsOneWidget);
  });

  testWidgets('on pace shows only where it lands', (tester) async {
    await pump(
      tester,
      BudgetPaceNote(
        pace: _pace(projected: 2000),
        isOver: false,
        remaining: 1000,
        format: (v) => '${v.round()} kr',
      ),
    );
    expect(find.text('Lands near 2000 kr'), findsOneWidget);
  });

  testWidgets('over budget or nothing left adds no note', (tester) async {
    await pump(
      tester,
      BudgetPaceNote(
        pace: _pace(projected: 4000, status: BudgetPaceStatus.over),
        isOver: true,
        remaining: -100,
        format: (v) => '$v',
      ),
    );
    expect(find.byType(Text), findsNothing);
    await pump(
      tester,
      BudgetPaceNote(
        pace: _pace(daysLeft: 0),
        isOver: false,
        remaining: 10,
        format: (v) => '$v',
      ),
    );
    expect(find.byType(Text), findsNothing);
  });
}
