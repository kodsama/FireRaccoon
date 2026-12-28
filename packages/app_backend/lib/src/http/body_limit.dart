import 'dart:async';

import 'package:shelf/shelf.dart';

/// Most a caller nobody has signed in yet may send: a name and two passwords.
const int kSignInBodyLimit = 64 * 1024;

/// Most a settings call may send. Avatars and the undo history are the big ones.
const int kSettingsBodyLimit = 16 * 1024 * 1024;

/// Most a backup part or a Firefly upload may be. Someone who may write the
/// ledger is trusted with more, and a large ledger's snapshot needs it.
const int kUploadBodyLimit = 256 * 1024 * 1024;

const _signIn = {'api/login', 'api/setup', 'api/store/unlock'};

int bodyLimitFor(String path) {
  if (_signIn.contains(path)) return kSignInBodyLimit;
  if (path.startsWith('api/backups/') || path.startsWith('api/firefly')) {
    return kUploadBodyLimit;
  }
  return kSettingsBodyLimit;
}

/// Refuses a body larger than its route has any use for, and one that is not
/// the JSON it should be.
///
/// Handlers read a body whole, so without a limit anyone who could reach the
/// sign-in page could fill the server's memory with one request. Malformed JSON
/// is answered here because the parser quotes what it choked on, and left to
/// escape it put pieces of sign-in bodies in the log.
Handler limitBodies(Handler inner) {
  return (request) async {
    final limit = bodyLimitFor(request.url.path);
    if ((request.contentLength ?? 0) > limit) return _tooLarge();
    try {
      return await inner(request.change(body: _counted(request.read(), limit)));
    } on _BodyTooLarge {
      return _tooLarge();
    } on FormatException {
      return Response.badRequest(
        body: '{"ok": false, "error": "The request body is not valid"}',
        headers: _json,
      );
    }
  };
}

const _json = {'content-type': 'application/json; charset=utf-8'};

Response _tooLarge() => Response(
  413,
  body: '{"ok": false, "error": "The request body is too large"}',
  headers: _json,
);

Stream<List<int>> _counted(Stream<List<int>> body, int limit) async* {
  var seen = 0;
  await for (final chunk in body) {
    seen += chunk.length;
    if (seen > limit) throw const _BodyTooLarge();
    yield chunk;
  }
}

class _BodyTooLarge implements Exception {
  const _BodyTooLarge();
}
