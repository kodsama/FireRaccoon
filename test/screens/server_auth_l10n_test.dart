import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:fireraccoon/l10n/app_localizations.dart';
import 'package:fireraccoon/providers/server_session_provider.dart';
import 'package:fireraccoon/screens/server_setup_screen.dart';
import 'package:fireraccoon/screens/server_unlock_screen.dart';
import 'package:fireraccoon/theme/app_colors.dart';
import 'package:fireraccoon/theme/app_theme.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeSession extends ServerSessionNotifier {
  _FakeSession(this._storeExists);
  final bool _storeExists;

  @override
  Future<ServerSession?> build() async =>
      ServerSession(token: '', proxyBase: '/x', storeExists: _storeExists);
}

Future<void> _pump(
  WidgetTester tester,
  Widget screen, {
  bool storeExists = false,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        serverSessionProvider.overrideWith(() => _FakeSession(storeExists)),
      ],
      child: MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.buildTheme(false, AppAccent.green),
        home: Scaffold(body: screen),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

const _createBodyOriginal =
    "Aucune donnée chiffrée n'a été trouvée. Choisissez un mot de passe de stockage, puis définissez la même valeur dans DATA_PASSWORD côté Compose pour que les redémarrages déverrouillent tout seuls. Ensuite, les utilisateurs saisiront uniquement le mot de passe de leur compte.";
const _createBodyLinked =
    'Choisissez un mot de passe de stockage, puis définissez la même valeur dans DATA_PASSWORD côté Compose pour que les redémarrages déverrouillent tout seuls. Ensuite, les utilisateurs saisiront uniquement le mot de passe de leur compte.';

void main() {
  testWidgets('setup screen renders in French', (tester) async {
    await _pump(tester, const ServerSetupScreen());

    expect(find.text('Bonjour ! Configurons tout ça'), findsOneWidget);
    expect(find.text("Créer l'administrateur et se connecter"), findsOneWidget);
    expect(find.text("Hello! Let's set things up"), findsNothing);
  });

  testWidgets('unlock create form renders in French', (tester) async {
    await _pump(tester, const ServerUnlockScreen());

    expect(find.text('Créer le stockage chiffré'), findsOneWidget);
    expect(find.text('Créer le stockage'), findsOneWidget);
    expect(find.text('Create storage'), findsNothing);
    expect(find.text(_createBodyOriginal), findsOneWidget);
    expect(find.text(_createBodyLinked), findsNothing);
  });

  testWidgets('unlock locked view and emergency form render in French', (
    tester,
  ) async {
    await _pump(tester, const ServerUnlockScreen(), storeExists: true);

    expect(find.text('Stockage verrouillé'), findsOneWidget);
    await tester.tap(find.text("Déverrouillage d'urgence (opérateur)"));
    await tester.pumpAndSettle();
    expect(find.text("Masquer le déverrouillage d'urgence"), findsOneWidget);
    expect(find.text('Mot de passe de stockage'), findsOneWidget);
    expect(find.text('Déverrouiller une fois'), findsOneWidget);
  });

  testWidgets('locked view switches to create form and back', (tester) async {
    await _pump(tester, const ServerUnlockScreen(), storeExists: true);

    expect(find.text('Stockage verrouillé'), findsOneWidget);
    await tester.tap(find.text('Première fois ici ? Créer le stockage'));
    await tester.pumpAndSettle();
    expect(find.text('Créer le stockage chiffré'), findsOneWidget);
    expect(find.text('Stockage verrouillé'), findsNothing);

    expect(find.text(_createBodyOriginal), findsNothing);
    expect(find.text(_createBodyLinked), findsOneWidget);

    await tester.tap(find.text("J'ai déjà un stockage"));
    await tester.pumpAndSettle();
    expect(find.text('Stockage verrouillé'), findsOneWidget);
    expect(find.text('Créer le stockage chiffré'), findsNothing);
  });

  testWidgets('create form without stored data offers the unlock form', (
    tester,
  ) async {
    await _pump(tester, const ServerUnlockScreen());

    expect(find.text('Créer le stockage chiffré'), findsOneWidget);
    await tester.tap(find.text("J'ai déjà un stockage"));
    await tester.pumpAndSettle();
    expect(find.text('Stockage verrouillé'), findsOneWidget);
    expect(find.text('Créer le stockage chiffré'), findsNothing);
  });
}
