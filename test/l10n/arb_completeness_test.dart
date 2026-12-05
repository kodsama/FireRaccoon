import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// A key missing from a locale falls back to English without any warning, so a
// whole screen can ship half translated. Every locale must carry every key.
void main() {
  Set<String> keys(String locale) {
    final arb = jsonDecode(
      File('lib/l10n/app_$locale.arb').readAsStringSync(),
    ) as Map<String, dynamic>;
    return arb.keys.where((k) => !k.startsWith('@')).toSet();
  }

  final english = keys('en');
  for (final locale in ['fr', 'ja', 'pt', 'sv', 'zh']) {
    test('$locale translates every English string', () {
      expect(english.difference(keys(locale)), isEmpty);
    });
  }
}
