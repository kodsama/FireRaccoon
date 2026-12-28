import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'biometric_auth_facade_stub.dart';

/// Starts a command line tool. [Process.start] outside a test.
typedef ToolStarter = Future<Process> Function(
  String executable,
  List<String> arguments,
);

/// Fingerprint unlock on Linux, which local_auth does not cover.
///
/// fprintd holds the fingers GNOME and KDE enrol, and its own tools are all it
/// takes to ask for one. A machine without them has no fingerprint unlock to
/// offer, which [isDeviceSupported] reports the same way as one without a
/// reader.
class FprintdAuthenticationFacade implements LocalAuthenticationFacade {
  FprintdAuthenticationFacade({
    ToolStarter? start,
    String? user,
    this.patience = const Duration(seconds: 15),
  }) : _start = start ?? Process.start,
       _user = user ?? Platform.environment['USER'] ?? '';

  final ToolStarter _start;
  final String _user;

  /// How long to wait for a finger. fprintd waits for ever, and Linux puts up
  /// no prompt of its own that could be cancelled.
  final Duration patience;

  @override
  Future<bool> get canCheckBiometrics => isDeviceSupported();

  @override
  Future<bool> isDeviceSupported() async {
    if (_user.isEmpty) return false;
    final listed = await _run('fprintd-list', [_user]);
    // One line per enrolled finger, as in ` - #0: right-index-finger`.
    return listed.output.contains(' - #');
  }

  @override
  Future<bool> authenticate({
    required String localizedReason,
    bool biometricOnly = false,
    bool persistAcrossBackgrounding = false,
    bool enrolling = false,
  }) async {
    final verified = await _run('fprintd-verify', const []);
    // Both, because older releases exit 0 on a finger that did not match.
    return verified.exitCode == 0 &&
        verified.output.contains('Verify result: verify-match');
  }

  Future<({int exitCode, String output})> _run(
    String tool,
    List<String> arguments,
  ) async {
    final process = await _start(tool, arguments);
    final deadline = Timer(patience, process.kill);
    try {
      unawaited(process.stderr.drain<void>());
      final output = await process.stdout.transform(utf8.decoder).join();
      return (exitCode: await process.exitCode, output: output);
    } finally {
      deadline.cancel();
    }
  }
}
