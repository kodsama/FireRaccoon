import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the Android 12 splash never falls back to the launcher icon', () {
    const res = 'android/app/src/main/res';
    final v31 = File('$res/values-v31/styles.xml').readAsStringSync();
    expect(
      v31,
      contains(
        '<item name="android:windowSplashScreenAnimatedIcon">'
        '@drawable/splash_icon</item>',
      ),
    );

    // Android ranks night above the version, so a LaunchTheme there would
    // bring the white circle back in dark mode only.
    final night = File('$res/values-night/styles.xml').readAsStringSync();
    expect(night, isNot(contains('<style name="LaunchTheme"')));
  });
}
