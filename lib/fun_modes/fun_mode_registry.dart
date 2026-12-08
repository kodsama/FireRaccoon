import 'package:material_ui/material_ui.dart';

import '../theme/theme_palette.dart';
import 'fun_mode.dart';
import 'fun_mode_definition.dart';
import 'fun_sticker.dart';
import 'painters/birthday_stickers.dart';
import 'painters/autumn_stickers.dart';
import 'painters/christmas_stickers.dart';
import 'painters/raccoon_stickers.dart';
import 'painters/spring_stickers.dart';
import 'painters/summer_stickers.dart';
import 'painters/winter_stickers.dart';

/// Central catalog of fun modes — add a definition here to ship a new theme.
class FunModeRegistry {
  const FunModeRegistry._();

  static const _none = FunModeDefinition(
    mode: FunMode.none,
    logoAsset: 'assets/fireraccoon_logo.png',
    stickers: [],
    confettiColors: [],
    celebrateOnEnable: false,
  );

  static const _raccoon = FunModeDefinition(
    mode: FunMode.raccoon,
    paletteOverride: ThemePaletteType.raccoon,
    logoAsset: 'assets/fireraccoon_logo.png',
    stickers: [
      FunStickerId.raccoonTail,
      FunStickerId.raccoonEyes,
      FunStickerId.goldCoin,
      FunStickerId.rainbow,
      FunStickerId.sparkle,
    ],
    confettiColors: [
      Color(0xFFFAFAFA),
      Color(0xFFDDDDDD),
      Color(0xFFAAAAAA),
      Color(0xFF777777),
      Color(0xFF444444),
      Color(0xFF111111),
    ],
    stickerSizeMultiplier: 1.0,
    wiggleAmplitude: 0.1,
  );

  static const _christmas = FunModeDefinition(
    mode: FunMode.christmas,
    paletteOverride: ThemePaletteType.classic,
    logoAsset: 'assets/fireraccoon_logo.png',
    logoOverlay: FunLogoOverlay(
      sticker: FunStickerId.santaHat,
      rect: Rect.fromLTWH(0.42, -0.10, 0.40, 0.36),
      tilt: 0.18,
    ),
    stickers: [
      FunStickerId.santaHat,
      FunStickerId.snowflake,
      FunStickerId.candyCane,
      FunStickerId.christmasStar,
    ],
    confettiColors: [
      Color(0xFFDC2626),
      Color(0xFF16A34A),
      Color(0xFFFFFFFF),
      Color(0xFFFACC15),
      Color(0xFF60A5FA),
    ],
    wiggleAmplitude: 0.06,
  );

  static const _birthday = FunModeDefinition(
    mode: FunMode.birthday,
    paletteOverride: ThemePaletteType.spectrum,
    logoAsset: 'assets/fireraccoon_logo.png',
    logoOverlay: FunLogoOverlay(
      sticker: FunStickerId.partyHat,
      rect: Rect.fromLTWH(0.50, -0.11, 0.24, 0.30),
      tilt: 0.25,
    ),
    stickers: [
      FunStickerId.balloon,
      FunStickerId.cupcake,
      FunStickerId.partyHat,
      FunStickerId.streamer,
    ],
    confettiColors: [
      Color(0xFFF472B6),
      Color(0xFF8B5CF6),
      Color(0xFFFACC15),
      Color(0xFF22D3EE),
      Color(0xFFFB7185),
    ],
    stickerSizeMultiplier: 1.1,
    wiggleAmplitude: 0.14,
  );

  static const _semla = FunModeDefinition(
    mode: FunMode.semla,
    logoAsset: 'assets/fireraccoon_logo.png',
    logoOverlay: FunLogoOverlay(
      sticker: FunStickerId.semlaBun,
      rect: Rect.fromLTWH(0.41, -0.14, 0.4, 0.38),
      tilt: 0.10,
    ),
    stickers: [FunStickerId.semlaBun],
    confettiColors: [
      Color(0xFFFFF7EC),
      Color(0xFFC98A4B),
      Color(0xFFFDE68A),
      Color(0xFF8B5A2B),
    ],
  );

  static const _valentine = FunModeDefinition(
    mode: FunMode.valentine,
    logoAsset: 'assets/fireraccoon_logo.png',
    logoOverlay: FunLogoOverlay(
      sticker: FunStickerId.heart,
      rect: Rect.fromLTWH(0.66, -0.12, 0.22, 0.22),
      tilt: 0.20,
    ),
    stickers: [FunStickerId.heart],
    confettiColors: [
      Color(0xFFDC2626),
      Color(0xFFF472B6),
      Color(0xFFFDA4AF),
      Color(0xFFFFFFFF),
    ],
  );

