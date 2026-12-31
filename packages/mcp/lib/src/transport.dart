import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import 'auth.dart';
import 'mcp_server.dart';

/// Builds the server a freshly authenticated connection will talk to.
///
/// The desktop app returns one shared server: every agent reaches the same
/// Firefly connection and only write access varies. A standalone server instead
/// builds a server per connection so Firefly traffic carries the caller's own
/// agent key, leaving the backend as the authority on what that key may do.
typedef McpServerForConnection = McpServer Function(
  AgentIdentity identity,
  String agentKey,
);

/// Serves [server] over stdio: newline-delimited JSON-RPC on stdin/stdout.
///
/// The parent process supplied the agent key in the environment, so [identity]
/// is resolved once at startup rather than challenged per message.
Future<void> serveStdio(
  McpServer server, {
  AgentIdentity? identity,
  Stream<List<int>>? input,
  IOSink? output,
}) async {
  final source = input ?? stdin;
  final sink = output ?? stdout;
  final lines = source.transform(utf8.decoder).transform(const LineSplitter());
  await for (final line in lines) {
    if (line.trim().isEmpty) continue;
    final response = await processLine(server, line, identity: identity);
    if (response != null) {
      sink.writeln(jsonEncode(response));
      await sink.flush();
    }
  }
}

/// Serves MCP over a localhost TCP socket.
///
/// Any local process can reach the port, so a connection must present a
/// FireRaccoon agent key in `initialize` params before any other method is
/// accepted. The resolved account is scoped to that connection and gates write
/// tools for its lifetime.
Future<ServerSocket> serveTcp({
  required McpServerForConnection server,
  required McpAuthenticator authenticator,
  String host = '127.0.0.1',
  int port = 52872,
  void Function(String message)? onLog,
}) async {
  final socket = await ServerSocket.bind(host, port);
  onLog?.call('MCP server listening on $host:${socket.port}');
  onLog?.call('TCP auth required (FireRaccoon agent key)');
  socket.listen((client) {
    onLog?.call('client connected: ${client.remoteAddress.address}');
    // The sink reports a broken pipe here as well as at the write site; both
    // paths have to be dead ends or the isolate dies.
    client.done.catchError((Object _) => client.destroy());
    unawaited(_serveClient(client, server, authenticator, onLog));
  });
  return socket;
}

/// Longest message accepted from a connection that has not signed in, which has
/// only an `initialize` to send.
const int kMaxUnauthenticatedLine = 64 * 1024;

/// Longest message accepted from an agent. A whole year of transactions written
/// in one call stays well under it.
const int kMaxLine = 16 * 1024 * 1024;

/// Answers one connection until it closes.
///
/// A client that hangs up mid-exchange makes the next write throw. Unhandled,
/// that error would take the whole server down with one rude disconnect, so
/// every failure ends here, at this connection.
Future<void> _serveClient(
  Socket client,
  McpServerForConnection server,
  McpAuthenticator authenticator,
  void Function(String message)? onLog,
) async {
  AgentIdentity? identity;
  McpServer? connectionServer;
  final lines = _boundedLines(
    client,
    () => identity == null ? kMaxUnauthenticatedLine : kMaxLine,
  );
  try {
    await for (final line in lines) {
      if (line.trim().isEmpty) continue;
      if (identity == null) {
        final admission = await admitConnection(line, authenticator);
        if (admission.rejection != null) {
          client.writeln(jsonEncode(admission.rejection));
          await client.flush();
          continue;
        }
        if (admission.silent) continue;
        identity = admission.identity;
        connectionServer = server(admission.identity!, admission.agentKey!);
        onLog?.call(
          'client authenticated as ${identity!.personName} '
          '(${identity.role})',
        );
      }
      final response = await processLine(
        connectionServer!,
        line,
        identity: identity,
      );
      if (response != null) {
        client.writeln(jsonEncode(response));
        // The next message is read once this one is taken. Queued instead, the
        // answers of a client that only sends would grow without end.
        await client.flush();
      }
    }
    onLog?.call('client disconnected');
  } on Object catch (error) {
    onLog?.call('dropping client after failure: $error');
    client.destroy();
  }
}

