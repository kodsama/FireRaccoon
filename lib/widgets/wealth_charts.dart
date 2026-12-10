import 'dart:math' as math;

import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'chart_zero_line.dart';

/// fl_chart fills each line down to one fixed baseline, so it cannot stack
/// bands that sit on a moving base. The bands are painted directly instead.
Color wealthBucketColor(AppColors colors, WealthBucket bucket) {
  return switch (bucket) {
    WealthBucket.cash => colors.moneyKept,
    WealthBucket.investments => colors.chartLine,
    WealthBucket.home => colors.warning,
    WealthBucket.pension => colors.moneyIn,
    WealthBucket.debts => colors.danger,
  };
}

/// Positive balances stack up from zero and debts stack down from it, so a
/// negative bucket never covers the assets above it.
class WealthStackChart extends StatelessWidget {
  final List<WealthMonth> months;
  final String Function(DateTime month) labelFor;
  final AppColors colors;
  final double height;

  const WealthStackChart({
    super.key,
    required this.months,
    required this.labelFor,
    required this.colors,
    this.height = 220,
  });

  @override
  Widget build(BuildContext context) {
    final labelStyle = TextStyle(fontSize: 11, color: colors.text3);
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        key: const Key('wealth-stack-chart'),
        painter: _StackPainter(
          months: months,
          colors: colors,
          firstLabel: months.isEmpty ? '' : labelFor(months.first.month),
          lastLabel: months.isEmpty ? '' : labelFor(months.last.month),
          labelStyle: labelStyle,
        ),
      ),
    );
  }
}

class _StackPainter extends CustomPainter {
  static const _labelBand = 20.0;

  final List<WealthMonth> months;
  final AppColors colors;
  final String firstLabel;
  final String lastLabel;
  final TextStyle labelStyle;