  static const _easter = FunModeDefinition(
    mode: FunMode.easter,
    logoAsset: 'assets/fireraccoon_logo.png',
    logoOverlay: FunLogoOverlay(
      sticker: FunStickerId.easterChick,
      rect: Rect.fromLTWH(0.40, -0.02, 0.40, 0.26),
      tilt: 0.0,
    ),
    stickers: [FunStickerId.easterChick, FunStickerId.easterEgg],
    confettiColors: [
      Color(0xFFFACC15),
      Color(0xFFA7F3D0),
      Color(0xFFF9A8D4),
      Color(0xFFC4B5FD),
    ],
  );

  static const _waffle = FunModeDefinition(
    mode: FunMode.waffle,
    logoAsset: 'assets/fireraccoon_logo.png',
    logoOverlay: FunLogoOverlay(
      sticker: FunStickerId.waffle,
      rect: Rect.fromLTWH(0.40, 0.0, 0.40, 0.24),
      tilt: 0.10,
    ),
    stickers: [FunStickerId.waffle],
    confettiColors: [
      Color(0xFFFBBF24),
      Color(0xFFB45309),
      Color(0xFFFFFBEB),
      Color(0xFF92400E),
    ],
  );

  static const _earthDay = FunModeDefinition(
    mode: FunMode.earthDay,
    logoAsset: 'assets/fireraccoon_logo.png',
    logoOverlay: FunLogoOverlay(
      sticker: FunStickerId.earthGlobe,
      rect: Rect.fromLTWH(0.60, -0.08, 0.26, 0.26),
      tilt: 0.10,
    ),
    stickers: [FunStickerId.earthGlobe],
    confettiColors: [
      Color(0xFF22C55E),
      Color(0xFF38BDF8),
      Color(0xFF84CC16),
      Color(0xFFFFFFFF),
    ],
  );

  static const _valborg = FunModeDefinition(
    mode: FunMode.valborg,
    logoAsset: 'assets/fireraccoon_logo.png',
    logoOverlay: FunLogoOverlay(
      sticker: FunStickerId.valborgFlame,
      rect: Rect.fromLTWH(0.48, -0.14, 0.26, 0.32),
      tilt: 0.12,
    ),
    stickers: [FunStickerId.valborgFlame],
    confettiColors: [
      Color(0xFFF97316),
      Color(0xFFEF4444),
      Color(0xFFFACC15),
      Color(0xFF92400E),
    ],
  );

  static const _nationalDay = FunModeDefinition(
    mode: FunMode.nationalDay,
    logoAsset: 'assets/fireraccoon_logo.png',
    logoOverlay: FunLogoOverlay(
      sticker: FunStickerId.swedishFlag,
      rect: Rect.fromLTWH(0.56, -0.20, 0.30, 0.32),
      tilt: 0.15,
    ),
    stickers: [FunStickerId.swedishFlag],
    confettiColors: [Color(0xFF006AA7), Color(0xFFFECC00), Color(0xFFFFFFFF)],
  );

  static const _pride = FunModeDefinition(
    mode: FunMode.pride,
    logoAsset: 'assets/fireraccoon_logo.png',
    logoOverlay: FunLogoOverlay(
      sticker: FunStickerId.prideRainbow,
      rect: Rect.fromLTWH(0.38, -0.12, 0.48, 0.30),
      tilt: 0.0,
    ),
    stickers: [FunStickerId.prideRainbow],
    confettiColors: [
      Color(0xFFE40303),
      Color(0xFFFF8C00),
      Color(0xFFFFED00),
      Color(0xFF008026),
      Color(0xFF24408E),
      Color(0xFF732982),
    ],
  );

  static const _midsummer = FunModeDefinition(
    mode: FunMode.midsummer,
    logoAsset: 'assets/fireraccoon_logo.png',
    logoOverlay: FunLogoOverlay(
      sticker: FunStickerId.flowerCrown,
      rect: Rect.fromLTWH(0.38, -0.04, 0.48, 0.22),
      tilt: 0.06,
    ),
    stickers: [FunStickerId.flowerCrown],
    confettiColors: [
      Color(0xFF22C55E),
      Color(0xFFFACC15),
      Color(0xFFF9A8D4),
      Color(0xFFFFFFFF),
    ],
  );

