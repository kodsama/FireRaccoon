// The save-dialog seam lives in file_selector's platform interface, which
// comes in transitively with file_selector itself.
// ignore: depend_on_referenced_packages
import 'package:file_selector_platform_interface/file_selector_platform_interface.dart';

/// Stands in for the OS save dialog, which blocks on a native window.
class FakeSaveDialog extends FileSelectorPlatform {
  FakeSaveDialog(this._directory);

  /// Null stands for the person dismissing the dialog.
  final String? _directory;
  final suggested = <String?>[];

  @override
  Future<FileSaveLocation?> getSaveLocation({
    List<XTypeGroup>? acceptedTypeGroups,
    SaveDialogOptions options = const SaveDialogOptions(),
  }) async {
    suggested.add(options.suggestedName);
    if (_directory == null) return null;
    return FileSaveLocation('$_directory/${options.suggestedName}');
  }
}
