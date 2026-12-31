import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fireraccoon/main.dart';
import 'package:fireraccoon/providers/auto_lock_provider.dart';
import 'package:fireraccoon/providers/people_providers.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon/screens/app_shell.dart';
import 'package:fireraccoon/screens/login_screen.dart';

import 'helpers/static_people_notifier.dart';

/// Minimal boot smoke — full device integration_test is optional in CI.
void main() {
  testWidgets('smoke: app boots to MaterialApp shell', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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
    expect(tester.takeException(), isNull);
  });

  testWidgets('an app left alone locks, open dialogs and all', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          peopleProvider.overrideWith(_PasswordPeople.new),
        ],
        child: const FireRaccoonApp(),
      ),
    );
    await tester.pumpAndSettle();
    showDialog<void>(
      context: tester.element(find.byType(AppShell)),
      builder: (_) => const Text('A balance'),
    ).ignore();
    await tester.pumpAndSettle();
    expect(find.text('A balance'), findsOneWidget);

    await tester.pump(kAutoLockAfter);
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('A balance'), findsNothing);
  });
}

class _PasswordPeople extends StaticPeopleNotifier {
  _PasswordPeople() : super([testPerson('1', 'Anna')]);

  @override
  PeopleState build() => super.build().copyWith(requirePasswordLogin: true);
}
