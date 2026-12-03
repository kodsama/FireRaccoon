import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fireraccoon/theme/app_theme.dart';
import 'package:fireraccoon/theme/app_colors.dart';

void main() {
  test('AppTypography exposes the figure font style', () {
    expect(AppTypography.figure.fontFamily, AppTypography.figureFont);
    expect(AppTypography.figure.fontWeight, FontWeight.w700);
    // Columns of amounts only line up with fixed-width digits.
    expect(
      AppTypography.figure.fontFeatures,
      contains(const FontFeature.tabularFigures()),
    );
  });

  test('body text uses the hyperlegible face, headings the rounded one', () {
    final theme = AppTheme.buildTheme(false, AppAccent.green);
    expect(theme.textTheme.bodyMedium!.fontFamily, AppTypography.bodyFont);
    expect(theme.textTheme.titleLarge!.fontFamily, AppTypography.headingFont);
    expect(AppTypography.bodyFont, isNot(AppTypography.headingFont));
  });

  double contrast(Color a, Color b) {
    final la = a.computeLuminance(), lb = b.computeLuminance();
    return (la > lb ? la + 0.05 : lb + 0.05) /
        (la > lb ? lb + 0.05 : la + 0.05);
  }

  for (final isDark in [false, true]) {
    test('every text shade reads at 4.5:1 (dark: $isDark)', () {
      final c = isDark
          ? AppColors.dark(AppAccent.green)
          : AppColors.light(AppAccent.green);
      for (final bg in [c.surface, c.pageBg]) {
        for (final fg in [
          c.text,
          c.text2,
          c.text3,
          c.moneyInText,
          c.moneyOutText,
          c.moneyKeptText,
        ]) {
          expect(
            contrast(fg, bg),
            greaterThanOrEqualTo(4.5),
            reason: '$fg on $bg',
          );
        }
      }
    });
  }

  test('Material controls take the accent, never stock purple', () {
    for (final accent in AccentColorType.values.map(AppAccent.fromType)) {
      for (final isDark in [false, true]) {
        final scheme = AppTheme.buildTheme(isDark, accent).colorScheme;
        expect([
          accent.acc,
          accent.strong,
          accent.deep,
        ], contains(scheme.primary));
        expect(
          contrast(scheme.onPrimary, scheme.primary),
          greaterThanOrEqualTo(4.5),
        );
      }
    }
  });

  test('money colours do not follow the accent', () {
    final green = AppColors.light(AppAccent.green);
    final violet = AppColors.light(AppAccent.violet);
    expect(green.moneyIn, violet.moneyIn);
    expect(green.moneyOut, violet.moneyOut);
    expect(green.moneyKept, violet.moneyKept);
  });

  test('AppTheme.buildTheme builds light theme correctly', () {
    final theme = AppTheme.buildTheme(false, AppAccent.green);

    expect(theme.brightness, Brightness.light);
    expect(
      theme.scaffoldBackgroundColor,
      const Color(0xFFFBF7F1),
    ); // pageBg light

    final colorsExtension = theme.extension<AppColors>();
    expect(colorsExtension, isNotNull);
    expect(colorsExtension!.isDark, false);
    expect(
      colorsExtension.accent.acc,
      const Color(0xFF1F8A5B),
    ); // Green accent acc
  });

  test('AppTheme.buildTheme builds dark theme correctly', () {
    final theme = AppTheme.buildTheme(true, AppAccent.violet);

    expect(theme.brightness, Brightness.dark);
    expect(
      theme.scaffoldBackgroundColor,
      const Color(0xFF1B1612),
    ); // pageBg dark

    final colorsExtension = theme.extension<AppColors>();
    expect(colorsExtension, isNotNull);
    expect(colorsExtension!.isDark, true);
    expect(
      colorsExtension.accent.acc,
      const Color(0xFF7A5AD6),
    ); // Violet accent acc
  });

  testWidgets('AppThemeContext extension works', (WidgetTester tester) async {
    final theme = AppTheme.buildTheme(false, AppAccent.green);

    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Builder(
          builder: (context) {
            expect(context.colors, isNotNull);
            expect(context.colors.isDark, false);
            expect(context.textTheme, isNotNull);
            return const SizedBox();
          },
        ),
      ),
    );
  });
}
