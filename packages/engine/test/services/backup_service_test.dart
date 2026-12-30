// Sealing and opening derive the key with the full 210 000 PBKDF2 rounds, the
// same as a real backup, and a test does that up to three times. Alone that is
// over a minute; next to the rest of the gate it outruns the default limit.
@Timeout.factor(4)
library;

import 'dart:convert';

import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:http/testing.dart';
import 'package:test/test.dart';

import '../helpers/firefly_fixtures.dart';
import 'firefly_api_service_fetch_test.dart' show jsonHttpResponse;

/// Keeps backups in memory, newest first, like the stores that write files do.
class _MemoryBackupStore implements BackupStore {
  final Map<String, Map<String, List<int>>> backups = {};

  @override
  Future<void> put(String backupId, String fileName, List<int> bytes) async {
    backups.putIfAbsent(backupId, () => {})[fileName] = bytes;
  }

  @override
  Future<List<int>?> get(String backupId, String fileName) async =>
      backups[backupId]?[fileName];

  @override
  Future<List<String>> listBackupIds() async =>
      backups.keys.toList()..sort((a, b) => b.compareTo(a));

  @override
  Future<void> deleteBackup(String backupId) async {
    backups.remove(backupId);
  }
}

/// Refuses a name that is not one of its own, as the one on disk does.
class _PickyBackupStore extends _MemoryBackupStore {
  @override
  Future<List<int>?> get(String backupId, String fileName) async {
    if (backupId.contains('/')) throw ArgumentError('not a backup id');
    return super.get(backupId, fileName);
  }
}

/// Counts how often each part is read back, to hold a check to one read apiece.
class _CountingBackupStore extends _MemoryBackupStore {
  final Map<String, int> reads = {};

  @override
  Future<List<int>?> get(String backupId, String fileName) {
    final key = '$backupId/$fileName';
    reads[key] = (reads[key] ?? 0) + 1;
    return super.get(backupId, fileName);
  }
}

FireflyApiService _serviceWith(MockClient client) => FireflyApiService(
  serverUrl: 'https://firefly.test',
  apiToken: 'test-token',
  client: client,
  readRetryBaseDelayMs: 0,
);

/// Answers every read a backup makes: the entity walk, then the CSV exports.
MockClient _ledger({
  List<Uri>? record,
  Set<String> failingExports = const {},
  List<Map<String, Object?>>? transactions,
  List<Map<String, Object?>> piggyBanks = const [],
}) {
  return MockClient((request) async {
    record?.add(request.url);
    final path = request.url.path;
    if (path.contains('/data/export/')) {
      final dataset = request.url.pathSegments.last;
      if (failingExports.contains(dataset)) {
        return jsonHttpResponse('{"message":"no"}', status: 500);
      }
      return jsonHttpResponse('id,name\n1,$dataset\n');
    }
    if (path.endsWith('/piggy-banks')) {
      return jsonHttpResponse({'data': piggyBanks});
    }
    if (path.endsWith('/about/user')) {
      return jsonHttpResponse(userBody());
    }
    if (path.endsWith('/accounts')) {
      // The walk asks per type; only the asset call has anything to answer.
      return jsonHttpResponse(
        request.url.queryParameters['type'] == 'asset'
            ? accountsBody()
            : {'data': <Object?>[]},
      );
    }
    if (path.endsWith('/transactions')) {
      return jsonHttpResponse(
        transactionsPageBody(
          items:
              transactions ??
              [
                transactionItem(id: '1', date: '2024-03-15'),
                transactionItem(id: '2', date: '2026-05-20'),
              ],
          total: 2,
        ),
      );
    }
    if (path.endsWith('/budgets')) {
      return jsonHttpResponse(budgetsBody());
    }
    return jsonHttpResponse({'data': <Object?>[]});
  });
}

/// Low enough that deriving a key is instant under coverage; what is under
/// test is the sealing, not the cost.
const _testSealIterations = 1000;

