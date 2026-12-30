import 'dart:convert';
import 'dart:io';

import 'package:fireraccoon_app_backend/fireraccoon_app_backend.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

import 'helpers/test_store.dart';

const _dataPassword = 'correct-horse-battery';

void main() {
  late Directory tmp;
  late StateRepository repo;
  late AppServer app;
  late List<http.Request> toFirefly;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('fireraccoon_mcp_');
    File('${tmp.path}/index.html').writeAsStringSync('<html></html>');
    final sealed = await openTestStore(
      dataDirPath: tmp.path,
      password: _dataPassword,
    );
    repo = StateRepository(sealed, passwordIterations: kTestPbkdf2Iterations);
    await repo.load();
    await repo.setup(
      adminName: 'Alex',
      adminPassword: 'Password1!',
      fireflyUrl: 'https://firefly.example',
      fireflyToken: 'ff-token-secret',
    );
    toFirefly = [];
    app = AppServer(
      config: ServerConfig(
        mode: FireraccoonMode.server,
        dataDir: tmp.path,
        dataPassword: _dataPassword,
        port: 0,
        webRoot: tmp.path,
      ),
      repository: repo,
      httpClient: MockClient((request) async {
        toFirefly.add(request);
        return http.Response(
          request.method == 'GET'
              ? jsonEncode({
                  'data': [
                    {
                      'id': '7',
                      'attributes': {'name': 'Food'},
                    },
                  ],
                  'meta': {
                    'pagination': {'total_pages': 1},
                  },
                })
              : '',
          request.method == 'GET' ? 200 : 204,
          headers: {'content-type': 'application/vnd.api+json'},
        );
      }),
    );
  });

  tearDown(() async {
    if (tmp.existsSync()) await tmp.delete(recursive: true);
  });

  Future<String> keyFor(String name) async {
    final login = await repo.login(name: name, password: 'Password1!');
    final issued = await repo.issueAgentKey(
      sessionToken: login.token,
      label: 'agent',
    );
    return issued.secret;
  }

  Future<Response> post(Object message, Map<String, String> headers) async =>
      app.handler(
        Request(
          'POST',
          Uri.parse('http://localhost/mcp'),
          headers: headers,
          body: jsonEncode(message),
        ),
      );

  Map<String, Object?> message(
    String method, [
    Map<String, Object?> params = const {},
  ]) => {'jsonrpc': '2.0', 'id': 1, 'method': method, 'params': params};

  Future<Map<String, dynamic>> decoded(Response response) async =>
      jsonDecode(await response.readAsString()) as Map<String, dynamic>;

  test('an agent key signs in, and its tools reach the ledger', () async {
    final auth = {'authorization': 'Bearer ${await keyFor('Alex')}'};

    final hello = await decoded(await post(message('initialize'), auth));
    expect((hello['result'] as Map)['fireraccoon'], {
      'account': isA<Map<String, dynamic>>(),
      'write_access': true,
    });
    final called = await post(
      message('tools/call', {'name': 'get_categories', 'arguments': {}}),
      auth,
    );

    expect(called.statusCode, 200);
    expect(await called.readAsString(), contains('Food'));
    // Through the proxy, which is what holds the token.
    expect(toFirefly.single.url.host, 'firefly.example');
    expect(toFirefly.single.headers['authorization'], 'Bearer ff-token-secret');
  });

  test('a session or its cookie is not an agent key', () async {
    final login = await repo.login(name: 'Alex', password: 'Password1!');
    final hello = message('initialize');

    for (final headers in [
      const <String, String>{},
      {'x-fireraccoon-session': login.token},
      {'cookie': 'fireraccoon_session=${login.token}'},
      {'authorization': 'Bearer ${login.token}'},
    ]) {
      expect((await post(hello, headers)).statusCode, 401);
    }
  });

  test('a viewer key reads and may not write', () async {
    await repo.replacePeopleConfig(
      people: [
        repo.state.people.first,
        {
          'id': 'viewer-1',
          'name': 'Robin',
          'colorValue': 0,
          'avatarKind': 'none',
          'role': 'viewer',
          'createdAt': '2026-01-01T00:00:00.000Z',
          'preferences': <String, dynamic>{},
        },
      ],
      accountOwnerships: const [],
      requirePasswordLogin: true,
      passwordUpdates: const {'viewer-1': 'Password1!'},
    );

    final answer = await post(
      message('tools/call', {
        'name': 'delete_account',
        'arguments': {'account_id': '3'},
      }),
      {'authorization': 'Bearer ${await keyFor('Robin')}'},
    );

    expect(await answer.readAsString(), contains('forbidden'));
    expect(toFirefly, isEmpty);
  });

  test('a notification is taken, and a GET is told to post', () async {
    final auth = {'authorization': 'Bearer ${await keyFor('Alex')}'};

    final taken = await post({
      'jsonrpc': '2.0',
      'method': 'notifications/initialized',
    }, auth);
    final asked = await app.handler(
      Request('GET', Uri.parse('http://localhost/mcp'), headers: auth),
    );

    expect(taken.statusCode, 202);
    expect(asked.statusCode, 405);
  });
}
