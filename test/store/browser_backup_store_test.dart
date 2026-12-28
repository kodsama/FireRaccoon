// Needs a real IndexedDB: flutter test --platform chrome <this file>
@TestOn('browser')
library;

import 'package:fireraccoon/store/browser_backup_store.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a backup outlives the store that wrote it, and goes when told', () async {
    final store = openBrowserBackupStore()!;
    const older = '20260101T000000+0000';
    // A second taken inside the same second, whose id starts with the first's.
    const newer = '$older-2';
    // Past what preferences hold in a browser, which is why they are not used.
    final ledger = List<int>.generate(12 << 20, (i) => i & 0xff);
    addTearDown(() async {
      await store.deleteBackup(older);
      await store.deleteBackup(newer);
    });

    await store.put(older, 'csv/rules.csv', [1, 2, 3]);
    expect(
      await store.listBackupIds(),
      isEmpty,
      reason: 'without its manifest it never finished',
    );
    await store.put(older, kBackupManifestFile, [4]);
    await store.put(newer, kBackupSnapshotFile, ledger);
    await store.put(newer, kBackupManifestFile, [5]);

    final reopened = openBrowserBackupStore()!;
    expect(await reopened.listBackupIds(), [newer, older]);
    expect(await reopened.get(older, 'csv/rules.csv'), [1, 2, 3]);
    expect(await reopened.get(newer, kBackupSnapshotFile), ledger);
    expect(await reopened.get(older, 'csv/absent.csv'), isNull);

    await reopened.deleteBackup(older);
    expect(await reopened.listBackupIds(), [newer]);
    expect(await reopened.get(older, 'csv/rules.csv'), isNull);
    expect(await reopened.get(newer, kBackupManifestFile), [5]);
  });
}
