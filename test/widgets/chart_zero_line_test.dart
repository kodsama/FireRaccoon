import 'package:fireraccoon/widgets/chart_zero_line.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _LineCanvas implements Canvas {
  final lines = <(Offset, Offset)>[];

  @override
  void drawLine(Offset p1, Offset p2, Paint paint) => lines.add((p1, p2));

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  double yFor(double value) => 100 - value;

  test('draws a dashed line at zero when the plot crosses it', () {
    final canvas = _LineCanvas();

    paintZeroLine(
      canvas,
      low: -20,
      high: 80,
      yFor: yFor,
      left: 0,
      right: 100,
      color: Colors.red,
    );

    expect(canvas.lines.length, greaterThan(1));
    expect(canvas.lines.every((l) => l.$1.dy == 100 && l.$2.dy == 100), isTrue);
    expect(canvas.lines.last.$2.dx, lessThanOrEqualTo(100));
  });

  test('draws nothing when the plot stays on one side of zero', () {
    for (final (low, high) in [(10.0, 80.0), (-80.0, -10.0), (0.0, 50.0)]) {
      final canvas = _LineCanvas();
      paintZeroLine(
        canvas,
        low: low,
        high: high,
        yFor: yFor,
        left: 0,
        right: 100,
        color: Colors.red,
      );
      expect(canvas.lines, isEmpty, reason: '$low..$high');
    }
  });

  test('fl_chart plots get the same rule', () {
    final crossing = zeroLineData(-5, 5, Colors.red).horizontalLines;
    expect(crossing.single.y, 0);
    expect(crossing.single.dashArray, isNotNull);
    expect(zeroLineData(1, 5, Colors.red).horizontalLines, isEmpty);
  });
}
