import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

const _dash = 5;
const _gap = 4;

/// Whether a plot running from [low] to [high] has zero strictly inside it.
///
/// A plot that sits entirely above or below zero gains nothing from the line,
/// and one that only touches it at an edge already shows it as the edge.
bool crossesZero(double low, double high) => low < 0 && high > 0;

/// A dashed line at zero across a custom painted plot, when zero is inside it.
void paintZeroLine(
  Canvas canvas, {
  required double low,
  required double high,
  required double Function(double value) yFor,
  required double left,
  required double right,
  required Color color,
}) {
  if (!crossesZero(low, high)) return;
  final y = yFor(0);
  final paint = Paint()
    ..color = color
    ..strokeWidth = 1;
  for (var x = left; x < right; x += _dash + _gap) {
    canvas.drawLine(
      Offset(x, y),
      Offset((x + _dash).clamp(left, right), y),
      paint,
    );
  }
}

/// The same line for an fl_chart plot running from [low] to [high].
ExtraLinesData zeroLineData(double low, double high, Color color) {
  return ExtraLinesData(
    horizontalLines: [
      if (crossesZero(low, high))
        HorizontalLine(
          y: 0,
          color: color,
          strokeWidth: 1,
          dashArray: const [_dash, _gap],
        ),
    ],
  );
}
