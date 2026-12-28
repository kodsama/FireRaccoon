import 'package:fireraccoon/models/people_models.dart';
import 'package:fireraccoon/providers/people_providers.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon/screens/login_screen.dart';
import 'package:fireraccoon/utils/app_feedback.dart';
import 'package:fireraccoon/widgets/people_settings_section.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/dialog_test_helpers.dart';
import '../helpers/fake_biometric_auth.dart';
import '../helpers/localized_test_app.dart';
import '../helpers/screen_test_app.dart';

final _ada = Person(
  id: 'p1',
  name: 'Ada',
  colorValue: 0xFF1565C0,
  createdAtIso: '2026-01-01T00:00:00.000Z',
  passwordHash: 'hash',
  salt: 'salt',
);

class _OnePerson extends PeopleNotifier {
  _OnePerson(
    this._person,
    FakeBiometricAuth biometrics, {
    required this.signedIn,
  }) : super(storage: const FlutterSecureStorage(), biometricAuth: biometrics);

  final Person _person;
  final bool signedIn;

  @override
  PeopleState build() => PeopleState(
    config: AccountOwnershipConfig(people: [_person]),
    requirePasswordLogin: true,
    loggedInPersonId: signedIn ? _person.id : null,
    lastSessionPersonId: _person.id,
    isHydrated: true,
  );
}

Future<void> _pump(
  WidgetTester tester, {
  required Widget child,
  required Person person,
  required FakeBiometricAuth biometrics,
  required bool signedIn,
}) async {
  configureLargeScreen(tester);
  addTearDown(tester.view.resetPhysicalSize);
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        peopleProvider.overrideWith(
          () => _OnePerson(person, biometrics, signedIn: signedIn),
        ),
      ],
      child: buildLocalizedTestApp(child: child),
    ),
  );
  await settleIgnoringOverflow(tester);
}

void main() {
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    dismissToast();
  });

  testWidgets('a switch that cannot be turned on says why', (tester) async {
    await _pump(
      tester,
      child: const SingleChildScrollView(child: PeopleSettingsSection()),
      person: _ada,
      biometrics: FakeBiometricAuth(available: false),
      signedIn: true,
    );
    final biometricSwitch = find.widgetWithText(
      SwitchListTile,
      'Unlock with biometrics',
    );
    if (biometricSwitch.evaluate().isEmpty) {
      await tester.tap(find.byType(ExpansionTile).first);
      await settleIgnoringOverflow(tester);
    }

    await tester.tap(biometricSwitch);
    await settleIgnoringOverflow(tester);

    // It used to slide back without a word on a machine with no reader.
    expect(
      find.text('Biometric unlock was cancelled or failed.'),
      findsOneWidget,
    );
  });

  testWidgets('Linux waits to be asked before it waits for a finger', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    final biometrics = FakeBiometricAuth(authenticateResult: false);
    await _pump(
      tester,
      child: const LoginScreen(),
      person: _ada.copyWith(biometricsEnabled: true),
      biometrics: biometrics,
      signedIn: false,
    );

    // The password field is shut while the reader is waited on, and there is
    // no system prompt to cancel, so opening the app must not start it.
    expect(biometrics.authenticateCalls, 0);

    await tester.tap(find.text('Unlock with biometrics'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(biometrics.authenticateCalls, 1);
    expect(find.text('Touch the fingerprint reader'), findsOneWidget);
    await settleIgnoringOverflow(tester);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('elsewhere the system prompt comes up on its own', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    final biometrics = FakeBiometricAuth(authenticateResult: false);
    await _pump(
      tester,
      child: const LoginScreen(),
      person: _ada.copyWith(biometricsEnabled: true),
      biometrics: biometrics,
      signedIn: false,
    );

    expect(biometrics.authenticateCalls, 1);
    expect(find.text('Touch the fingerprint reader'), findsNothing);
    debugDefaultTargetPlatformOverride = null;
  });
}
