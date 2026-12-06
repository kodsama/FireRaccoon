// coverage:ignore-file: decorative painter shell
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../fun_sticker.dart';

final Map<FunStickerId, FunStickerPainterBuilder> summerStickerPainters = {
  FunStickerId.flowerCrown: FlowerCrownPainter.new,
  FunStickerId.swedishFlag: SwedishFlagPainter.new,
  FunStickerId.prideRainbow: PrideRainbowPainter.new,
  FunStickerId.crayfish: CrayfishPainter.new,
};

/// Midsummer wreath of daisies, roses and buttercups along an arc.
class FlowerCrownPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final ring = Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.85),
      width: w * 0.9,
      height: h * 0.6,
    );

    canvas.drawArc(
      ring,
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = const Color(0xFF16A34A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.05,
    );

    const petalColors = [
      Color(0xFFFFFFFF),
      Color(0xFFF9A8D4),
      Color(0xFFFDE047),
      Color(0xFFFFFFFF),
      Color(0xFFC4B5FD),
    ];
    for (var i = 0; i < petalColors.length; i++) {
      final angle = math.pi * (1.12 + i * 0.19);
      final at =
          ring.center +
          Offset(
            math.cos(angle) * ring.width / 2,
            math.sin(angle) * ring.height / 2,
          );
      final petal = Paint()..color = petalColors[i];
      for (var p = 0; p < 5; p++) {
        final spoke = p * 2 * math.pi / 5;
        canvas.drawCircle(
          at + Offset(math.cos(spoke), math.sin(spoke)) * w * 0.07,
          w * 0.07,
          petal,
        );
      }
      canvas.drawCircle(at, w * 0.05, Paint()..color = const Color(0xFFFACC15));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Swedish flag on a pole: blue field, yellow Nordic cross set off-centre.
class SwedishFlagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawRect(
      Rect.fromLTWH(w * 0.08, h * 0.04, w * 0.05, h * 0.94),
      Paint()..color = const Color(0xFF78716C),
    );

    final flag = Rect.fromLTWH(w * 0.13, h * 0.06, w * 0.8, h * 0.5);
    canvas.drawRect(flag, Paint()..color = const Color(0xFF006AA7));

    final yellow = Paint()..color = const Color(0xFFFECC00);
    final crossX = flag.left + flag.width * 0.36;
    final crossY = flag.top + flag.height * 0.5;
    canvas.drawRect(
      Rect.fromLTWH(crossX, flag.top, flag.width * 0.14, flag.height),
      yellow,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        flag.left,
        crossY - flag.height * 0.07,
        flag.width,
        flag.height * 0.14,
      ),
      yellow,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Six-band rainbow arc, the Pride colours, over the head.
class PrideRainbowPainter extends CustomPainter {
  static const _bands = [
    Color(0xFFE40303),
    Color(0xFFFF8C00),
    Color(0xFFFFED00),
    Color(0xFF008026),
    Color(0xFF24408E),
    Color(0xFF732982),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = w * 0.07;
    final outer = Rect.fromLTWH(w * 0.04, h * 0.4, w * 0.92, h * 1.0);

    for (var i = 0; i < _bands.length; i++) {
      canvas.drawArc(
        outer.deflate(i * stroke * 0.95),
        math.pi,
        math.pi,
        false,
        Paint()
          ..color = _bands[i]
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Red crayfish with claws raised, the kräftskiva guest of honour.
class CrayfishPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final red = Paint()..color = const Color(0xFFDC2626);

    final antenna = Paint()
      ..color = const Color(0xFFB91C1C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.03
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.44, h * 0.25),
      Offset(w * 0.3, h * 0.02),
      antenna,
    );
    canvas.drawLine(
      Offset(w * 0.56, h * 0.25),
      Offset(w * 0.7, h * 0.02),
      antenna,
    );

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.6),
        width: w * 0.42,
        height: h * 0.6,
      ),
      red,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.9),
        width: w * 0.4,
        height: h * 0.2,
      ),
      Paint()..color = const Color(0xFFEF4444),
    );

    canvas.drawCircle(Offset(w * 0.2, h * 0.36), w * 0.13, red);
    canvas.drawCircle(Offset(w * 0.8, h * 0.36), w * 0.13, red);

    final eye = Paint()..color = const Color(0xFF111111);
    canvas.drawCircle(Offset(w * 0.44, h * 0.42), w * 0.035, eye);
    canvas.drawCircle(Offset(w * 0.56, h * 0.42), w * 0.035, eye);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
