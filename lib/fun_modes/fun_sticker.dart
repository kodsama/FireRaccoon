import 'package:material_ui/material_ui.dart';

/// Identifies a corner sticker; painters live in mode-specific files.
enum FunStickerId {
  raccoonTail,
  raccoonEyes,
  goldCoin,
  rainbow,
  sparkle,
  santaHat,
  snowflake,
  candyCane,
  christmasStar,
  balloon,
  cupcake,
  partyHat,
  streamer,
  semlaBun,
  heart,
  sparkler,
  easterChick,
  easterEgg,
  waffle,
  earthGlobe,
  valborgFlame,
  flowerCrown,
  swedishFlag,
  prideRainbow,
  crayfish,
  witchHat,
  pumpkin,
  cinnamonBun,
  autumnLeaf,
}

typedef FunStickerPainterBuilder = CustomPainter Function();
