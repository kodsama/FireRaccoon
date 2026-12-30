import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:fireraccoon/l10n/app_localizations.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon/theme/app_colors.dart';
import 'package:fireraccoon/theme/app_theme.dart';
import 'package:fireraccoon/widgets/category_form_dialog.dart';
import 'package:fireraccoon/widgets/payee_form_dialog.dart';
import 'package:fireraccoon/widgets/side_menu_settings_section.dart';
import 'package:fireraccoon/widgets/tag_form_dialog.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpSwedish(WidgetTester tester, Widget child) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        locale: const Locale('sv'),
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.buildTheme(false, AppAccent.green),
        home: Scaffold(body: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Widget _opener(
  String label,
  Future<Object?> Function(BuildContext, WidgetRef) open,
) {
  return Consumer(
    builder: (context, ref, _) => Center(
      child: ElevatedButton(
        onPressed: () => open(context, ref),
        child: Text(label),
      ),
    ),
  );
}

void main() {
  testWidgets('category, tag and payee dialogs render in Swedish', (
    tester,
  ) async {
    await _pumpSwedish(
      tester,
      _opener(
        'open category',
        (context, ref) => showCategoryFormDialog(context: context, ref: ref),
      ),
    );
    await tester.tap(find.text('open category'));
    await tester.pumpAndSettle();
    expect(find.text('Kategorinamn'), findsOneWidget);
    expect(find.text('Anteckningar (valfritt)'), findsOneWidget);
    expect(find.text('Category Name'), findsNothing);
    await tester.tap(find.text('Avbryt'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox());
    await _pumpSwedish(
      tester,
      _opener(
        'open tag',
        (context, ref) => showTagFormDialog(context: context, ref: ref),
      ),
    );
    await tester.tap(find.text('open tag'));
    await tester.pumpAndSettle();
    expect(find.text('Taggnamn'), findsOneWidget);
    expect(find.text('Beskrivning (valfritt)'), findsOneWidget);
    await tester.tap(find.text('Avbryt'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox());
    await _pumpSwedish(
      tester,
      _opener(
        'open payee',
        (context, ref) => showPayeeFormDialog(context: context, ref: ref),
      ),
    );
    await tester.tap(find.text('open payee'));
    await tester.pumpAndSettle();
    expect(find.text('Namn på mottagare eller mål'), findsOneWidget);
    expect(find.text('Ny mottagare'), findsOneWidget);
    expect(find.text('Payee / Destination Name'), findsNothing);
  });

  testWidgets('side menu settings render in Swedish', (tester) async {
    await _pumpSwedish(
      tester,
      const SingleChildScrollView(child: SideMenuSettingsSection()),
    );
    expect(find.text('Sidmenyns layout'), findsOneWidget);
    await tester.tap(find.text('Sidmenyns layout'));
    await tester.pumpAndSettle();
    expect(find.text('Lägg till behållare'), findsOneWidget);
    expect(find.text('Dina pengar'), findsWidgets);
    expect(find.text('Your money'), findsNothing);
  });
}
