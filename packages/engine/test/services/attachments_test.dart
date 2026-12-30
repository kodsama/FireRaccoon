import 'dart:convert';

import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

class _Store implements BackupStore {
  final files = <String, List<int>>{};

  @override
  Future<void> put(String backupId, String fileName, List<int> bytes) async =>
      files['$backupId/$fileName'] = bytes;

  @override
  Future<List<int>?> get(String backupId, String fileName) async =>
      files['$backupId/$fileName'];

  @override
  Future<List<String>> listBackupIds() async =>
      {for (final name in files.keys) name.split('/').first}.toList();

  @override
  Future<void> deleteBackup(String backupId) async =>
      files.removeWhere((name, _) => name.startsWith('$backupId/'));
}

Map<String, Object?> _line(String journal, String text, String amount) => {
  'transaction_journal_id': journal,
  'type': 'withdrawal',
  'date': '2026-03-01T00:00:00+00:00',
  'amount': amount,
  'description': text,
  'source_id': '1',
  'source_name': 'Bank',
  'destination_id': '2',
  'destination_name': 'Shop',
  'currency_code': 'EUR',
};

Map<String, Object?> _group(String id, List<Map<String, Object?>> lines) => {
  'id': id,
  'attributes': {
    'group_title': lines.length > 1 ? 'Split' : null,
    'transactions': lines,
  },
};

/// A ledger small enough to hold in two maps, answering as Firefly does.
class _Firefly {
  Map<String, Object?>? group = _group('10', [
    _line('100', 'Food', '5.00'),
    _line('101', 'Soap', '7.00'),
  ]);
  final attachments = <Map<String, Object?>>[
    {
      'id': '55',
      'attributes': {
        'attachable_type': 'TransactionJournal',
        'attachable_id': '101',
        'filename': 'receipt.html',
        'title': 'Receipt',
        'size': 6,
      },
    },
  ];
  final writes = <String>[];
  Map<String, dynamic>? sentGroup;
  var refuseUpload = false;

  /// Calls answered with a 404, as `METHOD /path`.
  final missing = <String>{};

  late final api = FireflyApiService(
    serverUrl: 'https://firefly.test',
    apiToken: 't',
    readRetryBaseDelayMs: 0,
    client: MockClient((request) async {
      final path = request.url.path.replaceFirst('/api/v1', '');
      http.Response json(Object body, [int status = 200]) => http.Response(
        jsonEncode(body),
        status,
        headers: {'content-type': 'application/json'},
      );
      if (request.method != 'GET') writes.add('${request.method} $path');
      if (missing.contains('${request.method} $path')) {
        return json({'message': 'Resource not found'}, 404);
      }
      switch ((request.method, path)) {
        case ('GET', '/attachments'):
          return json({'data': attachments});
        case ('GET', '/transactions/10/attachments'):
          return json({'data': attachments});
        case ('GET', '/attachments/55/download'):
          return http.Response(
            '<html>',
            200,
            headers: {
              'content-type': 'text/html',
              'content-disposition': 'attachment; filename=receipt.html',
            },
          );
        case ('POST', '/attachments'):
          writes.last += ' on ${jsonDecode(request.body)['attachable_id']}';
          return json({
            'data': {'id': '77'},
          });
        case ('POST', '/attachments/77/upload'):
          writes.last += ' ${request.body}';
          return http.Response('', refuseUpload ? 422 : 204);
        case ('DELETE', _):
          return http.Response('', 204);
        case ('GET', '/transactions'):
          return json({
            'data': [?group],
          });
        case ('GET', '/transactions/10'):
          return json({'data': group});
        case ('POST', '/transactions'):
          return json({
            'data': _group('20', [
              // Not in the order it was sent.
              _line('201', 'Soap', '7.00'),
              _line('200', 'Food', '5.00'),
            ]),
          });
        case ('PUT', '/transactions/10'):
          sentGroup = jsonDecode(request.body) as Map<String, dynamic>;
          return json({'data': group});
        case ('GET', '/about/user'):
          return json({
            'data': {
              'id': '1',
              'attributes': {'email': 'a@b.test'},
            },
          });
        default:
          return json({'data': <Object?>[]});
      }
    }),
  );

  Future<Map<String, Object?>> snapshot() async =>
      (await DataExportService(api).export()).toJson();
}

