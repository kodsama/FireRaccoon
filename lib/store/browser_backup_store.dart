// coverage:ignore-file: platform channel / conditional import shim
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import 'browser_backup_store_stub.dart'
    if (dart.library.js_interop) 'browser_backup_store_web.dart'
    as store;

/// Backups kept in the browser's own storage, or null outside a browser.
BackupStore? openBrowserBackupStore() => store.openBrowserBackupStore();
