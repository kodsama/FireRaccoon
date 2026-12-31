import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';

import '../config.dart';
import 'attempt_limiter.dart';
import '../crypto/passwords.dart';
import '../crypto/sealed_store.dart';
import '../store/sealed_backup_store.dart';
import '../store/state_repository.dart';
import 'body_limit.dart';
import 'mcp_endpoint.dart';
import 'caller_address.dart';
import 'web_files.dart';

const _sessionCookie = 'fireraccoon_session';
const _sessionHeader = 'x-fireraccoon-session';
const _minDataPasswordLength = 10;

/// Password derivations allowed at once. Each is about a second of one core and
/// anyone who can reach the sign-in page can ask for one, so past this the
/// answer is to come back rather than to queue without end.
const _maxDerivations = 4;

/// The part of Firefly's API that is the ledger, which is all that may be
/// written through here.
///
/// The token attached is the installation owner's, and Firefly lets it change
/// configuration and users, empty the ledger, and register webhooks that go on
/// sending data out after the person who made one has lost their access.
final _writableFireflyPath = RegExp(
  '^/api/v1/(accounts|attachments|bills|budgets|categories|currencies|'
  'object-groups|piggy-banks|preferences|recurrences|rule-groups|rules|tags|'
  r'transaction-journals|transaction-links|transactions)(/|$)',
);

/// What Firefly tells its owner about the installation rather than the ledger:
/// who else has an account, where webhooks send data, how it is set up.
final _ownersFireflyPath = RegExp(
  r'^/api/v1/(configuration|user-groups|users|webhooks)(/|$)',
);

/// Two dots standing alone between separators, encoded or not.
///
/// Encoded ones survive normalising here. Whatever stands in front of Firefly
/// may decode them, and climb out of the part [_writableFireflyPath] allows.
final _climbingPath = RegExp(
  r'(^|/|\\|%2f|%5c)(\.|%2e){2}(/|\\|%2f|%5c|$)',
  caseSensitive: false,
);

final _encodedSlash = RegExp('%2f|%5c', caseSensitive: false);

/// Builds and serves the FireRaccoon server-mode HTTP API + static web UI.
///
/// When [DATA_PASSWORD] is unset, the process starts **locked** and the UI
/// collects the password via [POST /api/store/unlock] (create or unlock).
class AppServer {
  AppServer({
    required this.config,
    this._repository,
    http.Client? httpClient,
    DateTime Function()? clock,
    this.passwordIterations = kPbkdf2Iterations,
    this.fireflyTimeout = const Duration(minutes: 2),
    this.signInBodyTimeout = const Duration(seconds: 15),
    this.storeIterations = kStorePbkdf2Iterations,
  }) : _http = httpClient ?? http.Client(),
       _clock = clock ?? DateTime.now;

  /// Derivation costs, lowered by tests so a suite does not pay production
  /// price for every store it opens and every password it sets.
  final int passwordIterations;

  /// How long Firefly may take before the caller is told. A proxied call would
  /// otherwise hold its connection for as long as Firefly hung.
  final Duration fireflyTimeout;

  /// How long a name and a password may take to arrive.
  final Duration signInBodyTimeout;
  final int storeIterations;

  final ServerConfig config;
  StateRepository? _repository;
  final http.Client _http;

  /// Injectable so a test can spend a lockout without waiting one out.
  final DateTime Function() _clock;

  /// Failed sign-ins, and failed attempts at the data password. Separate
  /// allowances: locking one out must not lock the other.
  final AttemptLimiter _loginAttempts = AttemptLimiter(
    maxAttempts: 5,
    lockout: const Duration(minutes: 15),
    window: const Duration(minutes: 15),
  );

  /// All of one caller's failed sign-ins, whatever the names. The other one
  /// starts afresh with every name, and there is no end of names.
  final AttemptLimiter _callerAttempts = AttemptLimiter(
    maxAttempts: 30,
    lockout: const Duration(minutes: 15),
    window: const Duration(minutes: 15),
  );
  final AttemptLimiter _unlockAttempts = AttemptLimiter(
    maxAttempts: 5,
    lockout: const Duration(minutes: 15),
    window: const Duration(minutes: 15),
  );

  StateRepository get repository {
    final repo = _repository;
    if (repo == null) {
      throw StateError('Encrypted store is locked');
    }
    return repo;
  }

  bool get isStoreLocked => _repository == null;

  bool get storeExists => SealedStore.exists(config.dataDir);

  /// What a browser has to send to create the store, printed in the log.
  ///
  /// Whoever creates it chooses the data password, becomes the admin and is
  /// handed the Firefly token from the environment. Reading the log takes the
  /// operator; reaching the port does not.
  final String setupCode = _newSetupCode();

  static String _newSetupCode() {
    // Without the letters and digits that are easily read as each other.
    const alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
    final random = Random.secure();
    String part() =>
        [for (var i = 0; i < 5; i++) alphabet[random.nextInt(alphabet.length)]]
            .join();
    return '${part()}-${part()}';
  }

  /// Starts unlocked when [config.dataPassword] is set; otherwise locked until
  /// [unlockStore] is called from the UI.
  ///
  /// Env [DATA_PASSWORD] is treated as confirmed: empty [DATA_DIR] creates a
  /// new sealed store on boot (Docker first start).
  static Future<AppServer> open(
    ServerConfig config, {
    int passwordIterations = kPbkdf2Iterations,
    int storeIterations = kStorePbkdf2Iterations,
  }) async {
    final server = AppServer(
      config: config,
      passwordIterations: passwordIterations,
      storeIterations: storeIterations,
    );
    final password = config.dataPassword;
    if (password != null && password.isNotEmpty) {
      await server.unlockStore(password: password, confirmPassword: password);
    }
    return server;
  }

