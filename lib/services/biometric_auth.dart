import 'biometric_auth_facade.dart';

export 'biometric_auth_facade.dart';

/// Thin wrapper around platform biometrics so tests can inject a fake.
abstract class BiometricAuth {
  /// True when the device can prompt for biometrics or a device credential.
  Future<bool> get isAvailable;

  /// Prompts the system biometric / device-credential UI.
  /// Returns `true` on success, `false` when the user cancels or auth fails
  /// without throwing.
  ///
  /// [enrolling] is for the prompt that turns biometric unlock on. A browser
  /// has to set something up then that every later unlock asks for.
  Future<bool> authenticate({
    required String localizedReason,
    bool enrolling = false,
  });
}

/// Production implementation. A device without the hardware reports false rather
/// than crashing the UI.
class LocalBiometricAuth implements BiometricAuth {
  LocalBiometricAuth({LocalAuthenticationFactory? factory})
    : _factory = factory ?? defaultLocalAuthenticationFactory;

  final LocalAuthenticationFactory _factory;

  @override
  Future<bool> get isAvailable async {
    try {
      final auth = _factory();
      return await auth.isDeviceSupported() || await auth.canCheckBiometrics;
    } on Object {
      return false;
    }
  }

  @override
  Future<bool> authenticate({
    required String localizedReason,
    bool enrolling = false,
  }) async {
    try {
      final auth = _factory();
      final available =
          await auth.isDeviceSupported() || await auth.canCheckBiometrics;
      if (!available) return false;
      // Allow device PIN/passcode fallback: Windows Hello doesn't support
      // biometricOnly, and users without enrolled biometrics still unlock.
      return await auth.authenticate(
        localizedReason: localizedReason,
        biometricOnly: false,
        persistAcrossBackgrounding: true,
        enrolling: enrolling,
      );
    } on Object {
      return false;
    }
  }
}
