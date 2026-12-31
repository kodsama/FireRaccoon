// coverage:ignore-file — platform channel / conditional import shim
import 'dart:io';

import 'package:path_provider/path_provider.dart';

Future<String> jsonStoreSupportPath(String fileName) async {
  final dir = await getApplicationSupportDirectory();
  return '${dir.path}/$fileName';
}

Future<bool> jsonStoreExists(String path) async => File(path).exists();

Future<String?> jsonStoreRead(String path) async {
  final file = File(path);
  if (!await file.exists()) return null;
  return file.readAsString();
}

/// Written beside the file and renamed over it, so an app killed halfway leaves
/// the old contents rather than half of the new.
Future<void> jsonStoreWrite(String path, String contents) async {
  final next = File('$path.tmp');
  await next.writeAsString(contents, flush: true);
  await next.rename(path);
}

Future<void> jsonStoreRename(String path, String to) => File(path).rename(to);

Future<void> jsonStoreWriteBytes(String path, List<int> bytes) async {
  await File(path).writeAsBytes(bytes, flush: true);
}
