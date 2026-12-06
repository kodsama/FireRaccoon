import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon/utils/app_feedback.dart';
import 'package:fireraccoon/widgets/rule_suggestion_card.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/localized_test_app.dart';
import '../helpers/mock_firefly_service.dart';

Transaction _tx(String destination, {String category = ''}) => Transaction(
  id: '1',
  journalId: '1',
  type: 'withdrawal',
  date: DateTime(2026, 7, 14),
  amount: 10,
  description: 'x',
  sourceName: 'Checking',
  destinationName: destination,
  categoryName: category,
  currencySymbol: 'kr',
  currencyCode: 'SEK',
);

Future<void> _pump(WidgetTester tester, FakeFireflyService? service) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        apiServiceProvider.overrideWithValue(service),
      ],
      child: buildLocalizedTestApp(
        child: Consumer(
          builder: (context, ref, _) => Column(
            children: [
              ElevatedButton(
                onPressed: () => offerRuleSuggestion(context, ref, [
                  (
                    previous: _tx('ICA Maxi'),
                    updated: _tx('ICA Maxi', category: 'Groceries'),
                  ),
                ]),
                child: const Text('file'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Future<void> _fileTwice(WidgetTester tester) async {
  await tester.tap(find.text('file'));
  await tester.pump();
  expect(find.text('Make it a rule'), findsNothing);
  await tester.tap(find.text('file'));
  await tester.pump();
}

void main() {
  tearDown(dismissToast);

  testWidgets('second filing shows the card and Make it a rule writes it', (
    tester,
  ) async {
    final service = FakeFireflyService();
    await _pump(tester, service);
    await _fileTwice(tester);

    expect(
      find.text('You put ICA Maxi under Groceries twice. Do that every time?'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField), 'ICA');
    await tester.pump();
    await tester.tap(find.text('Make it a rule'));
    await tester.pump();
    await tester.pump();

    expect(service.createdRules.single.input.stem, 'ICA');
    expect(
      find.text('Rule created: ICA now goes under Groceries.'),
      findsOneWidget,
    );
    expect(find.text('Make it a rule'), findsNothing);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('Not now closes the card and it is not offered again', (
    tester,
  ) async {
    final service = FakeFireflyService();
    await _pump(tester, service);
    await _fileTwice(tester);

    await tester.tap(find.text('Not now'));
    await tester.pump();
    expect(find.text('Make it a rule'), findsNothing);

    await tester.tap(find.text('file'));
    await tester.pump();
    expect(find.text('Make it a rule'), findsNothing);
    expect(service.createdRules, isEmpty);
  });

  testWidgets('an empty match text disables Make it a rule', (tester) async {
    await _pump(tester, FakeFireflyService());
    await _fileTwice(tester);

    await tester.enterText(find.byType(TextField), '  ');
    await tester.pump();
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('a refused rule shows the error and keeps the offer', (
    tester,
  ) async {
    final service = FakeFireflyService()..throwOn = Exception('boom');
    await _pump(tester, service);
    await _fileTwice(tester);

    await tester.tap(find.text('Make it a rule'));
    await tester.pump();
    await tester.pump();

    expect(find.textContaining('Could not create the rule'), findsOneWidget);
    dismissToast();
    await tester.pump();

    await tester.tap(find.text('file'));
    await tester.pump();
    expect(find.text('Make it a rule'), findsOneWidget);
  });

  testWidgets('no card without a connected service', (tester) async {
    await _pump(tester, null);
    await _fileTwice(tester);
    expect(find.text('Make it a rule'), findsNothing);
  });
}
