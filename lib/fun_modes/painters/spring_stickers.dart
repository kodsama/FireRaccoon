// coverage:ignore-file: decorative painter shell
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../fun_sticker.dart';

final Map<FunStickerId, FunStickerPainterBuilder> springStickerPainters = {
  FunStickerId.easterChick: EasterChickPainter.new,
  FunStickerId.easterEgg: EasterEggPainter.new,
  FunStickerId.waffle: WafflePainter.new,
  FunStickerId.earthGlobe: EarthGlobePainter.new,
  FunStickerId.valborgFlame: ValborgFlamePainter.new,
};

class EasterChickPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final yellow = Paint()..color = const Color(0xFFFACC15);

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.62),
        width: w * 0.8,
        height: h * 0.62,
      ),
      yellow,
    );
    canvas.drawCircle(Offset(w * 0.5, h * 0.3), w * 0.26, yellow);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.45, h * 0.66),
        width: w * 0.36,
        height: h * 0.26,
      ),
      Paint()..color = const Color(0xFFFDE047),
    );

    final beak = Path()
      ..moveTo(w * 0.72, h * 0.27)
      ..lineTo(w * 0.92, h * 0.32)
      ..lineTo(w * 0.72, h * 0.37)
      ..close();
    canvas.drawPath(beak, Paint()..color = const Color(0xFFF97316));

    canvas.drawCircle(
      Offset(w * 0.6, h * 0.25),
      w * 0.04,
      Paint()..color = const Color(0xFF1F2937),
    );

    final legs = Paint()
      ..color = const Color(0xFFF97316)
      ..strokeWidth = w * 0.04
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * 0.42, h * 0.92), Offset(w * 0.4, h * 1.0), legs);
    canvas.drawLine(Offset(w * 0.58, h * 0.92), Offset(w * 0.6, h * 1.0), legs);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Painted egg with zigzag bands, the usual påsk decoration.
class EasterEggPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final egg = Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.55),
      width: w * 0.72,
      height: h * 0.88,
    );
    canvas.drawOval(egg, Paint()..color = const Color(0xFFA7F3D0));

    final zigzag = Path()..moveTo(egg.left, h * 0.42);
    for (var i = 1; i <= 8; i++) {
      zigzag.lineTo(egg.left + egg.width * i / 8, h * (i.isEven ? 0.42 : 0.5));
    }
    canvas.drawPath(
      zigzag,
      Paint()
        ..color = const Color(0xFFF472B6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.06,
    );
    canvas.drawCircle(
      Offset(w * 0.34, h * 0.28),
      w * 0.05,
      Paint()..color = Colors.white.withValues(alpha: 0.7),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Golden waffle square with the grid pockets cut in.
class WafflePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final square = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.08, h * 0.08, w * 0.84, h * 0.84),
      Radius.circular(w * 0.1),
    );
    canvas.drawRRect(square, Paint()..color = const Color(0xFFFBBF24));

    final pocket = Paint()..color = const Color(0xFFB45309);
    for (var row = 0; row < 3; row++) {
      for (var col = 0; col < 3; col++) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              w * (0.2 + col * 0.25),
              h * (0.2 + row * 0.25),
              w * 0.14,
              h * 0.14,
            ),
            Radius.circular(w * 0.03),
          ),
          pocket,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class EarthGlobePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w * 0.5, h * 0.5);
    final radius = w * 0.42;

    canvas.drawCircle(center, radius, Paint()..color = const Color(0xFF38BDF8));

    final land = Paint()..color = const Color(0xFF22C55E);
    canvas.drawOval(
      Rect.fromCenter(
        center: center + Offset(-w * 0.15, -h * 0.08),
        width: w * 0.36,
        height: h * 0.44,
      ),
      land,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: center + Offset(w * 0.2, h * 0.2),
        width: w * 0.28,
        height: h * 0.3,
      ),
      land,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * 0.8),
      math.pi * 1.1,
      math.pi * 0.4,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.05
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Bonfire flame for Valborg: orange outer tongue, yellow core.
class ValborgFlamePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    Path tongue(double scale) => Path()
      ..moveTo(w * 0.5, h * (0.95 - 0.1 * scale))
      ..cubicTo(
        w * (0.5 - 0.42 * scale),
        h * 0.7,
        w * (0.5 - 0.3 * scale),
        h * 0.3,
        w * 0.5,
        h * 0.02,
      )
      ..cubicTo(
        w * (0.5 + 0.28 * scale),
        h * 0.3,
        w * (0.5 + 0.44 * scale),
        h * 0.7,
        w * 0.5,
        h * (0.95 - 0.1 * scale),
      )
      ..close();

    canvas.drawPath(tongue(1), Paint()..color = const Color(0xFFF97316));
    canvas.drawPath(tongue(0.55), Paint()..color = const Color(0xFFFACC15));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
