import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:path/path.dart' as p;

import 'passwords.dart';

/// Production cost of turning DATA_PASSWORD into the key-encrypting key.
const int kStorePbkdf2Iterations = kPbkdf2Iterations;

/// Lowest count [SealedStore] will derive a key at.
///
/// Set below every legitimate count, including the low ones tests seal with, so
/// this rejects nonsense rather than policing strength. It is no defence against
/// someone editing the header: to do that they already hold the ciphertext, and
/// they would write this number instead of one. What it catches is a count that
/// cannot have been meant, zero, negative, or truncated to a digit or two,
/// quietly deriving a weak key and opening the store as though nothing were
/// wrong.
const int kMinStorePbkdf2Iterations = 100;

/// AES-256-GCM sealed filesystem under [SealedStore.dataDir], unlocked by a
/// password.
///
/// Layout:
/// - `store.header` — salt + wrapped DEK (not the password)
/// - arbitrary relative paths written as ciphertext via [SealedStore.write] and
///   [SealedStore.read]
class SealedStore {
  SealedStore._(this._dataDir, this._dataKey);

  static const _headerName = 'store.header';

  /// What a header that names no count was sealed with.
  static const _iterationsBeforeRecorded = 210000;

  static const _saltLength = 16;
  static const _dekLength = 32;

  final Directory _dataDir;
  final SecretKey _dataKey;
  final AesGcm _aes = AesGcm.with256bits();

  Directory get dataDir => _dataDir;

  /// True when [dataDirPath] already contains a sealed store header.
  static bool exists(String dataDirPath) {
    final headerFile = File(p.join(dataDirPath, _headerName));
    return headerFile.existsSync();
  }

  /// Creates a new store when [dataDir] has no header, otherwise unlocks it.
  ///
  /// [iterations] applies only when creating: unlocking reads the count out of
  /// the header, so a store stays openable after this default changes. Tests
  /// pass a low count because each derive at the production cost takes long
  /// enough that a test opening two stores exceeds the 30 second timeout.
  static Future<SealedStore> open({
    required String dataDirPath,
    required String password,
    int iterations = kStorePbkdf2Iterations,
  }) async {
    if (password.isEmpty) {
      throw ArgumentError('password must not be empty');
    }
    final dataDir = Directory(dataDirPath);
    if (!dataDir.existsSync()) {
      await dataDir.create(recursive: true);
    }

    final headerFile = File(p.join(dataDir.path, _headerName));
    if (!headerFile.existsSync()) {
      return _create(
        dataDir: dataDir,
        password: password,
        headerFile: headerFile,
        iterations: iterations,
      );
    }
    return _unlock(
      dataDir: dataDir,
      password: password,
      headerFile: headerFile,
    );
  }

  static Future<SealedStore> _create({
    required Directory dataDir,
    required String password,
    required File headerFile,
    required int iterations,
  }) async {
    final random = Random.secure();
    final salt = Uint8List.fromList(
      List<int>.generate(_saltLength, (_) => random.nextInt(256)),
    );
    final dekBytes = Uint8List.fromList(
      List<int>.generate(_dekLength, (_) => random.nextInt(256)),
    );
    final kek = await _deriveKek(password, salt, iterations);
    final aes = AesGcm.with256bits();
    final wrapped = await aes.encrypt(
      dekBytes,
      secretKey: kek,
      aad: utf8.encode('fireraccoon-dek-v1'),
    );
    final header = <String, Object?>{
      'v': 1,
      'kdf': 'pbkdf2-hmac-sha256',
      'iterations': iterations,
      'salt': base64Encode(salt),
      'nonce': base64Encode(wrapped.nonce),
      'mac': base64Encode(wrapped.mac.bytes),
      'wrappedDek': base64Encode(wrapped.cipherText),
    };
    await _replaceFile(
      headerFile,
      const JsonEncoder.withIndent('  ').convert(header),
    );
    return SealedStore._(dataDir, SecretKey(dekBytes));
  }

  static Future<SealedStore> _unlock({
    required Directory dataDir,
    required String password,
    required File headerFile,
  }) async {
    final header =
        jsonDecode(await headerFile.readAsString()) as Map<String, dynamic>;
    if (header['v'] != 1) {
      throw StateError('Unsupported store header version: ${header['v']}');
    }
    final salt = base64Decode(header['salt'] as String);
    // Read from the header, never from the constant: deriving with a different
    // count than the store was sealed with fails as SecretBoxAuthenticationError
    // and is reported as a wrong password, so changing the default would have
    // locked every existing store out permanently.
    final iterations =
        (header['iterations'] as num?)?.toInt() ?? _iterationsBeforeRecorded;
    // A count that cannot have been meant is refused rather than used. See
    // [kMinStorePbkdf2Iterations] for what that does and does not protect.
    if (iterations < kMinStorePbkdf2Iterations) {
      throw StateError(
        'Store header asks for $iterations PBKDF2 iterations, below the '
        '$kMinStorePbkdf2Iterations floor. Refusing to derive a weak key.',
      );
    }
    final kek = await _deriveKek(password, salt, iterations);
    final aes = AesGcm.with256bits();
    try {
      final dekBytes = await aes.decrypt(
        SecretBox(
          base64Decode(header['wrappedDek'] as String),
          nonce: base64Decode(header['nonce'] as String),
          mac: Mac(base64Decode(header['mac'] as String)),
        ),
        secretKey: kek,
        aad: utf8.encode('fireraccoon-dek-v1'),
      );
      return SealedStore._(dataDir, SecretKey(dekBytes));
    } on SecretBoxAuthenticationError {
      throw StateError(
        'DATA_PASSWORD does not unlock DATA_DIR (wrong password).',
      );
    }
  }