void main() {
  group('pruning', () {
    final cutoff = DateTime.utc(2026, 9, 1);
    final recent = _manifest('c', DateTime.utc(2026, 10, 1));
    final old = _manifest('b', DateTime.utc(2026, 6, 1));
    final older = _manifest('a', DateTime.utc(2026, 1, 1));

    test('takes the backups from before the cutoff', () {
      expect(backupsTakenBefore([recent, old, older], cutoff), [old, older]);
    });

    test('never takes the newest complete backup, however old', () {
      // Every backup is past the cutoff, and a prune that took them all would
      // leave nothing to restore from.
      expect(backupsTakenBefore([old, older], cutoff), [older]);
    });

    test('an incomplete backup does not count as the one kept', () {
      final broken = _manifest('d', DateTime.utc(2026, 8, 1), complete: false);
      expect(backupsTakenBefore([broken, old, older], cutoff), [broken, older]);
    });

    test('keepLatest zero keeps nothing back', () {
      expect(backupsTakenBefore([old, older], cutoff, keepLatest: 0), [
        old,
        older,
      ]);
    });
  });

  group('deleting several', () {
    test('answers per id, an unknown one included', () async {
      final store = _MemoryBackupStore();
      _keep(store, _manifest('a', DateTime.utc(2026, 1, 1)));
      final service = BackupService(
        _serviceWith(_ledger()),
        store,
        sealIterations: _testSealIterations,
      );

      final results = await service.deleteAll(['a', 'missing']);

      expect(results, {
        'a': BackupDeletion.deleted,
        'missing': BackupDeletion.notFound,
      });
      expect(store.backups, isEmpty);
    });

    test('an id the store refuses does not stop the rest', () async {
      final store = _PickyBackupStore();
      _keep(store, _manifest('a', DateTime.utc(2026, 1, 1)));
      final service = BackupService(
        _serviceWith(_ledger()),
        store,
        sealIterations: _testSealIterations,
      );

      expect(await service.deleteAll(['bad/id', 'a']), {
        'bad/id': BackupDeletion.failed,
        'a': BackupDeletion.deleted,
      });
    });

    test('stored files are the manifest and every part as written', () async {
      final store = _MemoryBackupStore();
      _keep(store, _manifest('a', DateTime.utc(2026, 1, 1)));
      final service = BackupService(
        _serviceWith(_ledger()),
        store,
        sealIterations: _testSealIterations,
      );

      final files = await service.storedFiles('a');

      expect(files.keys, [kBackupManifestFile, kBackupSnapshotFile]);
      expect(await service.storedFiles('missing'), isEmpty);
    });
  });

  group('naming', () {
    test('an id carries the date, the time and the offset', () {
      final id = backupIdFor(DateTime(2026, 9, 1, 22, 27, 36));
      expect(id, matches(RegExp(r'^20260901T222736[+-]\d{4}$')));
    });

    test('a UTC moment is named with a zero offset', () {
      expect(
        backupIdFor(DateTime.utc(2026, 9, 1, 20, 27, 36)),
        '20260901T202736+0000',
      );
    });

    test('a stamp keeps the offset RFC 3339 wants', () {
      expect(
        backupTimestampFor(DateTime.utc(2026, 9, 1, 20, 27, 36)),
        '2026-09-01T20:27:36Z',
      );
      expect(
        backupTimestampFor(DateTime(2026, 9, 1, 22, 27, 36)),
        matches(RegExp(r'^2026-09-01T22:27:36[+-]\d{2}:\d{2}$')),
      );
    });

    test('a moment read back is stamped in the zone it was taken in', () {
      // A parsed timestamp is a UTC instant whatever offset it carried, so
      // the manifest's own offset is what puts the wall clock back.
      expect(
        backupTimestampFor(
          DateTime.utc(2026, 9, 1, 20, 27, 36),
          offset: const Duration(hours: 2),
        ),
        '2026-09-01T22:27:36+02:00',
      );
      expect(
        backupTimestampFor(
          DateTime.utc(2026, 9, 1, 20, 27, 36),
          offset: const Duration(hours: -5, minutes: -30),
        ),
        '2026-09-01T14:57:36-05:30',
      );
      expect(
        backupTimestampFor(
          DateTime.utc(2026, 9, 1, 20, 27, 36),
          offset: Duration.zero,
        ),
        '2026-09-01T20:27:36Z',
      );
    });
  });

  group('manifest', () {
    test('survives a round trip through JSON', () {
      final manifest = BackupManifest(
        id: '20260901T222736+0200',
        takenAt: DateTime.utc(2026, 9, 1, 20, 27, 36),
        timeZoneName: 'CEST',
        timeZoneOffset: const Duration(hours: 2),
        counts: const {'accounts': 2},
        entries: const [
          BackupEntry(name: 'snapshot.json', bytes: 12),
          BackupEntry(name: 'csv/rules.csv', bytes: 30, rows: 2),
        ],
        covers: const ['snapshot.json'],
        excludes: const ['database'],
        ownerId: '1',
        ownerEmail: 'admin@local.test',
        transactionsFrom: DateTime.utc(2024, 3, 15),
        transactionsTo: DateTime.utc(2026, 5, 20),
      );

      final restored = BackupManifest.fromJson(manifest.toJson());

      expect(restored.id, manifest.id);
      expect(restored.takenAt, manifest.takenAt);
      expect(restored.timeZoneName, 'CEST');
      expect(restored.timeZoneOffset, const Duration(hours: 2));
      expect(restored.counts, {'accounts': 2});
      expect(restored.entries.map((e) => e.name), [
        'snapshot.json',
        'csv/rules.csv',
      ]);
      expect(restored.entries.last.rows, 2);
      expect(restored.ownerEmail, 'admin@local.test');
      expect(restored.transactionsFrom, DateTime.utc(2024, 3, 15));
      expect(restored.transactionsTo, DateTime.utc(2026, 5, 20));
      expect(restored.schemaVersion, kBackupSchemaVersion);
      expect(restored.complete, isTrue);
      expect(restored.failedExports, isEmpty);
      expect(restored.totalBytes, 42);
      // The same moment stamps the same way before and after the trip. It
      // used to come back in UTC, so create_backup and list_backups gave two
      // spellings of one field.
      expect(manifest.takenAtStamp, '2026-09-01T22:27:36+02:00');
      expect(restored.toJson()['taken_at'], manifest.toJson()['taken_at']);
    });

    test('reads an empty object without inventing values', () {
      final manifest = BackupManifest.fromJson(const {});

      expect(manifest.id, isEmpty);
      expect(manifest.counts, isEmpty);
      expect(manifest.entries, isEmpty);
      expect(manifest.covers, isEmpty);
      expect(manifest.excludes, isEmpty);
      expect(manifest.ownerId, isNull);
      expect(manifest.transactionsFrom, isNull);
      expect(manifest.schemaVersion, 0);
      expect(manifest.takenAt, DateTime.fromMillisecondsSinceEpoch(0));
    });

    test('an export Firefly could not produce leaves the backup complete', () {
      // A restore reads the snapshot and never opens a CSV, so the export
      // Firefly refused is named rather than counted against the backup.
      final manifest = BackupManifest.fromJson({
        'entries': [
          {'name': 'snapshot.json', 'bytes': 10},
          {'name': 'csv/rules.csv', 'bytes': 0, 'error': 'HTTP 500'},
        ],
      });

      expect(manifest.complete, isTrue);
      expect(manifest.failedExports, ['csv/rules.csv']);
      expect(manifest.toJson()['failed_exports'], ['csv/rules.csv']);
      expect(manifest.totalBytes, 10);
      expect(manifest.entries.last.ok, isFalse);
    });

    test('an entry FireRaccoon wrote in place of an export says so', () {
      final manifest = BackupManifest.fromJson({
        'entries': [
          {'name': 'snapshot.json', 'bytes': 10},
          {
            'name': 'csv/piggy-banks.csv',
            'bytes': 80,
            'rows': 1,
            'source': 'fireraccoon',
            'export_error': 'HTTP 500',
          },
        ],
      });

      expect(manifest.failedExports, isEmpty);
      final written = manifest.entries.last;
      expect(written.ok, isTrue);
      expect(written.source, kBackupSourceFireRaccoon);
      expect(written.exportError, 'HTTP 500');
      expect(written.toJson(), containsPair('source', 'fireraccoon'));
      expect(written.toJson(), containsPair('export_error', 'HTTP 500'));
      // Absent means Firefly's own columns, on the snapshot and every export.
      expect(manifest.entries.first.toJson().keys, isNot(contains('source')));
    });

    test('a snapshot that failed leaves the backup incomplete', () {
      final manifest = BackupManifest.fromJson({
        'entries': [
          {'name': 'snapshot.json', 'bytes': 0, 'error': 'timed out'},
          {'name': 'csv/rules.csv', 'bytes': 30, 'rows': 2},
        ],
      });

      expect(manifest.complete, isFalse);
      expect(manifest.failedExports, isEmpty);
    });
  });

  group('create', () {
    test('writes the snapshot, every export and a manifest', () async {
      final store = _MemoryBackupStore();
      final service = BackupService(
        _serviceWith(_ledger()),
        store,
        sealIterations: _testSealIterations,
      );

      final manifest = await service.create(
        takenAt: DateTime.utc(2026, 9, 1, 20, 27, 36),
      );

      expect(manifest.id, '20260901T202736+0000');
      expect(store.backups.keys, [manifest.id]);
      expect(
        store.backups[manifest.id]!.keys,
        containsAll(<String>[
          'manifest.json',
          'snapshot.json',
          'csv/rules.csv',
          'csv/piggy-banks.csv',
          'csv/transactions.csv',
        ]),
      );
      expect(manifest.complete, isTrue);
      expect(manifest.counts['accounts'], 2);
      expect(manifest.counts['transactions'], 2);
      expect(manifest.ownerId, '1');
      expect(manifest.ownerEmail, 'admin@local.test');
      expect(manifest.covers, contains('csv/rules.csv'));
      expect(manifest.excludes, isNot(contains('attachments')));
      expect(manifest.totalBytes, greaterThan(0));
    });

    test('reads the whole ledger rather than the default lookback', () async {
      final urls = <Uri>[];
      final service = BackupService(
        _serviceWith(_ledger(record: urls)),
        _MemoryBackupStore(),
        sealIterations: _testSealIterations,
      );

      await service.create(takenAt: DateTime.utc(2026, 9, 1));

      final walk = urls.firstWhere(
        (u) => u.path.endsWith('/api/v1/transactions'),
      );
      expect(walk.queryParameters['start'], '1970-01-03');
      expect(walk.queryParameters['end'], '2038-01-15');
    });

    test('exports CSV over the window the ledger actually covers', () async {
      final urls = <Uri>[];
      final service = BackupService(
        _serviceWith(_ledger(record: urls)),
        _MemoryBackupStore(),
        sealIterations: _testSealIterations,
      );

      await service.create(takenAt: DateTime.utc(2026, 9, 1));

      final windows = urls
          .where((u) => u.path.endsWith('/data/export/transactions'))
          .map((u) => u.queryParameters['start'])
          .toList();
      expect(windows, ['2024-03-15', '2025-01-01', '2026-01-01']);
    });

    test('falls back to the current year when the ledger is empty', () async {
      final urls = <Uri>[];
      final service = BackupService(
        _serviceWith(_ledger(record: urls, transactions: const [])),
        _MemoryBackupStore(),
        sealIterations: _testSealIterations,
      );

      final manifest = await service.create(
        takenAt: DateTime.utc(2026, 9, 1, 12),
      );

      expect(manifest.transactionsFrom, DateTime.utc(2026));
      final windows = urls
          .where((u) => u.path.endsWith('/data/export/transactions'))
          .toList();
      expect(windows, hasLength(1));
    });

    test('stamps itself with now when no moment is given', () async {
      final store = _MemoryBackupStore();
      final service = BackupService(
        _serviceWith(_ledger()),
        store,
        sealIterations: _testSealIterations,
      );
      final before = DateTime.now();

      final manifest = await service.create();

      expect(manifest.takenAt.isBefore(before), isFalse);
      expect(manifest.id, backupIdFor(manifest.takenAt));
      expect(manifest.timeZoneOffset, DateTime.now().timeZoneOffset);
    });

    test('keeps the local zone in an empty ledger window', () async {
      final service = BackupService(
        _serviceWith(_ledger(transactions: const [])),
        _MemoryBackupStore(),
        sealIterations: _testSealIterations,
      );

      final manifest = await service.create(takenAt: DateTime(2026, 9, 1, 12));

      expect(manifest.transactionsFrom, DateTime(2026));
      expect(manifest.transactionsFrom!.isUtc, isFalse);
    });

    test(
      'never writes a second backup over one from the same second',
      () async {
        final store = _MemoryBackupStore();
        final service = BackupService(
          _serviceWith(_ledger()),
          store,
          sealIterations: _testSealIterations,
        );
        final at = DateTime.utc(2026, 9, 1, 20, 27, 36);

        final first = await service.create(takenAt: at);
        final second = await service.create(takenAt: at);
        final third = await service.create(takenAt: at);

        expect(first.id, '20260901T202736+0000');
        expect(second.id, '20260901T202736+0000-2');
        expect(third.id, '20260901T202736+0000-3');
        expect(store.backups, hasLength(3));
      },
    );

    test('records an export that failed and keeps the backup', () async {
      final store = _MemoryBackupStore();
      final service = BackupService(
        _serviceWith(_ledger(failingExports: {'rules'})),
        store,
        sealIterations: _testSealIterations,
      );

      final manifest = await service.create(takenAt: DateTime.utc(2026, 9, 1));

      final rules = manifest.entries.firstWhere(
        (e) => e.name == 'csv/rules.csv',
      );
      expect(rules.ok, isFalse);
      expect(rules.error, contains('500'));
      expect(rules.bytes, 0);
      expect(manifest.complete, isTrue);
      expect(manifest.failedExports, ['csv/rules.csv']);
      // The part that failed is absent rather than written empty.
      expect(store.backups[manifest.id]!.containsKey('csv/rules.csv'), isFalse);
      expect(store.backups[manifest.id]!.containsKey('snapshot.json'), isTrue);
    });

    test('writes the piggy banks itself when Firefly cannot', () async {
      // Since 0.8.0 such a backup was complete with failed_exports naming the
      // file, which was honest and still left it out of every backup for as
      // long as this Firefly version is installed.
      final store = _MemoryBackupStore();
      final service = BackupService(
        _serviceWith(
          _ledger(
            failingExports: {'piggy-banks'},
            piggyBanks: [
              {
                'id': '4',
                'attributes': {
                  'name': 'New Laptop',
                  'target_amount': '2500.00',
                  'current_amount': '100.00',
                  'currency_code': 'EUR',
                  'start_date': '2026-01-01T00:00:00+00:00',
                  'accounts': [
                    {
                      'account_id': '5',
                      'name': 'Checking',
                      'current_amount': '100.00',
                    },
                  ],
                },
              },
            ],
          ),
        ),
        store,
      );

      final manifest = await service.create(takenAt: DateTime.utc(2026, 9, 1));

      final piggies = manifest.entries.firstWhere(
        (e) => e.name == 'csv/piggy-banks.csv',
      );
      expect(piggies.ok, isTrue);
      expect(piggies.source, kBackupSourceFireRaccoon);
      expect(piggies.exportError, contains('500'));
      expect(piggies.rows, 1);
      expect(manifest.failedExports, isEmpty);
      expect(manifest.toJson()['failed_exports'], isEmpty);
      expect(
        utf8.decode(store.backups[manifest.id]!['csv/piggy-banks.csv']!),
        startsWith('piggy_bank_id,name,'),
      );
      // Firefly's own exports are not marked.
      final rules = manifest.entries.firstWhere(
        (e) => e.name == 'csv/rules.csv',
      );
      expect(rules.source, isNull);
      expect(rules.exportError, isNull);
    });

    test('reports what it is reading and how far along it is', () async {
      final reports = <BackupProgress>[];
      final service = BackupService(
        _serviceWith(_ledger()),
        _MemoryBackupStore(),
        sealIterations: _testSealIterations,
      );

      await service.create(
        takenAt: DateTime.utc(2026, 9, 1),
        onProgress: reports.add,
      );

      final stages = [for (final report in reports) report.stage];
      expect(stages.first, 'owner');
      expect(stages, containsAll(<String>['transactions', 'csv:rules']));
      expect(reports.last.stage, 'manifest');
      expect(reports.last.fraction, 1);

      // Countable once the page walk answers, and never going backwards.
      final fractions = [
        for (final report in reports)
          if (report.fraction != null) report.fraction!,
      ];
      expect(fractions.first, 0);
      for (var i = 1; i < fractions.length; i++) {
        expect(
          fractions[i],
          greaterThanOrEqualTo(fractions[i - 1]),
          reason: 'progress went backwards at $i',
        );
      }
      // The snapshot half stops where the exports take over.
      final snapshotEnd = reports
          .where((r) => r.stage == 'snapshot')
          .last
          .fraction;
      expect(snapshotEnd, closeTo(kSnapshotShareOfBackup, 0.001));
    });

    test('says nothing about how far along until the walk is countable', () {
      const early = BackupProgress(stage: 'owner');

      expect(early.fraction, isNull);
      expect(early.stage, 'owner');
    });
  });

  group('reading back', () {
    test('lists what the store holds, newest first', () async {
      final store = _MemoryBackupStore();
      final service = BackupService(
        _serviceWith(_ledger()),
        store,
        sealIterations: _testSealIterations,
      );
      await service.create(takenAt: DateTime.utc(2026, 1, 1));
      await service.create(takenAt: DateTime.utc(2026, 9, 1));

      final manifests = await service.list();

      expect(manifests.map((m) => m.id), [
        '20260901T000000+0000',
        '20260101T000000+0000',
      ]);
    });

    test('orders by the moment taken, not by the name', () async {
      final store = _MemoryBackupStore();
      final service = BackupService(
        _serviceWith(_ledger()),
        store,
        sealIterations: _testSealIterations,
      );
      // Named 00:30 in a zone two hours ahead, so it sorts first by name and
      // second by the instant it actually happened.
      await service.create(
        takenAt: DateTime.parse('2026-09-02T00:30:00+02:00').toUtc(),
      );
      await service.create(
        takenAt: DateTime.parse('2026-09-01T23:45:00+01:00').toUtc(),
      );

      final manifests = await service.list();

      expect(manifests.first.takenAt, DateTime.utc(2026, 9, 1, 22, 45));
    });

    test('skips a backup whose manifest cannot be read', () async {
      final store = _MemoryBackupStore();
      final service = BackupService(
        _serviceWith(_ledger()),
        store,
        sealIterations: _testSealIterations,
      );
      await service.create(takenAt: DateTime.utc(2026, 9, 1));
      store.backups['broken'] = {
        'manifest.json': utf8.encode('not json at all'),
      };
      store.backups['listy'] = {'manifest.json': utf8.encode('[1,2,3]')};
      store.backups['empty'] = {};

      final manifests = await service.list();

      expect(manifests.map((m) => m.id), ['20260901T000000+0000']);
    });

    test('reads the snapshot a restore needs', () async {
      final store = _MemoryBackupStore();
      final service = BackupService(
        _serviceWith(_ledger()),
        store,
        sealIterations: _testSealIterations,
      );
      final manifest = await service.create(takenAt: DateTime.utc(2026, 9, 1));

      final snapshot = await service.snapshot(manifest.id);

      expect(snapshot!['schema_version'], kDataExportSchemaVersion);
      expect((snapshot['accounts'] as List), hasLength(2));
    });

    test('answers nothing for a snapshot that is missing or broken', () async {
      final store = _MemoryBackupStore();
      final service = BackupService(
        _serviceWith(_ledger()),
        store,
        sealIterations: _testSealIterations,
      );

      expect(await service.snapshot('nope'), isNull);
      store.backups['bad'] = {'snapshot.json': utf8.encode('{oops')};
      expect(await service.snapshot('bad'), isNull);
      store.backups['listy'] = {'snapshot.json': utf8.encode('[]')};
      expect(await service.snapshot('listy'), isNull);
      expect(await service.read('nope'), isNull);
    });

    test('hands back one file, or nothing when it is not there', () async {
      final store = _MemoryBackupStore();
      final service = BackupService(
        _serviceWith(_ledger()),
        store,
        sealIterations: _testSealIterations,
      );
      final manifest = await service.create(takenAt: DateTime.utc(2026, 9, 1));

      expect(await service.file(manifest.id, 'csv/tags.csv'), contains('tags'));
      expect(await service.file(manifest.id, 'csv/nope.csv'), isNull);
    });

    test('deletes a backup whole', () async {
      final store = _MemoryBackupStore();
      final service = BackupService(
        _serviceWith(_ledger()),
        store,
        sealIterations: _testSealIterations,
      );
      final manifest = await service.create(takenAt: DateTime.utc(2026, 9, 1));

      await service.delete(manifest.id);

      expect(store.backups, isEmpty);
      expect(await service.list(), isEmpty);
    });
  });

  group('sealed with a password', () {
    test('a new backup is sealed at the full cost unless told otherwise', () {
      expect(BackupSeal.create().iterations, kBackupPbkdf2Iterations);
      expect(
        BackupService(
          _serviceWith(_ledger()),
          _MemoryBackupStore(),
        ).sealIterations,
        kBackupPbkdf2Iterations,
      );
    });

    test('nothing carrying ledger data is left in the clear', () async {
      final store = _MemoryBackupStore();
      final service = BackupService(
        _serviceWith(_ledger()),
        store,
        sealIterations: _testSealIterations,
      );

      final manifest = await service.create(
        takenAt: DateTime.utc(2026, 9, 1),
        password: 'correct horse battery staple',
      );

      expect(manifest.encrypted, isTrue);
      expect(manifest.seal!.iterations, _testSealIterations);
      final files = store.backups[manifest.id]!;
      for (final entry in files.entries) {
        if (entry.key == kBackupManifestFile) {
          // The list has to stay readable, and this holds counts, not rows.
          expect(isSealedBackupFile(entry.value), isFalse);
          continue;
        }
        expect(
          isSealedBackupFile(entry.value),
          isTrue,
          reason: '${entry.key} was written in the clear',
        );
        expect(
          utf8.decode(entry.value, allowMalformed: true),
          isNot(contains('Groceries')),
        );
      }
    });

    test('the password reads it back, unchanged', () async {
      final store = _MemoryBackupStore();
      final service = BackupService(
        _serviceWith(_ledger()),
        store,
        sealIterations: _testSealIterations,
      );
      final sealed = await service.create(password: 'a good password');
      final plain = await BackupService(
        _serviceWith(_ledger()),
        _MemoryBackupStore(),
        sealIterations: _testSealIterations,
      ).create();

      final snapshot = await service.snapshot(
        sealed.id,
        password: 'a good password',
      );

      expect(snapshot!['counts'], isNotNull);
      expect(
        (snapshot['transactions']! as List).length,
        plain.counts['transactions'],
      );
      expect(
        await service.file(
          sealed.id,
          'csv/tags.csv',
          password: 'a good password',
        ),
        contains('tags'),
      );
    });

    test('a wrong or missing password is refused, not answered', () async {
      final store = _MemoryBackupStore();
      final service = BackupService(
        _serviceWith(_ledger()),
        store,
        sealIterations: _testSealIterations,
      );
      final manifest = await service.create(password: 'the right one');

      await expectLater(
        service.snapshot(manifest.id),
        throwsA(
          isA<BackupPasswordException>().having(
            (e) => e.message,
            'message',
            contains('password protected'),
          ),
        ),
      );
      await expectLater(
        service.snapshot(manifest.id, password: 'the wrong one'),
        throwsA(
          isA<BackupPasswordException>().having(
            (e) => e.message,
            'message',
            contains('does not open'),
          ),
        ),
      );
    });

    test('a backup with no password is read without one', () async {
      final store = _MemoryBackupStore();
      final service = BackupService(
        _serviceWith(_ledger()),
        store,
        sealIterations: _testSealIterations,
      );

      final manifest = await service.create(password: '');

      expect(manifest.encrypted, isFalse);
      expect(await service.snapshot(manifest.id), isNotNull);
    });

    test('a sealed file whose manifest lost its salt says so', () async {
      final store = _MemoryBackupStore();
      final service = BackupService(
        _serviceWith(_ledger()),
        store,
        sealIterations: _testSealIterations,
      );
      final manifest = await service.create(password: 'a good password');
      final json = jsonDecode(
        utf8.decode(store.backups[manifest.id]![kBackupManifestFile]!),
      ) as Map<String, Object?>;
      json.remove('encryption');
      store.backups[manifest.id]![kBackupManifestFile] = utf8.encode(
        jsonEncode(json),
      );

      await expectLater(
        service.snapshot(manifest.id, password: 'a good password'),
        throwsA(
          isA<BackupPasswordException>().having(
            (e) => e.message,
            'message',
            contains('does not say how'),
          ),
        ),
      );
    });

    test('the manifest says whether a backup is sealed', () {
      final open = BackupManifest.fromJson(const {});
      final sealed = BackupManifest.fromJson({
        'encryption': {
          'iterations': 1000,
          'salt': base64Encode(const [1, 2, 3]),
        },
      });

      expect(open.encrypted, isFalse);
      expect(sealed.encrypted, isTrue);
      expect(sealed.seal!.iterations, 1000);
      expect(sealed.toJson()['encrypted'], isTrue);
    });
  });

  group('checking a backup against itself', () {
    test('a backup as written is intact', () async {
      final store = _MemoryBackupStore();
      final service = BackupService(
        _serviceWith(_ledger()),
        store,
        sealIterations: _testSealIterations,
      );
      final manifest = await service.create();

      final check = await service.check(manifest.id);

      expect(check.intact, isTrue);
      expect(check.problems, isEmpty);
      expect(check.readableFiles, manifest.entries.length);
      expect(check.manifest!.id, manifest.id);
      expect(check.toJson()['intact'], isTrue);
    });

    test('a file changed without changing size is caught', () async {
      final store = _MemoryBackupStore();
      final service = BackupService(
        _serviceWith(_ledger()),
        store,
        sealIterations: _testSealIterations,
      );
      final manifest = await service.create();
      final tags = store.backups[manifest.id]!['csv/tags.csv']!;
      // Same length, different bytes: only a digest tells these apart.
      store.backups[manifest.id]!['csv/tags.csv'] = utf8.encode(
        'x' * tags.length,
      );

      final check = await service.check(manifest.id);

      expect(check.intact, isFalse);
      expect(
        check.problems.single,
        contains('has changed since it was written'),
      );
    });

    test('a backup written before digests is checked on what it has', () async {
      final store = _MemoryBackupStore();
      final service = BackupService(
        _serviceWith(_ledger()),
        store,
        sealIterations: _testSealIterations,
      );
      final manifest = await service.create();
      final json = jsonDecode(
        utf8.decode(store.backups[manifest.id]![kBackupManifestFile]!),
      ) as Map<String, Object?>;
      for (final entry in (json['entries']! as List)) {
        (entry as Map).remove('sha256');
      }
      store.backups[manifest.id]![kBackupManifestFile] = utf8.encode(
        jsonEncode(json),
      );

      final check = await service.check(manifest.id);

      expect(check.intact, isTrue);
      expect(check.readableFiles, manifest.entries.length);
    });

    test('a part gone missing or resized is reported', () async {
      final store = _MemoryBackupStore();
      final service = BackupService(
        _serviceWith(_ledger()),
        store,
        sealIterations: _testSealIterations,
      );
      final manifest = await service.create();
      store.backups[manifest.id]!.remove('csv/tags.csv');
      store.backups[manifest.id]!['csv/rules.csv'] = utf8.encode('truncated');

      final check = await service.check(manifest.id);

      expect(check.intact, isFalse);
      expect(check.problems, hasLength(2));
      expect(check.problems, contains('csv/tags.csv is missing'));
      expect(
        check.problems,
        contains(contains('csv/rules.csv is 9 bytes, the manifest says')),
      );
    });

    test('a sealed backup is checked by opening it', () async {
      final store = _MemoryBackupStore();
      final service = BackupService(
        _serviceWith(_ledger()),
        store,
        sealIterations: _testSealIterations,
      );
      final manifest = await service.create(password: 'a good password');

      final wrong = await service.check(manifest.id, password: 'not it');
      final right = await service.check(
        manifest.id,
        password: 'a good password',
      );

      expect(right.intact, isTrue);
      expect(wrong.intact, isFalse);
      expect(wrong.problems.first, contains('would not open'));
    });

    test(
      'a data set that never made it is named, not held against it',
      () async {
        // The backup on disk is exactly what its manifest describes, and the
        // snapshot a restore reads is there. Counting the export as damage kept
        // every backup on a Firefly that refuses one export reading broken.
        final store = _MemoryBackupStore();
        final service = BackupService(
          _serviceWith(_ledger(failingExports: {'rules'})),
          store,
          sealIterations: _testSealIterations,
        );
        final manifest = await service.create();

        final check = await service.check(manifest.id);

        expect(check.intact, isTrue);
        expect(check.problems, isEmpty);
        expect(check.neverWritten.single, startsWith('csv/rules.csv: '));
        expect(check.toJson()['never_written'], check.neverWritten);
      },
    );

    test('a backup that is not there cannot be checked', () async {
      final service = BackupService(
        _serviceWith(_ledger()),
        _MemoryBackupStore(),
        sealIterations: _testSealIterations,
      );

      final check = await service.check('nope');

      expect(check.intact, isFalse);
      expect(check.manifest, isNull);
    });
  });

  group('a sealed backup that is not what it says', () {
    test('a part stored in plain text is refused, not trusted', () async {
      final store = _MemoryBackupStore();
      final service = BackupService(
        _serviceWith(_ledger()),
        store,
        sealIterations: _testSealIterations,
      );
      final manifest = await service.create(password: 'a good password');
      store.backups[manifest.id]!['csv/tags.csv'] = utf8.encode(
        'id,name\n1,forged\n',
      );

      await expectLater(
        service.file(manifest.id, 'csv/tags.csv', password: 'a good password'),
        throwsA(
          isA<BackupPasswordException>().having(
            (e) => e.message,
            'message',
            contains('is not sealed'),
          ),
        ),
      );
    });

    test('check does not pass a plain part of a sealed backup', () async {
      final store = _MemoryBackupStore();
      final service = BackupService(
        _serviceWith(_ledger()),
        store,
        sealIterations: _testSealIterations,
      );
      final manifest = await service.create(password: 'a good password');
      final json = jsonDecode(
        utf8.decode(store.backups[manifest.id]![kBackupManifestFile]!),
      ) as Map<String, Object?>;
      for (final entry in (json['entries']! as List)) {
        (entry as Map).remove('sha256');
      }
      store.backups[manifest.id]![kBackupManifestFile] = utf8.encode(
        jsonEncode(json),
      );
      final tags = store.backups[manifest.id]!['csv/tags.csv']!;
      store.backups[manifest.id]!['csv/tags.csv'] = utf8.encode(
        'x' * tags.length,
      );

      final check = await service.check(
        manifest.id,
        password: 'a good password',
      );

      expect(check.intact, isFalse);
      expect(check.problems.single, contains('is not sealed'));
    });

    test('an unsealed backup still opens without a password', () async {
      final store = _MemoryBackupStore();
      final service = BackupService(
        _serviceWith(_ledger()),
        store,
        sealIterations: _testSealIterations,
      );
      final manifest = await service.create();

      expect(await service.file(manifest.id, 'csv/tags.csv'), contains('tags'));
    });
  });

  group('checking a sealed backup costs one read a part', () {
    test('each part is read once and opened with the password', () async {
      final store = _CountingBackupStore();
      final service = BackupService(
        _serviceWith(_ledger()),
        store,
        sealIterations: _testSealIterations,
      );
      final manifest = await service.create(password: 'a good password');
      store.reads.clear();

      final check = await service.check(
        manifest.id,
        password: 'a good password',
      );

      expect(check.intact, isTrue);
      final parts = {
        for (final entry in manifest.entries)
          '${manifest.id}/${entry.name}': entry.name,
      };
      expect(parts, isNotEmpty);
      for (final key in parts.keys) {
        expect(store.reads[key], 1, reason: '$key was read more than once');
      }
    });

    test('a backup of many takes lists every one, newest first', () async {
      final store = _MemoryBackupStore();
      final service = BackupService(
        _serviceWith(_ledger()),
        store,
        sealIterations: _testSealIterations,
      );
      for (var day = 1; day <= 8; day++) {
        _keep(store, _manifest('b$day', DateTime.utc(2026, 9, day)));
      }

      final manifests = await service.list();

      expect(manifests.map((m) => m.id), [
        for (var day = 8; day >= 1; day--) 'b$day',
      ]);
    });
  });
}

BackupManifest _manifest(String id, DateTime takenAt, {bool complete = true}) =>
    BackupManifest(
      id: id,
      takenAt: takenAt,
      timeZoneName: 'UTC',
      timeZoneOffset: Duration.zero,
      counts: const {},
      entries: [
        BackupEntry(
          name: kBackupSnapshotFile,
          bytes: 2,
          error: complete ? null : 'never written',
        ),
      ],
      covers: const [],
      excludes: const [],
    );

void _keep(_MemoryBackupStore store, BackupManifest manifest) {
  store
    ..put(manifest.id, kBackupManifestFile, utf8.encode(jsonEncode(manifest)))
    ..put(manifest.id, kBackupSnapshotFile, utf8.encode('{}'));
}