  Future<void> unlockStore({
    required String password,
    String? confirmPassword,
  }) async {
    if (password.length < _minDataPasswordLength) {
      throw ArgumentError(
        'Password must be at least $_minDataPasswordLength characters',
      );
    }
    final exists = SealedStore.exists(config.dataDir);
    if (exists) {
      // Existing encrypted DATA_DIR: unlock only (no create).
    } else {
      // Empty DATA_DIR: create a new sealed store (require confirmation).
      if (password.startsWith('CHANGE_ME')) {
        throw ArgumentError(
          'DATA_PASSWORD is still the placeholder from the example, which '
          'anyone can read. Choose your own before the first start.',
        );
      }
      if (confirmPassword == null || confirmPassword != password) {
        throw ArgumentError('Password confirmation does not match');
      }
    }
    final sealed = await SealedStore.open(
      dataDirPath: config.dataDir,
      password: password,
      iterations: storeIterations,
    );
    final repo = StateRepository(
      sealed,
      passwordIterations: passwordIterations,
    );
    await repo.load();
    await repo.applyBootstrap(
      fireflyUrl: config.bootstrapFireflyUrl,
      fireflyToken: config.bootstrapFireflyToken,
    );
    _repository = repo;
  }

  /// The routes alone, for calls the server makes to itself.
  late final Handler _apiHandler = _api.call;

  late final Router _api = Router()
    ..get('/api/capabilities', _capabilities)
    ..get('/config.json', _configJson)
    ..post('/api/store/unlock', _unlock)
    ..post('/api/setup', _setup)
    ..post('/api/login', _login)
    ..post('/api/logout', _logout)
    ..get('/api/me', _me)
    ..put('/api/me/preferences', _putOwnPreferences)
    ..post('/api/me/password', _changeOwnPassword)
    ..get('/api/state', _state)
    ..get('/api/state/backup-secrets', _backupSecrets)
    ..put('/api/state/undo', _putUndo)
    ..put('/api/state/firefly', _putFirefly)
    ..put('/api/state/people', _putPeople)
    ..get('/api/agent-keys', _listAgentKeys)
    ..post('/api/agent-keys', _issueAgentKey)
    ..get('/api/agent-keys/<keyId>/secret', _revealAgentKey)
    ..delete('/api/agent-keys/<keyId>/record', _forgetAgentKey)
    ..delete('/api/agent-keys/<keyId>', _revokeAgentKey)
    ..get('/api/backups', _listBackups)
    ..get('/api/backups/<backupId>/files/<file|.*>', _getBackupFile)
    ..put('/api/backups/<backupId>/files/<file|.*>', _putBackupFile)
    ..delete('/api/backups/<backupId>', _deleteBackup)
    ..get('/api/avatars/<personId>', _getAvatar)
    ..put('/api/avatars/<personId>', _putAvatar)
    ..all('/api/firefly/<path|.*>', _fireflyProxyTagged)
    ..all('/api/firefly', _fireflyProxyRoot)
    ..all('/mcp', _mcp);

  Handler get handler {
    final web = Directory(config.webRoot).existsSync()
        ? webFiles(config.webRoot)
        : null;
    // By path, not by a 404: the web app answers any path with its page, and
    // what the API says is not there came back as that page with a 200.
    Future<Response> route(Request request) async {
      final path = request.url.path;
      final ours =
          path == 'mcp' || path == 'config.json' || path.startsWith('api/');
      return ours || web == null ? _api.call(request) : web(request);
    }

    return Pipeline()
        .addMiddleware(logRequests())
        .addMiddleware(_cors)
        .addMiddleware(limitBodies)
        .addMiddleware(_recordCredentialUse)
        .addHandler(route);
  }

  Future<HttpServer> serve() async {
    final server = await shelf_io.serve(
      handler,
      InternetAddress.anyIPv4,
      config.port,
    );
    // Reaches the answers passed on from Firefly, which are streamed: a page of
    // transactions is mostly repeated field names and shrinks tenfold.
    server.autoCompress = true;
    return server;
  }

  /// Whether the store is being opened. Two people creating it at once would
  /// each write a header, and what one key seals the other cannot open.
  bool _unlocking = false;

  int _derivations = 0;

  /// Runs [derive], or answers 503 when enough of them are already running.
  ///
  /// The body is in before a place is taken. Waited for afterwards, a few
  /// callers who announced one and never sent it kept everybody signed out.
  Future<Response> _derivation(
    Request request,
    Future<Response> Function(Request) derive,
  ) async {
    final String body;
    try {
      body = await request.readAsString().timeout(signInBodyTimeout);
    } on TimeoutException {
      return _json({
        'ok': false,
        'error': 'The request took too long to arrive',
      }, status: 408);
    }
    if (_derivations >= _maxDerivations) return _busy();
    _derivations++;
    try {
      return await derive(request.change(body: body));
    } finally {
      _derivations--;
    }
  }

  /// What was sent under [name], or null when it is not text.
  static String? _text(Map<String, dynamic> body, String name) {
    final value = body[name];
    return value is String ? value : null;
  }

  /// [text] as a JSON object. Anything else is answered as malformed.
  static Map<String, dynamic> _object(String text) {
    final decoded = jsonDecode(text);
    if (decoded is Map<String, dynamic>) return decoded;
    throw const FormatException('not an object');
  }

  Response _busy() => _json(
    {'ok': false, 'error': 'The server is busy. Try again in a moment.'},
    status: 503,
    headers: {'retry-after': '2'},
  );

  /// Stamps `lastUsedAt` on whichever agent key carried this request, and keeps
  /// a session in use from running out.
  ///
  /// One middleware rather than a call per handler, so the Firefly proxy counts
  /// as use too: a long-running agent that only reads should not look idle.
  /// Runs after the handler, so a rejected key leaves no trace.
  Middleware get _recordCredentialUse => (inner) {
    return (request) async {
      final response = await inner(request);
      if (isStoreLocked) return response;
      try {
        final session = _session(request);
        await repository.touchAgentKey(session);
        await repository.touchSession(session);
      } on Object {
        // A usage stamp is bookkeeping: never fail a served request over it.
      }
      return response;
    };
  };

  /// Answers a browser's cross-origin question, for the origins configured.
  ///
  /// This used to answer every origin with a wildcard. Nothing could be read
  /// with it, because a wildcard forbids credentials and the session cookie is
  /// SameSite=Lax, so a page on another site could reach nothing it was not
  /// already entitled to. It was still an authenticated API telling the whole
  /// web it was open, and the only thing that needs cross-origin permission here
  /// is a web build running on its own port, which can be named.
  Middleware get _cors => (inner) {
    return (request) async {
      final origin = request.headers['origin'];
      final headers = _corsHeadersFor(origin);
      if (request.method == 'OPTIONS') {
        return Response.ok('', headers: headers);
      }
      final response = await inner(request);
      return response.change(headers: {...response.headers, ...headers});
    };
  };

