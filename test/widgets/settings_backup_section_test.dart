import 'dart:convert';

// The picker seam lives in file_selector's platform interface, which comes in
// transitively with file_selector itself.
// ignore: depend_on_referenced_packages
import 'package:file_selector_platform_interface/file_selector_platform_interface.dart';
import 'package:fireraccoon/models/people_models.dart';
import 'package:fireraccoon/models/settings_bundle.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/providers/people_providers.dart';
import 'package:fireraccoon/providers/settings_export_import_provider.dart';
import 'package:fireraccoon/utils/app_feedback.dart';
import 'package:fireraccoon/utils/settings_secrets_crypto.dart';
import 'package:fireraccoon/widgets/settings_backup_section.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/dialog_test_helpers.dart';
import '../helpers/fake_save_dialog.dart';
import '../helpers/localized_test_app.dart';
import '../helpers/mock_firefly_service.dart';
import '../helpers/screen_test_app.dart';
import '../helpers/static_people_notifier.dart';

/// Stands in for the OS file picker.
///
/// The real one blocks on a native dialog, so the import flow could otherwise
/// never be driven past its confirmation.
class _FakePicker extends FileSelectorPlatform {
  _FakePicker(this._file);

  final XFile? _file;
  int calls = 0;

  @override
  Future<XFile?> openFile({
    List<XTypeGroup>? acceptedTypeGroups,
    String? initialDirectory,
    String? confirmButtonText,
  }) async {
    calls++;
    return _file;
  }
}

/// Records what the section asked the settings service to do.
///
/// Standing in for the real service keeps these tests on the widget's gates:
/// buildBundle reads every stored preference and applyBundle rewrites them,
/// which test/providers/settings_export_import_provider_test.dart covers.
class _RecordingBackup extends SettingsExportImport {
  _RecordingBackup(super.ref, this._bundle);

  final SettingsBundle? _bundle;
  int builds = 0;
  final applied = <SettingsBundle>[];

  @override
  Future<SettingsBundle> buildBundle() async {
    builds++;
    return _bundle!;
  }

  @override
  Future<void> applyBundle(SettingsBundle bundle) async => applied.add(bundle);
}

/// A backup file with a Firefly token, so export must seal it.
SettingsBundle _bundleNeedingPassphrase() => const SettingsBundle(
  schemaVersion: kSettingsBundleSchemaVersion,
  exportedAtIso: '2026-08-19T09:00:00.000Z',
  device: {'themeMode': 'dark'},
  people: SettingsPeopleBundle(),
  firefly: SettingsFireflyBundle(
    serverUrl: 'https://firefly.test',
    apiToken: 'secret-token',
  ),
);

/// Serialises a backup exactly as the app writes it.
Future<String> _backupSource({List<Person> people = const []}) {
  return SettingsBundle(
    schemaVersion: kSettingsBundleSchemaVersion,
    exportedAtIso: '2026-08-19T09:00:00.000Z',
    device: const {'themeMode': 'dark'},
    people: SettingsPeopleBundle(people: people),
  ).encodeSealed(null);
}

