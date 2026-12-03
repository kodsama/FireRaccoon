import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'theme_palette.dart';

class AppTypography {
  // Atkinson Hyperlegible keeps 0/O, 1/l/I and 6/8 apart for low vision;
  // Comfortaa stays for headings, where the rounded look carries the mood.
  static const String bodyFont = 'Atkinson Hyperlegible Next';
  static const String headingFont = 'Comfortaa';
  static const String figureFont = bodyFont;

  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  static TextStyle get body =>
      const TextStyle(fontFamily: bodyFont, height: 1.45);
  static TextStyle get heading => const TextStyle(
    fontFamily: headingFont,
    fontWeight: FontWeight.w600,
    height: 1.1,
    letterSpacing: -0.02,
  );
  static TextStyle get figure => const TextStyle(
    fontFamily: figureFont,
    fontWeight: FontWeight.w700,
    fontFeatures: _tabular,
  );
}

class AppTheme {
  static ThemeData buildFromSettings({
    required bool isDark,
    required ThemePaletteType palette,
    required AccentColorType accentType,
  }) {
    final colors = ThemePalette.resolve(
      isDark: isDark,
      palette: palette,
      accentType: accentType,
    );
    return _buildThemeData(isDark, colors);
  }

  static ThemeData buildTheme(bool isDark, AppAccent accent) {
    final colors = isDark ? AppColors.dark(accent) : AppColors.light(accent);
    return _buildThemeData(isDark, colors);
  }

  static double _contrast(Color a, Color b) {
    final la = a.computeLuminance(), lb = b.computeLuminance();
    final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
    return (hi + 0.05) / (lo + 0.05);
  }

  /// Material's own controls (switches, segmented buttons, checkboxes) read
  /// the colour scheme, so it follows the accent instead of stock purple. The
  /// fill is the first accent shade that keeps white text at 4.5:1.
  static ColorScheme _scheme(bool isDark, AppColors colors) {
    final accent = colors.accent;
    bool readable(Color c) => _contrast(Colors.white, c) >= 4.5;
    final fill = readable(accent.acc)
        ? accent.acc
        : readable(accent.strong)
        ? accent.strong
        : accent.deep;
    return ColorScheme.fromSeed(
      seedColor: accent.acc,
      brightness: isDark ? Brightness.dark : Brightness.light,
    ).copyWith(
      primary: fill,
      onPrimary: Colors.white,
      secondaryContainer: colors.iconBg,
      onSecondaryContainer: isDark ? colors.text : accent.deep,
      surface: colors.surface,
      onSurface: colors.text,
      onSurfaceVariant: colors.text2,
      outline: colors.trackStrong,
      outlineVariant: colors.border,
      error: colors.danger,
    );
  }

  static ThemeData _buildThemeData(bool isDark, AppColors colors) {
    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      colorScheme: _scheme(isDark, colors),
      scaffoldBackgroundColor: colors.pageBg,
      fontFamily: AppTypography.bodyFont,
      textTheme: TextTheme(
        bodyMedium: AppTypography.body.copyWith(
          color: colors.text,
          fontSize: 15,
        ),
        bodyLarge: AppTypography.body.copyWith(
          color: colors.text,
          fontSize: 16,
        ),
        bodySmall: AppTypography.body.copyWith(
          color: colors.text2,
          fontSize: 13,
        ),
        titleLarge: AppTypography.heading.copyWith(
          color: colors.text,
          fontSize: 24,
        ),
        titleMedium: AppTypography.heading.copyWith(
          color: colors.text,
          fontSize: 18,
        ),
        titleSmall: AppTypography.heading.copyWith(
          color: colors.text,
          fontSize: 14,
        ),
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: colors.border, width: 1.5),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: DividerThemeData(
        color: colors.divider,
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.accent.acc,
      ),
      extensions: [colors],
    );
  }
}

extension AppThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  TextTheme get textTheme => Theme.of(this).textTheme;
}