  _StackPainter({
    required this.months,
    required this.colors,
    required this.firstLabel,
    required this.lastLabel,
    required this.labelStyle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (months.length < 2) return;

    final plotHeight = size.height - _labelBand;
    final bands = _bands();
    final totals = [for (final month in months) month.netWorth];

    var floor = 0.0;
    var ceiling = 0.0;
    for (final layer in bands.values) {
      for (var i = 0; i < months.length; i++) {
        floor = floor < layer.lower[i] ? floor : layer.lower[i];
        ceiling = ceiling > layer.upper[i] ? ceiling : layer.upper[i];
      }
    }
    final span = (ceiling - floor) == 0 ? 1.0 : ceiling - floor;

    double xAt(int index) => index * size.width / (months.length - 1);
    double yAt(double value) =>
        plotHeight - (value - floor) / span * plotHeight;

    final zero = yAt(0);
    canvas.drawLine(
      Offset(0, zero),
      Offset(size.width, zero),
      Paint()
        ..color = colors.border
        ..strokeWidth = 1,
    );

    for (final entry in bands.entries) {
      final layer = entry.value;
      final path = Path()..moveTo(xAt(0), yAt(layer.upper[0]));
      for (var i = 1; i < months.length; i++) {
        path.lineTo(xAt(i), yAt(layer.upper[i]));
      }
      for (var i = months.length - 1; i >= 0; i--) {
        path.lineTo(xAt(i), yAt(layer.lower[i]));
      }
      path.close();
      canvas.drawPath(
        path,
        Paint()
          ..color = wealthBucketColor(
            colors,
            entry.key,
          ).withValues(alpha: 0.55),
      );
    }

    final line = Path()..moveTo(xAt(0), yAt(totals[0]));
    for (var i = 1; i < months.length; i++) {
      line.lineTo(xAt(i), yAt(totals[i]));
    }
    canvas.drawPath(
      line,
      Paint()
        ..color = colors.text
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round,
    );

    _paintLabel(canvas, firstLabel, Offset(0, plotHeight + 4), size, false);
    _paintLabel(
      canvas,
      lastLabel,
      Offset(size.width, plotHeight + 4),
      size,
      true,
    );
  }

  Map<WealthBucket, _Layer> _bands() {
    final layers = {
      for (final bucket in WealthBucket.values)
        bucket: _Layer(
          lower: List.filled(months.length, 0),
          upper: List.filled(months.length, 0),
        ),
    };
    for (var i = 0; i < months.length; i++) {
      var up = 0.0;
      var down = 0.0;
      for (final bucket in WealthBucket.values) {
        final value = months[i].of(bucket);
        final layer = layers[bucket]!;
        if (value >= 0) {
          layer.lower[i] = up;
          up += value;
          layer.upper[i] = up;
        } else {
          layer.upper[i] = down;
          down += value;
          layer.lower[i] = down;
        }
      }
    }
    return layers;
  }

  void _paintLabel(
    Canvas canvas,
    String text,
    Offset anchor,
    Size size,
    bool alignRight,
  ) {
    if (text.isEmpty) return;
    final painter = TextPainter(
      text: TextSpan(text: text, style: labelStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = alignRight ? anchor.dx - painter.width : anchor.dx;
    painter.paint(canvas, Offset(dx, anchor.dy));
  }

  @override
  bool shouldRepaint(_StackPainter oldDelegate) {
    return oldDelegate.months != months ||
        oldDelegate.colors != colors ||
        oldDelegate.firstLabel != firstLabel ||
        oldDelegate.lastLabel != lastLabel;
  }
}

class _Layer {
  final List<double> lower;
  final List<double> upper;

  _Layer({required this.lower, required this.upper});
}

/// Each month's change as two bars from a dashed zero line: what was kept
/// from income and what the market moved. A bar above the line added to net
/// worth, one below took from it. Tapping a month picks it.
class WealthMoveBars extends StatelessWidget {
  final List<({DateTime month, MonthMove move})> moves;
  final int selected;
  final ValueChanged<int> onSelect;
  final String Function(DateTime month) labelFor;
  final AppColors colors;
  final double height;

  const WealthMoveBars({
    super.key,
    required this.moves,
    required this.selected,
    required this.onSelect,
    required this.labelFor,
    required this.colors,
    this.height = 160,
  });

  @override
  Widget build(BuildContext context) {
    // A long window would crowd the axis, so only every few months is named.
    final labelEvery = (moves.length / 12).ceil().clamp(1, moves.length);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: height,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _MovePainter(
                    moves: [for (final entry in moves) entry.move],
                    selected: selected,
                    colors: colors,
                  ),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < moves.length; i++)
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: i == selected,
                        label: labelFor(moves[i].month),
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            key: Key('wealth-move-$i'),
                            behavior: HitTestBehavior.opaque,
                            onTap: () => onSelect(i),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (var i = 0; i < moves.length; i++)
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    i % labelEvery == 0 || i == selected
                        ? labelFor(moves[i].month)
                        : '',
                    style: TextStyle(
                      fontSize: 11,
                      color: i == selected ? colors.text : colors.text3,
                      fontWeight: i == selected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _MovePainter extends CustomPainter {
  final List<MonthMove> moves;
  final int selected;
  final AppColors colors;

  _MovePainter({
    required this.moves,
    required this.selected,
    required this.colors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (moves.isEmpty) return;
    final values = [
      for (final move in moves) ...[move.saved, move.market],
    ];
    final bounds = boundsWithZero(
      values.reduce(math.min),
      values.reduce(math.max),
    );
    final span = bounds.high - bounds.low;
    double yFor(double value) =>
        size.height - (value - bounds.low) / span * size.height;
    final zero = yFor(0);
    final slot = size.width / moves.length;
    final barWidth = math.min(slot * 0.32, 28.0);

    for (var i = 0; i < moves.length; i++) {
      final center = slot * i + slot / 2;
      if (i == selected) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(slot * i + 1, 0, slot - 2, size.height),
            const Radius.circular(6),
          ),
          Paint()..color = colors.text.withValues(alpha: 0.08),
        );
      }
      void bar(double left, double value, Color color) {
        final y = yFor(value);
        // A month that barely moved would otherwise draw nothing.
        final top = value >= 0 ? math.min(y, zero - 1.5) : zero;
        final bottom = value >= 0 ? zero : math.max(y, zero + 1.5);
        canvas.drawRect(
          Rect.fromLTRB(left, top, left + barWidth, bottom),
          Paint()..color = color,
        );
      }

      bar(center - barWidth - 1, moves[i].saved, colors.moneyKept);
      bar(center + 1, moves[i].market, colors.chartLine);
    }

    paintZeroLine(
      canvas,
      low: bounds.low,
      high: bounds.high,
      yFor: yFor,
      left: 0,
      right: size.width,
      color: colors.text2,
    );
  }

  @override
  bool shouldRepaint(_MovePainter oldDelegate) =>
      oldDelegate.moves != moves ||
      oldDelegate.selected != selected ||
      oldDelegate.colors != colors;
}
