import 'package:clock/clock.dart';
import 'package:fireraccoon/widgets/jar_goal_plan.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/screen_test_app.dart';

final _now = DateTime(2026, 12, 5);

PiggyBank _jar({double saved = 1000, DateTime? due}) => PiggyBank(
  id: 'j',
  name: 'Trip',
  targetAmount: 4000,
  currentAmount: saved,
  currencyCode: 'EUR',
  currencySymbol: '€',
  startDate: DateTime(2026, 1, 5),
  targetDate: due,
);

Future<void> _pump(
  WidgetTester tester,
  PiggyBank jar,
  List<PiggyBankEvent> events,
) async {
  final app = await buildScreenTestApp(
    child: JarGoalPlanView(piggyBank: jar, events: events),
  );
  await withClock(Clock.fixed(_now), () async {
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
  });
}

PiggyBankEvent _move(double amount) =>
    PiggyBankEvent(createdAt: DateTime(2026, 11, 1), amount: amount);

void main() {
  final due = DateTime(2027, 3, 5);

  testWidgets('behind jar shows the chip, need, pace and pace month', (
    tester,
  ) async {
    await _pump(tester, _jar(due: due), [_move(300)]);

    expect(find.text('Behind'), findsOneWidget);
    expect(find.textContaining('Needed:'), findsOneWidget);
    expect(find.textContaining('You put in:'), findsOneWidget);
    expect(find.textContaining('Reaching it at this pace:'), findsOneWidget);
  });

  testWidgets('chip follows the pace', (tester) async {
    await _pump(tester, _jar(due: due), [_move(4000)]);
    expect(find.text('Ahead'), findsOneWidget);

    await _pump(tester, _jar(due: due), [_move(3000)]);
    expect(find.text('On track'), findsOneWidget);
  });

  testWidgets('passed date shows the passed chip and no monthly need', (
    tester,
  ) async {
    await _pump(tester, _jar(due: DateTime(2026, 11, 1)), []);

    expect(find.text('Target date passed'), findsOneWidget);
    expect(find.textContaining('Needed:'), findsNothing);
  });

  testWidgets('no target date shows only the pace line', (tester) async {
    await _pump(tester, _jar(), [_move(300)]);

    expect(find.text('Behind'), findsNothing);
    expect(find.textContaining('Needed:'), findsNothing);
    expect(find.textContaining('You put in:'), findsNothing);
    expect(find.textContaining('Reaching it at this pace:'), findsOneWidget);
  });

  testWidgets('a full jar shows nothing', (tester) async {
    await _pump(tester, _jar(saved: 4000, due: due), []);

    expect(find.textContaining('Needed:'), findsNothing);
    expect(find.text('On track'), findsNothing);
  });
}
