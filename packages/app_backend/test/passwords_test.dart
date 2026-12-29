import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:fireraccoon_app_backend/src/crypto/passwords.dart';
import 'package:test/test.dart';

void main() {
  test('a long password is shortened once and verifies as it always did', () async {
    // Anyone who can reach the sign-in page may send 64 KB of password, and the
    // cost of a derivation used to grow with it.
    final long = 'Password1!' * 6000;
    expect(derivationKey(long), hasLength(32));

    // A hash made before the shortening, from the password as it was typed.
    final password = 'Correct-Horse1!' * 6;
    final salt = List<int>.generate(16, (i) => i);
    final before = await Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: 10,
      bits: 256,
    ).deriveKey(secretKey: SecretKey(utf8.encode(password)), nonce: salt);

    expect(
      await verifyPassword(
        password: password,
        hash: encodePasswordHash(10, base64Encode(await before.extractBytes())),
        salt: base64Encode(salt),
      ),
      isTrue,
    );
  });
}
