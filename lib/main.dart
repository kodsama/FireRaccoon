// coverage:ignore-file — app bootstrap shell
import 'dart:ui';

import 'package:desktop_webview_window/desktop_webview_window.dart'
    show runWebViewTitleBarWidget;
import 'package:material_ui/material_ui.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'deployment/deployment_providers.dart';
import 'l10n/app_localizations.dart';
import 'providers/locale_provider.dart';
import 'providers/mcp_provider.dart';
import 'providers/server_session_provider.dart';
import 'providers/theme_provider.dart';
import 'router/app_router.dart';
import 'providers/backup_providers.dart';
import 'services/mcp_service.dart';
import 'utils/backup_directory.dart';
import 'utils/system_region.dart';
import 'store/legacy_rename_migration.dart';
import 'store/legacy_support_directory.dart';
import 'store/secure_storage.dart';
import 'theme/app_theme.dart';
import 'widgets/app_text_scale.dart';

Future<void> main(List<String> args) async {
  // On Windows and Linux a sign-in window draws its title bar with a second
  // engine, which starts here as well. Unanswered, it booted the whole app
  // again inside that strip, MCP server included.
  if (runWebViewTitleBarWidget(args)) return;
  WidgetsFlutterBinding.ensureInitialized();
  _configureLogging();
  // Dates can be written in a locale the interface is not translated into, and
  // flutter_localizations only loads symbols for the languages it ships. Asking
  // DateFormat for one it has never seen throws, so they are all loaded here.
  await initializeDateFormatting();
  final prefs = await SharedPreferences.getInstance();
  await _recoverSettingsFromBeforeTheRename(prefs);
  final deployment = await loadDeploymentConfig();
  // One keychain trip before anything hydrates. Each provider reads its own
  // secrets, and on macOS an unprimed read is a separate keychain access and so
  // a separate password prompt.
  await appSecureStorage.prime();
  // Resolved here rather than lazily: the path comes from a platform channel,
  // and the MCP server hands it to its isolate at spawn, which cannot wait.
  final backupsDirectory = await resolveBackupsDirectory();
  final systemRegion = await resolveSystemRegion();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        deploymentConfigProvider.overrideWithValue(deployment),
        backupsDirectoryProvider.overrideWithValue(backupsDirectory),
        systemRegionProvider.overrideWithValue(systemRegion),
      ],
      child: const FireRaccoonApp(),
    ),
  );
}

/// Recovers what an install from before the raccoon spelling was corrected
/// left behind, before anything reads a preference.
///
/// The directory is read once and then recorded, because a file the person
/// deleted on purpose coming back is the one step this cannot undo. The keys
/// carry no such flag: adopting one drops the old copy, so there is nothing
/// left to adopt twice.
Future<void> _recoverSettingsFromBeforeTheRename(
  SharedPreferences prefs,
) async {
  final log = AppLogger.scoped('app.startup');
  final keys = await adoptLegacyRenamedPreferences(prefs);
  if (keys.isNotEmpty) {
    log.info('Recovered ${keys.length} setting(s) from before the rename');
  }
  if (prefs.getBool(kLegacySupportAdoptedKey) ?? false) return;
  try {
    final files = await adoptLegacySupportDirectory();
    if (files.isNotEmpty) {
      log.info('Recovered ${files.length} file(s) from before the rename');
    }
  } on Object catch (error, stackTrace) {
    // A sandboxed build cannot reach the old directory at all. Nothing is
    // lost by failing here, but a silent failure would look like an empty
    // history rather than an unreadable one.
    log.warning('Could not read the pre-rename directory', error, stackTrace);
  }
  await prefs.setBool(kLegacySupportAdoptedKey, true);
}

void _configureLogging() {
  const envLogLevel = String.fromEnvironment('LOG_LEVEL');
  final level = AppLogger.parseLevel(envLogLevel.isEmpty ? null : envLogLevel);
  // Bearer tokens are pattern-redacted by AppLogger; no static secret list
  // is needed now that credentials never pass through build-time config.
  AppLogger.configure(minLevel: level, secrets: const []);
  final startupLog = AppLogger.scoped('app.startup');

  FlutterError.onError = (details) {
    startupLog.severe(
      'Uncaught Flutter framework error: ${details.exceptionAsString()}',
      details.exception,
      details.stack,
    );
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    startupLog.shout('Uncaught platform error', error, stack);
    return true;
  };
  const fromDefine = String.fromEnvironment('FIRERACCOON_MODE');
  startupLog.info(
    'Logging configured at level ${level.name}; '
    'FIRERACCOON_MODE=${fromDefine.isEmpty ? 'local (default)' : fromDefine}',
  );
}

class FireRaccoonApp extends ConsumerWidget {
  const FireRaccoonApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deployment = ref.watch(deploymentConfigProvider);
    if (deployment.isServer) {
      ref.watch(serverSessionProvider);
    }
    final router = ref.watch(routerProvider);
    final themeSettings = ref.watch(themeProvider);
    final appLocale = ref.watch(localeProvider);
    if (mcpServerSupported) {
      ref.watch(mcpServiceProvider);
    }

    return MaterialApp.router(
      title: 'FireRaccoon',
      locale: appLocale.locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocale.supported,
      themeMode: themeSettings.themeMode,
      theme: AppTheme.buildFromSettings(
        isDark: false,
        palette: themeSettings.effectivePalette,
        accentType: themeSettings.effectiveAccent,
      ),
      darkTheme: AppTheme.buildFromSettings(
        isDark: true,
        palette: themeSettings.effectivePalette,
        accentType: themeSettings.effectiveAccent,
      ),
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      builder: (context, child) => AppTextScale(
        size: themeSettings.textSize,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
