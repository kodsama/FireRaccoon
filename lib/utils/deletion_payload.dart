import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

/// What the history keeps of a deletion only to be able to take it back. None
/// of it reads as a change to a person.
const kHiddenPayloadKeys = {'rows', 'remap', 'left', 'files', 'fileRows'};

/// The most one deletion keeps, of rows and of files each. The history is held
/// in memory and written whole, so it cannot take a scanned archive.
const kDeletionPayloadLimit = 2 * 1024 * 1024;

/// The files on a transaction about to be deleted, to lay over its payload.
Future<Map<String, Object?>> transactionFilesPayload(
  FireflyService service,
  String transactionId,
) async {
  final attachments = await service.getTransactionAttachments(transactionId);
  return {
    if (attachments.isNotEmpty)
      'fileRows': [
        for (final file in attachments)
          {
            'file': file.id,
            'name': file.filename,
            'title': file.title,
            'notes': file.notes,
            // Under the name the history renames a line by.
            'journalId': file.ownerId,
          },
      ],
    ...await _files(service, attachments),
  };
}

/// Puts the files [payload] kept on the lines of a transaction written again.
/// [journals] says what each old line is called now. Answers what was refused.
Future<List<String>> restoreTransactionFiles(
  FireflyService service,
  Map<String, Object?> payload,
  Map<String, String> journals,
) async {
  final errors = <String>[];
  for (final row in payload['fileRows'] as List? ?? const []) {
    if (row is! Map) continue;
    final bytes = _file(payload, '${row['file']}');
    if (bytes == null) continue;
    try {
      await service.createAttachment(
        Attachment(
          id: '${row['file']}',
          ownerType: 'TransactionJournal',
          ownerId: journals['${row['journalId']}'] ?? '${row['journalId']}',
          filename: '${row['name']}',
          title: row['title'] as String?,
          notes: row['notes'] as String?,
        ),
        bytes,
      );
    } on Object catch (error) {
      errors.add('$error');
    }
  }
  return errors;
}

/// An account about to be deleted, with all that Firefly deletes along with it.
Future<Map<String, Object?>> accountDeletionPayload(
  FireflyService service,
  String accountId,
) async {
  final capture = await captureAccount(service, accountId);
  final account = capture.accounts.single;
  final files = await _files(service, capture.attachments);
  final kept = files['files'] as Map? ?? const {};
  final rows = base64Encode(
    GZipEncoder().encode(
      utf8.encode(
        jsonEncode({
          ...capture.toJson(),
          // One without its file would be refused on every try.
          'attachments': [
            for (final file in capture.attachments)
              if (kept.containsKey(file.id)) file.toRow(),
          ],
          'recurrences': _namedLines(capture),
        }),
      ),
    ),
  );
  final counts = {
    'transactions': capture.transactions.length,
    'recurrences': capture.recurrences.length,
    'piggyBanks': capture.piggyBanks.length,
    'attachments': kept.length,
  }..removeWhere((_, count) => count == 0);
  return {
    'name': account.name,
    'type': account.type,
    'currencyCode': account.currencyCode,
    if (rows.length > kDeletionPayloadLimit)
      'rowsLeftOut': capture.transactions.length
    else ...{
      ...counts,
      'rows': rows,
      ...files,
    },
  };
}

/// The repeating transactions of [capture] with the ids of their lines, which a
/// backup leaves out and an edit in the history names.
List<Object?> _namedLines(FireflyDataExport capture) => [
  for (final (index, row) in (capture.toJson()['recurrences'] as List).indexed)
    {
      ...row as Map<String, Object?>,
      'transactions': [
        for (final (at, line) in (row['transactions']! as List).indexed)
          {
            ...line as Map<String, Object?>,
            'id': capture.recurrences[index].transactions[at].id,
          },
      ],
    },
];

/// The files [payload] could not keep, by name.
List<String> filesLeftOut(Map<String, Object?> payload) => [
  for (final name in payload['filesLeftOut'] as List? ?? const []) '$name',
];

/// Puts back what [accountDeletionPayload] kept, or what an earlier try left.
Future<AccountComeback> restoreDeletedAccount(
  FireflyService service,
  Map<String, Object?> payload,
) => bringAccountBack(
  service,
  Map<String, Object?>.from(
    jsonDecode(
      utf8.decode(
        GZipDecoder().decodeBytes(base64Decode(payload['rows']! as String)),
      ),
    ) as Map,
  ),
  readFile: (name) async => _file(payload, name.split('/').last),
  remapped: payloadRemap(payload),
  only: (payload['left'] as List?)?.map((row) => '$row').toSet(),
);

/// What rows of an account's payload are called now, by type and old id.
Map<String, Map<String, String>> payloadRemap(Map<String, Object?> payload) => {
  for (final MapEntry(:key, :value)
      in (payload['remap'] as Map? ?? const {}).entries)
    '$key': Map<String, String>.from(value as Map),
};

/// Drops what the oldest of [payloads] kept once together they hold more than
/// [limit]. Those deletions can still be undone, without what went along, and
/// say so.
///
/// Given newest first. Answers the ones to replace, by index.
Map<int, Map<String, Object?>> withoutHeavyPayloads(
  Iterable<Map<String, Object?>> payloads,
  int limit,
) {
  final lighter = <int, Map<String, Object?>>{};
  var held = 0;
  for (final (index, payload) in payloads.indexed) {
    final weight =
        ((payload['rows'] as String?)?.length ?? 0) +
        (payload['files'] as Map? ?? const {}).values.fold<int>(
          0,
          (sum, file) => sum + '$file'.length,
        );
    if (weight == 0) continue;
    held += weight;
    if (held <= limit) continue;
    final names = [
      ...filesLeftOut(payload),
      for (final row in payload['fileRows'] as List? ?? const [])
        if (row is Map) '${row['name']}',
    ];
    lighter[index] = {
      for (final MapEntry(:key, :value) in payload.entries)
        if (!kHiddenPayloadKeys.contains(key)) key: value,
      // What undoing it then has to say.
      if (payload['rows'] != null) 'rowsLeftOut': payload['transactions'] ?? 0,
      if (names.isNotEmpty) 'filesLeftOut': names,
    };
  }
  return lighter;
}

Future<Map<String, Object?>> _files(
  FireflyService service,
  List<Attachment> attachments,
) async {
  final files = <String, String>{};
  final leftOut = <String>[];
  var room = kDeletionPayloadLimit;
  for (final attachment in attachments) {
    // Firefly has nothing to hand out for one that was never uploaded.
    if (attachment.size == 0 || attachment.size > room) {
      leftOut.add(attachment.filename);
      continue;
    }
    final List<int> bytes;
    try {
      bytes = await service.downloadAttachment(attachment.id);
    } on FireflyApiException {
      // Its file is gone from the server, which is no reason to keep the row.
      leftOut.add(attachment.filename);
      continue;
    }
    room -= bytes.length;
    files[attachment.id] = base64Encode(bytes);
  }
  return {
    if (files.isNotEmpty) 'files': files,
    if (leftOut.isNotEmpty) 'filesLeftOut': leftOut,
  };
}

List<int>? _file(Map<String, Object?> payload, String id) {
  final file = (payload['files'] as Map?)?[id];
  return file is String ? base64Decode(file) : null;
}
