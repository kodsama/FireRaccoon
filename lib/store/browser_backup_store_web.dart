// coverage:ignore-file: IndexedDB only exists in a browser, where
// test/store/browser_backup_store_test.dart runs against the real one.
import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:web/web.dart' as web;

BackupStore? openBrowserBackupStore() => BrowserBackupStore();

/// Backups in IndexedDB, for a web build with no server behind it.
///
/// Not in preferences with the rest of the web build's state: those share a few
/// megabytes, and one ledger can be larger than that on its own. Each file is
/// one record under `backup id/file name`, and an id never holds a slash.
class BrowserBackupStore implements BackupStore {
  BrowserBackupStore({this.databaseName = 'fireraccoon_backups'});

  static const _files = 'files';

  final String databaseName;
  web.IDBDatabase? _database;

  @override
  Future<void> put(String backupId, String fileName, List<int> bytes) async {
    await _askToKeep();
    final transaction = await _transaction('readwrite');
    transaction
        .objectStore(_files)
        .put(Uint8List.fromList(bytes).toJS, '$backupId/$fileName'.toJS);
    await _committed(transaction);
  }

  @override
  Future<List<int>?> get(String backupId, String fileName) async {
    final transaction = await _transaction('readonly');
    final found = await _answer(
      transaction.objectStore(_files).get('$backupId/$fileName'.toJS),
    );
    return (found as JSUint8Array?)?.toDart;
  }

  @override
  Future<List<String>> listBackupIds() async {
    final transaction = await _transaction('readonly');
    final keys = await _answer(transaction.objectStore(_files).getAllKeys());
    // A backup without a manifest never finished, so there is nothing to
    // report about it.
    const manifest = '/$kBackupManifestFile';
    return [
      for (final key in (keys! as JSArray<JSString>).toDart)
        if (key.toDart.endsWith(manifest))
          key.toDart.substring(0, key.toDart.length - manifest.length),
    ]..sort((a, b) => b.compareTo(a));
  }

  @override
  Future<void> deleteBackup(String backupId) async {
    final transaction = await _transaction('readwrite');
    transaction
        .objectStore(_files)
        // '0' is the character after '/', so this is every key under the id.
        .delete(
          web.IDBKeyRange.bound(
            '$backupId/'.toJS,
            '${backupId}0'.toJS,
            false,
            true,
          ),
        );
    await _committed(transaction);
  }

  Future<web.IDBTransaction> _transaction(String mode) async =>
      (_database ??= await _open()).transaction(_files.toJS, mode);

  Future<web.IDBDatabase> _open() async {
    final request = web.window.indexedDB.open(databaseName, 1);
    request.onupgradeneeded = ((web.Event _) {
      (request.result! as web.IDBDatabase).createObjectStore(_files);
    }).toJS;
    return await _answer(request) as web.IDBDatabase;
  }

  /// Asks the browser not to clear this under storage pressure. It may refuse,
  /// and a page served over plain http has nobody to ask.
  Future<void> _askToKeep() async {
    if (!web.window.isSecureContext) return;
    await web.window.navigator.storage.persist().toDart;
  }

  static Future<JSAny?> _answer(web.IDBRequest request) {
    final done = Completer<JSAny?>();
    request
      ..onsuccess = ((web.Event _) => done.complete(request.result)).toJS
      ..onerror = ((web.Event _) => done.completeError(
        StateError('Browser storage: ${request.error?.message}'),
      )).toJS;
    return done.future;
  }

  /// Completes once [transaction] is on disk. A full disk is reported here and
  /// not by the write that filled it.
  static Future<void> _committed(web.IDBTransaction transaction) {
    final done = Completer<void>();
    transaction
      ..oncomplete = ((web.Event _) => done.complete()).toJS
      ..onabort = ((web.Event _) => done.completeError(
        StateError('Browser storage: ${transaction.error?.message}'),
      )).toJS;
    return done.future;
  }
}
