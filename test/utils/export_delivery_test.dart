import 'dart:io';

// The save-dialog seam lives in file_selector's platform interface, which
// comes in transitively with file_selector itself.
// ignore: depend_on_referenced_packages
import 'package:file_selector_platform_interface/file_selector_platform_interface.dart';
import 'package:fireraccoon/utils/export_delivery.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
// The share sheet's seam, which comes in with share_plus itself.
// ignore: depend_on_referenced_packages
import 'package:share_plus_platform_interface/share_plus_platform_interface.dart';

import '../helpers/fake_save_dialog.dart';

class _FakeShareSheet extends SharePlatform {
  ShareResultStatus status = ShareResultStatus.success;
  final shared = <ShareParams>[];

  @override
  Future<ShareResult> share(ShareParams params) async {
    shared.add(params);
    return ShareResult('', status);
  }
}

void main() {
  late FileSelectorPlatform original;
  late Directory temp;

  setUp(() {
    original = FileSelectorPlatform.instance;
    temp = Directory.systemTemp.createTempSync('fireraccoon_export_test');
    // The share sheet on macOS is NSSharingServicePicker: it lists apps to
    // send a file to and has no save-to-disk service, so an export asked for
    // an application and never offered a folder. Windows and Linux the same.
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
  });

  tearDown(() {
    FileSelectorPlatform.instance = original;
    debugDefaultTargetPlatformOverride = null;
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  test('a desktop export is written where the person chose', () async {
    final dialog = FakeSaveDialog(temp.path);
    FileSelectorPlatform.instance = dialog;

    final path = await deliverExportFile(
      fileName: 'fireraccoon_settings_20260910.json',
      contents: '{"hello":"world"}',
    );

    expect(path, '${temp.path}/fireraccoon_settings_20260910.json');
    expect(File(path!).readAsStringSync(), '{"hello":"world"}');
    // The name is offered, so the dialog opens on something sensible.
    expect(dialog.suggested, ['fireraccoon_settings_20260910.json']);
  });

  group('on a phone', () {
    final sheet = _FakeShareSheet();

    setUp(() {
      // SharePlus.instance keeps the platform it first saw, so there is one.
      SharePlatform.instance = sheet;
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      sheet.shared.clear();
    });

    Future<String?> export() =>
        deliverExportFile(fileName: 'fireraccoon_history.json', contents: '{}');

    test('a shared export is named, not located', () async {
      sheet.status = ShareResultStatus.success;

      expect(await export(), 'fireraccoon_history.json');
      expect(sheet.shared.single.fileNameOverrides, [
        'fireraccoon_history.json',
      ]);
      expect(await sheet.shared.single.files!.single.readAsString(), '{}');
    });

    test('closing the share sheet is not an export', () async {
      sheet.status = ShareResultStatus.dismissed;

      expect(await export(), isNull);
    });

    test('a platform that cannot tell is taken at its word', () async {
      sheet.status = ShareResultStatus.unavailable;

      expect(await export(), 'fireraccoon_history.json');
    });
  });

  test('dismissing the dialog writes nothing and says so', () async {
    FileSelectorPlatform.instance = FakeSaveDialog(null);

    final path = await deliverExportFile(
      fileName: 'fireraccoon_settings_20260910.json',
      contents: '{"hello":"world"}',
    );

    // Null rather than a path, so a caller does not report an export that
    // never happened.
    expect(path, isNull);
    expect(temp.listSync(), isEmpty);
  });
}