  static const _kraftskiva = FunModeDefinition(
    mode: FunMode.kraftskiva,
    logoAsset: 'assets/fireraccoon_logo.png',
    logoOverlay: FunLogoOverlay(
      sticker: FunStickerId.crayfish,
      rect: Rect.fromLTWH(0.56, -0.02, 0.34, 0.24),
      tilt: 0.10,
    ),
    stickers: [FunStickerId.crayfish],
    confettiColors: [
      Color(0xFFDC2626),
      Color(0xFFF97316),
      Color(0xFFFDE68A),
      Color(0xFFFFFFFF),
    ],
  );

  static const _autumn = FunModeDefinition(
    mode: FunMode.autumn,
    logoAsset: 'assets/fireraccoon_logo.png',
    logoOverlay: FunLogoOverlay(
      sticker: FunStickerId.autumnLeaf,
      rect: Rect.fromLTWH(0.40, -0.06, 0.46, 0.26),
      tilt: 0.0,
    ),
    stickers: [FunStickerId.autumnLeaf],
    confettiColors: [
      Color(0xFFB45309),
      Color(0xFFDC2626),
      Color(0xFFF97316),
      Color(0xFFFACC15),
    ],
  );

  static const _cinnamonBun = FunModeDefinition(
    mode: FunMode.cinnamonBun,
    logoAsset: 'assets/fireraccoon_logo.png',
    logoOverlay: FunLogoOverlay(
      sticker: FunStickerId.cinnamonBun,
      rect: Rect.fromLTWH(0.46, 0.0, 0.34, 0.22),
      tilt: -0.10,
    ),
    stickers: [FunStickerId.cinnamonBun],
    confettiColors: [
      Color(0xFF92400E),
      Color(0xFFD97706),
      Color(0xFFFDE68A),
      Color(0xFFFFFBEB),
    ],
  );

  static const _halloween = FunModeDefinition(
    mode: FunMode.halloween,
    logoAsset: 'assets/fireraccoon_logo.png',
    logoOverlay: FunLogoOverlay(
      sticker: FunStickerId.witchHat,
      rect: Rect.fromLTWH(0.42, -0.22, 0.40, 0.46),
      tilt: 0.18,
    ),
    stickers: [FunStickerId.witchHat, FunStickerId.pumpkin],
    confettiColors: [
      Color(0xFFF97316),
      Color(0xFF111111),
      Color(0xFF8B5CF6),
      Color(0xFF84CC16),
    ],
  );

  static const _newYear = FunModeDefinition(
    mode: FunMode.newYear,
    logoAsset: 'assets/fireraccoon_logo.png',
    logoOverlay: FunLogoOverlay(
      sticker: FunStickerId.sparkler,
      rect: Rect.fromLTWH(0.50, -0.18, 0.30, 0.34),
      tilt: 0.25,
    ),
    stickers: [FunStickerId.sparkler],
    confettiColors: [
      Color(0xFFFACC15),
      Color(0xFFE5E7EB),
      Color(0xFF60A5FA),
      Color(0xFFF472B6),
    ],
  );

  static const Map<FunMode, FunModeDefinition> definitions = {
    FunMode.none: _none,
    FunMode.raccoon: _raccoon,
    FunMode.christmas: _christmas,
    FunMode.birthday: _birthday,
    FunMode.semla: _semla,
    FunMode.valentine: _valentine,
    FunMode.easter: _easter,
    FunMode.waffle: _waffle,
    FunMode.earthDay: _earthDay,
    FunMode.valborg: _valborg,
    FunMode.nationalDay: _nationalDay,
    FunMode.pride: _pride,
    FunMode.midsummer: _midsummer,
    FunMode.kraftskiva: _kraftskiva,
    FunMode.autumn: _autumn,
    FunMode.cinnamonBun: _cinnamonBun,
    FunMode.halloween: _halloween,
    FunMode.newYear: _newYear,
  };

  static FunModeDefinition get(FunMode mode) =>
      definitions[mode] ?? definitions[FunMode.none]!;

  static CustomPainter? painterFor(FunStickerId id) {
    final builder =
        raccoonStickerPainters[id] ??
        christmasStickerPainters[id] ??
        birthdayStickerPainters[id] ??
        winterStickerPainters[id] ??
        springStickerPainters[id] ??
        summerStickerPainters[id] ??
        autumnStickerPainters[id];
    return builder?.call();
  }
}
