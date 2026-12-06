import 'package:fireraccoon/utils/locale_formatting.dart';
import 'package:fireraccoon/widgets/money_flow_card.dart';
import 'package:fireraccoon/widgets/money_flow_chart.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/localized_test_app.dart';

const _flow = MoneyFlow(
  sources: [
    MoneyFlowStream(kind: MoneyFlowKind.category, name: 'Salary', amount: 900),
    MoneyFlowStream(kind: MoneyFlowKind.category, name: 'Gifts', amount: 100),
  ],
  uses: [
    MoneyFlowStream(kind: MoneyFlowKind.kept, amount: 400),
    MoneyFlowStream(kind: MoneyFlowKind.category, name: 'Rent', amount: 500),
    MoneyFlowStream(kind: MoneyFlowKind.other, amount: 100),
  ],
  totalIn: 1000,
  totalOut: 600,
);

void main() {
  Future<void> pump(
    WidgetTester tester,
    MoneyFlow flow, {
    double width = 1100,
    VoidCallback? onIncome,
  }) async {
    tester.view.physicalSize = Size(width, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      buildLocalizedTestApp(
        child: SingleChildScrollView(
          child: MoneyFlowCard(
            flow: flow,
            currency: '€',
            format: LocaleFormatting(const Locale('en')),
            onOpenIncome: onIncome,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('tallies what came in, went out and was kept', (tester) async {
    await pump(tester, _flow);
    expect(find.text('Came in'), findsOneWidget);
    expect(find.text('€1,000'), findsOneWidget);
    expect(find.text('€600'), findsOneWidget);
    expect(find.text('€400'), findsWidgets);
  });

  testWidgets('kept is a tally, not somewhere the money went', (tester) async {
    await pump(tester, _flow);
    final wentOut = tester.getTopLeft(find.text('Went out to'));
    final cameFrom = tester.getTopLeft(find.text('Came in from'));
    final rent = tester.getTopLeft(find.text('Rent'));
    expect(rent.dy, greaterThan(wentOut.dy));
    expect(rent.dy, lessThan(cameFrom.dy));
    // Only the tally names what was kept; the lists do not.
    expect(find.text('Kept'), findsOneWidget);
    expect(find.text('Everything else'), findsOneWidget);
  });

  testWidgets('more out than in is shown as drawn from savings', (
    tester,
  ) async {
    await pump(
      tester,
      const MoneyFlow(
        sources: [
          MoneyFlowStream(
            kind: MoneyFlowKind.category,
            name: 'Pay',
            amount: 100,
          ),
          MoneyFlowStream(kind: MoneyFlowKind.fromReserves, amount: 50),
        ],
        uses: [
          MoneyFlowStream(
            kind: MoneyFlowKind.category,
            name: 'Trip',
            amount: 150,
          ),
        ],
        totalIn: 100,
        totalOut: 150,
      ),
    );
    expect(find.text('From savings'), findsWidgets);
    expect(find.text('Kept'), findsNothing);
  });

  testWidgets('the chart describes itself to a screen reader', (tester) async {
    await pump(tester, _flow);
    expect(
      find.bySemanticsLabel('€1,000 came in and €600 went out.'),
      findsOneWidget,
    );
  });

  testWidgets('a narrow card drops chart labels and stacks the lists', (
    tester,
  ) async {
    await pump(tester, _flow, width: 390);
    final chart = tester.widget<MoneyFlowChart>(find.byType(MoneyFlowChart));
    expect(chart.showLabels, isFalse);
    expect(
      tester.getTopLeft(find.text('Went out to')).dy,
      greaterThan(tester.getBottomLeft(find.byType(MoneyFlowChart)).dy),
    );
  });

  testWidgets('tapping what came in opens income', (tester) async {
    var opened = false;
    await pump(tester, _flow, onIncome: () => opened = true);
    await tester.tap(find.text('Came in'));
    expect(opened, isTrue);
  });

  testWidgets('an empty period says so instead of drawing', (tester) async {
    await pump(tester, MoneyFlow.empty);
    expect(
      find.text('Nothing came in or went out in this period.'),
      findsOneWidget,
    );
    expect(find.byType(MoneyFlowChart), findsNothing);
  });

  final history = MoneyFlow(
    sources: const [
      MoneyFlowStream(
        kind: MoneyFlowKind.category,
        name: 'Salary',
        amount: 1000,
        categories: ['Salary'],
        usual: 1000,
        previous: 1000,
        count: 1,
      ),
    ],
    uses: [
      MoneyFlowStream(
        kind: MoneyFlowKind.kept,
        amount: 400,
        trend: const [300, 300, 300, 300, 300, 400],
      ),
      const MoneyFlowStream(
        kind: MoneyFlowKind.category,
        name: 'Rent',
        amount: 500,
        categories: ['Rent'],
        trend: [400, 400, 400, 400, 400, 500],
        usual: 400,
        previous: 250,
        payees: [MapEntry('Landlord', 500)],
        count: 1,
      ),
    ],
    totalIn: 1000,
    totalOut: 600,
    trendMonths: [for (var m = 6; m <= 11; m++) DateTime(2026, m)],
    singleMonth: true,
  );

  testWidgets('a month names each row against its usual', (tester) async {
    await pump(tester, history);
    expect(find.text('25% more than usual'), findsOneWidget);
  });

  testWidgets('a longer period names each row against the period before', (
    tester,
  ) async {
    final quarter = MoneyFlow(
      sources: history.sources,
      uses: history.uses,
      totalIn: history.totalIn,
      totalOut: history.totalOut,
      trendMonths: history.trendMonths,
    );
    await pump(tester, quarter);
    expect(find.text('100% more than before'), findsOneWidget);
    expect(find.text('25% more than usual'), findsNothing);
  });

  testWidgets('selecting a stream opens its detail in place of the lists', (
    tester,
  ) async {
    await pump(tester, history);
    await tester.tap(find.text('Rent'));
    await tester.pumpAndSettle();

    expect(find.text('Went out to'), findsNothing);
    expect(find.text('Everything'), findsOneWidget);
    expect(find.text('83% of everything that went out'), findsOneWidget);
    expect(find.text('Last six months'), findsOneWidget);
    expect(find.text('What is inside'), findsOneWidget);
    expect(find.text('Landlord'), findsOneWidget);
    expect(find.text('See 1 transaction'), findsOneWidget);
  });

  testWidgets('everything brings back the lists', (tester) async {
    await pump(tester, history);
    await tester.tap(find.text('Rent'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Everything'));
    await tester.pumpAndSettle();

    expect(find.text('Went out to'), findsOneWidget);
    expect(find.text('What is inside'), findsNothing);
  });

  testWidgets('kept opens from its tally with its share of what came in', (
    tester,
  ) async {
    await pump(tester, history);
    await tester.tap(find.text('Kept'));
    await tester.pumpAndSettle();

    expect(find.text('40% of what came in stayed with you'), findsOneWidget);
    expect(find.text('See 1 transaction'), findsNothing);
  });

  testWidgets('tapping a segment of the chart selects that stream', (
    tester,
  ) async {
    await pump(tester, _flow, width: 390);
    // Narrow chart: no labels, so the right-hand nodes sit at the chart's
    // edge. Rent is the second use, a band of 110px below the kept band.
    final chart = tester.getRect(find.byType(MoneyFlowChart));
    await tester.tapAt(Offset(chart.right - 6, chart.top + 150));
    await tester.pumpAndSettle();

    expect(find.text('Went out to'), findsNothing);
    expect(find.text('Everything'), findsOneWidget);
    expect(find.text('83% of everything that went out'), findsOneWidget);
  });

  testWidgets('hovering a stream lights it and fades the rest', (tester) async {
    await pump(tester, _flow, width: 390);
    MoneyFlowHit? lit() {
      final paint = tester.widget<CustomPaint>(
        find
            .descendant(
              of: find.byType(MoneyFlowChart),
              matching: find.byType(CustomPaint),
            )
            .first,
      );
      return (paint.painter! as MoneyFlowPainter).highlight;
    }

    final chart = tester.getRect(find.byType(MoneyFlowChart));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(Offset(chart.right - 6, chart.top + 150));
    await tester.pump();
    expect(lit(), const MoneyFlowHit(fromSource: false, index: 1));

    await mouse.moveTo(Offset(chart.left - 20, chart.top - 20));
    await tester.pump();
    expect(lit(), isNull);
  });

  testWidgets(
    'uncategorized money offers to sort the transactions missing one',
    (tester) async {
      await pump(
        tester,
        const MoneyFlow(
          sources: [
            MoneyFlowStream(
              kind: MoneyFlowKind.category,
              name: 'Salary',
              amount: 1000,
              categories: ['Salary'],
              count: 1,
            ),
          ],
          uses: [
            MoneyFlowStream(
              kind: MoneyFlowKind.other,
              amount: 300,
              categories: [''],
              count: 2,
            ),
          ],
          totalIn: 1000,
          totalOut: 300,
        ),
      );
      await tester.tap(find.text('Everything else'));
      await tester.pumpAndSettle();

      expect(find.text('Sort 2 transactions'), findsOneWidget);
      expect(find.text('See 2 transactions'), findsNothing);
    },
  );
}
