import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../store/secure_storage.dart';

import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:oauth2/oauth2.dart' as oauth2;
import 'package:http/http.dart' as http;

import '../store/cosmos_session_client.dart';
import 'cosmos_session_provider.dart';
import '../deployment/deployment_providers.dart';
import '../utils/transport_security.dart';
import '../utils/debug_env_credentials.dart';
import '../utils/web_backend_proxy.dart';

enum AuthMode { token, oauth2 }

class AuthSettings {
  final String serverUrl;
  final String apiToken;
  final AuthMode authMode;
  final bool allowInsecure;

  /// False until persisted credentials (or env fallbacks) have been read once.
  final bool isHydrated;

  /// True when the credential read failed, as against answering and holding
  /// nothing.
  ///
  /// A locked keychain and a keychain with no credentials in it both left this
  /// object empty, so a machine whose keychain had not been unlocked yet was
  /// told to open Settings and connect a server it had already connected to.
  final bool storageUnavailable;

  AuthSettings({
    this.serverUrl = '',
    this.apiToken = '',
    this.authMode = AuthMode.token,
    this.allowInsecure = false,
    this.isHydrated = false,
    this.storageUnavailable = false,
  });

  bool get isValid => serverUrl.isNotEmpty && apiToken.isNotEmpty;

  /// Value equality so redundant hydration writes do not re-notify listeners
  /// (a spurious notify recreates apiServiceProvider and refetches every
  /// startup endpoint).
  @override
  bool operator ==(Object other) {
    return other is AuthSettings &&
        other.serverUrl == serverUrl &&
        other.apiToken == apiToken &&
        other.authMode == authMode &&
        other.allowInsecure == allowInsecure &&
        other.isHydrated == isHydrated &&
        other.storageUnavailable == storageUnavailable;
  }

  @override
  int get hashCode => Object.hash(
    serverUrl,
    apiToken,
    authMode,
    allowInsecure,
    isHydrated,
    storageUnavailable,
  );
}

/// How long the credential read is given to answer at all.
///
/// A keychain prompt can sit unanswered for as long as nobody types into it,
/// and a read that never returns is neither a success nor a failure. Without a
/// deadline the app waits on it forever, with a spinner and nothing to say.
/// Answering late is covered by the connection poll, which reads again.
@visibleForTesting
const Duration kCredentialReadTimeout = Duration(seconds: 5);

/// How long one attempt of [AuthNotifier.testConnection] may take in all.
@visibleForTesting
const Duration kConnectionTestTimeout = Duration(seconds: 10);

/// Loads debug-only fallback credentials (see [loadDebugEnvCredentials]).
typedef DebugEnvLoader = Future<Map<String, String>> Function();

/// Why a connection test did not succeed.
///
/// A bare false told somebody typing a server address that something was wrong
/// and nothing about what, which is the least useful moment to be vague: the
/// address, the token and the network all fail the same way from outside.
enum ConnectionFailure {
  /// A plain http:// address without the insecure switch on.
  insecureRefused,

  /// Nothing answered, or not in time.
  unreachable,

  /// It answered, and refused the token.
  unauthorized,

  /// It answered with something that is not the Firefly III API, which is what
  /// a user interface address or a sign-in page does.
  notFirefly,

  /// A Cosmos Cloud route stands in front of it and nobody has signed in. Told
  /// apart from [notFirefly] because the address is right and the fix is a
  /// sign-in, not a correction.
  cosmosLoginRequired,

  /// It answered with a server error.
  serverError,
}

/// The outcome of [AuthNotifier.testConnection].
class ConnectionTestResult {
  const ConnectionTestResult.ok() : failure = null, statusCode = null;
  const ConnectionTestResult.failed(this.failure, {this.statusCode});

  final ConnectionFailure? failure;
  final int? statusCode;

  bool get ok => failure == null;
}

