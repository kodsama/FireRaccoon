import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_secure_storage/test/test_flutter_secure_storage_platform.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fireraccoon/models/people_models.dart';
import 'package:fireraccoon/providers/people_providers.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon/screens/login_screen.dart';
import 'package:fireraccoon/utils/password_policy.dart';
import 'package:fireraccoon/widgets/people_settings_section.dart';

import '../helpers/dialog_test_helpers.dart';
import '../helpers/fake_biometric_auth.dart';
import '../helpers/localized_test_app.dart';
import '../helpers/password_cost.dart';
import '../helpers/screen_test_app.dart';

const String _kPassword = 'Correct-Horse9!';

late PasswordHash _hash;
late Person _alex;
late Person _bo;

List<Override> _overrides(SharedPreferences prefs) => [
  sharedPreferencesProvider.overrideWithValue(prefs),
  peopleProvider.overrideWith(
    () => PeopleNotifier(
      storage: const FlutterSecureStorage(),
      biometricAuth: FakeBiometricAuth(),
      pbkdf2Iterations: kTestPbkdf2Iterations,
    ),
  ),
];

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(LoginScreen)));

Future<void> _pumpPicker(WidgetTester tester) async {
  configureLargeScreen(tester);
  addTearDown(tester.view.resetPhysicalSize);
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: _overrides(prefs),
      child: buildLocalizedTestApp(child: const LoginScreen()),
    ),
  );
  for (var i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 10));
    if (_container(tester).read(peopleProvider).isHydrated) break;
  }
  await settleIgnoringOverflow(tester);
}

/// Password verification hashes off-isolate, which only completes outside the
/// fake-async zone, so the tap and its await run inside runAsync.
Future<void> _submitPassword(
  WidgetTester tester,
  String password, {
  required bool accepted,
}) async {
  await tester.enterText(find.byType(TextField), password);
  await tester.runAsync(() async {
    await tester.tap(find.widgetWithText(ElevatedButton, 'Log in'));
  });
  // The check derives a key over 600k rounds on a real isolate. A fixed wait
  // passes on an idle machine and fails on a busy one, so wait for its answer.
  for (var i = 0; i < 300; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    // The dialog closes once the password is taken.
    final closed = find.textContaining('Password for').evaluate().isEmpty;
    final refused = find
        .text('Incorrect name or password.')
        .evaluate()
        .isNotEmpty;
    if (accepted ? closed : refused) break;
  }
  await settleIgnoringOverflow(tester);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    _hash = await hashTestPassword(_kPassword);
    _alex = Person(
      id: 'alex',
      name: 'Alex',
      colorValue: 0xFF3B82F6,
      role: PersonRole.admin,
      passwordHash: _hash.hash,
      salt: _hash.salt,
      createdAtIso: '2026-01-01T00:00:00.000Z',
    );
    _bo = const Person(
      id: 'bo',
      name: 'Bo',
      colorValue: 0xFF10B981,
      createdAtIso: '2026-01-01T00:00:00.000Z',
    );
  });

  setUp(() {
    FlutterSecureStoragePlatform.instance = TestFlutterSecureStoragePlatform({
      kPeopleAuthStorageKey: PeopleAuthStorage(
        byPersonId: {'alex': _alex.toAuthJson()},
      ).encode(),
    });
    SharedPreferences.setMockInitialValues({
      kPeopleConfigPreferenceKey: AccountOwnershipConfig(people: [_alex, _bo])
          .encode(),
    });
  });

  testWidgets('tapping a person with a password asks for it and a wrong one '
      'does not log in', (tester) async {
    await _pumpPicker(tester);

    await tester.tap(find.widgetWithText(ListTile, 'Alex'));
    await settleIgnoringOverflow(tester);

    expect(find.text('Password for Alex'), findsOneWidget);

    await _submitPassword(tester, 'Wrong-Horse9!', accepted: false);

    expect(find.text('Password for Alex'), findsOneWidget);
    expect(find.text('Incorrect name or password.'), findsOneWidget);
    expect(_container(tester).read(peopleProvider).loggedInPersonId, isNull);
  });

  testWidgets('the right password logs the person in', (tester) async {
    await _pumpPicker(tester);

    await tester.tap(find.widgetWithText(ListTile, 'Alex'));
    await settleIgnoringOverflow(tester);
    await _submitPassword(tester, _kPassword, accepted: true);

    expect(find.text('Password for Alex'), findsNothing);
    expect(_container(tester).read(peopleProvider).loggedInPersonId, 'alex');
  });

  testWidgets('tapping a person without a password logs them in directly', (
    tester,
  ) async {
    await _pumpPicker(tester);

    await tester.tap(find.widgetWithText(ListTile, 'Bo'));
    await settleIgnoringOverflow(tester);

    expect(find.byType(AlertDialog), findsNothing);
    expect(_container(tester).read(peopleProvider).loggedInPersonId, 'bo');
  });

  testWidgets('switch person asks a password holder and a wrong one keeps '
      'the current person', (tester) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: _overrides(prefs),
        child: buildLocalizedTestApp(child: const PeopleSettingsSection()),
      ),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(PeopleSettingsSection)),
    );
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 10));
      if (container.read(peopleProvider).isHydrated) break;
    }
    await tester.runAsync(
      () => container.read(peopleProvider.notifier).selectPerson('bo'),
    );
    await settleIgnoringOverflow(tester);

    await tester.tap(find.text('People'));
    await settleIgnoringOverflow(tester);
    await tester.tap(find.widgetWithText(ListTile, 'Switch person'));
    await settleIgnoringOverflow(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(ListTile, 'Alex'),
      ),
    );
    await settleIgnoringOverflow(tester);

    expect(find.text('Password for Alex'), findsOneWidget);

    await _submitPassword(tester, 'Wrong-Horse9!', accepted: false);

    expect(find.text('Password for Alex'), findsOneWidget);
    expect(container.read(peopleProvider).loggedInPersonId, 'bo');

    await _submitPassword(tester, _kPassword, accepted: true);

    expect(find.text('Password for Alex'), findsNothing);
    expect(container.read(peopleProvider).loggedInPersonId, 'alex');
  });
}
