import 'package:fireraccoon/l10n/app_localizations.dart';
import 'package:fireraccoon/utils/file_type_groups.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every file picker filter carries what each platform reads', () {
    // iOS throws on a group without uniform type identifiers, so a filter
    // written with extensions alone leaves the button dead there and working
    // everywhere it is likely to be tried first.
    final l10n = lookupAppLocalizations(const Locale('en'));
    for (final group in [
      kJsonFiles,
      kCsvFiles,
      bankExportFiles(l10n),
      imageFiles(l10n),
      kZipFiles,
    ]) {
      expect(group.uniformTypeIdentifiers, isNotEmpty, reason: group.label);
      expect(group.mimeTypes, isNotEmpty, reason: group.label);
      expect(group.extensions, isNotEmpty, reason: group.label);
    }
  });
}
