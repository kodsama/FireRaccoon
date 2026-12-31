import 'package:fireraccoon_engine/utils/agent_key.dart' as keys;

import '../crypto/passwords.dart';
import '../crypto/sealed_store.dart';
import 'app_state.dart';

/// How long a session survives without being used.
///
/// Sessions used to last forever: a token copied off a machine once opened the
/// household's finances for good, and nothing short of editing the store ended
/// it.
const Duration kSessionIdleLimit = Duration(days: 30);

const int _maxAgentKeyLabel = 200;
const int _maxAgentKeysPerPerson = 50;
const int _maxSessionsPerPerson = 50;

/// Loads and persists [AppState] through [SealedStore].
class StateRepository {
  StateRepository(
    this._store, {
    this.passwordIterations = kPbkdf2Iterations,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  /// Cost of hashing a password here. Tests lower it; nothing else should.
  final int passwordIterations;

  static const statePath = 'state';

  final SealedStore _store;
  AppState _state = AppState();

  AppState get state => _state;
  SealedStore get store => _store;

  Future<void>? _saving;
  Future<void>? _nextSave;

  Future<void> load() async {
    final raw = await _store.readJson(statePath);
    if (raw is Map<String, dynamic>) {
      _state = AppState.fromJson(raw);
    } else if (raw is Map) {
      _state = AppState.fromJson(raw.map((k, v) => MapEntry(k.toString(), v)));
    } else {
      _state = AppState();
      await save();
    }
    _startSessionClock();
  }

  /// Persists the state as it is when the write starts.
  ///
  /// Everyone who asks while a write is running shares the next one: it carries
  /// all their changes, and a client restoring its layout asks half a dozen
  /// times at once.
  Future<void> save() {
    final running = _saving;
    if (running != null) {
      return _nextSave ??= running.then((_) {}, onError: (Object _) {}).then((
        _,
      ) {
        _nextSave = null;
        return save();
      });
    }
    return _saving = _store
        .writeJson(statePath, _state.toJson())
        .whenComplete(() => _saving = null);
  }

  /// Gives sessions from before they expired a full allowance to start with.
  void _startSessionClock() {
    final now = _clock().toUtc().toIso8601String();
    for (final session in _state.sessions.values) {
      if (session is Map) session['lastSeenAt'] ??= now;
    }
  }

  bool _sessionExpired(Map<Object?, Object?> session) {
    final seen = DateTime.tryParse(session['lastSeenAt'] as String? ?? '');
    return seen == null || _clock().difference(seen) >= kSessionIdleLimit;
  }

  /// Keeps a session in use from expiring. Written at most once a day, since
  /// the limit is counted in weeks.
  Future<void> touchSession(String? sessionToken) async {
    if (sessionToken == null) return;
    final session = _state.sessions[hashSessionToken(sessionToken)];
    if (session is! Map || _sessionExpired(session)) return;
    final now = _clock().toUtc();
    final seen = DateTime.parse(session['lastSeenAt'] as String);
    if (now.difference(seen) < const Duration(days: 1)) return;
    session['lastSeenAt'] = now.toIso8601String();
    await save();
  }

  Future<void> applyBootstrap({
    String? fireflyUrl,
    String? fireflyToken,
  }) async {
    var changed = false;
    if (fireflyUrl != null &&
        fireflyUrl.isNotEmpty &&
        _state.firefly.url.isEmpty) {
      _state.firefly.url = fireflyUrl;
      changed = true;
    }
    if (fireflyToken != null &&
        fireflyToken.isNotEmpty &&
        _state.firefly.token.isEmpty) {
      _state.firefly.token = fireflyToken;
      changed = true;
    }
    if (changed) await save();
  }

  Future<Map<String, dynamic>> setup({
    required String adminName,
    required String adminPassword,
    required String fireflyUrl,
    required String fireflyToken,
    bool allowInsecure = false,
  }) async {
    if (_state.people.isNotEmpty) {
      throw StateError('Setup already completed');
    }
    if (adminName.trim().isEmpty) {
      throw ArgumentError('adminName is required');
    }
    if (adminPassword.length < 10) {
      throw ArgumentError('adminPassword must be at least 10 characters');
    }
    if (fireflyUrl.trim().isEmpty || fireflyToken.trim().isEmpty) {
      throw ArgumentError('fireflyUrl and fireflyToken are required');
    }

    final id = newId();
    final password = await hashPassword(
      adminPassword,
      iterations: passwordIterations,
    );
    final person = <String, dynamic>{
      'id': id,
      'name': adminName.trim(),
      'colorValue': 0xFF1565C0,
      'avatarKind': 'none',
      'role': 'admin',
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'preferences': <String, dynamic>{},
    };
    _state.people = [person];
    _state.authByPersonId[id] = {
      'role': 'admin',
      'passwordHash': password.hash,
      'passwordSalt': password.salt,
      'preferences': <String, dynamic>{},
      'biometricsEnabled': false,
    };
    _state.requirePasswordLogin = true;
    _state.firefly = FireflyConnection(
      url: fireflyUrl.trim(),
      token: fireflyToken.trim(),
      allowInsecure: allowInsecure,
    );
    await save();
    return person;
  }

  /// Admin-only backup payload: Firefly PAT + salted password hashes.
  ///
  /// Used by settings export so server mode can seal the same secrets blob as
  /// local mode. Never include this in the public `/api/state` snapshot.
  Map<String, dynamic> backupSecretsForAdmin() {
    final peopleAuth = <String, Map<String, String>>{};
    for (final entry in _state.authByPersonId.entries) {
      final raw = entry.value;
      if (raw is! Map) continue;
      final auth = raw.map((k, v) => MapEntry(k.toString(), v));
      final hash = auth['passwordHash'] as String?;
      final salt = auth['passwordSalt'] as String?;
      if (hash == null || hash.isEmpty || salt == null || salt.isEmpty) {
        continue;
      }
      peopleAuth[entry.key] = {'passwordHash': hash, 'salt': salt};
    }
    return {
      'firefly': {
        'url': _state.firefly.url,
        'token': _state.firefly.token,
        'allowInsecure': _state.firefly.allowInsecure,
      },
      'requirePasswordLogin': _state.requirePasswordLogin,
      'peopleAuth': peopleAuth,
    };
  }

  /// Replaces people profiles, ownerships, and optional password updates.
  ///
  /// Existing password hashes are kept unless [passwordUpdates] supplies a
  /// new plaintext password for that person id, or [authImports] supplies a
  /// portable hash/salt pair (settings import from local or another server).
  ///
  /// A person whose password changed, or who is gone, is signed out everywhere.
  /// Changing a password is what someone does when they think it is known, and
  /// it has to end the sessions that came from it. [keepSession] is spared: it
  /// belongs to whoever is making the change.
  Future<void> replacePeopleConfig({
    required List<Map<String, dynamic>> people,
    required List<Map<String, dynamic>> accountOwnerships,
    required bool requirePasswordLogin,
    Map<String, String> passwordUpdates = const {},
    Map<String, Map<String, String>> authImports = const {},
    String? keepSession,
  }) async {
    if (people.isEmpty) {
      throw ArgumentError('At least one person is required');
    }
    // Derived before anything is read: each takes about a second, and what was
    // copied first and written back after undid a password changed meanwhile.
    final derived = <String, PasswordHash>{};
    for (final MapEntry(key: id, value: plaintext) in passwordUpdates.entries) {
      if (plaintext.isEmpty) continue;
      if (plaintext.length < 10) {
        throw ArgumentError('Password must be at least 10 characters');
      }
      derived[id] = await hashPassword(
        plaintext,
        iterations: passwordIterations,
      );
    }
    final previousAuth = Map<String, dynamic>.from(_state.authByPersonId);
    final nextAuth = <String, dynamic>{};
    final nextPeople = <Map<String, dynamic>>[];

    for (final raw in people) {
      final id = (raw['id'] as String?)?.trim() ?? '';
      final name = (raw['name'] as String?)?.trim() ?? '';
      if (id.isEmpty || name.isEmpty) {
        throw ArgumentError('Each person needs id and name');
      }
      final role = (raw['role'] as String?) ?? 'user';
      final prev = previousAuth[id];
      final prevMap = prev is Map
          ? prev.map((k, v) => MapEntry(k.toString(), v))
          : <String, dynamic>{};

      var passwordHash = prevMap['passwordHash'] as String?;
      var passwordSalt = prevMap['passwordSalt'] as String?;
      if (derived[id] case final hashed?) {
        passwordHash = hashed.hash;
        passwordSalt = hashed.salt;
      } else {
        final imported = authImports[id];
        if (imported != null) {
          final hash = imported['passwordHash']?.trim() ?? '';
          final salt =
              (imported['salt'] ?? imported['passwordSalt'])?.trim() ?? '';
          if (hash.isEmpty || salt.isEmpty) {
            throw ArgumentError(
              'authImports for $id needs passwordHash and salt',
            );
          }
          if (hash == 'server' || salt == 'server') {
            throw ArgumentError(
              'authImports cannot use server password placeholders',
            );
          }
          passwordHash = hash;
          passwordSalt = salt;
        }
      }

      nextPeople.add({
        'id': id,
        'name': name,
        'colorValue': raw['colorValue'] as int? ?? 0xFF1565C0,
        'avatarKind': raw['avatarKind'] as String? ?? 'none',
        if (raw['avatarValue'] != null) 'avatarValue': raw['avatarValue'],
        'role': role,
        'createdAt':
            raw['createdAt'] as String? ??
            raw['createdAtIso'] as String? ??
            DateTime.now().toUtc().toIso8601String(),
        'preferences':
            (raw['preferences'] as Map?)?.cast<String, dynamic>() ??
            (prevMap['preferences'] as Map?)?.cast<String, dynamic>() ??
            <String, dynamic>{},
      });
      nextAuth[id] = {
        'role': role,
        'passwordHash': ?passwordHash,
        'passwordSalt': ?passwordSalt,
        'preferences':
            (raw['preferences'] as Map?)?.cast<String, dynamic>() ??
            (prevMap['preferences'] as Map?)?.cast<String, dynamic>() ??
            <String, dynamic>{},
        'biometricsEnabled':
            raw['biometricsEnabled'] as bool? ??
            prevMap['biometricsEnabled'] == true,
      };
    }

    if (!nextPeople.any((p) => p['role'] == 'admin')) {
      throw ArgumentError('At least one admin is required');
    }

    final previousHadPassword = previousAuth.values.any((value) {
      if (value is! Map) return false;
      return _authEntryHasPassword(
        value.map((k, v) => MapEntry(k.toString(), v)),
      );
    });
    final nextHasPassword = nextAuth.values.any((value) {
      if (value is! Map) return false;
      return _authEntryHasPassword(
        value.map((k, v) => MapEntry(k.toString(), v)),
      );
    });
    if (previousHadPassword && !nextHasPassword) {
      throw ArgumentError('Cannot remove the last remaining password');
    }
    if (requirePasswordLogin && !nextHasPassword) {
      throw ArgumentError('Password login requires at least one password');
    }

    _state.people = nextPeople;
    _state.peopleAuth = {
      'byPersonId': nextAuth,
      'requirePasswordLogin': requirePasswordLogin,
    };
    _state.accountOwnerships = accountOwnerships;
    _state.undoByPerson.removeWhere((id, _) => !nextAuth.containsKey(id));

    final spared = keepSession == null ? null : hashSessionToken(keepSession);
    _state.sessions.removeWhere((tokenHash, session) {
      if (tokenHash == spared || session is! Map) return false;
      final id = session['personId'];
      return _passwordHashOf(previousAuth[id]) != _passwordHashOf(nextAuth[id]);
    });
    _revokeKeysOf({
      for (final id in previousAuth.keys)
        if (_passwordHashOf(previousAuth[id]) != null &&
            _passwordHashOf(previousAuth[id]) != _passwordHashOf(nextAuth[id]))
          id,
    });
    await save();
  }

  /// Ends the live agent keys of [personIds], whose password was replaced.
  ///
  /// Whoever knew the old one could sign in and read those keys, so leaving
  /// them working would leave that person in.
  void _revokeKeysOf(Set<Object?> personIds) {
    final now = DateTime.now().toUtc().toIso8601String();
    for (final raw in _state.agentKeys) {
      if (personIds.contains(raw['personId'])) raw['revokedAt'] ??= now;
    }
  }

  /// Saves how [personId] likes the app, whatever their role. The rest of a
  /// person is an admin's to edit, through [replacePeopleConfig].
  void setPreferences(String personId, Map<String, dynamic> preferences) {
    for (final person in _state.people) {
      if (person['id'] == personId) person['preferences'] = preferences;
    }
    final auth = _state.authByPersonId[personId];
    if (auth is Map) auth['preferences'] = preferences;
  }

  /// Gives [personId] a new password, or answers false when [oldPassword] is
  /// not the one they have.
  ///
  /// Ends every session of theirs but [keepSession] and their agent keys, as an
  /// admin changing it does.
  Future<bool> changePassword({
    required String personId,
    required String oldPassword,
    required String newPassword,
    required String keepSession,
  }) async {
    if (newPassword.length < 10) {
      throw ArgumentError('Password must be at least 10 characters');
    }
    final auth = _state.authByPersonId[personId];
    if (auth is! Map || auth['passwordHash'] is! String) return false;
    final hash = auth['passwordHash'] as String;
    final ok = await verifyPassword(
      password: oldPassword,
      hash: hash,
      salt: auth['passwordSalt'] as String,
    );
    if (!ok) return false;
    final next = await hashPassword(
      newPassword,
      iterations: passwordIterations,
    );
    // Read again, since deriving takes seconds: an admin may have changed it.
    final current = _state.authByPersonId[personId];
    if (current is! Map || current['passwordHash'] != hash) return false;
    current['passwordHash'] = next.hash;
    current['passwordSalt'] = next.salt;
    final spared = hashSessionToken(keepSession);
    _state.sessions.removeWhere(
      (tokenHash, session) =>
          tokenHash != spared &&
          session is Map &&
          session['personId'] == personId,
    );
    _revokeKeysOf({personId});
    await save();
    return true;
  }

  static Object? _passwordHashOf(Object? auth) =>
      auth is Map ? auth['passwordHash'] : null;

  static bool _authEntryHasPassword(Map<String, dynamic> auth) {
    final hash = auth['passwordHash'];
    final salt = auth['passwordSalt'];
    return hash is String &&
        hash.isNotEmpty &&
        salt is String &&
        salt.isNotEmpty;
  }

  /// Stand-ins so a login for a name nobody has still pays for a derivation.
  ///
  /// Any well-formed salt and hash will do: the comparison is meant to fail, and
  /// what matters is that it costs the same as a real one.
  static const String _absentPersonSalt = 'AAAAAAAAAAAAAAAAAAAAAA==';

  /// Says how many rounds it took, like a real one. Without that it counted as
  /// a hash from before the number was raised, and a name nobody has was
  /// answered six times sooner than one somebody does.
  String get absentPersonHash => encodePasswordHash(
    passwordIterations,
    'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=',
  );

  Future<({String token, Map<String, dynamic> person})> login({
    required String name,
    required String password,
  }) async {
    final person = _state.people.cast<Map<String, dynamic>?>().firstWhere(
      (p) =>
          (p?['name'] as String?)?.toLowerCase() == name.trim().toLowerCase(),
      orElse: () => null,
    );
    // A name nobody has answered before the derivation ran, and a real one
    // answered a second later, which told a caller which names exist. The
    // derivation happens either way now, against a throwaway hash when there is
    // nothing to check, so the two take the same time.
    final id = person?['id'] as String?;
    final auth = id == null
        ? null
        : _state.authByPersonId[id] as Map<String, dynamic>?;
    final hash = auth?['passwordHash'] as String?;
    final salt = auth?['passwordSalt'] as String?;
    final ok = await verifyPassword(
      password: password,
      hash: hash ?? absentPersonHash,
      salt: salt ?? _absentPersonSalt,
    );
    // Only a sign-in has the password in hand, so it is the one moment an old
    // hash can be made again at today's cost.
    final renewed =
        ok &&
            hash != null &&
            decodePasswordHash(hash).iterations < passwordIterations
        ? await hashPassword(password, iterations: passwordIterations)
        : null;
    // Read again, since deriving takes a second: a password changed meanwhile
    // is neither signed in with nor written over.
    if (person == null ||
        auth == null ||
        hash == null ||
        salt == null ||
        !ok ||
        _passwordHashOf(_state.authByPersonId[id]) != hash) {
      throw StateError('Invalid credentials');
    }
    if (renewed != null) {
      auth['passwordHash'] = renewed.hash;
      auth['passwordSalt'] = renewed.salt;
    }

    final token = newSessionToken();
    final tokenHash = hashSessionToken(token);
    final now = _clock().toUtc().toIso8601String();
    _state.sessions
      ..removeWhere((_, session) => session is! Map || _sessionExpired(session))
      ..[tokenHash] = {'personId': id, 'createdAt': now, 'lastSeenAt': now};
    _dropIdlestSessions(id);
    await save();
    return (token: token, person: _publicPerson(person, auth));
  }

  /// Signs [personId] out where they were longest away, past
  /// [_maxSessionsPerPerson]. The store is written whole on every sign-in.
  void _dropIdlestSessions(Object? personId) {
    final theirs = [
      for (final MapEntry(:key, :value) in _state.sessions.entries)
        if (value is Map && value['personId'] == personId)
          (hash: key, seen: '${value['lastSeenAt']}'),
    ]..sort((a, b) => b.seen.compareTo(a.seen));
    for (final session in theirs.skip(_maxSessionsPerPerson)) {
      _state.sessions.remove(session.hash);
    }
  }

  Future<void> logout(String? sessionToken) async {
    if (sessionToken == null || sessionToken.isEmpty) return;
    _state.sessions.remove(hashSessionToken(sessionToken));
    await save();
  }

  /// Resolves a bearer to its person. Accepts both credential kinds a client
  /// may hold: a browser/app session token, or an MCP agent key.
  Map<String, dynamic>? personForSession(String? sessionToken) {
    if (sessionToken == null || sessionToken.isEmpty) return null;
    final session = _state.sessions[hashSessionToken(sessionToken)];
    if (session is! Map) {
      final identity = identityForAgentKey(sessionToken);
      return identity == null ? null : _personById(identity.personId);
    }
    if (_sessionExpired(session)) return null;
    final personId = session['personId'] as String?;
    if (personId == null) return null;
    return _personById(personId);
  }

  String? roleForSession(String? sessionToken) {
    return personForSession(sessionToken)?['role'] as String?;
  }

  Map<String, dynamic>? _personById(String personId) {
    final person = _state.people.cast<Map<String, dynamic>?>().firstWhere(
      (p) => p?['id'] == personId,
      orElse: () => null,
    );
    if (person == null) return null;
    final auth = _state.authByPersonId[personId] as Map<String, dynamic>?;
    return _publicPerson(person, auth);
  }

  List<keys.AgentKey> get _agentKeys => [
    for (final raw in _state.agentKeys) ?keys.AgentKey.fromJson(raw),
  ];

  keys.AgentKeyPerson? _keyPerson(String personId) {
    final person = _state.people.cast<Map<String, dynamic>?>().firstWhere(
      (p) => p?['id'] == personId,
      orElse: () => null,
    );
    if (person == null) return null;
    return keys.AgentKeyPerson(
      id: personId,
      name: person['name'] as String? ?? '',
      role: person['role'] as String? ?? 'viewer',
    );
  }

  /// Identity an MCP agent key grants, or null when it is not a valid key.
  keys.AgentIdentity? identityForAgentKey(String? key) {
    // Asked on every request, most of which carry a session instead.
    if (key == null || !key.trim().startsWith(keys.kAgentKeyTag)) return null;
    return keys.resolveAgentKey(key, keys: _agentKeys, person: _keyPerson);
  }

  /// Keys visible to [sessionToken]: an admin sees every key, anyone else sees
  /// only the keys issued to them.
  List<Map<String, dynamic>> agentKeysFor(String? sessionToken) {
    final person = personForSession(sessionToken);
    if (person == null) return const [];
    final personId = person['id'] as String?;
    final all = isAdmin(sessionToken);
    return [
      for (final key in _agentKeys)
        if (all || key.personId == personId) key.toPublicJson().cast(),
    ];
  }

  /// Reveals the secret of [keyId], or null when it is not readable.
  ///
  /// Owner-only, deliberately narrower than [agentKeysFor]: an admin can see
  /// that someone else has a key and revoke it, but reading their credential is
  /// not part of administering them. Returns null for a key issued before
  /// secrets were retained, which has to be reissued instead.
  String? agentKeySecret({
    required String? sessionToken,
    required String keyId,
  }) {
    final person = personForSession(sessionToken);
    final personId = person?['id'] as String?;
    if (personId == null) return null;
    // An agent key must not be able to read any secret, including its own:
    // that would let one leaked key enumerate the rest of its person's keys.
    if (identityForAgentKey(sessionToken) != null) return null;
    for (final key in _agentKeys) {
      if (key.id == keyId && key.personId == personId) return key.secret;
    }
    return null;
  }

  /// Mints a key for the caller's own account. The secret is returned once here
  /// and stays readable afterwards through [agentKeySecret].
  Future<({String secret, Map<String, dynamic> key})> issueAgentKey({
    required String? sessionToken,
    required String label,
  }) async {
    final person = personForSession(sessionToken);
    final personId = person?['id'] as String?;
    if (personId == null) {
      throw StateError('Unauthorized');
    }
    if (label.trim().isEmpty) {
      throw ArgumentError('label is required');
    }
    if (label.length > _maxAgentKeyLabel) {
      throw ArgumentError('label is longer than $_maxAgentKeyLabel characters');
    }
    // Every request looks through all the keys, and any signed-in person can
    // make them.
    final live = _state.agentKeys.where(
      (raw) => raw['personId'] == personId && raw['revokedAt'] == null,
    );
    if (live.length >= _maxAgentKeysPerPerson) {
      throw ArgumentError(
        'You have $_maxAgentKeysPerPerson agent keys. Revoke one first.',
      );
    }
    final issued = keys.issueAgentKey(
      personId: personId,
      label: label,
      id: newId(),
      now: DateTime.now().toUtc(),
    );
    _state.agentKeys.add(issued.record.toJson().cast<String, dynamic>());
    _dropOldestRevoked(personId);
    await save();
    return (
      secret: issued.secret,
      key: issued.record.toPublicJson().cast<String, dynamic>(),
    );
  }

  /// Keeps as many revoked keys of a person as they may have live ones. Every
  /// one is looked at when a key is checked, and making and revoking them in a
  /// loop had no end.
  void _dropOldestRevoked(String personId) {
    final revoked = [
      for (final raw in _state.agentKeys)
        if (raw['personId'] == personId && raw['revokedAt'] != null) raw,
    ]..sort((a, b) => '${a['revokedAt']}'.compareTo('${b['revokedAt']}'));
    final excess = revoked.length - _maxAgentKeysPerPerson;
    if (excess <= 0) return;
    final dropped = {for (final raw in revoked.take(excess)) raw['id']};
    _state.agentKeys.removeWhere((raw) => dropped.contains(raw['id']));
  }

  /// Revokes [keyId]. A person may revoke their own keys; admins may revoke any.
  Future<bool> revokeAgentKey({
    required String? sessionToken,
    required String keyId,
  }) async {
    final person = personForSession(sessionToken);
    final personId = person?['id'] as String?;
    if (personId == null) return false;
    final index = _state.agentKeys.indexWhere((raw) => raw['id'] == keyId);
    if (index < 0) return false;
    final owner = _state.agentKeys[index]['personId'] as String?;
    if (owner != personId && !isAdmin(sessionToken)) return false;
    if (_state.agentKeys[index]['revokedAt'] != null) return true;
    _state.agentKeys[index]['revokedAt'] = DateTime.now()
        .toUtc()
        .toIso8601String();
    await save();
    return true;
  }

  /// Records that [key] was just used, if it is a valid agent key.
  ///
  /// Throttled by [kAgentKeyUsageInterval]: a chatty agent would otherwise
  /// rewrite the encrypted store on every call. The in-memory record and the
  /// store wait for the interval together, so `/api/agent-keys` can report a
  /// stamp up to that interval old.
  Future<void> touchAgentKey(String? key, {DateTime? now}) async {
    final identity = identityForAgentKey(key);
    if (identity == null) return;
    final index = _state.agentKeys.indexWhere(
      (raw) => raw['id'] == identity.keyId,
    );
    if (index < 0) return;

    final at = (now ?? DateTime.now()).toUtc();
    final previous = DateTime.tryParse(
      _state.agentKeys[index]['lastUsedAt'] as String? ?? '',
    );
    if (!keys.shouldRecordAgentKeyUse(previous, at)) return;
    _state.agentKeys[index]['lastUsedAt'] = at.toIso8601String();
    await save();
  }

  /// Deletes a revoked key's record. A person may forget their own; admins may
  /// forget any.
  ///
  /// Revoked only: dropping a live key's record would revoke it as a side
  /// effect, and those are separate intentions.
  Future<bool> forgetAgentKey({
    required String? sessionToken,
    required String keyId,
  }) async {
    final person = personForSession(sessionToken);
    final personId = person?['id'] as String?;
    if (personId == null) return false;
    final index = _state.agentKeys.indexWhere((raw) => raw['id'] == keyId);
    if (index < 0) return false;
    final raw = _state.agentKeys[index];
    if (raw['personId'] != personId && !isAdmin(sessionToken)) return false;
    if (raw['revokedAt'] == null) return false;
    _state.agentKeys.removeAt(index);
    await save();
    return true;
  }

  /// Drops the keys of a person who no longer exists, so a recycled person id
  /// cannot inherit their agent access.
  Future<void> pruneAgentKeys() async {
    final ids = _state.people.map((p) => p['id']).toSet();
    final before = _state.agentKeys.length;
    _state.agentKeys.removeWhere((raw) => !ids.contains(raw['personId']));
    if (_state.agentKeys.length != before) await save();
  }

  bool canWrite(String? sessionToken) {
    final role = roleForSession(sessionToken);
    return role == 'admin' || role == 'user';
  }

  bool isAdmin(String? sessionToken) => roleForSession(sessionToken) == 'admin';

  /// Keeps [undo] for whoever holds [sessionToken]. Each their own: everybody
  /// sends the whole of it, and in a shared one the last to save removed what
  /// the others had done since they signed in.
  void setUndo(String? sessionToken, Map<String, dynamic> undo) {
    final id = personForSession(sessionToken)?['id'];
    if (id is String) _state.undoByPerson[id] = undo;
  }

  Map<String, dynamic> snapshotForClient({String? sessionToken}) {
    final me = personForSession(sessionToken);
    return {
      'setupRequired': _state.setupRequired,
      'firefly': _state.firefly.toPublicJson(),
      'people': _state.people.map((p) {
        final auth = _state.authByPersonId[p['id']] as Map<String, dynamic>?;
        return _publicPerson(p, auth);
      }).toList(),
      'accountOwnerships': _state.accountOwnerships,
      'requirePasswordLogin': _state.requirePasswordLogin,
      'undo': _state.undoByPerson[me?['id']] ?? _state.undo,
      'me': me,
      'avatars': _state.avatars.keys.toList(),
    };
  }

  Map<String, dynamic> _publicPerson(
    Map<String, dynamic> person,
    Map<String, dynamic>? auth,
  ) {
    return {
      ...person,
      'hasPassword':
          (auth?['passwordHash'] as String?)?.isNotEmpty == true &&
          (auth?['passwordSalt'] as String?)?.isNotEmpty == true,
      'preferences':
          auth?['preferences'] ?? person['preferences'] ?? <String, dynamic>{},
      'biometricsEnabled': auth?['biometricsEnabled'] == true,
    };
  }
}
