import 'dart:convert';
import 'dart:io';

import 'package:fireraccoon_app_backend/fireraccoon_app_backend.dart';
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