  /// Nothing at all unless [origin] was configured: no header is the answer
  /// that means "not allowed", and a same-origin caller never asks.
  Map<String, String> _corsHeadersFor(String? origin) {
    if (origin == null || !config.allowedOrigins.contains(origin)) {
      return const <String, String>{};
    }
    return {
      'access-control-allow-origin': origin,
      // Named rather than wildcarded, so a browser is willing to send the
      // session cookie, which is what an allowed origin needs to be useful.
      'access-control-allow-credentials': 'true',
      'vary': 'origin',
      'access-control-allow-headers':
          'authorization, content-type, x-fireraccoon-session',
      'access-control-allow-methods': 'GET, POST, PUT, PATCH, DELETE, OPTIONS',
      'access-control-expose-headers': 'set-cookie',
    };
  }

  Map<String, Object?> get _storeStatus => {
    'storeLocked': isStoreLocked,
    'storeExists': storeExists,
    'setupRequired': isStoreLocked ? true : repository.state.setupRequired,
  };

  Response? _lockedResponse() {
    if (!isStoreLocked) return null;
    return _json({
      'ok': false,
      'error': 'Encrypted store is locked',
      'code': 'store_locked',
      ..._storeStatus,
    }, status: 503);
  }

  /// The session or agent key this request carries, or null if none resolves.
  ///
  /// Every source is checked the same way. The header and the cookie used to be
  /// returned exactly as presented while only a bearer was resolved, so whether
  /// a caller received a validated token or an arbitrary string depended on
  /// which header it happened to arrive in. Nothing was reachable with a forged
  /// one, because each handler resolves again before it acts, but a helper whose
  /// answer means two different things is waiting for the handler that forgets.
  String? _session(Request request) {
    final repo = _repository;
    if (repo == null) return null;
    for (final candidate in _sessionCandidates(request)) {
      if (candidate.isNotEmpty && repo.personForSession(candidate) != null) {
        return candidate;
      }
    }
    return null;
  }

  /// Where a session can arrive, in the order they are trusted.
  ///
  /// The cookie only reads. A browser attaches it for every app on the same
  /// host, whatever its port, and SameSite does not tell those apart, so a form
  /// posted from one of them would otherwise write as whoever is signed in.
  /// FireRaccoon's own clients all send the header.
  Iterable<String> _sessionCandidates(Request request) {
    final candidates = <String>[];
    final header = request.headers[_sessionHeader];
    if (header != null) candidates.add(header.trim());

    final bearer = _bearer(request);
    if (bearer != null) candidates.add(bearer);

    if (request.method != 'GET' && request.method != 'HEAD') return candidates;
    for (final part in (request.headers['cookie'] ?? '').split(';')) {
      final trimmed = part.trim();
      if (trimmed.startsWith('$_sessionCookie=')) {
        candidates.add(trimmed.substring(_sessionCookie.length + 1).trim());
      }
    }
    return candidates;
  }

  String? _bearer(Request request) {
    final auth = request.headers['authorization'];
    return auth != null && auth.toLowerCase().startsWith('bearer ')
        ? auth.substring(7).trim()
        : null;
  }

  Response _json(
    Object? body, {
    int status = 200,
    Map<String, String>? headers,
  }) {
    return Response(
      status,
      body: const JsonEncoder.withIndent('  ').convert(body),
      headers: {
        'content-type': 'application/json; charset=utf-8',
        // Some of these carry tokens, and all of them someone's finances.
        'cache-control': 'no-store',
        ...?headers,
      },
    );
  }

  Future<Response> _capabilities(Request request) async {
    return _json({'deployment': 'server', 'mode': 'server', ..._storeStatus});
  }

  Future<Response> _configJson(Request request) async {
    return _json({
      'FIRERACCOON_MODE': 'server',
      'mode': 'server',
      ..._storeStatus,
    });
  }

  Future<Response> _unlock(Request request) => _derivation(request, _unlockNow);

  Future<Response> _unlockNow(Request request) async {
    if (!isStoreLocked) {
      return _json({'ok': true, 'alreadyUnlocked': true, ..._storeStatus});
    }
    // The data password opens every secret in the store, so it is the one worth
    // guessing. There is no name to key on: the caller is the identity.
    final identity = _attemptIdentity(request, 'store');
    final wait = _unlockAttempts.retryAfter(identity, now: _clock());
    if (wait != null) return _tooManyAttempts(wait);
    if (_unlocking) return _busy();
    _unlocking = true;
    try {
      final body = _object(await request.readAsString());
      final password = _text(body, 'password') ?? '';
      final confirm = _text(body, 'confirmPassword');
      final code = (_text(body, 'setupCode') ?? '').trim().toUpperCase();
      if (!storeExists && code != setupCode) {
        _unlockAttempts.recordFailure(identity, now: _clock());
        return _json({
          'ok': false,
          'error': 'The setup code from the server log is required.',
          'code': 'setup_code_required',
        }, status: 403);
      }
      await unlockStore(password: password, confirmPassword: confirm);
      _unlockAttempts.recordSuccess(identity);
      return _json({'ok': true, ..._storeStatus});
    } on ArgumentError catch (e) {
      _unlockAttempts.recordFailure(identity, now: _clock());
      return _json({'ok': false, 'error': e.message}, status: 400);
    } on StateError catch (e) {
      _unlockAttempts.recordFailure(identity, now: _clock());
      return _json({'ok': false, 'error': e.message}, status: 401);
    } finally {
      _unlocking = false;
    }
  }

  /// True when [password] is the one the store was sealed with.
  ///
  /// Checked by opening the store rather than by keeping the password in memory
  /// after unlock: the header's own MAC is the answer, and nothing has to hold a
  /// secret it does not need. Costs one derivation, on a call made once.
  Future<bool> _opensTheStore(String password) async {
    if (password.isEmpty) return false;
    if (!SealedStore.exists(config.dataDir)) return false;
    try {
      await SealedStore.open(dataDirPath: config.dataDir, password: password);
      return true;
    } on StateError {
      return false;
    } on ArgumentError {
      return false;
    }
  }