  static Future<SecretKey> _deriveKek(
    String password,
    List<int> salt,
    int iterations,
  ) {
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations,
      bits: 256,
    );
    return pbkdf2.deriveKey(
      secretKey: SecretKey(derivationKey(password)),
      nonce: salt,
    );
  }

  File _fileFor(String relativePath) {
    final normalized = p.normalize(relativePath);
    if (normalized.startsWith('..') || p.isAbsolute(normalized)) {
      throw ArgumentError('invalid relative path: $relativePath');
    }
    return File(p.join(_dataDir.path, '$normalized.enc'));
  }

  /// The last write asked for per path, which the next one waits for.
  final Map<String, Future<void>> _writes = {};

  /// Encrypts [bytes] and writes them under [relativePath].enc.
  ///
  /// Writes to one path run one after another, in the order asked for. Two at
  /// once interleaved inside the file, and what was left opened as neither.
  Future<void> write(String relativePath, List<int> bytes) {
    final file = _fileFor(relativePath);
    final previous = _writes[file.path] ?? Future<void>.value();
    final next = previous.then((_) => _seal(relativePath, file, bytes));
    late final Future<void> settled;
    settled = next.then<void>((_) {}, onError: (Object _) {}).whenComplete(() {
      if (identical(_writes[file.path], settled)) _writes.remove(file.path);
    });
    _writes[file.path] = settled;
    return next;
  }

  Future<void> _seal(String relativePath, File file, List<int> bytes) async {
    await file.parent.create(recursive: true);
    final box = await _aes.encrypt(
      bytes,
      secretKey: _dataKey,
      aad: utf8.encode(relativePath),
    );
    final payload = <String, Object?>{
      'nonce': base64Encode(box.nonce),
      'mac': base64Encode(box.mac.bytes),
      'ciphertext': base64Encode(box.cipherText),
    };
    await _replaceFile(file, jsonEncode(payload));
  }

  /// Puts [contents] in place of [file] whole or not at all.
  ///
  /// Written beside it and renamed over it, so a crash or a full disk halfway
  /// leaves the old version rather than half of the new one.
  static Future<void> _replaceFile(File file, String contents) async {
    final draft = File('${file.path}.tmp');
    await draft.writeAsString(contents, flush: true);
    await draft.rename(file.path);
  }

  /// Reads and decrypts [relativePath], or returns null if missing.
  Future<Uint8List?> read(String relativePath) async {
    final file = _fileFor(relativePath);
    if (!file.existsSync()) return null;
    final payload =
        jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    final clear = await _aes.decrypt(
      SecretBox(
        base64Decode(payload['ciphertext'] as String),
        nonce: base64Decode(payload['nonce'] as String),
        mac: Mac(base64Decode(payload['mac'] as String)),
      ),
      secretKey: _dataKey,
      aad: utf8.encode(relativePath),
    );
    return Uint8List.fromList(clear);
  }

  Future<void> writeJson(String relativePath, Object? value) {
    return write(relativePath, utf8.encode(jsonEncode(value)));
  }

  Future<Object?> readJson(String relativePath) async {
    final bytes = await read(relativePath);
    if (bytes == null) return null;
    return jsonDecode(utf8.decode(bytes));
  }

  Future<void> delete(String relativePath) async {
    final file = _fileFor(relativePath);
    if (file.existsSync()) {
      await file.delete();
    }
  }

  /// Names of the directories directly under [relativePath].
  ///
  /// Contents are ciphertext but the layout is not, which is what lets a store
  /// holding many of something be enumerated without a separate index that could
  /// disagree with the files.
  Future<List<String>> listDirectories(String relativePath) async {
    final dir = _directoryFor(relativePath);
    if (!dir.existsSync()) return const [];
    return [
      for (final entry in dir.listSync(followLinks: false))
        if (entry is Directory) p.basename(entry.path),
    ];
  }

  /// Removes [relativePath] and everything below it.
  Future<void> deleteDirectory(String relativePath) async {
    final dir = _directoryFor(relativePath);
    if (dir.existsSync()) {
      await dir.delete(recursive: true);
    }
  }

  Directory _directoryFor(String relativePath) {
    final normalized = p.normalize(relativePath);
    if (normalized.startsWith('..') || p.isAbsolute(normalized)) {
      throw ArgumentError('invalid relative path: $relativePath');
    }
    return Directory(p.join(_dataDir.path, normalized));
  }
}