class AuthNotifier extends Notifier<AuthSettings> {
  AuthNotifier({
    FlutterSecureStorage? storage,
    http.Client? httpClient,
    DebugEnvLoader? debugEnvLoader,
    Duration readTimeout = kCredentialReadTimeout,
    // An initializing formal would name this parameter privately, and a private
    // name cannot be passed from the tests that set it.
    // ignore: prefer_initializing_formals
  }) : _readTimeout = readTimeout,
       _storage = storage ?? appSecureStorage,
       _httpClient = httpClient ?? http.Client(),
       _debugEnvLoader = debugEnvLoader ?? loadDebugEnvCredentials;

  final FlutterSecureStorage _storage;
  final http.Client _httpClient;

  /// The client the connection test uses.
  ///
  /// Wrapped so a server behind a Cosmos route is tested the way it will
  /// actually be used. Without this, signing in to Cosmos changed nothing for
  /// the one button whose whole job is to say whether the connection works:
  /// the test kept getting the sign-in page and reporting "not the Firefly
  /// III API".
  http.Client _testClient() => CosmosSessionClient(
    inner: _httpClient,
    session: () => ref.read(cosmosSessionProvider),
    onSessionExpired: () => ref.read(cosmosSessionProvider.notifier).expired(),
  );
  final DebugEnvLoader _debugEnvLoader;
  final Duration _readTimeout;
  final _log = AppLogger.scoped('providers.auth');

  /// How often the credentials were set, so a read that answers late can tell
  /// that somebody typed them in meanwhile.
  var _changes = 0;

  /// Deadlines currently running, so they die with the notifier rather than
  /// outliving it.
  final Set<Timer> _deadlines = {};

  /// Registers the token with the logger on the way through.
  ///
  /// A token only exists once the keychain answers or someone signs in, which is
  /// long after [AppLogger.configure] ran, so it cannot be registered at
  /// startup. Until it is, redaction has nothing to match but the word Bearer,
  /// and any line carrying the token prints it. Hooking the setter rather than
  /// each assignment means a new way of setting one is covered by default.
  @override
  set state(AuthSettings value) {
    AppLogger.addSecret(value.apiToken);
    _changes++;
    super.state = value;
  }

  @override
  AuthSettings build() {
    ref.onDispose(() {
      for (final deadline in _deadlines) {
        deadline.cancel();
      }
      _deadlines.clear();
    });
    _loadFromStorage();
    _log.finer('Auth notifier initialized; loading persisted settings');
    return AuthSettings();
  }

  /// Runs [read] with a deadline, answering null if it does not finish in time
  /// or fails.
  ///
  /// A keychain prompt nobody types into never returns, and neither does the
  /// read waiting on it. `Future.timeout` would do this, but the timer it hides
  /// cannot be cancelled, so it outlives the notifier that started it.
  Future<T?> _withDeadline<T>(Future<T> Function() read, String what) {
    final settled = Completer<T?>();
    void finish(T? value) {
      if (!settled.isCompleted) settled.complete(value);
    }

    final deadline = Timer(_readTimeout, () {
      _log.warning('$what did not answer within $_readTimeout');
      finish(null);
    });
    _deadlines.add(deadline);

    read().then(
      finish,
      onError: (Object error, StackTrace stackTrace) {
        _log.warning('$what would not answer', error, stackTrace);
        finish(null);
      },
    );

    return settled.future.whenComplete(() {
      deadline.cancel();
      _deadlines.remove(deadline);
    });
  }

  /// Credentials live exclusively in platform secure storage (Keychain on
  /// desktop, encrypted browser storage on web), entered via Settings.
  ///
  /// A keychain that has not been unlocked fails the read rather than answering
  /// that it holds nothing, and the two used to be indistinguishable here. The
  /// failure settled as "no credentials", so every screen said to go and connect
  /// a server that was already connected, and nothing read the keychain again
  /// once its password had been typed. A read that does not answer now says so
  /// instead of passing for an empty one, and the connection poll reads again.
  Future<void> _loadFromStorage() async {
    final before = _changes;
    final stored = await _readStoredCredentials();
    if (!ref.mounted) return;

    var next =
        stored ?? AuthSettings(isHydrated: true, storageUnavailable: true);
    if (!next.isValid) {
      next = await _fillFromEnv(next);
      if (!ref.mounted) return;
    }

    if (_changes != before) return;
    if (next != state) state = next;
    _log.info(
      'Auth settings hydrated '
      '(valid=${next.isValid}, storageUnavailable=${next.storageUnavailable})',
    );
  }

