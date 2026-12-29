import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fireraccoon_app_backend/fireraccoon_app_backend.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

import 'helpers/test_store.dart';

void main() {
  late Directory tmp;
  const storePassword = 'Store-Password1!';

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('fireraccoon-proxy');
  });

  tearDown(() async {
    if (tmp.existsSync()) await tmp.delete(recursive: true);
  });

  /// A server with one signed-in admin and a recording upstream.
  Future<({AppServer app, String session, List<Uri> asked})> ready({
    Map<String, String> upstreamHeaders = const {
      'content-type': 'application/vnd.api+json',
    },
    bool hangs = false,
  }) async {
    final asked = <Uri>[];
    final client = MockClient((request) async {
      asked.add(request.url);
      if (hangs) await Completer<void>().future;
      return http.Response('{"data":[]}', 200, headers: upstreamHeaders);
    });
    final app = AppServer(
      config: ServerConfig(
        mode: FireraccoonMode.server,
        dataDir: tmp.path,
        dataPassword: storePassword,
        port: 0,
        webRoot: tmp.path,
      ),
      httpClient: client,
      fireflyTimeout: Duration(milliseconds: hangs ? 10 : 60000),
      passwordIterations: kTestPbkdf2Iterations,
      storeIterations: kTestPbkdf2Iterations,
    );
    await app.unlockStore(
      password: storePassword,
      confirmPassword: storePassword,
    );
    await app.repository.setup(
      adminName: 'Alex',
      adminPassword: 'Password1!',
      fireflyUrl: 'https://firefly.example',
      fireflyToken: 'ff-token-secret',
    );
    final login = await app.repository.login(
      name: 'Alex',
      password: 'Password1!',
    );
    return (app: app, session: login.token, asked: asked);
  }

  Future<Response> proxy(
    AppServer app,
    String session,
    String path, {
    String method = 'GET',
  }) async {
    return await app.handler(
      Request(
        method,
        Uri.parse('http://localhost/api/firefly/$path'),
        headers: {'x-fireraccoon-session': session},
      ),
    );
  }

  test('an API path is proxied through', () async {
    final (app: app, session: session, asked: asked) = await ready();

    final response = await proxy(app, session, 'api/v1/accounts?limit=2');

    expect(response.statusCode, 200);
    expect(asked.single.toString(), contains('/api/v1/accounts'));
    expect(asked.single.queryParameters['limit'], '2');
  });

  test('a path outside the API is refused', () async {
    // The token this attaches is the installation's own, so an unrestricted
    // path would reach any address on the Firefly host carrying it.
    final (app: app, session: session, asked: asked) = await ready();

    final response = await proxy(app, session, 'login');

    expect(response.statusCode, 404);
    expect(asked, isEmpty);
  });

  test('a traversal out of the API is refused', () async {
    final (app: app, session: session, asked: asked) = await ready();

    final response = await proxy(app, session, 'api/../../secrets');

    expect(response.statusCode, 404);
    expect(asked, isEmpty);
  });

  test('an encoded traversal is refused too', () async {
    // Left as it is by this server, and decoded by the proxy in front of
    // Firefly, which would then climb out of the part that may be written.
    final (app: app, session: session, asked: asked) = await ready();

    for (final path in [
      'api/v1/accounts/..%2fusers',
      'api/v1/accounts/..%2F..%2Fv1%2Fusers',
      'api/v1/accounts/..%5cusers',
    ]) {
      final response = await proxy(app, session, path, method: 'POST');
      expect(response.statusCode, 404, reason: path);
    }
    expect(asked, isEmpty);

    // A tag may hold a slash, and two dots that climb nowhere.
    final tag = await proxy(app, session, 'api/v1/tags/a%2Fb..c');
    expect(tag.statusCode, 200);
    expect(asked.single.path, '/api/v1/tags/a%2Fb..c');
  });

  test('only the ledger can be written through the proxy', () async {
    final (app: app, session: session, asked: asked) = await ready();

    for (final (method, path) in [
      ('POST', 'api/v1/webhooks'),
      ('PUT', 'api/v1/configuration/configuration.is_demo_site'),
      ('DELETE', 'api/v1/data/destroy'),
      ('POST', 'api/v1/users'),
      ('POST', 'api/v1/transactions/../webhooks'),
    ]) {
      final response = await proxy(app, session, path, method: method);
      expect(response.statusCode, 403, reason: '$method $path');
    }
    expect(asked, isEmpty);

    final write = await proxy(
      app,
      session,
      'api/v1/transactions/5',
      method: 'DELETE',
    );
    expect(write.statusCode, 200);
    expect(write.headers['content-security-policy'], 'sandbox');
  });

  test(
    'a Firefly that never answers is a 504, not a held connection',
    () async {
      final (app: app, session: session, asked: _) = await ready(hangs: true);

      final response = await proxy(app, session, 'api/v1/accounts');

      expect(response.statusCode, 504);
      expect(await response.readAsString(), isNot(contains('saved')));

      // Firefly goes on with a write nobody waits for any more.
      final write = await proxy(app, session, 'api/v1/tags', method: 'POST');
      expect(write.statusCode, 504);
      expect(await write.readAsString(), contains('may still have been saved'));
    },
  );

  test('an upstream cookie is not passed on', () async {
    // Firefly's cookies belong to Firefly. Forwarded, they land scoped to this
    // origin, where they mean nothing and can collide with the session cookie
    // this server sets.
    final (app: app, session: session, asked: _) = await ready(
      upstreamHeaders: const {
        'content-type': 'application/vnd.api+json',
        'set-cookie': 'firefly_session=upstream-value; Path=/',
      },
    );

    final response = await proxy(app, session, 'api/v1/accounts');

    expect(response.statusCode, 200);
    expect(response.headers.containsKey('set-cookie'), isFalse);
  });

  test('the length Firefly announced does not outlive its encoding', () async {
    final (app: app, session: session, asked: _) = await ready(
      upstreamHeaders: {
        'content-type': 'application/json',
        'content-encoding': 'gzip',
        'content-length': '5',
      },
    );
    final response = await proxy(app, session, 'api/v1/about');
    expect(response.headers['content-length'], isNot('5'));
    expect(await response.readAsString(), '{"data":[]}');
  });

  test('an unauthenticated caller reaches nothing', () async {
    final (app: app, session: _, asked: asked) = await ready();

    final response = await app.handler(
      Request('GET', Uri.parse('http://localhost/api/firefly/api/v1/accounts')),
    );

    expect(response.statusCode, 401);
    expect(asked, isEmpty);
  });

  test('every place a session can arrive is checked the same way', () async {
    // The header and the cookie were returned exactly as presented while only a
    // bearer was resolved, so what this helper meant depended on which header
    // the token arrived in.
    final (app: app, session: session, asked: asked) = await ready();

    Future<int> statusWith(Map<String, String> headers) async {
      final response = await app.handler(
        Request(
          'GET',
          Uri.parse('http://localhost/api/firefly/api/v1/accounts'),
          headers: headers,
        ),
      );
      return response.statusCode;
    }

    // A real session works from all three.
    expect(await statusWith({'x-fireraccoon-session': session}), 200);
    expect(await statusWith({'authorization': 'Bearer $session'}), 200);
    expect(await statusWith({'cookie': 'fireraccoon_session=$session'}), 200);

    // An invented one works from none of them.
    expect(await statusWith({'x-fireraccoon-session': 'not-a-session'}), 401);
    expect(await statusWith({'authorization': 'Bearer not-a-session'}), 401);
    expect(
      await statusWith({'cookie': 'fireraccoon_session=not-a-session'}),
      401,
    );

    // Only the six that carried a real session reached upstream.
    expect(asked, hasLength(3));
  });

  test('the cookie alone reads but never writes', () async {
    // A browser attaches the cookie for any app on the same host, whatever its
    // port, so a form posted from one of those arrives signed in.
    final (app: app, session: session, asked: asked) = await ready();

    Future<int> post(Map<String, String> headers) async {
      final response = await app.handler(
        Request(
          'POST',
          Uri.parse('http://localhost/api/firefly/api/v1/tags'),
          headers: {
            'content-type': 'application/x-www-form-urlencoded',
            ...headers,
          },
          body: 'tag=planted',
        ),
      );
      return response.statusCode;
    }

    expect(await post({'cookie': 'fireraccoon_session=$session'}), 401);
    expect(asked, isEmpty);

    expect(
      await post({
        'cookie': 'fireraccoon_session=$session',
        'x-fireraccoon-session': session,
      }),
      200,
    );
  });

  test('no answer of its own may be kept by a cache', () async {
    final (app: app, session: session, asked: _) = await ready();

    final response = await app.handler(
      Request(
        'GET',
        Uri.parse('http://localhost/api/state/backup-secrets'),
        headers: {'x-fireraccoon-session': session},
      ),
    );

    expect(response.statusCode, 200);
    expect(response.headers['cache-control'], 'no-store');
  });

  test('setup needs the data password, not just first arrival', () async {
    // Setup cannot require a session: there is nobody to authenticate until it
    // succeeds. That made first boot a race, and the winner became admin and
    // inherited the bootstrapped Firefly token.
    final tmp2 = await Directory.systemTemp.createTemp('fireraccoon-setup');
    addTearDown(() async {
      if (tmp2.existsSync()) await tmp2.delete(recursive: true);
    });

    final app = await openTestServer(
      ServerConfig(
        mode: FireraccoonMode.server,
        dataDir: tmp2.path,
        dataPassword: 'Store-Password1!',
        port: 0,
        webRoot: tmp2.path,
      ),
    );

    Future<Response> attemptSetup(String dataPassword) async {
      return await app.handler(
        Request(
          'POST',
          Uri.parse('http://localhost/api/setup'),
          body: jsonEncode({
            'adminName': 'Whoever',
            'adminPassword': 'Password1!',
            'dataPassword': dataPassword,
            'fireflyUrl': 'https://firefly.example',
            'fireflyToken': 'ff-token-secret',
          }),
          headers: const {'content-type': 'application/json'},
        ),
      );
    }

    // Arriving first is not enough.
    expect((await attemptSetup('')).statusCode, 403);
    expect((await attemptSetup('Not-The-Password1!')).statusCode, 403);
    expect(app.repository.state.people, isEmpty);

    // The operator knows it.
    final ok = await attemptSetup('Store-Password1!');
    expect(ok.statusCode, 200);
    expect(app.repository.state.people, hasLength(1));
  });
}
