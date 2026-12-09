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
    expect(find.byKey(const Key('wealth-waterfall')), findsOneWidget);
    expect(find.textContaining('Money in and out'), findsOneWidget);
    expect(find.textContaining('Market:'), findsOneWidget);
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