  Future<Response> _setup(Request request) => _derivation(request, _setupNow);

  Future<Response> _setupNow(Request request) async {
    final locked = _lockedResponse();
    if (locked != null) return locked;
    if (repository.state.people.isNotEmpty) {
      return _json({
        'ok': false,
        'error': 'Setup already completed',
      }, status: 409);
    }
    try {
      final body = _object(await request.readAsString());

      // Setup cannot require a session: there is nobody to authenticate until
      // it succeeds. That made first boot a race, and whoever won it became
      // admin and inherited the bootstrapped Firefly token. With DATA_PASSWORD
      // in the environment the store unlocks itself, so the race opened the
      // moment the process started. Knowing the data password settles it: the
      // operator has it and an unattended port does not.
      final identity = _attemptIdentity(request, 'setup');
      final wait = _unlockAttempts.retryAfter(identity, now: _clock());
      if (wait != null) return _tooManyAttempts(wait);
      if (!await _opensTheStore(_text(body, 'dataPassword') ?? '')) {
        _unlockAttempts.recordFailure(identity, now: _clock());
        return _json({
          'ok': false,
          'error': 'The data password is required to complete setup.',
        }, status: 403);
      }
      _unlockAttempts.recordSuccess(identity);

      final person = await repository.setup(
        adminName: _text(body, 'adminName') ?? '',
        adminPassword: _text(body, 'adminPassword') ?? '',
        fireflyUrl: _text(body, 'fireflyUrl') ?? '',
        fireflyToken: _text(body, 'fireflyToken') ?? '',
        allowInsecure: body['allowInsecure'] == true,
      );
      final login = await repository.login(
        name: person['name'] as String,
        password: _text(body, 'adminPassword') ?? '',
      );
      return _json({
        'ok': true,
        'person': login.person,
        'sessionToken': login.token,
      }, headers: _sessionCookieHeader(request, login.token));
    } on ArgumentError catch (e) {
      return _json({'ok': false, 'error': e.message}, status: 400);
    } on StateError catch (e) {
      return _json({'ok': false, 'error': e.message}, status: 409);
    }
  }

  /// Who a failed attempt is counted against.
  ///
  /// The name and the caller together: keying on the name alone lets anyone lock
  /// a person out of their own account, and keying on the caller alone lets one
  /// attacker spread guesses across every name for free.
  String _attemptIdentity(Request request, String name) {
    final peer = _peer(request);
    final forwardedFor = request.headers['x-forwarded-for'];
    if (forwardedFor != null &&
        config.trustedProxies.isEmpty &&
        !_warnedAboutProxy) {
      _warnedAboutProxy = true;
      stderr.writeln(
        'WARNING: requests come through a proxy ($peer) and TRUSTED_PROXIES is '
        'not set. Everyone looks like that one address, so a few wrong '
        'passwords from anybody lock that name for all. See docs/deployment.md.',
      );
    }
    final caller = callerAddress(
      peer: peer,
      forwardedFor: forwardedFor,
      trustedProxies: config.trustedProxies,
    );
    return '$caller|${name.trim().toLowerCase()}';
  }

  static String _peer(Request request) =>
      (request.context['shelf.io.connection_info'] as HttpConnectionInfo?)
          ?.remoteAddress
          .address ??
      'unknown';

  bool _warnedAboutProxy = false;

  Response _tooManyAttempts(Duration wait) {
    return _json(
      {
        'ok': false,
        'error': 'Too many attempts. Try again in ${wait.inSeconds} seconds.',
      },
      status: 429,
      headers: {'retry-after': '${wait.inSeconds}'},
    );
  }

  /// The session cookie, or its removal when [token] is empty.
  ///
  /// `Secure` whenever the browser came over https, which only the proxy in
  /// front can say. Believing it costs nothing: a caller who lies about it is
  /// only refusing itself the cookie over http.
  Map<String, String> _sessionCookieHeader(Request request, String token) {
    final https =
        request.requestedUri.scheme == 'https' ||
        request.headers['x-forwarded-proto']?.split(',').first.trim() ==
            'https';
    return {
      'set-cookie': [
        '$_sessionCookie=$token',
        'Path=/',
        if (token.isEmpty) 'Max-Age=0',
        'HttpOnly',
        'SameSite=Lax',
        if (https) 'Secure',
      ].join('; '),
    };
  }

  Future<Response> _login(Request request) => _derivation(request, _loginNow);

  Future<Response> _loginNow(Request request) async {
    final locked = _lockedResponse();
    if (locked != null) return locked;
    final body = jsonDecode(await request.readAsString());
    if (body is! Map<String, dynamic>) {
      return _json({'ok': false, 'error': 'Expected JSON object'}, status: 400);
    }
    final name = _text(body, 'name') ?? '';
    final identity = _attemptIdentity(request, name);
    // Not counted behind a proxy nobody named: every person shares its address
    // there, and one stranger would lock the whole household out. A proxy sits
    // on the own network, so from outside the header is only somebody's claim.
    final caller =
        config.trustedProxies.isEmpty &&
            request.headers['x-forwarded-for'] != null &&
            isPrivateAddress(_peer(request))
        ? null
        : _attemptIdentity(request, '');
    final wait =
        _loginAttempts.retryAfter(identity, now: _clock()) ??
        (caller == null
            ? null
            : _callerAttempts.retryAfter(caller, now: _clock()));
    if (wait != null) return _tooManyAttempts(wait);
    try {
      final login = await repository.login(
        name: name,
        password: _text(body, 'password') ?? '',
      );
      _loginAttempts.recordSuccess(identity);
      return _json({
        'ok': true,
        'person': login.person,
        'sessionToken': login.token,
      }, headers: _sessionCookieHeader(request, login.token));
    } on StateError catch (e) {
      _loginAttempts.recordFailure(identity, now: _clock());
      if (caller != null) _callerAttempts.recordFailure(caller, now: _clock());
      return _json({'ok': false, 'error': e.message}, status: 401);
    }
  }

  Future<Response> _logout(Request request) async {
    final locked = _lockedResponse();
    if (locked != null) return locked;
    await repository.logout(_session(request));
    return _json({'ok': true}, headers: _sessionCookieHeader(request, ''));
  }