  /// The stored credentials, or null if the keychain did not answer.
  ///
  /// A locked keychain, a denied prompt and a missing entitlement all fail the
  /// read, and a prompt left untouched never returns at all. None of the three
  /// means "there are no credentials".
  Future<AuthSettings?> _readStoredCredentials() =>
      _withDeadline(_readAllCredentials, 'Secure storage');

  Future<AuthSettings> _readAllCredentials() async {
    final url = await _storage.read(key: 'serverUrl') ?? '';
    final token = await _storage.read(key: 'apiToken') ?? '';
    final mode = await _storage.read(key: 'authMode') ?? 'token';
    final insecure = await _storage.read(key: 'allowInsecure') ?? 'false';
    return AuthSettings(
      serverUrl: url,
      apiToken: token,
      authMode: mode == 'oauth2' ? AuthMode.oauth2 : AuthMode.token,
      allowInsecure: insecure == 'true',
      isHydrated: true,
    );
  }

  /// Fills whatever [partial] is missing from the debug `.env` fallback.
  ///
  /// Deadlined like the keychain read: this one reads a file, and hydration that
  /// waits on any unbounded call is hydration that can never finish.
  Future<AuthSettings> _fillFromEnv(AuthSettings partial) async {
    final env = await _withDeadline(_debugEnvLoader, 'Debug .env fallback');
    if (env == null || env.isEmpty) return partial;

    final envInsecure = env['FIREFLY_ALLOW_INSECURE'];
    final envUrl = partial.serverUrl.isEmpty
        ? env['FIREFLY_URL'] ?? ''
        : partial.serverUrl;
    final envAllowsInsecure = envInsecure != null
        ? envInsecure == 'true'
        : partial.allowInsecure;
    // The same rule as every other way a URL arrives. A development fallback
    // that quietly allows what the app refuses everywhere else is how an http
    // address gets tested for weeks and then fails on the first real install.
    if (!envAllowsInsecure && isUnencryptedUrl(envUrl)) {
      _log.warning(
        'Ignored the debug .env fallback: it names a plain http:// server '
        'without FIREFLY_ALLOW_INSECURE=true',
      );
      return partial;
    }
    _log.info('Applied debug .env credential fallback');
    return AuthSettings(
      serverUrl: partial.serverUrl.isEmpty
          ? env['FIREFLY_URL'] ?? ''
          : partial.serverUrl,
      apiToken: partial.apiToken.isEmpty
          ? env['FIREFLY_TOKEN'] ?? ''
          : partial.apiToken,
      authMode: partial.authMode,
      allowInsecure: envInsecure != null
          ? envInsecure == 'true'
          : partial.allowInsecure,
      isHydrated: true,
      storageUnavailable: partial.storageUnavailable,
    );
  }

  /// Reads the credentials again, for when the keychain has since been unlocked.
  Future<void> retryCredentialRead() => _loadFromStorage();

  /// Answers whether they were saved, as [applyImportedCredentials] does.
  Future<bool> saveSettings(String url, String token, bool insecure) =>
      applyImportedCredentials(
        serverUrl: url,
        apiToken: token,
        authMode: AuthMode.token,
        allowInsecure: insecure,
      );

