import 'package:fireraccoon/utils/file_type_groups.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every file picker filter carries what each platform reads', () {
    // iOS throws on a group without uniform type identifiers, so a filter
    // written with extensions alone leaves the button dead there and working
    // everywhere it is likely to be tried first.
    for (final group in [
      kJsonFiles,
      kCsvFiles,
      kBankExportFiles,
      kImageFiles,
      kZipFiles,
    ]) {
      expect(group.uniformTypeIdentifiers, isNotEmpty, reason: group.label);
      expect(group.mimeTypes, isNotEmpty, reason: group.label);
      expect(group.extensions, isNotEmpty, reason: group.label);
    }
  });
}