  Future<Response> _me(Request request) async {
    final locked = _lockedResponse();
    if (locked != null) return locked;
    final token = _session(request);
    final person = repository.personForSession(token);
    if (person == null) {
      return _json({'ok': false, 'error': 'Unauthorized'}, status: 401);
    }
    // MCP clients authenticate here to learn which account and role their key
    // grants before they start calling tools.
    final identity = repository.identityForAgentKey(token);
    return _json({
      'ok': true,
      'person': person,
      if (identity != null) 'agentKeyId': identity.keyId,
    });
  }

  /// A person's own preferences, which every role may change.
  Future<Response> _putOwnPreferences(Request request) async {
    final session = _session(request);
    final refused = _refuseAgentKey(session);
    if (refused != null) return refused;
    return _requireAuthPut(request, (body) async {
      final person = repository.personForSession(session)!;
      repository.setPreferences(person['id'] as String, body);
    }, write: false);
  }

  Future<Response> _changeOwnPassword(Request request) =>
      _derivation(request, _changeOwnPasswordNow);

  /// Changes the password of whoever is signed in.
  ///
  /// The people list is an admin's to write, so without this a member could not
  /// change a password they thought was known. Wrong guesses count against the
  /// sign-in limit, or a stolen session could be used to find the password.
  Future<Response> _changeOwnPasswordNow(Request request) async {
    final locked = _lockedResponse();
    if (locked != null) return locked;
    final session = _session(request);
    final person = repository.personForSession(session);
    if (session == null || person == null) {
      return _json({'ok': false, 'error': 'Unauthorized'}, status: 401);
    }
    final refused = _refuseAgentKey(session);
    if (refused != null) return refused;
    final body = jsonDecode(await request.readAsString());
    if (body is! Map<String, dynamic>) {
      return _json({'ok': false, 'error': 'Expected JSON object'}, status: 400);
    }
    final identity = _attemptIdentity(request, person['name'] as String);
    final wait = _loginAttempts.retryAfter(identity, now: _clock());
    if (wait != null) return _tooManyAttempts(wait);
    try {
      final changed = await repository.changePassword(
        personId: person['id'] as String,
        oldPassword: body['oldPassword'] as String? ?? '',
        newPassword: body['newPassword'] as String? ?? '',
        keepSession: session,
      );
      if (!changed) {
        _loginAttempts.recordFailure(identity, now: _clock());
        return _json({
          'ok': false,
          'error': 'The current password is wrong',
          'code': 'wrong_password',
        }, status: 403);
      }
      _loginAttempts.recordSuccess(identity);
      return _json({'ok': true});
    } on ArgumentError catch (e) {
      return _json({'ok': false, 'error': e.message}, status: 400);
    }
  }

  /// MCP over HTTP. Takes an agent key and nothing else: a browser sends its
  /// cookie by itself, so taking a session would let another site drive the
  /// tools.
  Future<Response> _mcp(Request request) async {
    final locked = _lockedResponse();
    if (locked != null) return locked;
    if (request.method != 'POST') {
      return Response(405, headers: const {'allow': 'POST'});
    }
    final key = _bearer(request);
    final identity = repository.identityForAgentKey(key);
    if (key == null || identity == null) {
      return _json(
        {'ok': false, 'error': 'Send a FireRaccoon agent key as the bearer'},
        status: 401,
        headers: const {'www-authenticate': 'Bearer'},
      );
    }
    return answerMcp(
      request,
      identity: identity,
      agentKey: key,
      api: _apiHandler,
    );
  }

  Future<Response> _listAgentKeys(Request request) async {
    final locked = _lockedResponse();
    if (locked != null) return locked;
    final session = _session(request);
    if (repository.personForSession(session) == null) {
      return _json({'ok': false, 'error': 'Unauthorized'}, status: 401);
    }
    return _json({'ok': true, 'keys': repository.agentKeysFor(session)});
  }

  Future<Response> _issueAgentKey(Request request) async {
    final locked = _lockedResponse();
    if (locked != null) return locked;
    final session = _session(request);
    if (repository.personForSession(session) == null) {
      return _json({'ok': false, 'error': 'Unauthorized'}, status: 401);
    }
    // An agent key must not be able to mint more keys: that would turn one
    // leaked secret into permanent access no revocation could reach.
    if (repository.identityForAgentKey(session) != null) {
      return _json({
        'ok': false,
        'error': 'Agent keys cannot issue agent keys',
      }, status: 403);
    }
    try {
      final body = _object(await request.readAsString());
      final issued = await repository.issueAgentKey(
        sessionToken: session,
        label: body['label'] as String? ?? '',
      );
      // The only time the secret is ever readable.
      return _json({
        'ok': true,
        'key': issued.key,
        'secret': issued.secret,
      }, status: 201);
    } on ArgumentError catch (e) {
      return _json({'ok': false, 'error': e.message}, status: 400);
    } on StateError catch (e) {
      return _json({'ok': false, 'error': e.message}, status: 401);
    }
  }

  Future<Response> _revealAgentKey(Request request, String keyId) async {
    final locked = _lockedResponse();
    if (locked != null) return locked;
    final session = _session(request);
    if (repository.personForSession(session) == null) {
      return _json({'ok': false, 'error': 'Unauthorized'}, status: 401);
    }
    final secret = repository.agentKeySecret(
      sessionToken: session,
      keyId: keyId,
    );
    if (secret == null) {
      // Same answer for "not yours", "no such key", and "issued before secrets
      // were kept": none of them should confirm another person's key exists.
      return _json({'ok': false, 'error': 'Not found'}, status: 404);
    }
    return _json({'ok': true, 'secret': secret});
  }

  /// Deletes a revoked key's record. Revoking is [_revokeAgentKey]; this is the
  /// separate step of clearing it from the list afterwards.
  Future<Response> _forgetAgentKey(Request request, String keyId) async {
    final locked = _lockedResponse();
    if (locked != null) return locked;
    final session = _session(request);
    if (repository.personForSession(session) == null) {
      return _json({'ok': false, 'error': 'Unauthorized'}, status: 401);
    }
    final refused = _refuseAgentKey(session);
    if (refused != null) return refused;
    final forgotten = await repository.forgetAgentKey(
      sessionToken: session,
      keyId: keyId,
    );
    if (!forgotten) {
      return _json({'ok': false, 'error': 'Not found'}, status: 404);
    }
    return _json({'ok': true, 'keys': repository.agentKeysFor(session)});
  }

