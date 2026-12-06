// coverage:ignore-file: decorative painter shell
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../fun_sticker.dart';

final Map<FunStickerId, FunStickerPainterBuilder> autumnStickerPainters = {
  FunStickerId.witchHat: WitchHatPainter.new,
  FunStickerId.pumpkin: PumpkinPainter.new,
  FunStickerId.cinnamonBun: CinnamonBunPainter.new,
  FunStickerId.autumnLeaf: AutumnLeafPainter.new,
};

class WitchHatPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final cone = Path()
      ..moveTo(w * 0.2, h * 0.8)
      ..quadraticBezierTo(w * 0.42, h * 0.6, w * 0.6, h * 0.02)
      ..quadraticBezierTo(w * 0.7, h * 0.4, w * 0.8, h * 0.8)
      ..close();
    canvas.drawPath(cone, Paint()..color = const Color(0xFF1F1B2E));

    canvas.save();
    canvas.clipPath(cone);
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.62, w, h * 0.12),
      Paint()..color = const Color(0xFFF97316),
    );
    canvas.restore();

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.8),
        width: w * 0.98,
        height: h * 0.24,
      ),
      Paint()..color = const Color(0xFF1F1B2E),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class PumpkinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final body = Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.58),
      width: w * 0.9,
      height: h * 0.7,
    );
    canvas.drawOval(body, Paint()..color = const Color(0xFFF97316));

    final rib = Paint()
      ..color = const Color(0xFFC2410C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.04;
    for (final dx in [-0.22, 0.0, 0.22]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * (0.5 + dx), h * 0.58),
          width: w * 0.2,
          height: h * 0.66,
        ),
        rib,
      );
    }

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.44, h * 0.02, w * 0.12, h * 0.2),
        Radius.circular(w * 0.04),
      ),
      Paint()..color = const Color(0xFF78350F),
    );
    canvas.drawOval(
      Rect.fromLTWH(w * 0.56, h * 0.08, w * 0.24, h * 0.12),
      Paint()..color = const Color(0xFF22C55E),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Cinnamon swirl seen from above: a spiral of dough on a golden disc.
class CinnamonBunPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w * 0.5, h * 0.5);

    canvas.drawCircle(
      center,
      w * 0.44,
      Paint()..color = const Color(0xFFE8A24A),
    );

    const steps = 80;
    final spiral = Path();
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final angle = t * 3.2 * math.pi * 2;
      final radius = w * (0.05 + 0.32 * t);
      final point = center + Offset(math.cos(angle), math.sin(angle)) * radius;
      if (i == 0) {
        spiral.moveTo(point.dx, point.dy);
      } else {
        spiral.lineTo(point.dx, point.dy);
      }
    }
    canvas.drawPath(
      spiral,
      Paint()
        ..color = const Color(0xFF92400E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.05
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Three leaves fanned from a shared stem, in autumn reds, oranges and yellows.
class AutumnLeafPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const leaves = [(-0.9, 0xFFDC2626), (0.0, 0xFFF97316), (0.9, 0xFFFACC15)];

    for (final (angle, color) in leaves) {
      canvas.save();
      canvas.translate(w * 0.5, h * 0.92);
      canvas.rotate(angle);
      final length = h * 0.85;
      final leaf = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(w * 0.22, -length * 0.5, 0, -length)
        ..quadraticBezierTo(-w * 0.22, -length * 0.5, 0, 0)
        ..close();
      canvas.drawPath(leaf, Paint()..color = Color(color));
      canvas.drawLine(
        Offset.zero,
        Offset(0, -length * 0.85),
        Paint()
          ..color = const Color(0xFF7C2D12)
          ..strokeWidth = w * 0.02,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
