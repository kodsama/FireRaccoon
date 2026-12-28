// coverage:ignore-file: WebAuthn only exists in a browser
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:math';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'biometric_auth_facade_stub.dart';

export 'biometric_auth_facade_stub.dart' hide defaultLocalAuthenticationFactory;

LocalAuthenticationFacade defaultLocalAuthenticationFactory() =>
    const WebAuthnAuthenticationFacade();

/// The device's own unlock, asked for through the browser.
///
/// A passkey is the only thing a page can have the device verify a person for,
/// so enrolling makes one and unlocking asks for it back. Nothing checks the
/// signature: as with local_auth, what counts is that the device was satisfied,
/// and there is no server in local mode to check it on.
class WebAuthnAuthenticationFacade implements LocalAuthenticationFacade {
  const WebAuthnAuthenticationFacade();

  static const _credentialKey = 'fireraccoon.biometricCredential';
  static const _timeoutMs = 60000;

  @override
  Future<bool> get canCheckBiometrics => isDeviceSupported();

  @override
  Future<bool> isDeviceSupported() async {
    // Browsers leave WebAuthn out of a page served over plain http.
    if (!web.window.has('PublicKeyCredential')) return false;
    final available =
        await web
                .PublicKeyCredential.isUserVerifyingPlatformAuthenticatorAvailable()
            .toDart;
    return available.toDart;
  }

  @override
  Future<bool> authenticate({
    required String localizedReason,
    bool biometricOnly = false,
    bool persistAcrossBackgrounding = false,
    bool enrolling = false,
  }) => enrolling ? _enroll() : _verify();

  Future<bool> _enroll() async {
    final created = await web.window.navigator.credentials
        .create(
          web.CredentialCreationOptions(
            publicKey: web.PublicKeyCredentialCreationOptions(
              rp: web.PublicKeyCredentialRpEntity(name: 'FireRaccoon'),
              // One fixed user and a resident key, which together make enrolling
              // again replace the passkey instead of leaving another behind.
              user: web.PublicKeyCredentialUserEntity(
                id: utf8.encode('fireraccoon').toJS,
                name: 'FireRaccoon',
                displayName: 'FireRaccoon',
              ),
              challenge: _challenge(),
              pubKeyCredParams: [
                // ES256, and RS256 for Windows Hello.
                for (final algorithm in [-7, -257])
                  web.PublicKeyCredentialParameters(
                    type: 'public-key',
                    alg: algorithm,
                  ),
              ].toJS,
              authenticatorSelection: web.AuthenticatorSelectionCriteria(
                authenticatorAttachment: 'platform',
                residentKey: 'required',
                userVerification: 'required',
              ),
              timeout: _timeoutMs,
            ),
          ),
        )
        .toDart;
    if (created == null) return false;
    final id = (created as web.PublicKeyCredential).rawId.toDart.asUint8List();
    web.window.localStorage.setItem(_credentialKey, base64Encode(id));
    return true;
  }

  Future<bool> _verify() async {
    final id = web.window.localStorage.getItem(_credentialKey);
    if (id == null) return false;
    final answer = await web.window.navigator.credentials
        .get(
          web.CredentialRequestOptions(
            publicKey: web.PublicKeyCredentialRequestOptions(
              challenge: _challenge(),
              allowCredentials: [
                web.PublicKeyCredentialDescriptor(
                  type: 'public-key',
                  id: base64Decode(id).toJS,
                ),
              ].toJS,
              userVerification: 'required',
              timeout: _timeoutMs,
            ),
          ),
        )
        .toDart;
    return answer != null;
  }

  static JSUint8Array _challenge() {
    final random = Random.secure();
    return Uint8List.fromList(List.generate(32, (_) => random.nextInt(256)))
        .toJS;
  }
}