  Future<Response> _revokeAgentKey(Request request, String keyId) async {
    final locked = _lockedResponse();
    if (locked != null) return locked;
    final session = _session(request);
    if (repository.personForSession(session) == null) {
      return _json({'ok': false, 'error': 'Unauthorized'}, status: 401);
    }
    // An admin's key resolves to the admin, so without this one leaked key
    // could cut off every other agent in the household.
    final refused = _refuseAgentKey(session);
    if (refused != null) return refused;
    final revoked = await repository.revokeAgentKey(
      sessionToken: session,
      keyId: keyId,
    );
    if (!revoked) {
      return _json({'ok': false, 'error': 'Not found'}, status: 404);
    }
    return _json({'ok': true, 'keys': repository.agentKeysFor(session)});
  }

  Future<Response> _state(Request request) async {
    final locked = _lockedResponse();
    if (locked != null) return locked;
    final session = _session(request);
    if (repository.state.setupRequired) {
      return _json({
        'ok': true,
        ...repository.snapshotForClient(sessionToken: session),
      });
    }
    if (repository.personForSession(session) == null) {
      return _json({'ok': false, 'error': 'Unauthorized'}, status: 401);
    }
    return _json({
      'ok': true,
      ...repository.snapshotForClient(sessionToken: session),
    });
  }

  /// Admin-only: Firefly PAT + salted password hashes for settings backup.
  Future<Response> _backupSecrets(Request request) async {
    final locked = _lockedResponse();
    if (locked != null) return locked;
    final session = _session(request);
    final refused = _refuseAgentKey(session);
    if (refused != null) return refused;
    if (!repository.isAdmin(session)) {
      return _json({'ok': false, 'error': 'Forbidden'}, status: 403);
    }
    return _json({'ok': true, ...repository.backupSecretsForAdmin()});
  }

  /// Refuses a request carrying an agent key instead of a person's session.
  ///
  /// An agent key is a scoped credential for reading and writing the ledger.
  /// personForSession resolves one to its owner, so an admin's key satisfies
  /// isAdmin and would otherwise reach the material that lets its holder become
  /// the account: the Firefly token, other people's password hashes, and the
  /// settings that point the app at a different server. issueAgentKey already
  /// refuses keys for the same reason.
  Response? _refuseAgentKey(String? session) {
    if (session == null || repository.identityForAgentKey(session) == null) {
      return null;
    }
    return _json({
      'ok': false,
      'error': 'Agent keys cannot reach credentials or account settings',
    }, status: 403);
  }

  Future<Response> _requireAdminPut(
    Request request,
    Future<void> Function(Map<String, dynamic> body) apply,
  ) async {
    final locked = _lockedResponse();
    if (locked != null) return locked;
    final session = _session(request);
    final refused = _refuseAgentKey(session);
    if (refused != null) return refused;
    if (!repository.isAdmin(session)) {
      return _json({'ok': false, 'error': 'Forbidden'}, status: 403);
    }
    final body = jsonDecode(await request.readAsString());
    if (body is! Map<String, dynamic>) {
      return _json({'ok': false, 'error': 'Expected JSON object'}, status: 400);
    }
    await apply(body);
    await repository.save();
    return _json({'ok': true});
  }

  Future<Response> _requireAuthPut(
    Request request,
    Future<void> Function(Map<String, dynamic> body) apply, {
    bool write = true,
  }) async {
    final locked = _lockedResponse();
    if (locked != null) return locked;
    final session = _session(request);
    if (repository.personForSession(session) == null) {
      return _json({'ok': false, 'error': 'Unauthorized'}, status: 401);
    }
    final refused = _refuseAgentKey(session);
    if (refused != null) return refused;
    if (write &&
        !repository.canWrite(session) &&
        !repository.isAdmin(session)) {
      return _json({'ok': false, 'error': 'Forbidden'}, status: 403);
    }
    final body = jsonDecode(await request.readAsString());
    if (body is! Map<String, dynamic>) {
      return _json({'ok': false, 'error': 'Expected JSON object'}, status: 400);
    }
    await apply(body);
    await repository.save();
    return _json({'ok': true});
  }

  Future<Response> _putUndo(Request request) async {
    final locked = _lockedResponse();
    if (locked != null) return locked;
    final session = _session(request);
    // What stands in it runs with the rights of whoever presses Undo.
    final refused = _refuseAgentKey(session);
    if (refused != null) return refused;
    if (!repository.canWrite(session)) {
      return _json({'ok': false, 'error': 'Forbidden'}, status: 403);
    }
    final body = jsonDecode(await request.readAsString());
    if (body is! Map<String, dynamic>) {
      return _json({'ok': false, 'error': 'Expected JSON object'}, status: 400);
    }
    repository.setUndo(session, body);
    await repository.save();
    return _json({'ok': true});
  }

  Future<Response> _putFirefly(Request request) =>
      _requireAdminPut(request, (body) async {
        repository.state.firefly.url = body['url'] as String? ?? '';
        final token = body['token'] as String?;
        if (token != null && token.isNotEmpty) {
          repository.state.firefly.token = token;
        }
        repository.state.firefly.allowInsecure =
            body['allowInsecure'] as bool? ?? false;
      });

