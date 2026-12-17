import 'package:material_ui/material_ui.dart';
import 'package:fireraccoon/utils/locale_formatting.dart';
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
  String? periodLabel,
}) {
  return buildLocalizedTestApp(
    child: RaccoonNotesCard(
      notes: notes,
      currency: '€',
      format: LocaleFormatting(const Locale('en')),
      onAction: onAction,
      periodLabel: periodLabel,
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

  testWidgets('uncategorised note names the period share when it has one', (
    tester,
  ) async {
    await tester.pumpWidget(
      _card(
        notes: const [UncategorisedNote(12, inPeriod: 1)],
        onAction: (_) {},
        periodLabel: '2026',
      ),
    );

    expect(
      find.text('12 transactions need a category, 1 in 2026.'),
      findsOneWidget,
    );
  });

  testWidgets('no period is named when the period has no uncategorised row', (
    tester,
  ) async {
    await tester.pumpWidget(
      _card(
        notes: const [UncategorisedNote(12)],
        onAction: (_) {},
        periodLabel: '2026',
      ),
    );

    expect(find.text('12 transactions need a category.'), findsOneWidget);
  });

  testWidgets('a period share without a period label names no period', (
    tester,
  ) async {
    await tester.pumpWidget(
      _card(
        notes: const [UncategorisedNote(12, inPeriod: 1)],
        onAction: (_) {},
      ),
    );

    expect(find.text('12 transactions need a category.'), findsOneWidget);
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
      _card(notes: const [BudgetAheadNote(120)], onAction: (_) {}),
    );

    expect(find.text('Spending runs ahead of the month'), findsOneWidget);
    expect(
      find.text('€120 more is spent than the month has earned so far.'),
      findsOneWidget,
    );
    expect(find.text('Open budgets'), findsOneWidget);
  });

  testWidgets('top-up note names the account, the amount and the day', (
    tester,
  ) async {
    CashMovement move(int day, double amount, String what, double after) =>
        CashMovement(
          date: DateTime(2026, 12, day),
          description: what,
          amount: amount,
          source: PrognosisEventSource.recurrence,
          balanceAfter: after,
        );
    final forecast = CashForecast(
      accountId: 'main',
      accountName: 'Lönekonto',
      currencySymbol: 'kr',
      currentBalance: 5000,
      start: DateTime(2026, 12, 16),
      movements: [
        move(20, -6000, 'Rent', -1000),
        move(28, -3199.5, 'Visa', -4199.5),
        move(30, 25000, 'Salary', 20800.5),
      ],
      lowBalance: -4199.5,
      lowDate: DateTime(2026, 12, 28),
    );
    RaccoonNote? opened;

    await tester.pumpWidget(
      _card(
        notes: [TopUpNote(forecast.topUp()!)],
        onAction: (note) => opened = note,
      ),
    );

    final format = LocaleFormatting(const Locale('en'));
    String money(double amount) =>
        format.formatMoney(amount, 'kr', decimalDigits: 0);
    expect(
      find.text(
        'Top up Lönekonto with ${money(4200)} before '
        '${format.formatDayMonth(DateTime(2026, 12, 20))}',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'It reaches ${money(-4199.5)} on '
        '${format.formatDayMonth(DateTime(2026, 12, 28))}, after Rent, Visa. '
        'Salary comes in on ${format.formatDayMonth(DateTime(2026, 12, 30))}.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('See the forecast'));
    expect(opened, isA<TopUpNote>());
  });

  testWidgets('with several notes the counter steps through them', (
    tester,
  ) async {
    await tester.pumpWidget(
      _card(
        notes: const [UncategorisedNote(2), BudgetAheadNote(40)],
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
