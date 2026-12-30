import 'dart:io';

import 'package:fireraccoon/utils/json_file_store_io.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('json_store'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('a write replaces the file and leaves nothing beside it', () async {
    final path = '${dir.path}/history.json';
    await jsonStoreWrite(path, 'old');
    await jsonStoreWrite(path, 'new');

    expect(await jsonStoreRead(path), 'new');
    expect(dir.listSync().map((e) => e.path), [path]);
  });

  test('a write that fails partway leaves the old contents', () async {
    final path = '${dir.path}/history.json';
    await jsonStoreWrite(path, 'old');
    // Stands in for a full disk: the new contents have nowhere to go.
    Directory('$path.tmp').createSync();

    await expectLater(
      jsonStoreWrite(path, 'new'),
      throwsA(isA<FileSystemException>()),
    );
    expect(await jsonStoreRead(path), 'old');
  });
}
