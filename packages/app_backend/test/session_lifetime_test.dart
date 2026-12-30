import 'dart:convert';
import 'dart:io';

import 'package:fireraccoon_app_backend/fireraccoon_app_backend.dart';
import 'package:fireraccoon_app_backend/src/crypto/passwords.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

import 'helpers/test_store.dart';

void main() {
  late Directory tmp;
  late DateTime now;
  late SealedStore store;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('fireraccoon_sessions_');
    now = DateTime.utc(2026, 12, 1);
    store = await openTestStore(dataDirPath: tmp.path, password: 'a-password');
  });

  tearDown(() async {
    if (tmp.existsSync()) await tmp.delete(recursive: true);
  });

  Future<StateRepository> open() async {
    final repo = StateRepository(
      store,
      passwordIterations: kTestPbkdf2Iterations,
      clock: () => now,
    );
    await repo.load();
    return repo;
  }

  Future<StateRepository> ready() async {
    final repo = await open();
    await repo.setup(
      adminName: 'Ada',
      adminPassword: 'Password1!',
      fireflyUrl: 'https://firefly.example',
      fireflyToken: 'token',
    );
    return repo;
  }

  Future<String> signIn(StateRepository repo) async =>
      (await repo.login(name: 'Ada', password: 'Password1!')).token;

  test('a session left alone for a month stops working', () async {
    final repo = await ready();
    final token = await signIn(repo);

    now = now.add(const Duration(days: 29));
    expect(repo.personForSession(token), isNotNull);
    now = now.add(const Duration(days: 1));
    expect(repo.personForSession(token), isNull);
  });

  test('a session in use does not', () async {
    final repo = await ready();
    final token = await signIn(repo);

    for (var week = 0; week < 10; week++) {
      now = now.add(const Duration(days: 7));
      await repo.touchSession(token);
    }
    expect(repo.personForSession(token), isNotNull);
    // Kept across a restart, or a server restarted monthly signs everyone out.
    expect((await open()).personForSession(token), isNotNull);
  });

  test('a session from before the limit starts with a full month', () async {
    final repo = await ready();
    final token = await signIn(repo);
    (repo.state.sessions.values.single as Map).remove('lastSeenAt');
    await repo.save();

    now = now.add(const Duration(days: 400));
    final reopened = await open();
    expect(reopened.personForSession(token), isNotNull);
  });

  test('changing a password ends the sessions it opened', () async {
    final repo = await ready();
    final mine = await signIn(repo);
    final stolen = await signIn(repo);

    await repo.replacePeopleConfig(
      people: repo.state.people,
      accountOwnerships: const [],
      requirePasswordLogin: true,
      passwordUpdates: {repo.state.people.single['id'] as String: 'Another1!!'},
      keepSession: mine,
    );

    expect(repo.personForSession(stolen), isNull);
    expect(repo.personForSession(mine), isNotNull);
  });

  test('a name nobody has takes as long as one somebody does', () async {
    final repo = await ready();
    expect(
      decodePasswordHash(repo.absentPersonHash).iterations,
      kTestPbkdf2Iterations,
    );
  });

  test('signing in makes an old hash again at today\'s cost', () async {
    final repo = await ready();
    final auth =
        repo.state.authByPersonId.values.single as Map<String, dynamic>;
    final weak = await hashPassword(
      'Password1!',
      iterations: kTestPbkdf2Iterations ~/ 2,
    );
    auth['passwordHash'] = weak.hash;
    auth['passwordSalt'] = weak.salt;

    await signIn(repo);

    expect(
      decodePasswordHash(auth['passwordHash'] as String).iterations,
      kTestPbkdf2Iterations,
    );
    // Still the same password, for whoever signs in after a restart.
    expect(await signIn(await open()), isNotEmpty);
  });

  test('editing people without touching a password ends nothing', () async {
    final repo = await ready();
    final token = await signIn(repo);
    await repo.replacePeopleConfig(
      people: [
        {...repo.state.people.single, 'name': 'Ada L'},
      ],
      accountOwnerships: const [],
      requirePasswordLogin: true,
    );
    expect(repo.personForSession(token), isNotNull);
  });

  group('over HTTP', () {
    late AppServer app;

    setUp(() async {
      final dir = Directory('${tmp.path}/http')..createSync();
      app = await openTestServer(
        ServerConfig(
          mode: FireraccoonMode.server,
          dataDir: dir.path,
          dataPassword: 'correct-horse-battery',
          port: 0,
          webRoot: '${tmp.path}/none',
        ),
      );
      await app.repository.setup(
        adminName: 'Ada',
        adminPassword: 'Password1!',
        fireflyUrl: 'https://firefly.example',
        fireflyToken: 'token',
      );
    });

    Future<Response> login({Map<String, String> headers = const {}}) async =>
        app.handler(
          Request(
            'POST',
            Uri.parse('http://localhost/api/login'),
            headers: headers,
            body: jsonEncode({'name': 'Ada', 'password': 'Password1!'}),
          ),
        );

    test('the cookie is Secure when the proxy says https', () async {
      final behindTls = await login(headers: {'x-forwarded-proto': 'https'});
      expect(behindTls.headers['set-cookie'], endsWith('; Secure'));

      // On plain http a Secure cookie is dropped, which reads as a sign-in that
      // silently fails.
      final plain = await login();
      expect(plain.headers['set-cookie'], isNot(contains('Secure')));
    });

    test('state stays private when the Firefly address is empty', () async {
      app.repository.state.firefly.url = '';
      final response = await app.handler(
        Request('GET', Uri.parse('http://localhost/api/state')),
      );
      expect(response.statusCode, 401);
      expect(await response.readAsString(), isNot(contains('Ada')));
    });

    test('derivations past the limit are turned away', () async {
      final answers = await Future.wait([for (var i = 0; i < 12; i++) login()]);
      final codes = answers.map((r) => r.statusCode).toList();
      expect(codes.where((c) => c == 200), hasLength(4));
      expect(codes.where((c) => c == 503), hasLength(8));
      // And the places are given back.
      expect((await login()).statusCode, 200);
    });

    /// Adds a viewer called Sam, and signs them in.
    Future<String> viewerSignedIn() async {
      await app.repository.replacePeopleConfig(
        people: [
          ...app.repository.state.people,
          {'id': 'sam', 'name': 'Sam', 'role': 'viewer'},
        ],
        accountOwnerships: const [],
        requirePasswordLogin: true,
        passwordUpdates: {'sam': 'Password2!'},
      );
      return (await app.repository.login(
        name: 'Sam',
        password: 'Password2!',
      )).token;
    }

    Future<Response> send(
      String method,
      String path,
      String token,
      Map<String, Object?> body,
    ) async => app.handler(
      Request(
        method,
        Uri.parse('http://localhost$path'),
        headers: {'authorization': 'Bearer $token'},
        body: jsonEncode(body),
      ),
    );

    test('anyone may change their own password, knowing the old one', () async {
      final here = await viewerSignedIn();
      final elsewhere = (await app.repository.login(
        name: 'Sam',
        password: 'Password2!',
      )).token;
      final ada = (await app.repository.login(
        name: 'Ada',
        password: 'Password1!',
      )).token;
      Future<Response> change(String old, String next) => send(
        'POST',
        '/api/me/password',
        here,
        {'oldPassword': old, 'newPassword': next},
      );

      final wrong = await change('not-it-at-all', 'Password3!');
      expect(wrong.statusCode, 403);
      expect(await wrong.readAsString(), contains('wrong_password'));
      expect((await change('Password2!', 'short')).statusCode, 400);
      expect((await change('Password2!', 'Password3!')).statusCode, 200);

      expect(app.repository.personForSession(here)?['id'], 'sam');
      expect(app.repository.personForSession(elsewhere), isNull);
      expect(app.repository.personForSession(ada), isNotNull);
      await expectLater(
        app.repository.login(name: 'Sam', password: 'Password2!'),
        throwsStateError,
      );
      await app.repository.login(name: 'Sam', password: 'Password3!');
    });

    test('a stolen session cannot be used to guess the password', () async {
      final here = await viewerSignedIn();
      Future<int> guess() async => (await send(
        'POST',
        '/api/me/password',
        here,
        {'oldPassword': 'a wrong guess', 'newPassword': 'Password3!'},
      )).statusCode;

      expect(
        [for (var i = 0; i < 6; i++) await guess()],
        [
          403, 403, 403, 403, 403, 429, //
        ],
      );
    });

    test('a viewer keeps their preferences, and only theirs', () async {
      final here = await viewerSignedIn();
      final saved = await send('PUT', '/api/me/preferences', here, {
        'themeModeName': 'light',
      });
      expect(saved.statusCode, 200);

      final reopened = StateRepository(app.repository.store);
      await reopened.load();
      final people = reopened.snapshotForClient(sessionToken: here)['people'];
      expect(
        {
          for (final person in people as List)
            person['name']: person['preferences'],
        },
        {
          'Ada': isEmpty,
          'Sam': {'themeModeName': 'light'},
        },
      );
    });

    test('an agent key cannot change the person it belongs to', () async {
      final issued = await app.repository.issueAgentKey(
        sessionToken: await viewerSignedIn(),
        label: 'agent',
      );
      for (final (method, path) in [
        ('POST', '/api/me/password'),
        ('PUT', '/api/me/preferences'),
      ]) {
        final response = await send(method, path, issued.secret, {
          'oldPassword': 'Password2!',
          'newPassword': 'Password3!',
        });
        expect(response.statusCode, 403, reason: path);
      }
      await app.repository.login(name: 'Sam', password: 'Password2!');
    });

    test('an agent key cannot revoke or forget keys', () async {
      final session = (await app.repository.login(
        name: 'Ada',
        password: 'Password1!',
      )).token;
      final issued = await app.repository.issueAgentKey(
        sessionToken: session,
        label: 'agent',
      );
      for (final path in ['', '/record']) {
        final response = await app.handler(
          Request(
            'DELETE',
            Uri.parse(
              'http://localhost/api/agent-keys/${issued.key['id']}$path',
            ),
            headers: {'authorization': 'Bearer ${issued.secret}'},
          ),
        );
        expect(response.statusCode, 403);
      }
      expect(app.repository.identityForAgentKey(issued.secret), isNotNull);
    });
  });
}