  /// Restores Firefly connection fields from a settings backup.
  ///
  /// Answers false when they hold for this session only, because the system
  /// refused to keep them.
  Future<bool> applyImportedCredentials({
    required String serverUrl,
    required String apiToken,
    AuthMode authMode = AuthMode.token,
    bool allowInsecure = false,
  }) async {
    // Every saved connection funnels through here, so this is where the rule
    // holds: the connection test refuses http too, but a settings import and an
    // OAuth sign-in never go near it.
    requireEncryptedTransport(
      serverUrl,
      allowInsecure: allowInsecure,
      dialledByServer: backendIsProxied(
        serverMode: ref.read(deploymentConfigProvider).isServer,
      ),
    );
    // Apply in memory first so the session works even if persistence fails.
    state = AuthSettings(
      serverUrl: serverUrl,
      apiToken: apiToken,
      authMode: authMode,
      allowInsecure: allowInsecure,
      isHydrated: true,
    );
    try {
      await _storage.write(key: 'serverUrl', value: serverUrl);
      await _storage.write(key: 'apiToken', value: apiToken);
      await _storage.write(
        key: 'authMode',
        value: authMode == AuthMode.oauth2 ? 'oauth2' : 'token',
      );
      await _storage.write(
        key: 'allowInsecure',
        value: allowInsecure ? 'true' : 'false',
      );
      _log.info('Auth settings saved and applied');
      return true;
    } on Object catch (error, stackTrace) {
      // Secure storage may be unavailable in development (e.g. macOS Keychain
      // entitlement issues). Keep the in-memory credentials for this session
      // and surface a non-fatal warning instead of crashing the save flow.
      _log.warning(
        'Credentials applied for this session but could not be persisted to '
        'secure storage. Use a .env fallback for development if this recurs.',
        error,
        stackTrace,
      );
      return false;
    }
  }

