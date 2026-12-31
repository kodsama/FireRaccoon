import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fireraccoon_app_backend/fireraccoon_app_backend.dart';
import 'package:fireraccoon_app_backend/src/crypto/passwords.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

import 'helpers/test_store.dart';

const _storePassword = 'Store-Password1!';

void main() {
  late Directory tmp;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('fireraccoon_access_');
  });

  tearDown(() async {
    if (tmp.existsSync()) await tmp.delete(recursive: true);
  });

  AppServer locked({
    http.Client? client,
    DateTime Function()? clock,
    List<String> trustedProxies = const [],
    Duration signInBodyTimeout = const Duration(seconds: 15),
  }) => AppServer(
    config: ServerConfig(
      mode: FireraccoonMode.server,
      dataDir: tmp.path,
      port: 0,
      webRoot: tmp.path,
      trustedProxies: trustedProxies,
    ),
    httpClient: client,
    clock: clock,
    signInBodyTimeout: signInBodyTimeout,
    passwordIterations: kTestPbkdf2Iterations,
    storeIterations: kTestPbkdf2Iterations,
  );

  Future<Response> send(
    AppServer app,
    String method,
    String path, {
    Object? body,
    String? session,
    Map<String, String> headers = const {},
    String? from,
  }) async => await app.handler(
    Request(
      method,
      Uri.parse('http://localhost$path'),
      body: body is String || body is Stream<List<int>> || body == null
          ? body
          : jsonEncode(body),
      headers: {'x-fireraccoon-session': ?session, ...headers},
      context: {
        if (from != null) 'shelf.io.connection_info': _Connection(from),
      },
    ),
  );

  Future<Map<String, dynamic>> json(Response response) async =>
      jsonDecode(await response.readAsString()) as Map<String, dynamic>;

  /// An unlocked server with an admin, Alex, and a viewer, Vic.
  Future<({AppServer app, String admin, String viewer})> household({
    http.Client? client,
    DateTime Function()? clock,
    Duration signInBodyTimeout = const Duration(seconds: 15),
  }) async {
    final app = locked(
      client: client,
      clock: clock,
      signInBodyTimeout: signInBodyTimeout,
    );
    await app.unlockStore(
      password: _storePassword,
      confirmPassword: _storePassword,
    );
    final repo = app.repository;
    final alex = await repo.setup(
      adminName: 'Alex',
      adminPassword: 'Password1!',
      fireflyUrl: 'https://firefly.example',
      fireflyToken: 'ff-token-secret',
    );
    await repo.replacePeopleConfig(
      people: [
        alex,
        {'id': 'vic', 'name': 'Vic', 'role': 'viewer'},
      ],
      accountOwnerships: const [],
      requirePasswordLogin: true,
      passwordUpdates: {'vic': 'Password2!'},
    );
    final admin = await repo.login(name: 'Alex', password: 'Password1!');
    final viewer = await repo.login(name: 'Vic', password: 'Password2!');
    return (app: app, admin: admin.token, viewer: viewer.token);
  }

  group('creating the store', () {
    test('takes the code from the log', () async {
      final app = locked();
      final password = {
        'password': _storePassword,
        'confirmPassword': _storePassword,
      };

      final refused = await send(
        app,
        'POST',
        '/api/store/unlock',
        body: password,
      );
      expect(refused.statusCode, 403);
      expect((await json(refused))['code'], 'setup_code_required');
      expect(app.storeExists, isFalse);

      final created = await send(
        app,
        'POST',
        '/api/store/unlock',
        body: {...password, 'setupCode': app.setupCode.toLowerCase()},
      );
      expect(created.statusCode, 200);
      expect(app.storeExists, isTrue);
    });

    test('opening one that exists does not', () async {
      await openTestStore(dataDirPath: tmp.path, password: _storePassword);
      final opened = await send(
        locked(),
        'POST',
        '/api/store/unlock',
        body: {'password': _storePassword},
      );
      expect(opened.statusCode, 200);
    });

    test('refuses the password of the examples', () {
      const placeholder = 'CHANGE_ME_DATA_PASSWORD';
      expect(
        locked().unlockStore(
          password: placeholder,
          confirmPassword: placeholder,
        ),
        throwsArgumentError,
      );
    });

    test('a store made with that password still opens', () async {
      const placeholder = 'CHANGE_ME_DATA_PASSWORD';
      await openTestStore(dataDirPath: tmp.path, password: placeholder);
      final app = locked();
      await app.unlockStore(password: placeholder);
      expect(app.isStoreLocked, isFalse);
    });
  });

  group('signing in', () {
    Future<Response> guess(
      AppServer app,
      String name, {
      Map<String, String> headers = const {},
    }) => send(
      app,
      'POST',
      '/api/login',
      body: {'name': name, 'password': 'wrong-password'},
      headers: headers,
    );

    test('a new name each time does not start the count again', () async {
      final (:app, admin: _, viewer: _) = await household();
      for (var i = 0; i < 30; i++) {
        expect((await guess(app, 'name$i')).statusCode, 401);
      }
      expect((await guess(app, 'another')).statusCode, 429);
    });

    test('an unnamed proxy is not locked out for everybody', () async {
      final (:app, admin: _, viewer: _) = await household();
      const headers = {'x-forwarded-for': '203.0.113.9'};
      for (var i = 0; i < 31; i++) {
        await guess(app, 'name$i', headers: headers);
      }
      expect((await guess(app, 'x', headers: headers)).statusCode, 401);
    });

    test('from outside, naming a proxy does not lift the limit', () async {
      final (:app, admin: _, viewer: _) = await household();
      Future<Response> spray(int i) => send(
        app,
        'POST',
        '/api/login',
        body: {'name': 'name$i', 'password': 'wrong-password'},
        headers: {'x-forwarded-for': '10.0.0.$i'},
        from: '203.0.113.9',
      );
      for (var i = 0; i < 30; i++) {
        expect((await spray(i)).statusCode, 401);
      }
      expect((await spray(30)).statusCode, 429);
    });

    test('a body that never comes keeps nobody else out', () async {
      final (:app, admin: _, viewer: _) = await household(
        signInBodyTimeout: const Duration(milliseconds: 300),
      );
      final stalled = [
        for (var i = 0; i < 8; i++)
          send(
            app,
            'POST',
            i.isEven ? '/api/login' : '/api/setup',
            body: StreamController<List<int>>().stream,
          ),
      ];
      final signedIn = await send(
        app,
        'POST',
        '/api/login',
        body: {'name': 'Alex', 'password': 'Password1!'},
      );
      expect(signedIn.statusCode, 200);
      for (final response in await Future.wait(stalled)) {
        expect(response.statusCode, 408);
      }
    });

    test('a name that is no text is a wrong one, not a crash', () async {
      final (:app, admin: _, viewer: _) = await household();
      final answer = await send(
        app,
        'POST',
        '/api/login',
        body: {'name': 1, 'password': true},
      );
      expect(answer.statusCode, 401);
      final list = await send(app, 'POST', '/api/setup', body: '[]');
      expect(list.statusCode, 409, reason: 'already set up');
      expect(
        (await send(
          locked(),
          'POST',
          '/api/store/unlock',
          body: '[1]',
        )).statusCode,
        400,
      );
    });

    test('a person keeps their 50 latest sessions', () async {
      var now = DateTime.utc(2026);
      final (:app, admin: _, viewer: _) = await household();
      final repo = StateRepository(
        app.repository.store,
        passwordIterations: kTestPbkdf2Iterations,
        clock: () => now = now.add(const Duration(seconds: 1)),
      );
      await repo.load();
      repo.state.sessions.clear();
      final tokens = [
        for (var i = 0; i < 51; i++)
          (await repo.login(name: 'Alex', password: 'Password1!')).token,
      ];
      expect(repo.state.sessions, hasLength(50));
      expect(repo.personForSession(tokens.first), isNull);
      expect(repo.personForSession(tokens.last), isNotNull);
    });
  });

  group('Firefly', () {
    test('only an admin reads about the installation', () async {
      final asked = <String>[];
      final (:app, :admin, :viewer) = await household(
        client: MockClient((request) async {
          asked.add(request.url.path);
          return http.Response('{}', 200);
        }),
      );
      for (final path in [
        'users',
        'webhooks/1',
        'webhooks%2F1',
        'configuration',
      ]) {
        final target = '/api/firefly/api/v1/$path';
        expect(
          (await send(app, 'GET', target, session: viewer)).statusCode,
          403,
        );
        expect(
          (await send(app, 'GET', target, session: admin)).statusCode,
          200,
        );
      }
      expect(asked, hasLength(4));
      final accounts = await send(
        app,
        'GET',
        '/api/firefly/api/v1/accounts',
        session: viewer,
      );
      expect(accounts.statusCode, 200);
    });

    test('a body on a read is not held or passed on', () async {
      var length = -1;
      final (:app, admin: _, :viewer) = await household(
        client: MockClient((request) async {
          length = request.bodyBytes.length;
          return http.Response('{}', 200);
        }),
      );
      await send(
        app,
        'GET',
        '/api/firefly/api/v1/accounts',
        session: viewer,
        body: 'x' * 1000,
      );
      expect(length, 0);
    });
  });

  group('agent keys', () {
    test('cannot change settings or pictures', () async {
      final (:app, :admin, viewer: _) = await household();
      final key = await app.repository.issueAgentKey(
        sessionToken: admin,
        label: 'agent',
      );
      final id = app.repository.personForSession(admin)!['id'];
      for (final path in ['/api/state/undo', '/api/avatars/$id']) {
        final body = {'pngBase64': 'AA=='};
        expect(
          (await send(
            app,
            'PUT',
            path,
            session: key.secret,
            body: body,
          )).statusCode,
          403,
          reason: path,
        );
        expect(
          (await send(app, 'PUT', path, session: admin, body: body)).statusCode,
          200,
          reason: path,
        );
      }
    });

    test('keep the 50 last revoked', () async {
      final (:app, :admin, viewer: _) = await household();
      final repo = app.repository;
      repo.state.agentKeys.addAll([
        for (var i = 0; i < 60; i++)
          {
            'id': 'old$i',
            'personId': repo.personForSession(admin)!['id'],
            'revokedAt': DateTime.utc(2026, 1, 1, 0, i).toIso8601String(),
          },
      ]);
      await repo.issueAgentKey(sessionToken: admin, label: 'new');
      final ids = [for (final key in repo.state.agentKeys) key['id']];
      expect(ids, hasLength(51));
      expect(ids, isNot(contains('old9')));
      expect(ids, contains('old10'));
    });
  });

  test('a password changed while an admin saves people is kept', () async {
    final (:app, :admin, :viewer) = await household();
    final repo = app.repository;
    final people = [
      for (final person in repo.state.people) Map<String, dynamic>.of(person),
    ];
    // Alex's derivation is under way when Vic's change lands.
    final saving = repo.replacePeopleConfig(
      people: people,
      accountOwnerships: const [],
      requirePasswordLogin: true,
      passwordUpdates: {people.first['id'] as String: 'Password3!'},
      keepSession: admin,
    );
    final other = await hashPassword('Password4!', iterations: 1);
    (repo.state.authByPersonId['vic'] as Map)
      ..['passwordHash'] = other.hash
      ..['passwordSalt'] = other.salt;
    await saving;
    expect(
      (repo.state.authByPersonId['vic'] as Map)['passwordHash'],
      other.hash,
    );
  });

  test('a backup file cannot be named around its owner', () async {
    final store = SealedBackupStore(
      await openTestStore(dataDirPath: tmp.path, password: _storePassword),
    );
    await store.claim('b1', 'alex');
    expect(() => store.put('b1', './owner', [1]), throwsArgumentError);
    expect(() => store.deleteBackup('.'), throwsArgumentError);
    expect(await store.isOwnedBy('b1', 'alex'), isTrue);
  });

  test('another spelling of a backup meets the same owner', () async {
    final store = SealedBackupStore(
      await openTestStore(dataDirPath: tmp.path, password: _storePassword),
    );
    await store.claim('20260901T1200', 'alex');
    expect(await store.exists('20260901t1200'), isTrue);
    expect(await store.exists('20260901T1201'), isFalse);
  });

  test('what the API does not have is no page of the web app', () async {
    await File('${tmp.path}/index.html').writeAsString('<html>app</html>');
    final (:app, :admin, viewer: _) = await household(
      client: MockClient((_) async => http.Response('{"message":"none"}', 404)),
    );
    for (final path in [
      '/api/firefly/api/v1/transactions/9',
      '/api/backups/20260901T1200/files/manifest.json',
      '/api/nothing-here',
    ]) {
      final response = await send(app, 'GET', path, session: admin);
      expect(response.statusCode, 404, reason: path);
      expect(await response.readAsString(), isNot(contains('<html>')));
    }
    final page = await send(app, 'GET', '/transactions');
    expect(await page.readAsString(), contains('app'));
  });

  test('each person has their own undo history', () async {
    final (:app, :admin, viewer: _) = await household();
    final repo = app.repository;
    await repo.replacePeopleConfig(
      people: [
        ...repo.state.people,
        {'id': 'kim', 'name': 'Kim', 'role': 'user'},
      ],
      accountOwnerships: const [],
      requirePasswordLogin: true,
      passwordUpdates: {'kim': 'Password3!'},
      keepSession: admin,
    );
    final kim = (await repo.login(name: 'Kim', password: 'Password3!')).token;
    repo.state.undo['entries'] = ['shared'];

    Future<Object?> entries(String session) async =>
        ((await json(
              await send(app, 'GET', '/api/state', session: session),
            ))['undo']
            as Map)['entries'];
    Future<void> save(String session, String entry) => send(
      app,
      'PUT',
      '/api/state/undo',
      session: session,
      body: {
        'entries': [entry],
      },
    );

    expect(await entries(kim), ['shared']);
    await save(admin, 'by Alex');
    await save(kim, 'by Kim');
    expect(await entries(admin), ['by Alex']);
    expect(await entries(kim), ['by Kim']);

    final reread = StateRepository(repo.store);
    await reread.load();
    expect(reread.state.undoByPerson.keys, hasLength(2));
  });
}

class _Connection implements HttpConnectionInfo {
  _Connection(String address) : remoteAddress = InternetAddress(address);

  @override
  final InternetAddress remoteAddress;

  @override
  int get localPort => 8080;

  @override
  int get remotePort => 50000;
}
