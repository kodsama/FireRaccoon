import 'package:flutter_test/flutter_test.dart';
import 'package:fireraccoon/l10n/app_localizations_en.dart';
import 'package:fireraccoon/l10n/app_localizations_fr.dart';

void main() {
  test('a quarter label writes the year without a thousands separator', () {
    expect(AppLocalizationsEn().statsQuarterLabel(3, 2026), 'Q3 2026');
  });

  test('the year stays plain in every locale that uses the label', () {
    expect(AppLocalizationsFr().statsQuarterLabel(1, 2026), 'T1 2026');
  });
}
