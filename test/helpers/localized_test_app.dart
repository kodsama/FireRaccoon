import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:fireraccoon/l10n/app_localizations.dart';
import 'package:fireraccoon/theme/app_colors.dart';
import 'package:fireraccoon/theme/app_theme.dart';

/// An empty keychain that answers, unless the test brought its own.
///
/// With no plugin behind it the read never comes back inside a widget test:
/// people never finish loading, and the app stays read-only as it does in the
/// moment before launch has settled.
void answerKeychain() {
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  if (!messenger.checkMockMessageHandler(channel.name, null)) return;
  messenger.setMockMethodCallHandler(
    channel,
    (call) async => switch (call.method) {
      'readAll' => <String, String>{},
      'containsKey' => false,
      _ => null,
    },
  );
}

Widget buildLocalizedTestApp({required Widget child}) {
  answerKeychain();
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    theme: AppTheme.buildTheme(false, AppAccent.green),
    home: Scaffold(body: child),
  );
}
