// coverage:ignore-file: decorative painter shell
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../fun_sticker.dart';

final Map<FunStickerId, FunStickerPainterBuilder> winterStickerPainters = {
  FunStickerId.semlaBun: SemlaBunPainter.new,
  FunStickerId.heart: HeartPainter.new,
  FunStickerId.sparkler: SparklerPainter.new,
};

/// Cream bun with the lid dusted in icing sugar, sitting on the head.
class SemlaBunPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final outline = Paint()
      ..color = const Color(0xFF6B3A17)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.025;

    // Base: the lower half of a golden bun, flat where it was cut.
    final base = Path()
      ..moveTo(w * 0.06, h * 0.58)
      ..quadraticBezierTo(w * 0.08, h * 0.98, w * 0.5, h * 0.98)
      ..quadraticBezierTo(w * 0.92, h * 0.98, w * 0.94, h * 0.58)
      ..close();
    canvas.drawPath(base, Paint()..color = const Color(0xFFC98A4B));
    canvas.drawPath(base, outline);

    // Almond paste showing at the cut.
    canvas.drawRect(
      Rect.fromLTRB(w * 0.12, h * 0.54, w * 0.88, h * 0.6),
      Paint()..color = const Color(0xFFD9B98C),
    );

    // Whipped cream piped thick, scalloped on top and bottom.
    final cream = Path()..moveTo(w * 0.04, h * 0.56);
    const bumps = 6;
    for (var i = 0; i < bumps; i++) {
      final x0 = w * (0.04 + i * 0.92 / bumps);
      final x1 = w * (0.04 + (i + 1) * 0.92 / bumps);
      cream.quadraticBezierTo((x0 + x1) / 2, h * 0.64, x1, h * 0.56);
    }
    for (var i = bumps; i > 0; i--) {
      final x0 = w * (0.04 + i * 0.92 / bumps);
      final x1 = w * (0.04 + (i - 1) * 0.92 / bumps);
      cream.quadraticBezierTo((x0 + x1) / 2, h * 0.22, x1, h * 0.3);
    }
    cream.close();
    canvas.drawPath(cream, Paint()..color = const Color(0xFFFFFBF3));
    canvas.drawPath(
      cream,
      Paint()
        ..color = const Color(0xFFE6DCCB)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.015,
    );

    // Lid: a small dome sat a little askew, as it is on a real semla.
    canvas.save();
    canvas.translate(w * 0.5, h * 0.34);
    canvas.rotate(-0.12);
    final lid = Path()
      ..moveTo(-w * 0.36, 0)
      ..quadraticBezierTo(-w * 0.34, -h * 0.3, 0, -h * 0.3)
      ..quadraticBezierTo(w * 0.34, -h * 0.3, w * 0.36, 0)
      ..close();
    canvas.drawPath(lid, Paint()..color = const Color(0xFFB8702F));
    canvas.drawPath(lid, outline);

    // Icing sugar dusted over the lid's crown.
    final sugar = Paint()..color = const Color(0xF2FFFFFF);
    final rnd = math.Random(7);
    for (var i = 0; i < 40; i++) {
      final x = (rnd.nextDouble() - 0.5) * w * 0.56;
      final top = -h * 0.3 * (1 - math.pow(x / (w * 0.36), 2));
      final y = top + rnd.nextDouble() * h * 0.12;
      canvas.drawCircle(
        Offset(x, y),
        w * (0.012 + rnd.nextDouble() * 0.012),
        sugar,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class HeartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final heart = Path()
      ..moveTo(w * 0.5, h * 0.92)
      ..cubicTo(w * 0.05, h * 0.62, w * 0.0, h * 0.22, w * 0.27, h * 0.14)
      ..cubicTo(w * 0.4, h * 0.09, w * 0.5, h * 0.2, w * 0.5, h * 0.3)
      ..cubicTo(w * 0.5, h * 0.2, w * 0.6, h * 0.09, w * 0.73, h * 0.14)
      ..cubicTo(w * 1.0, h * 0.22, w * 0.95, h * 0.62, w * 0.5, h * 0.92)
      ..close();
    canvas.drawPath(heart, Paint()..color = const Color(0xFFDC2626));
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.3, h * 0.28),
        width: w * 0.14,
        height: h * 0.1,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.6),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Lit sparkler: a wire stick with a fizzing burst of gold and white sparks.
class SparklerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final burst = Offset(w * 0.5, h * 0.3);

    canvas.drawLine(
      Offset(w * 0.5, h * 0.95),
      burst,
      Paint()
        ..color = const Color(0xFF78716C)
        ..strokeWidth = w * 0.05
        ..strokeCap = StrokeCap.round,
    );

    for (var i = 0; i < 10; i++) {
      final angle = i * math.pi / 5;
      final dir = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        burst + dir * w * 0.1,
        burst + dir * w * (i.isEven ? 0.45 : 0.32),
        Paint()
          ..color = i.isEven ? const Color(0xFFFACC15) : Colors.white
          ..strokeWidth = w * 0.035
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.drawCircle(burst, w * 0.08, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