/// [source] split at newlines, failing once a line passes [limit].
///
/// Any local process can open the port, so what it may make this one hold in
/// memory has to end somewhere. Read one line at a time, a client that sends
/// faster than it is answered waits in the socket rather than here.
Stream<String> _boundedLines(
  Stream<Uint8List> source,
  int Function() limit,
) async* {
  final pending = BytesBuilder(copy: false);
  void hold(Uint8List bytes) {
    pending.add(bytes);
    if (pending.length > limit()) {
      throw const FormatException('message too long');
    }
  }

  await for (final chunk in source) {
    var start = 0;
    var end = chunk.indexOf(0x0a);
    while (end >= 0) {
      hold(Uint8List.sublistView(chunk, start, end));
      yield utf8.decode(pending.takeBytes());
      start = end + 1;
      end = chunk.indexOf(0x0a, start);
    }
    hold(Uint8List.sublistView(chunk, start));
  }
}

/// Outcome of vetting the first message on an unauthenticated connection.
class ConnectionAdmission {
  const ConnectionAdmission.admitted(this.identity, this.agentKey)
    : rejection = null,
      silent = false;

  const ConnectionAdmission.rejected(this.rejection)
    : identity = null,
      agentKey = null,
      silent = false;

  /// A notification arrived before `initialize`: nothing to answer, nothing to
  /// admit.
  const ConnectionAdmission.ignored()
    : identity = null,
      agentKey = null,
      rejection = null,
      silent = true;

  final AgentIdentity? identity;
  final String? agentKey;
  final Map<String, Object?>? rejection;
  final bool silent;
}

/// Vets [line] as the `initialize` that opens an authenticated session.
Future<ConnectionAdmission> admitConnection(
  String line,
  McpAuthenticator authenticator,
) async {
  final decoded = _decode(line);
  if (decoded.malformed != null) {
    return ConnectionAdmission.rejected(decoded.malformed);
  }
  final request = decoded.request!;
  final id = request['id'];
  if (request['method'] != 'initialize') {
    if (id == null) return const ConnectionAdmission.ignored();
    return ConnectionAdmission.rejected(
      _error(
        id,
        -32000,
        'Unauthorized: authenticate via initialize params.apiKey',
      ),
    );
  }

  final params =
      (request['params'] as Map?)?.cast<String, Object?>() ?? const {};
  final key = extractAgentKey(params);
  final identity = key == null ? null : await authenticator.authenticate(key);
  if (identity == null) {
    return ConnectionAdmission.rejected(
      _error(
        id,
        -32000,
        'Unauthorized: unknown, revoked, or missing FireRaccoon agent key. '
        'Issue one in Settings under MCP.',
      ),
    );
  }
  return ConnectionAdmission.admitted(identity, key!);
}

/// Decodes one line and dispatches it against [server].
Future<Map<String, Object?>?> processLine(
  McpServer server,
  String line, {
  AgentIdentity? identity,
}) async {
  final decoded = _decode(line);
  if (decoded.malformed != null) return decoded.malformed;
  final request = decoded.request!;
  try {
    return await server.handle(request, identity: identity);
  } on TypeError {
    // A field of the wrong type, such as params sent as a list. Over stdio one
    // such message would otherwise end the server.
    final id = request['id'];
    return id == null ? null : _error(id, -32602, 'Invalid params');
  }
}

/// A decoded request, or the JSON-RPC error to return instead of one.
class _Decoded {
  const _Decoded.request(this.request) : malformed = null;
  const _Decoded.malformed(this.malformed) : request = null;

  final Map<String, Object?>? request;
  final Map<String, Object?>? malformed;
}

_Decoded _decode(String line) {
  final Object? decoded;
  try {
    decoded = jsonDecode(line);
  } on FormatException {
    return _Decoded.malformed(_error(null, -32700, 'Parse error'));
  }
  if (decoded is! Map) {
    return _Decoded.malformed(_error(null, -32600, 'Invalid Request'));
  }
  return _Decoded.request(decoded.cast<String, Object?>());
}

Map<String, Object?> _error(Object? id, int code, String message) => {
  'jsonrpc': '2.0',
  'id': id,
  'error': {'code': code, 'message': message},
};
