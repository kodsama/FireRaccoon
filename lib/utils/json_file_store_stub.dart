// coverage:ignore-file — platform channel / conditional import shim
/// Web / no-`dart:io` platforms: persistence is a no-op stub.
Future<String> jsonStoreSupportPath(String fileName) async => fileName;

Future<bool> jsonStoreExists(String path) async => false;

Future<String?> jsonStoreRead(String path) async => null;

Future<void> jsonStoreWrite(String path, String contents) async {}

Future<void> jsonStoreRename(String path, String to) async {}

Future<void> jsonStoreWriteBytes(String path, List<int> bytes) async {}
