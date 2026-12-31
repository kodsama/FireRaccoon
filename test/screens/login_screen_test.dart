import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:fireraccoon/deployment/deployment_providers.dart';
import 'package:fireraccoon/deployment/fireraccoon_mode.dart';
import 'package:fireraccoon/providers/server_session_provider.dart';
import 'package:fireraccoon/store/remote_server_client.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:fireraccoon/l10n/app_localizations.dart';
import 'package:fireraccoon/models/people_models.dart';
import 'package:fireraccoon/providers/people_providers.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon/screens/login_screen.dart';
import 'package:fireraccoon/theme/app_colors.dart';
import 'package:fireraccoon/theme/app_theme.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_biometric_auth.dart';
import '../helpers/password_cost.dart';
import '../helpers/static_people_notifier.dart';

class _FixedPeopleNotifier extends PeopleNotifier {
  _FixedPeopleNotifier(
    this._people, {
    required this.requirePassword,
    this.unread = false,
  }) : super(
         storage: const FlutterSecureStorage(),
         biometricAuth: FakeBiometricAuth(available: false),
         pbkdf2Iterations: kTestPbkdf2Iterations,
       );

  final List<Person> _people;
  final bool requirePassword;
  final bool unread;
  var retries = 0;

  @override
  Future<void> retryPasswords() async => retries++;

  @override
  PeopleState build() => PeopleState(
    passwordsUnread: unread,
    config: AccountOwnershipConfig(people: _people),
    requirePasswordLogin: requirePassword,
    isHydrated: true,
  );
}

class _RefusingServerSession extends ServerSessionNotifier {
  _RefusingServerSession(this.error);

  final Object error;

  @override
  Future<ServerSession?> build() async => null;

  @override
  Future<void> login({required String name, required String password}) async =>
      throw error;
}

Future<void> _pump(
  WidgetTester tester, {
  required List<Person> people,
  required bool requirePassword,
  List<Override> extraOverrides = const [],
  _FixedPeopleNotifier? notifier,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = const Size(900, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        peopleProvider.overrideWith(
          () =>
              notifier ??
              _FixedPeopleNotifier(people, requirePassword: requirePassword),
        ),
        ...extraOverrides,
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.buildTheme(false, AppAccent.green),
        home: const Scaffold(body: LoginScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Login verifies the password on an isolate. Its reply arrives on the real
/// event loop, which testWidgets' fake-async zone never runs, so the wait is
/// driven through runAsync.
Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 500 && finder.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
}

Future<List<Person>> _peopleWithPassword() async {
  final hashed = await hashTestPassword('Correct-Horse9!');
  return [
    Person(
      id: 'p1',
      name: 'Alex',
      colorValue: 0xFF3B82F6,
      role: PersonRole.admin,
      createdAtIso: '2026-01-01T00:00:00.000Z',
      passwordHash: hashed.hash,
      salt: hashed.salt,
    ),
    testPerson('p2', 'Sam'),
  ];
}

void main() {
  const switchLabel = 'Sign in with a password instead';
  const backLabel = 'Back to profiles';

  // Hashing runs an isolate, which never completes inside testWidgets'
  // fake-async zone, so it is awaited here instead.
  late List<Person> passwordPeople;
  setUpAll(() async {
    passwordPeople = await _peopleWithPassword();
  });

  testWidgets('picker switches to the password form and back', (tester) async {
    final people = passwordPeople;
    await _pump(tester, people: people, requirePassword: false);

    expect(find.text('Alex'), findsOneWidget);
    expect(find.text(backLabel), findsNothing);
    expect(find.byType(TextField), findsNothing);

    await tester.tap(find.text(switchLabel));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.text(backLabel), findsOneWidget);
    expect(find.text('Alex'), findsNothing);
    expect(find.text(switchLabel), findsNothing);

    await tester.tap(find.text(backLabel));
    await tester.pumpAndSettle();

    expect(find.text('Alex'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.text(switchLabel), findsOneWidget);
  });

  testWidgets(
    'password form still rejects a wrong password for a password holder',
    (tester) async {
      final people = passwordPeople;
      await _pump(tester, people: people, requirePassword: false);

      await tester.tap(find.text(switchLabel));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(0), 'Alex');
      await tester.enterText(find.byType(TextField).at(1), 'wrong-password');
      await tester.tap(find.text('Log in'));
      await _waitFor(tester, find.text('Incorrect name or password.'));

      expect(find.text('Incorrect name or password.'), findsOneWidget);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(LoginScreen)),
      );
      expect(container.read(peopleProvider).loggedInPersonId, isNull);
    },
  );

  testWidgets('password required hides the picker and the back link', (
    tester,
  ) async {
    final people = passwordPeople;
    await _pump(tester, people: people, requirePassword: true);

    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.text('Alex'), findsNothing);
    expect(find.text('Sam'), findsNothing);
    expect(find.text(switchLabel), findsNothing);
    expect(find.text(backLabel), findsNothing);
  });

  testWidgets(
    'password required still rejects a wrong password for a password holder',
    (tester) async {
      final people = passwordPeople;
      await _pump(tester, people: people, requirePassword: true);

      await tester.enterText(find.byType(TextField).at(0), 'Alex');
      await tester.enterText(find.byType(TextField).at(1), 'wrong-password');
      await tester.tap(find.text('Log in'));
      await _waitFor(tester, find.text('Incorrect name or password.'));

      expect(find.text('Incorrect name or password.'), findsOneWidget);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(LoginScreen)),
      );
      expect(container.read(peopleProvider).loggedInPersonId, isNull);
    },
  );

  testWidgets('only a refusal reads as a wrong password', (tester) async {
    for (final (error, message) in [
      (
        RemoteServerException(message: 'Unauthorized', statusCode: 401),
        'Incorrect name or password.',
      ),
      (
        RemoteServerException(message: 'Too many attempts', statusCode: 429),
        'Too many attempts',
      ),
      (TimeoutException('no answer'), 'Could not reach that server.'),
    ]) {
      await _pump(
        tester,
        people: passwordPeople,
        requirePassword: true,
        extraOverrides: [
          deploymentConfigProvider.overrideWithValue(
            const DeploymentConfig(
              mode: FireraccoonMode.server,
              apiBase: 'http://example.test',
            ),
          ),
          serverSessionProvider.overrideWith(
            () => _RefusingServerSession(error),
          ),
        ],
      );
      await tester.enterText(find.byType(TextField).first, 'Alex');
      await tester.enterText(find.byType(TextField).last, 'whatever');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(find.textContaining(message), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('switching back clears a typed password', (tester) async {
    final people = passwordPeople;
    await _pump(tester, people: people, requirePassword: false);

    await tester.tap(find.text(switchLabel));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), 'typed-secret');
    await tester.tap(find.text(backLabel));
    await tester.pumpAndSettle();
    await tester.tap(find.text(switchLabel));
    await tester.pumpAndSettle();

    final password = tester.widget<EditableText>(
      find.descendant(
        of: find.byType(TextField).at(1),
        matching: find.byType(EditableText),
      ),
    );
    expect(password.controller.text, isEmpty);
  });

  testWidgets('says when the passwords could not be read, and tries again', (
    tester,
  ) async {
    final notifier = _FixedPeopleNotifier(
      [testPerson('p1', 'Alex')],
      requirePassword: true,
      unread: true,
    );
    await _pump(
      tester,
      people: const [],
      requirePassword: true,
      notifier: notifier,
    );
    expect(find.textContaining('could not be read'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(notifier.retries, 1);
  });
}
