import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fireraccoon/main.dart' as app;
import 'package:fireraccoon/main.dart' show FireRaccoonApp;
import 'package:fireraccoon/providers/theme_provider.dart';

void main() {
  testWidgets('the title bar of a sign-in window is not a second app', (
    tester,
  ) async {
    // What desktop_webview_window hands the engine it starts for the strip.
    await app.main(['web_view_title_bar', '1']);
    await tester.pump();

    expect(find.byType(MaterialApp), findsNothing);
    expect(find.byType(FireRaccoonApp), findsNothing);
  });

  testWidgets('App bootstraps and renders properly', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const FireRaccoonApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
