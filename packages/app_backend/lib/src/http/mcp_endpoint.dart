import 'dart:convert';

import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:fireraccoon_mcp/fireraccoon_mcp.dart';
import 'package:http/http.dart' as http;
import 'package:shelf/shelf.dart';

/// Answers one MCP message posted to the server, for clients that speak MCP
/// over HTTP and for people whose FireRaccoon is a browser tab, which cannot
/// listen for an agent itself.
///
/// Stateless: every message carries its key, so there is no session to keep or
/// to steal. The tools send their calls back through [api] with that same key,
/// so what it may do is decided in the one place that already decides it.
Future<Response> answerMcp(
  Request request, {
  required AgentIdentity identity,
  required String agentKey,
  required Handler api,
}) async {
  final server = McpServer(
    tools: buildTools(
      target: FireflyTarget(
        baseUrl: 'http://localhost/api/firefly',
        bearer: agentKey,
      ),
      httpClient: HandlerClient(api),
      identity: identity,
      appVersion: mcpPackageVersion,
    ),
  );
  final answer = await processLine(
    server,
    await request.readAsString(),
    identity: identity,
  );
  // A notification has no answer, which HTTP says with a bare 202.
  if (answer == null) return Response(202);
  return Response.ok(
    jsonEncode(answer),
    headers: const {'content-type': 'application/json; charset=utf-8'},
  );
}

/// Sends requests straight to [_handler] instead of over the network.
class HandlerClient extends http.BaseClient {
  HandlerClient(this._handler);

  final Handler _handler;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final response = await _handler(
      Request(
        request.method,
        request.url,
        headers: request.headers,
        body: await request.finalize().toBytes(),
      ),
    );
    return http.StreamedResponse(
      response.read(),
      response.statusCode,
      contentLength: response.contentLength,
      headers: response.headers,
      request: request,
    );
  }
}