void main() {
  test('a deleted split comes back with its file on the same line', () async {
    final firefly = _Firefly();
    final backups = BackupService(firefly.api, _Store(), sealIterations: 10);
    final manifest = await backups.create(password: 'secret');
    final backup = await backups.snapshot(manifest.id, password: 'secret');
    // Firefly may go on listing the file of a line that is gone.
    firefly.group = null;

    final plan = planRestore(
      backup: backup!,
      current: await firefly.snapshot(),
    );
    expect(plan.countsByType, {'transactions': 1, 'attachments': 1});
    final outcomes = await RestoreRunner(
      firefly.api,
      readFile: backups.reader(manifest.id, password: 'secret'),
    ).apply(plan);

    expect(outcomes.map((o) => o.error), everyElement(isNull));
    expect(firefly.writes, [
      'POST /transactions',
      'POST /attachments on 201',
      'POST /attachments/77/upload <html>',
    ]);
    expect(manifest.failedExports, isEmpty);
    expect(
      (await backups.check(manifest.id, password: 'secret')).problems,
      isEmpty,
    );
  });

  test('a file removed from a row that is still there comes back', () async {
    final firefly = _Firefly();
    final backup = await firefly.snapshot();
    firefly.attachments.clear();
    final current = await firefly.snapshot();

    expect(planRestore(backup: backup, current: current).countsByType, {
      'attachments': 1,
    });
    // Without its row there is nothing to put it on.
    firefly.group = null;
    expect(
      planRestore(
        backup: backup,
        current: await firefly.snapshot(),
        types: {'attachments'},
      ).isEmpty,
      isTrue,
    );
  });

  test('files are only removed by a backup that kept files', () async {
    final firefly = _Firefly();
    final current = await firefly.snapshot();
    RestorePlan plan(Map<String, Object?> backup) =>
        planRestore(backup: backup, current: current, includeDeletes: true);

    expect(plan({...current}..remove('attachments')).isEmpty, isTrue);
    final steps = plan({...current, 'attachments': <Object?>[]}).steps;
    expect(steps.single.action, RestoreAction.delete);
    await RestoreRunner(firefly.api)
        .apply(RestorePlan(steps: steps, unrestorable: const []));
    expect(firefly.writes, ['DELETE /attachments/55']);
  });

  test(
    'restoring a changed split keeps its lines, and so their files',
    () async {
      final firefly = _Firefly();
      final backup = await firefly.snapshot();
      firefly.group = _group('10', [
        _line('100', 'Food', '6.00'),
        _line('101', 'Soap', '7.00'),
      ]);

      await RestoreRunner(
        firefly.api,
      ).apply(planRestore(backup: backup, current: await firefly.snapshot()));

      expect(
        [
          for (final line in firefly.sentGroup!['transactions'] as List)
            '${line['transaction_journal_id']} ${line['amount']}',
        ],
        ['100 5.00', '101 7.00'],
      );
    },
  );

  test('a file Firefly refuses leaves no empty name behind', () async {
    final firefly = _Firefly()..refuseUpload = true;
    final file = (await firefly.api.getAttachments()).single;

    await expectLater(
      firefly.api.createAttachment(file, utf8.encode('x')),
      throwsA(
        isA<FireflyApiException>().having(
          (error) => '$error',
          'text',
          contains('receipt.html'),
        ),
      ),
    );
    expect(firefly.writes.last, 'DELETE /attachments/77');
  });

  test('a file that is not in the backup is reported', () async {
    final firefly = _Firefly();
    final backup = await firefly.snapshot();
    firefly.attachments.clear();

    final outcome = (await RestoreRunner(firefly.api).apply(
      planRestore(backup: backup, current: await firefly.snapshot()),
    )).single;

    expect(outcome.applied, isFalse);
    expect(outcome.error, contains('does not hold the file'));
  });

  test('a file Firefly lost is named in the backup, not fatal to it', () async {
    final firefly = _Firefly()..missing.add('GET /attachments/55/download');
    final manifest = await BackupService(
      firefly.api,
      _Store(),
      sealIterations: 10,
    ).create(password: 'secret');

    final lost = manifest.entries.singleWhere((entry) => entry.error != null);
    expect(lost.name, backupAttachmentFile('55'));
    expect(lost.error, contains('404'));
  });

  test('the files of one transaction are listed with their line', () async {
    final file = (await _Firefly().api.getTransactionAttachments('10')).single;

    expect((file.filename, file.ownerId), ('receipt.html', '101'));
  });

  test('a refused create sends no file, a refused delete is heard', () async {
    final firefly = _Firefly()
      ..missing.addAll({'POST /attachments', 'DELETE /attachments/55'});
    final file = (await firefly.api.getAttachments()).single;
    final refused = throwsA(
      isA<FireflyApiException>().having((e) => '$e', 'text', contains('404')),
    );

    await expectLater(
      firefly.api.createAttachment(file, utf8.encode('x')),
      refused,
    );
    await expectLater(firefly.api.deleteAttachment('55'), refused);
    expect(firefly.writes, ['POST /attachments', 'DELETE /attachments/55']);
  });
}
