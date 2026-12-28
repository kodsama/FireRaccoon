import 'dart:convert';

import 'package:http/http.dart' as http;

/// Refuses a viewer's writes before they reach Firefly III.
///
/// In server mode the backend answers 403 to them. Here the app holds the token
/// itself, so hiding a button was all that stood in the way, and any screen that
/// forgot to left a viewer able to change the ledger.
class ViewerGuardClient extends http.BaseClient {
  ViewerGuardClient({required this._inner, required this._canWrite});

  final http.Client _inner;
  final bool Function() _canWrite;

  static const _reads = {'GET', 'HEAD'};

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (_reads.contains(request.method) ||
        // Where the app mirrors its own People settings, not ledger data.
        request.url.path.contains('/api/v1/preferences') ||
        _canWrite()) {
      return _inner.send(request);
    }
    return http.StreamedResponse(
      Stream.value(utf8.encode('{"message": "Viewers cannot make changes"}')),
      403,
      headers: const {'content-type': 'application/json'},
      request: request,
    );
  }

  @override
  void close() => _inner.close();
}