  Future<Response> _putPeople(Request request) async {
    final locked = _lockedResponse();
    if (locked != null) return locked;
    final session = _session(request);
    final refused = _refuseAgentKey(session);
    if (refused != null) return refused;
    if (!repository.isAdmin(session)) {
      return _json({'ok': false, 'error': 'Forbidden'}, status: 403);
    }
    final body = jsonDecode(await request.readAsString());
    if (body is! Map<String, dynamic>) {
      return _json({'ok': false, 'error': 'Expected JSON object'}, status: 400);
    }
    final rawPeople = body['people'];
    if (rawPeople is! List) {
      return _json({
        'ok': false,
        'error': 'people must be a list',
      }, status: 400);
    }
    final people = <Map<String, dynamic>>[];
    for (final item in rawPeople) {
      if (item is Map<String, dynamic>) {
        people.add(item);
      } else if (item is Map) {
        people.add(item.map((k, v) => MapEntry(k.toString(), v)));
      }
    }

    final ownerships = <Map<String, dynamic>>[];
    final rawOwnerships = body['accountOwnerships'];
    if (rawOwnerships is List) {
      for (final item in rawOwnerships) {
        if (item is Map<String, dynamic>) {
          ownerships.add(item);
        } else if (item is Map) {
          ownerships.add(item.map((k, v) => MapEntry(k.toString(), v)));
        }
      }
    } else if (rawOwnerships is Map) {
      for (final entry in rawOwnerships.entries) {
        final value = entry.value;
        if (value is Map<String, dynamic>) {
          ownerships.add({
            'accountId': value['accountId'] ?? entry.key.toString(),
            'personShares': value['personShares'] ?? const <String, dynamic>{},
          });
        } else if (value is Map) {
          ownerships.add({
            'accountId': value['accountId'] ?? entry.key.toString(),
            'personShares': value['personShares'] ?? const <String, dynamic>{},
          });
        }
      }
    }

    final passwordUpdates = <String, String>{};
    final rawPasswords = body['passwordUpdates'];
    if (rawPasswords is Map) {
      for (final entry in rawPasswords.entries) {
        final value = entry.value;
        if (value is String && value.isNotEmpty) {
          passwordUpdates[entry.key.toString()] = value;
        }
      }
    }

    final authImports = <String, Map<String, String>>{};
    final rawAuthImports = body['authImports'];
    if (rawAuthImports is Map) {
      for (final entry in rawAuthImports.entries) {
        final value = entry.value;
        if (value is! Map) continue;
        final map = value.map((k, v) => MapEntry(k.toString(), v.toString()));
        final hash = map['passwordHash'] ?? '';
        final salt = map['salt'] ?? map['passwordSalt'] ?? '';
        // Forwarded even when incomplete so replacePeopleConfig can refuse it.
        // Dropping it here meant a person's password quietly failed to import
        // and the caller was told the request succeeded.
        authImports[entry.key.toString()] = {
          'passwordHash': hash,
          'salt': salt,
        };
      }
    }

    try {
      await repository.replacePeopleConfig(
        people: people,
        accountOwnerships: ownerships,
        requirePasswordLogin: body['requirePasswordLogin'] as bool? ?? true,
        passwordUpdates: passwordUpdates,
        authImports: authImports,
        keepSession: session,
      );
      // A deleted person must not leave working agent keys behind.
      await repository.pruneAgentKeys();
    } on ArgumentError catch (error) {
      return _json({'ok': false, 'error': '${error.message}'}, status: 400);
    }
    return _json({
      'ok': true,
      ...repository.snapshotForClient(sessionToken: session),
    });
  }

  /// Backups the sealed store holds.
  ///
  /// Storage only: what a backup is and how one is taken lives in the engine,
  /// and the app and the MCP binary both run that themselves. This end keeps
  /// the bytes so a server deployment has one copy rather than one per client.
  SealedBackupStore get _backups => SealedBackupStore(repository.store);

  Future<Response> _listBackups(Request request) async {
    final locked = _lockedResponse();
    if (locked != null) return locked;
    if (repository.personForSession(_session(request)) == null) {
      return _json({'ok': false, 'error': 'Unauthorized'}, status: 401);
    }
    return _json({'ok': true, 'backups': await _backups.listBackupIds()});
  }

  Future<Response> _getBackupFile(
    Request request,
    String backupId,
    String file,
  ) async {
    final locked = _lockedResponse();
    if (locked != null) return locked;
    if (repository.personForSession(_session(request)) == null) {
      return _json({'ok': false, 'error': 'Unauthorized'}, status: 401);
    }
    final List<int>? bytes;
    try {
      bytes = await _backups.get(backupId, Uri.decodeComponent(file));
    } on ArgumentError catch (error) {
      return _json({'ok': false, 'error': '${error.message}'}, status: 400);
    }
    if (bytes == null) {
      return _json({'ok': false, 'error': 'Not found'}, status: 404);
    }
    return Response.ok(
      bytes,
      headers: {'content-type': 'application/octet-stream'},
    );
  }

  Future<Response> _putBackupFile(
    Request request,
    String backupId,
    String file,
  ) async {
    final locked = _lockedResponse();
    if (locked != null) return locked;
    final session = _session(request);
    if (repository.personForSession(session) == null) {
      return _json({'ok': false, 'error': 'Unauthorized'}, status: 401);
    }
    // Same gate as a Firefly write: a viewer cannot fill the volume up.
    if (!repository.canWrite(session)) {
      return _json({'ok': false, 'error': 'Forbidden'}, status: 403);
    }
    final bytes = await _bodyBytes(request);
    try {
      // Writing over a part is as final as deleting it.
      if (!await _backups.exists(backupId)) {
        final person = repository.personForSession(session)!;
        await _backups.claim(backupId, person['id'] as String);
      } else if (!await _mayChangeBackup(session, backupId)) {
        return _notYourBackup();
      }
      await _backups.put(backupId, Uri.decodeComponent(file), bytes);
    } on ArgumentError catch (error) {
      return _json({'ok': false, 'error': '${error.message}'}, status: 400);
    }
    return _json({'ok': true, 'bytes': bytes.length}, status: 201);
  }

  /// A backup is the whole household's way back, so it takes an admin or
  /// whoever took it to change or remove one.
  Future<bool> _mayChangeBackup(String? session, String backupId) async {
    if (repository.isAdmin(session)) return true;
    final person = repository.personForSession(session);
    return person != null &&
        await _backups.isOwnedBy(backupId, person['id'] as String);
  }

  Response _notYourBackup() => _json({
    'ok': false,
    'error': 'Only an admin or whoever took this backup may change it',
    'code': 'not_your_backup',
  }, status: 403);

  Future<Response> _deleteBackup(Request request, String backupId) async {
    final locked = _lockedResponse();
    if (locked != null) return locked;
    final session = _session(request);
    if (repository.personForSession(session) == null) {
      return _json({'ok': false, 'error': 'Unauthorized'}, status: 401);
    }
    if (!repository.canWrite(session)) {
      return _json({'ok': false, 'error': 'Forbidden'}, status: 403);
    }
    try {
      if (await _backups.exists(backupId) &&
          !await _mayChangeBackup(session, backupId)) {
        return _notYourBackup();
      }
      await _backups.deleteBackup(backupId);
    } on ArgumentError catch (error) {
      return _json({'ok': false, 'error': '${error.message}'}, status: 400);
    }
    return _json({'ok': true, 'deleted': true});
  }

