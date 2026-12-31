/// In-memory FireRaccoon app state persisted as one encrypted JSON document.
class AppState {
  AppState({
    FireflyConnection? firefly,
    List<Map<String, dynamic>>? people,
    Map<String, dynamic>? peopleAuth,
    List<Map<String, dynamic>>? accountOwnerships,
    Map<String, dynamic>? undo,
    Map<String, dynamic>? undoByPerson,
    Map<String, dynamic>? sessions,
    List<Map<String, dynamic>>? agentKeys,
    Map<String, String>? avatars,
  }) : firefly = firefly ?? FireflyConnection.empty(),
       agentKeys = agentKeys ?? <Map<String, dynamic>>[],
       people = people ?? <Map<String, dynamic>>[],
       peopleAuth =
           peopleAuth ?? <String, dynamic>{'byPersonId': <String, dynamic>{}},
       accountOwnerships = accountOwnerships ?? <Map<String, dynamic>>[],
       undo = undo ?? <String, dynamic>{'entries': <dynamic>[], 'index': 0},
       undoByPerson = undoByPerson ?? <String, dynamic>{},
       sessions = sessions ?? <String, dynamic>{},
       avatars = avatars ?? <String, String>{};

  FireflyConnection firefly;
  List<Map<String, dynamic>> people;
  Map<String, dynamic> peopleAuth;
  List<Map<String, dynamic>> accountOwnerships;

  /// The history everybody shared before each had their own. Whoever has not
  /// saved one since still starts from it.
  final Map<String, dynamic> undo;

  /// personId → undo history.
  Map<String, dynamic> undoByPerson;
  Map<String, dynamic> sessions;

  /// MCP agent keys. Each record carries its digest and, so the owner can
  /// read the key back rather than reissue it, the secret itself. See
  /// `AgentKey` in fireraccoon_engine.
  List<Map<String, dynamic>> agentKeys;

  /// personId → base64 PNG
  Map<String, String> avatars;

  /// Whether nobody has set this server up yet.
  ///
  /// People only. An empty Firefly address used to count as well, and while
  /// setup is required the state is readable without signing in, so clearing
  /// the address handed everyone's names and history to whoever asked.
  bool get setupRequired => people.isEmpty;

  bool get requirePasswordLogin {
    final value = peopleAuth['requirePasswordLogin'];
    return value is bool ? value : true;
  }

  set requirePasswordLogin(bool value) {
    peopleAuth['requirePasswordLogin'] = value;
  }

  Map<String, dynamic> get authByPersonId {
    final raw = peopleAuth['byPersonId'];
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) {
      return raw.map((k, v) => MapEntry(k.toString(), v));
    }
    final empty = <String, dynamic>{};
    peopleAuth['byPersonId'] = empty;
    return empty;
  }

  Map<String, dynamic> toJson() => {
    'firefly': firefly.toJson(),
    'people': people,
    'peopleAuth': peopleAuth,
    'accountOwnerships': accountOwnerships,
    'undo': undo,
    'undoByPerson': undoByPerson,
    'sessions': sessions,
    'agentKeys': agentKeys,
    'avatars': avatars,
  };

  factory AppState.fromJson(Map<String, dynamic> json) {
    return AppState(
      firefly: FireflyConnection.fromJson(
        (json['firefly'] as Map?)?.cast<String, dynamic>() ?? const {},
      ),
      people: _listOfMaps(json['people']),
      peopleAuth:
          (json['peopleAuth'] as Map?)?.cast<String, dynamic>() ??
          <String, dynamic>{'byPersonId': <String, dynamic>{}},
      accountOwnerships: _listOfMaps(json['accountOwnerships']),
      undo:
          (json['undo'] as Map?)?.cast<String, dynamic>() ??
          <String, dynamic>{'entries': <dynamic>[], 'index': 0},
      undoByPerson:
          (json['undoByPerson'] as Map?)?.cast<String, dynamic>() ?? {},
      sessions: (json['sessions'] as Map?)?.cast<String, dynamic>() ?? {},
      agentKeys: _listOfMaps(json['agentKeys']),
      avatars:
          (json['avatars'] as Map?)?.map(
            (k, v) => MapEntry(k.toString(), v.toString()),
          ) ??
          {},
    );
  }

  static List<Map<String, dynamic>> _listOfMaps(Object? raw) {
    if (raw is! List) return [];
    return raw
        .whereType<Map<Object?, Object?>>()
        .map((e) => e.map((k, v) => MapEntry(k.toString(), v)))
        .toList();
  }
}

class FireflyConnection {
  FireflyConnection({
    required this.url,
    required this.token,
    this.allowInsecure = false,
  });

  factory FireflyConnection.empty() =>
      FireflyConnection(url: '', token: '', allowInsecure: false);

  factory FireflyConnection.fromJson(Map<String, dynamic> json) {
    return FireflyConnection(
      url: json['url'] as String? ?? '',
      token: json['token'] as String? ?? '',
      allowInsecure: json['allowInsecure'] as bool? ?? false,
    );
  }

  String url;
  String token;
  bool allowInsecure;

  Map<String, dynamic> toJson() => {
    'url': url,
    'token': token,
    'allowInsecure': allowInsecure,
  };

  Map<String, dynamic> toPublicJson() => {
    'url': url,
    'allowInsecure': allowInsecure,
    'configured': url.isNotEmpty && token.isNotEmpty,
  };
}