  /// True when the body is Firefly's `about` payload and not a page.
  ///
  /// `/api/v1/about` answers `{"data": {"version": ...}}`. A UI host or a single
  /// sign-on front door answers the same path with a login page, which is what
  /// made a wrong URL pass this test.
  bool _answeredAsFirefly(http.Response response) {
    final contentType = response.headers['content-type'] ?? '';
    if (!contentType.contains('json')) return false;
    final Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      return false;
    }
    return decoded is Map && decoded['data'] is Map;
  }

  Future<ConnectionTestResult> testConnection(
    String url,
    String token,
    bool insecure,
  ) async {
    final baseUrl = url.endsWith('/') ? url.substring(0, url.length - 1) : url;
    final proxied = backendIsProxied(
      serverMode: ref.read(deploymentConfigProvider).isServer,
    );
    // Refusing plain http here only ever spoke for a request this process was
    // about to make. Proxied, it is the server that dials, and the address it
    // dials is the one this refusal made unsaveable.
    if (!insecure && !proxied && isUnencryptedUrl(baseUrl)) {
      return const ConnectionTestResult.failed(
        ConnectionFailure.insecureRefused,
      );
    }
    final requestBaseUrl = resolveBackendUrlForHttp(baseUrl, proxied: proxied);

    _log.fine('Testing Firefly connection endpoint');
    // Two bounded attempts: a stalled request must not hang the status
    // indicator, and a single transient blip must not flap it to unreachable.
    var failure = const ConnectionTestResult.failed(
      ConnectionFailure.unreachable,
    );
    for (var attempt = 1; attempt <= 2; attempt++) {
      try {
        // Redirects are not followed, so a Cosmos route's 302 to its sign-in
        // is visible here. Followed, it lands on the login page as a perfectly
        // successful 200 and reads as "not the Firefly III API", which sends
        // someone off to correct an address that was right.
        final probe = http.Request(
          'GET',
          Uri.parse('$requestBaseUrl/api/v1/about'),
        )..followRedirects = false;
        probe.headers.addAll({
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        });
        // Over the whole exchange: a server that accepts the connection and
        // then says nothing stalls in send, before there is a body to time.
        final response = await _testClient()
            .send(probe)
            .then(http.Response.fromStream)
            .timeout(kConnectionTestTimeout);
        if (isCosmosLoginRedirect(response.statusCode, response.headers)) {
          _log.warning('Connection test met a Cosmos sign-in');
          return const ConnectionTestResult.failed(
            ConnectionFailure.cosmosLoginRequired,
          );
        }
        if (response.statusCode == 200) {
          if (_answeredAsFirefly(response)) {
            return const ConnectionTestResult.ok();
          }
          // A sign-in page is a perfectly successful HTTP response, so a status
          // code on its own called a wrong address a working one. Every later
          // request then failed on HTML that this test had already blessed.
          _log.warning(
            'Connection test got HTTP 200 that was not the Firefly API',
          );
          return const ConnectionTestResult.failed(
            ConnectionFailure.notFirefly,
            statusCode: 200,
          );
        }
        _log.warning('Connection test returned HTTP ${response.statusCode}');
        if (response.statusCode == 401 || response.statusCode == 403) {
          return ConnectionTestResult.failed(
            ConnectionFailure.unauthorized,
            statusCode: response.statusCode,
          );
        }
        if (response.statusCode < 500) {
          return ConnectionTestResult.failed(
            ConnectionFailure.notFirefly,
            statusCode: response.statusCode,
          );
        }
        failure = ConnectionTestResult.failed(
          ConnectionFailure.serverError,
          statusCode: response.statusCode,
        );
      } on Object catch (error, stackTrace) {
        failure = const ConnectionTestResult.failed(
          ConnectionFailure.unreachable,
        );
        _log.warning(
          'Connection test failed (attempt $attempt/2): $error',
          error,
          stackTrace,
        );
      }
      if (attempt < 2) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
    }
    return failure;
  }

  Future<bool> authenticateOAuth(
    String url,
    String clientId,
    bool insecure,
  ) async {
    final baseUrl = url.endsWith('/') ? url.substring(0, url.length - 1) : url;
    // Before the browser opens, since the code is exchanged over this address.
    requireEncryptedTransport(baseUrl, allowInsecure: insecure);

    _log.info('Starting OAuth authentication flow');
    final authorizationEndpoint = Uri.parse('$baseUrl/oauth/authorize');
    final tokenEndpoint = Uri.parse('$baseUrl/oauth/token');
    final redirectUrl = oauthRedirectUrl();

    final grant = oauth2.AuthorizationCodeGrant(
      clientId,
      authorizationEndpoint,
      tokenEndpoint,
    );

    // Any app or page can open the callback address. The state ties the answer
    // to this sign-in, so one that nobody here asked for is refused.
    final authorizationUrl = grant.getAuthorizationUrl(
      redirectUrl,
      state: _randomState(),
    );

    final result = await FlutterWebAuth2.authenticate(
      url: authorizationUrl.toString(),
      callbackUrlScheme: kOAuthCallbackScheme,
    );

    final client = await grant.handleAuthorizationResponse(
      Uri.parse(result).queryParameters,
    );

    final token = client.credentials.accessToken;
    client.close();

    final saved = await applyImportedCredentials(
      serverUrl: baseUrl,
      apiToken: token,
      authMode: AuthMode.oauth2,
      allowInsecure: insecure,
    );
    _log.info('OAuth authentication completed successfully');
    return saved;
  }

  static String _randomState() {
    final random = Random.secure();
    return base64Url.encode([for (var i = 0; i < 24; i++) random.nextInt(256)]);
  }

  Future<void> clearSettings() async {
    await _storage.delete(key: 'serverUrl');
    await _storage.delete(key: 'apiToken');
    await _storage.delete(key: 'authMode');
    await _storage.delete(key: 'allowInsecure');
    state = AuthSettings(isHydrated: true);
    _log.info('Auth settings cleared');
  }

  /// Server-mode bridge: session token acts as the API bearer against the BFF.
  void applyServerSession({required String url, required String token}) {
    state = AuthSettings(
      serverUrl: url,
      apiToken: token,
      authMode: AuthMode.token,
      allowInsecure: true,
      isHydrated: true,
    );
  }
}

/// Scheme an installed app is called back on. iOS and macOS declare it in
/// Info.plist, Android in its manifest.
const kOAuthCallbackScheme = 'fireraccoon';

/// Where Firefly III sends the browser after an OAuth sign-in, and so the
/// redirect URI its OAuth client has to be registered with.
///
/// A web page cannot be opened through a scheme of its own, so there it is
/// `auth.html` beside the app, which hands the answer to the waiting tab.
Uri oauthRedirectUrl({bool isWeb = kIsWeb, Uri? base}) => isWeb
    ? (base ?? Uri.base).resolve('auth.html')
    : Uri.parse('$kOAuthCallbackScheme://oauth-callback');

final authProvider = NotifierProvider<AuthNotifier, AuthSettings>(
  () => AuthNotifier(),
);