  Future<Response> _getAvatar(Request request, String personId) async {
    final locked = _lockedResponse();
    if (locked != null) return locked;
    final session = _session(request);
    if (repository.personForSession(session) == null &&
        !repository.state.setupRequired) {
      return _json({'ok': false, 'error': 'Unauthorized'}, status: 401);
    }
    final b64 = repository.state.avatars[personId];
    if (b64 == null) return Response.notFound('Not found');
    return _json({'ok': true, 'personId': personId, 'pngBase64': b64});
  }

  Future<Response> _putAvatar(Request request, String personId) async {
    final locked = _lockedResponse();
    if (locked != null) return locked;
    final session = _session(request);
    final refused = _refuseAgentKey(session);
    if (refused != null) return refused;
    if (!repository.isAdmin(session) &&
        repository.personForSession(session)?['id'] != personId) {
      return _json({'ok': false, 'error': 'Forbidden'}, status: 403);
    }
    // Every sibling PUT answers a malformed body with 400 through
    // _requireAuthPut. Casting here without one turned a bad request into a
    // 500, which reads as the server's fault.
    final Map<String, dynamic> body;
    try {
      body = jsonDecode(await request.readAsString()) as Map<String, dynamic>;
    } on Object {
      return _json({'ok': false, 'error': 'Invalid JSON body'}, status: 400);
    }
    final b64 = body['pngBase64'] as String? ?? '';
    if (b64.isEmpty) {
      repository.state.avatars.remove(personId);
    } else {
      repository.state.avatars[personId] = b64;
    }
    await repository.save();
    return _json({'ok': true});
  }

  Future<Response> _fireflyProxyRoot(Request request) {
    return _proxyFirefly(request, '');
  }

  Future<Response> _fireflyProxyTagged(Request request, String path) {
    return _proxyFirefly(request, path);
  }

  Future<Response> _proxyFirefly(Request request, String path) async {
    final locked = _lockedResponse();
    if (locked != null) return locked;
    final session = _session(request);
    if (repository.personForSession(session) == null) {
      return _json({'ok': false, 'error': 'Unauthorized'}, status: 401);
    }
    final method = request.method.toUpperCase();
    final isWrite = method != 'GET' && method != 'HEAD' && method != 'OPTIONS';
    if (isWrite && !repository.canWrite(session)) {
      return _json({'ok': false, 'error': 'Forbidden'}, status: 403);
    }

    final conn = repository.state.firefly;
    if (conn.url.isEmpty || conn.token.isEmpty) {
      return _json({
        'ok': false,
        'error': 'Firefly connection not configured',
      }, status: 503);
    }

    // Only Firefly's API, and only below it. The token this attaches is the
    // installation's own, so an unrestricted path would let anyone who can sign
    // in here reach any address on the Firefly host carrying it, and a `..`
    // would climb out of the API entirely.
    final normalized = p.posix.normalize('/${path.replaceAll('\\', '/')}');
    // Firefly reads an encoded slash as a slash, so the rules do too.
    final asRead = normalized.replaceAll(_encodedSlash, '/');
    if (!normalized.startsWith('/api/') || _climbingPath.hasMatch(path)) {
      return _json({
        'ok': false,
        'error': 'Only Firefly III API paths can be proxied',
      }, status: 404);
    }

    if (!repository.isAdmin(session) && _ownersFireflyPath.hasMatch(asRead)) {
      return _json({'ok': false, 'error': 'Forbidden'}, status: 403);
    }

    if (isWrite && !_writableFireflyPath.hasMatch(asRead)) {
      return _json({
        'ok': false,
        'error': 'This Firefly III path cannot be written to from here',
      }, status: 403);
    }

    final base = conn.url.endsWith('/')
        ? conn.url.substring(0, conn.url.length - 1)
        : conn.url;
    final query = request.url.query.isEmpty ? '' : '?${request.url.query}';
    final target = Uri.parse('$base$normalized$query');

    final headers = <String, String>{
      'authorization': 'Bearer ${conn.token}',
      'accept': request.headers['accept'] ?? 'application/vnd.api+json',
      if (request.headers['content-type'] != null)
        'content-type': request.headers['content-type']!,
    };

    // Held whole before it is passed on, so only from who may send one.
    final bodyBytes = isWrite ? await _bodyBytes(request) : Uint8List(0);

    final http.StreamedResponse upstream;
    try {
      upstream = await _http
          .send(
            http.Request(method, target)
              ..headers.addAll(headers)
              ..bodyBytes = bodyBytes,
          )
          .timeout(fireflyTimeout);
    } on TimeoutException {
      // Giving up here does not stop Firefly, and a write sent again because it
      // looked refused is a second transaction.
      return _json({
        'ok': false,
        'error': isWrite
            ? 'Firefly III took too long to answer. The change may still have '
                  'been saved: check before sending it again.'
            : 'Firefly III took too long to answer',
      }, status: 504);
    } on http.ClientException catch (error) {
      return _json({
        'ok': false,
        'error': 'Firefly III did not answer: ${error.message}',
      }, status: 502);
    }
    final responseHeaders = Map<String, String>.from(upstream.headers)
      ..remove('transfer-encoding')
      // The client undid Firefly's compression on the way in, so neither the
      // encoding nor the length it announced describes what is passed on.
      ..remove('content-encoding')
      ..remove('content-length')
      // Firefly's cookies belong to Firefly. Passed on, they land scoped to this
      // origin, where they mean nothing and can only collide with the session
      // cookie this server sets.
      ..remove('set-cookie')
      // An attachment is whatever somebody uploaded. Opened from this origin as
      // a page, it must not run as one.
      ..['content-security-policy'] = 'sandbox'
      ..['x-content-type-options'] = 'nosniff';
    return Response(
      upstream.statusCode,
      body: upstream.stream,
      headers: responseHeaders,
    );
  }

  static Future<Uint8List> _bodyBytes(Request request) async {
    final bytes = BytesBuilder(copy: false);
    await request.read().forEach(bytes.add);
    return bytes.takeBytes();
  }
}
