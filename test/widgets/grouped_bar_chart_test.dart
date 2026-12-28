import 'package:fireraccoon/theme/app_colors.dart';
import 'package:fireraccoon/theme/app_theme.dart';
import 'package:fireraccoon/widgets/simple_charts.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  var cardTaps = 0;
  int? read;

  /// The chart inside a card with a tap action of its own, as on the dashboard.
  Future<void> pumpCard(WidgetTester tester) async {
    cardTaps = 0;
    read = null;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.buildTheme(
          false,
          AppAccent.fromType(AccentColorType.green),
        ),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => InkWell(
              onTap: () => cardTaps++,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Cash flow'),
                  GroupedBarChart(
                    labels: const ['Jan', 'Feb', 'Mar'],
                    incomeValues: const [10, 20, 0],
                    spendingValues: const [5, 1, 30],
                    incomeColor: Colors.green,
                    spendingColor: Colors.red,
                    highlightedGroupIndex: read,
                    onGroupHover: (index) => setState(() => read = index),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('a tap reads a group and a second one lets it go', (
    tester,
  ) async {
    await pumpCard(tester);

    await tester.tap(find.text('Feb'));
    await tester.pump();
    expect(read, 1);

    await tester.tap(find.text('Mar'));
    await tester.pump();
    expect(read, 2);

    await tester.tap(find.text('Mar'));
    await tester.pump();
    expect(read, isNull);
    expect(cardTaps, 0);
  });

  testWidgets('the empty space over a short bar counts as its group', (
    tester,
  ) async {
    await pumpCard(tester);
    final chart = tester.getRect(find.byType(GroupedBarChart));

    await tester.tapAt(chart.topLeft + const Offset(20, 4));
    await tester.pump();

    expect(read, 0);
  });

  testWidgets('a tap elsewhere clears it and still reaches the card', (
    tester,
  ) async {
    await pumpCard(tester);
    await tester.tap(find.text('Jan'));
    await tester.pump();

    await tester.tap(find.text('Cash flow'));
    await tester.pump();

    expect(read, isNull);
    expect(cardTaps, 1);
  });

  testWidgets('the pointer still reads whatever it is over', (tester) async {
    await pumpCard(tester);
    await tester.tap(find.text('Feb'));
    await tester.pump();
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);

    await mouse.moveTo(tester.getCenter(find.text('Jan')));
    await tester.pump();
    expect(read, 0);

    await mouse.moveTo(tester.getCenter(find.text('Cash flow')));
    await tester.pump();
    expect(read, 1, reason: 'the tapped group comes back');
  });
}