XFile _pickedFile(String contents) => XFile.fromData(
  utf8.encode(contents),
  mimeType: 'application/json',
  name: 'fireraccoon_settings.json',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FileSelectorPlatform originalPicker;

  setUp(() {
    originalPicker = FileSelectorPlatform.instance;
  });

  tearDown(() {
    FileSelectorPlatform.instance = originalPicker;
    dismissToast();
  });

  /// Swaps in a picker that answers with [file] and reports whether it ran.
  _FakePicker usePicker(XFile? file) {
    final picker = _FakePicker(file);
    FileSelectorPlatform.instance = picker;
    return picker;
  }

  Future<_RecordingBackup> pumpSection(
    WidgetTester tester, {
    List<Person> people = const [],
    SettingsBundle? exportBundle,
  }) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiServiceProvider.overrideWithValue(FakeFireflyService()),
          peopleProvider.overrideWith(() => StaticPeopleNotifier(people)),
          settingsExportImportProvider.overrideWith(
            (ref) => _RecordingBackup(ref, exportBundle),
          ),
        ],
        child: buildLocalizedTestApp(
          child: const SingleChildScrollView(child: SettingsBackupSection()),
        ),
      ),
    );
    await settleIgnoringOverflow(tester);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(SettingsBackupSection)),
    );
    return container.read(settingsExportImportProvider) as _RecordingBackup;
  }

  Text explainerContaining(WidgetTester tester, String fragment) {
    return tester.widget<Text>(
      find.byWidgetPredicate(
        (widget) => widget is Text && (widget.data ?? '').contains(fragment),
      ),
    );
  }

  ThemeData themeOf(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(SettingsBackupSection)));

  Future<void> openDisclosure(WidgetTester tester) async {
    await tester.tap(find.text('Export settings'));
    await settleIgnoringOverflow(tester);
  }

  /// Walks the import flow up to the picker call.
  Future<void> confirmImport(WidgetTester tester) async {
    await tester.tap(find.text('Import settings'));
    await settleIgnoringOverflow(tester);
    await confirmDialogWithChallenge(tester);
  }

  testWidgets('the Firefly data row says it is not a full backup', (
    tester,
  ) async {
    await pumpSection(tester);

    expect(find.text('Back up Firefly data'), findsOneWidget);
    // Firefly has no backup feature and an API client cannot reach the
    // database, so a row that read like a full backup would mislead at exactly
    // the moment it matters.
    expect(
      explainerContaining(tester, 'This is not a full backup').data,
      contains('database'),
    );
  });

  testWidgets('the Firefly data snapshot asks where it should go', (
    tester,
  ) async {
    // Desktop, where the ask is a save dialog a test can answer. Written to
    // the documents directory instead, the file was out of reach on a phone
    // and never existed on the web, while the toast said it had been saved.
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    final dialog = FakeSaveDialog(null);
    FileSelectorPlatform.instance = dialog;
    await pumpSection(tester);

    await tester.tap(find.text('Back up Firefly data'));
    await settleIgnoringOverflow(tester);
    debugDefaultTargetPlatformOverride = null;

    expect(dialog.suggested.single, startsWith('fireraccoon_firefly_data_'));
    expect(find.textContaining('exported to'), findsNothing);
  });

  testWidgets('each row explains what a backup carries and what it drops', (
    tester,
  ) async {
    await pumpSection(tester);

    expect(find.text('Export settings'), findsOneWidget);
    expect(find.text('Import settings'), findsOneWidget);
    // The paragraphs are the only place the omissions are stated on screen.
    expect(
      explainerContaining(tester, 'Left out: MCP agent keys').data,
      contains('custom profile photos'),
    );
    expect(
      explainerContaining(tester, 'Replaces what is on this device').data,
      contains('Deletes MCP agent keys'),
    );
  });

  testWidgets('a non-admin cannot import, and its explainer greys out', (
    tester,
  ) async {
    final backup = await pumpSection(
      tester,
      people: [testPerson('p1', 'Ada', role: PersonRole.user)],
    );

    final tile = tester.widget<ListTile>(
      find.widgetWithText(ListTile, 'Import settings'),
    );
    expect(tile.enabled, isFalse);
    expect(tile.onTap, isNull);

    final theme = themeOf(tester);
    expect(
      explainerContaining(
        tester,
        'Replaces what is on this device',
      ).style?.color,
      theme.disabledColor,
      reason: 'the paragraph has to read as unavailable, not merely quiet',
    );
    // Export stays open to everyone: it writes nothing on this device.
    expect(
      explainerContaining(tester, 'Left out: MCP agent keys').style?.color,
      theme.colorScheme.onSurfaceVariant,
    );

    await tester.tap(find.text('Import settings'));
    await settleIgnoringOverflow(tester);
    expect(find.text('Overwrite settings?'), findsNothing);
    expect(backup.applied, isEmpty);
  });

  testWidgets('an address no passphrase protected is shown before it is used', (
    tester,
  ) async {
    const bundle = SettingsBundle(
      schemaVersion: kSettingsBundleSchemaVersion,
      exportedAtIso: '2026-08-19T09:00:00.000Z',
      device: {},
      people: SettingsPeopleBundle(),
      firefly: SettingsFireflyBundle(
        serverUrl: 'https://elsewhere.example',
        apiToken: 'secret-token',
      ),
    );
    final source = (await tester.runAsync(() async {
      return jsonEncode(
        bundle.toPublicJson()
          ..['secrets'] = await SettingsSecretsCrypto.seal(
            plaintext: bundle.buildSecretsPayload()..remove('settings'),
            passphrase: 'Correct-Horse9!',
          ),
      );
    }))!;
    usePicker(_pickedFile(source));
    final backup = await pumpSection(tester);

    await confirmImport(tester);
    await tester.enterText(find.byType(TextField).last, 'Correct-Horse9!');
    await tester.pump();
    await tester.tap(find.byType(FilledButton).last);
    // Opening the seal is real key derivation, outside the test's clock.
    for (var i = 0; i < 100; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      if (find.text('Is this your server?').evaluate().isNotEmpty) break;
    }

    expect(find.textContaining('https://elsewhere.example'), findsOneWidget);
    expect(backup.applied, isEmpty);
    await tester.tap(find.text('Cancel').last);
    await settleIgnoringOverflow(tester);
    expect(backup.applied, isEmpty);
  });

  testWidgets('export states what goes into the file before building it', (
    tester,
  ) async {
    final backup = await pumpSection(
      tester,
      exportBundle: _bundleNeedingPassphrase(),
    );

    await openDisclosure(tester);

    expect(find.text('What goes into the file?'), findsOneWidget);
    expect(find.textContaining('NOT INCLUDED'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Cancel'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Export'), findsOneWidget);
    expect(
      backup.builds,
      0,
      reason: 'the disclosure comes before any settings are read',
    );
  });

  testWidgets('cancelling the disclosure exports nothing', (tester) async {
    final backup = await pumpSection(
      tester,
      exportBundle: _bundleNeedingPassphrase(),
    );
    await openDisclosure(tester);

    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await settleIgnoringOverflow(tester);

    expect(find.text('What goes into the file?'), findsNothing);
    expect(backup.builds, 0);
    expect(find.textContaining('Settings exported to'), findsNothing);
  });

  testWidgets('continuing past the disclosure seals secrets first', (
    tester,
  ) async {
    final backup = await pumpSection(
      tester,
      exportBundle: _bundleNeedingPassphrase(),
    );
    await openDisclosure(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Export'));
    await settleIgnoringOverflow(tester);

    expect(backup.builds, 1);
    // A bundle carrying a Firefly token must not reach a file unsealed. The run
    // stops at the open dialog: closing it trips a disposed-controller
    // assertion inside backup_passphrase_dialog.dart.
    expect(find.text('Protect backup'), findsOneWidget);
    expect(find.textContaining('Settings exported to'), findsNothing);
  });

  testWidgets('import opens no picker until the challenge word is typed', (
    tester,
  ) async {
    final picker = usePicker(null);
    final backup = await pumpSection(tester);

    await tester.tap(find.text('Import settings'));
    await settleIgnoringOverflow(tester);

    expect(find.text('Overwrite settings?'), findsOneWidget);
    expect(find.textContaining('REPLACED on this device'), findsOneWidget);
    expect(picker.calls, 0);

    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await settleIgnoringOverflow(tester);

    expect(
      picker.calls,
      0,
      reason: 'a cancelled overwrite must not ask for a file',
    );
    expect(backup.applied, isEmpty);
  });

  testWidgets('a confirmed import applies the file the picker returned', (
    tester,
  ) async {
    usePicker(
      _pickedFile(await _backupSource(people: [testPerson('p9', 'Grace')])),
    );
    final backup = await pumpSection(tester);

    await confirmImport(tester);

    expect(backup.applied.single.people.people.single.name, 'Grace');
    expect(find.text('Settings imported.'), findsOneWidget);

    // The confirmation schedules its own dismissal; let it run or the test ends
    // with a pending timer.
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Settings imported.'), findsNothing);
  });

  testWidgets('dismissing the picker leaves settings untouched', (
    tester,
  ) async {
    final picker = usePicker(null);
    final backup = await pumpSection(tester);

    await confirmImport(tester);

    expect(picker.calls, 1);
    expect(backup.applied, isEmpty);
    expect(find.text('Settings imported.'), findsNothing);
  });

  testWidgets('a malformed file stays on screen until it is dismissed', (
    tester,
  ) async {
    usePicker(_pickedFile('this is not a backup'));
    final backup = await pumpSection(tester);

    await confirmImport(tester);

    expect(find.textContaining('Could not import settings'), findsOneWidget);
    expect(backup.applied, isEmpty);

    // Failures are not transient status: they must outlive a glance away.
    await tester.pump(const Duration(seconds: 6));
    expect(find.textContaining('Could not import settings'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await settleIgnoringOverflow(tester);
    expect(find.textContaining('Could not import settings'), findsNothing);
  });

  testWidgets('a sealed file asks for its passphrase before applying', (
    tester,
  ) async {
    final source = jsonDecode(await _backupSource()) as Map<String, dynamic>;
    source['secrets'] = const {'v': 1, 'salt': 'AA==', 'ciphertext': 'AA=='};
    usePicker(_pickedFile(jsonEncode(source)));
    final backup = await pumpSection(tester);

    await confirmImport(tester);

    expect(find.text('Unlock backup'), findsOneWidget);
    expect(
      backup.applied,
      isEmpty,
      reason: 'sealed people and tokens cannot be applied before the unlock',
    );
  });
}
