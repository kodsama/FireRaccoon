import 'dart:convert';
import 'dart:io';

import 'package:fireraccoon/providers/locale_provider.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final languages = {
    for (final locale in AppLocale.supported) locale.languageCode,
  };
  String read(String path) => File(path).readAsStringSync();

  for (final platform in ['ios', 'macos']) {
    test('$platform offers every language the app speaks', () {
      final array = RegExp(
        r'<key>CFBundleLocalizations</key>\s*<array>(.*?)</array>',
        dotAll: true,
      ).firstMatch(read('$platform/Runner/Info.plist'));

      expect({
        for (final entry in RegExp(
          '<string>(.*?)</string>',
        ).allMatches(array?.group(1) ?? ''))
          entry.group(1),
      }, languages);
    });
  }

  test('Android offers every language the app speaks', () {
    expect(
      read('android/app/src/main/AndroidManifest.xml'),
      contains('android:localeConfig="@xml/locales_config"'),
    );
    expect({
      for (final entry in RegExp(
        '<locale android:name="(.*?)"',
      ).allMatches(read('android/app/src/main/res/xml/locales_config.xml')))
        entry.group(1),
    }, languages);
  });

  test('the installed web app follows the device when it is turned', () {
    final manifest =
        jsonDecode(read('web/manifest.json')) as Map<String, dynamic>;

    expect(manifest['orientation'], 'any');
  });

  group('language', () {
    Future<String> languageFor({
      required String system,
      Map<String, Object> stored = const {},
    }) async {
      SharedPreferences.setMockInitialValues(stored);
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(
            await SharedPreferences.getInstance(),
          ),
          systemLanguageProvider.overrideWithValue(system),
        ],
      );
      addTearDown(container.dispose);
      return container.read(localeProvider).languageCode;
    }

    test('follows the system until one is chosen', () async {
      expect(await languageFor(system: 'sv'), 'sv');
      expect(await languageFor(system: 'de'), 'en');
      expect(await languageFor(system: 'sv', stored: {'locale': 'ja'}), 'ja');
    });
  });
}
