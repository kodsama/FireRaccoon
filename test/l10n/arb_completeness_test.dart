import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// A key missing from a locale falls back to English without any warning, so a
// whole screen can ship half translated. Every locale must carry every key.
void main() {
  Map<String, Object?> texts(String locale) => {
    ...jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync()) as Map,
  }..removeWhere((key, _) => key.startsWith('@'));

  final english = texts('en');
  for (final locale in ['fr', 'ja', 'pt', 'sv', 'zh']) {
    test('$locale translates every English string', () {
      expect(
        english.keys.toSet().difference(texts(locale).keys.toSet()),
        isEmpty,
      );
    });

    // Copied over in English, a text counts as there and reads as forgotten.
    // One or two words may well be the same in both.
    test('$locale has no sentence left in English', () {
      final translated = texts(locale);
      expect([
        for (final MapEntry(:key, :value) in english.entries)
          if (translated[key] == value &&
              RegExp(r'\p{L}{2,}', unicode: true)
                      .allMatches('$value'.replaceAll(RegExp(r'\{[^}]*\}'), ''))
                      .length >
                  2)
            key,
      ], isEmpty);
    });
  }

  // Written into the code, a sentence reaches no translator and no test above.
  test('no screen or widget holds a sentence of its own', () {
    final notShown = RegExp(
      r'^\s*//.*$|_log\.\w+\([^;]*;|(Exception|Error)\([^;]*;',
      multiLine: true,
    );
    final sentence = RegExp(
      r"'(?!Bearer )([A-Z][a-z]+(?: [^'\n]*[a-z][^'\n]*)+)'",
    );
    expect([
      for (final folder in ['lib/widgets', 'lib/screens'])
        for (final file in Directory(folder).listSync(recursive: true))
          if (file is File && file.path.endsWith('.dart'))
            for (final match in sentence.allMatches(
              file.readAsStringSync().replaceAll(notShown, ''),
            ))
              '${file.path}: ${match[1]}',
    ], isEmpty);
  });
}
