import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/screens/wealth_screen.dart';

import '../helpers/fixed_accounts_notifier.dart';
import '../helpers/mock_firefly_service.dart';
import '../helpers/screen_test_app.dart';

void main() {
  testWidgets('shows the stacked history, the total line and the sentence', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      await buildScreenTestApp(child: const WealthScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wealth-stack-chart')), findsOneWidget);
    expect(find.byKey(const Key('wealth-move-0')), findsOneWidget);
    expect(find.textContaining('Kept from income:'), findsOneWidget);
    expect(find.textContaining('Market:'), findsOneWidget);
  });

  testWidgets('tapping a month spells out that month', (tester) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const WealthScreen(),
        prefsValues: const {
          'isRaccoonMode': false,
          // Not this year: in January that is one month.
          'defaultDashboardPeriod': 'last2Years',
        },
      ),
    );
    await tester.pumpAndSettle();

    String sentence() =>
        tester.widget<Text>(find.textContaining('Kept from income:')).data!;
    final latest = sentence();
    await tester.tap(find.byKey(const Key('wealth-move-0')));
    await tester.pump();

    expect(sentence(), isNot(latest));
  });

  testWidgets('says so when there is no balance history to chart', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const WealthScreen(),
        fireflyService: FakeFireflyService(),
        extraOverrides: [
          accountsProvider.overrideWith(() => FixedAccountsNotifier(const [])),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wealth-stack-chart')), findsNothing);
    expect(
      find.text('Not enough balance history for this period yet.'),
      findsOneWidget,
    );
  });
}
