import 'package:material_ui/material_ui.dart';
import 'package:fireraccoon/utils/locale_formatting.dart';
import 'package:fireraccoon/utils/raccoon_notes.dart';
import 'package:fireraccoon/widgets/raccoon_notes_card.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/localized_test_app.dart';

PiggyBank _jar() => PiggyBank(
  id: 'trip',
  name: 'Lisbon',
  targetAmount: 1000,
  currentAmount: 850,
  currencyCode: 'EUR',
  currencySymbol: '€',
  startDate: DateTime(2026, 1, 1),
);

Widget _card({
  required List<RaccoonNote> notes,
  required void Function(RaccoonNote) onAction,
}) {
  return buildLocalizedTestApp(
    child: RaccoonNotesCard(
      notes: notes,
      currency: '€',
      format: LocaleFormatting(const Locale('en')),
      onAction: onAction,
    ),
  );
}

void main() {
  testWidgets('shows nothing when there are no notes', (tester) async {
    await tester.pumpWidget(_card(notes: const [], onAction: (_) {}));

    expect(find.byType(FilledButton), findsNothing);
    expect(find.textContaining('Next note'), findsNothing);
  });

  testWidgets('uncategorised note shows its words and sends its action', (
    tester,
  ) async {
    RaccoonNote? tapped;
    await tester.pumpWidget(
      _card(
        notes: const [UncategorisedNote(3)],
        onAction: (note) => tapped = note,
      ),
    );

    expect(find.text('3 transactions need a category.'), findsOneWidget);
    expect(find.text('Sort them now'), findsOneWidget);
    expect(find.textContaining('Next note'), findsNothing);

    await tester.tap(find.text('Sort them now'));
    expect(tapped, isA<UncategorisedNote>());
  });

  testWidgets('jar note names the jar, its percent and the amount left', (
    tester,
  ) async {
    await tester.pumpWidget(
      _card(notes: [JarNearTargetNote(_jar(), 85)], onAction: (_) {}),
    );

    expect(find.text('85% of Lisbon saved'), findsOneWidget);
    expect(find.text('€150 left to reach the target.'), findsOneWidget);
    expect(find.text('Look inside the jar'), findsOneWidget);
  });

  testWidgets('budget note carries the pace in money', (tester) async {
    await tester.pumpWidget(
      _card(notes: const [BudgetPaceNote(120)], onAction: (_) {}),
    );

    expect(find.text('Spending runs ahead of the month'), findsOneWidget);
    expect(
      find.text('€120 more is spent than the month has earned so far.'),
      findsOneWidget,
    );
    expect(find.text('Open budgets'), findsOneWidget);
  });

  testWidgets('with several notes the counter steps through them', (
    tester,
  ) async {
    await tester.pumpWidget(
      _card(
        notes: const [UncategorisedNote(2), BudgetPaceNote(40)],
        onAction: (_) {},
      ),
    );

    expect(find.text('Next note, 1 of 2'), findsOneWidget);
    expect(find.text('2 transactions need a category.'), findsOneWidget);

    await tester.tap(find.text('Next note, 1 of 2'));
    await tester.pump();

    expect(find.text('Next note, 2 of 2'), findsOneWidget);
    expect(find.text('Spending runs ahead of the month'), findsOneWidget);

    await tester.tap(find.text('Next note, 2 of 2'));
    await tester.pump();

    expect(find.text('Next note, 1 of 2'), findsOneWidget);
    expect(find.text('2 transactions need a category.'), findsOneWidget);
  });
}
