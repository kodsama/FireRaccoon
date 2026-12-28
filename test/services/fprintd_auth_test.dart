@TestOn('!windows')
library;

import 'dart:io';

import 'package:fireraccoon/services/fprintd_auth.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs [script] whichever fprintd tool is asked for.
FprintdAuthenticationFacade _facade(
  String script, {
  Duration patience = const Duration(seconds: 15),
}) => FprintdAuthenticationFacade(
  start: (tool, arguments) => Process.start('/bin/sh', ['-c', script]),
  user: 'ada',
  patience: patience,
);

void main() {
  test('only a reader with an enrolled finger counts as supported', () async {
    final enrolled = _facade(
      "printf 'Fingerprints for user ada on Goodix (press):\\n"
      " - #0: right-index-finger\\n'",
    );
    final bare = _facade(
      "printf 'User ada has no fingers enrolled for Goodix.\\n'",
    );
    final noReader = _facade("printf 'No devices available\\n'; exit 1");

    expect(await enrolled.isDeviceSupported(), isTrue);
    expect(await bare.isDeviceSupported(), isFalse);
    expect(await noReader.isDeviceSupported(), isFalse);
  });

  test('a finger that does not match is refused, whatever the exit code', () {
    // fprintd-verify exited 0 on a failed match before it learned not to, and
    // distributions still ship that one.
    final olderRelease = _facade(
      "printf 'Verify result: verify-no-match (done)\\n'; exit 0",
    );

    expect(
      olderRelease.authenticate(localizedReason: 'Unlock'),
      completion(isFalse),
    );
  });

  test('a finger that matches unlocks', () async {
    final facade = _facade(
      "printf 'Verify result: verify-retry-scan (not done)\\n"
      "Verify result: verify-match (done)\\n'",
    );

    expect(await facade.authenticate(localizedReason: 'Unlock'), isTrue);
  });

  test('a finger that never comes gives the password form back', () async {
    final facade = _facade(
      'exec sleep 30',
      patience: const Duration(milliseconds: 200),
    );

    expect(
      await facade
          .authenticate(localizedReason: 'Unlock')
          .timeout(const Duration(seconds: 5)),
      isFalse,
    );
  });
}
