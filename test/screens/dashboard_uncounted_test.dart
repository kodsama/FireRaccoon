import 'package:fireraccoon/providers/primary_rates_provider.dart';
import 'package:fireraccoon/screens/dashboard_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/screen_test_app.dart';

void main() {
  Future<void> pump(WidgetTester tester, List<String> uncounted) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const DashboardScreen(),
        extraOverrides: [
          uncountedCurrenciesProvider.overrideWithValue(uncounted),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the dashboard names the money its totals leave out', (
    tester,
  ) async {
    await pump(tester, ['TWD', 'VND']);
    expect(
      find.textContaining('Not counted in the totals: TWD, VND.'),
      findsOneWidget,
    );
  });

  testWidgets('and says nothing when everything counts', (tester) async {
    await pump(tester, const []);
    expect(find.textContaining('Not counted in the totals'), findsNothing);
  });
}
