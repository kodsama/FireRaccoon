import 'package:fireraccoon/utils/locale_formatting.dart';
import 'package:fireraccoon/widgets/money_flow_card.dart';
import 'package:fireraccoon/widgets/money_flow_chart.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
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
}
