import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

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

/// Room above the tallest bar for its amount.
const _waterfallAmountRoom = 20.0;

/// The four bar rectangles of [move] inside [size]. The y axis covers only the
/// levels the bars reach, padded, so a move that is tiny next to the totals
/// still shows. Start and end rise from the bottom edge, truncated.
@visibleForTesting
List<Rect> waterfallRects(MonthMove move, Size size) {
  final afterSaving = move.start + move.saved;
  final levels = [move.start, afterSaving, move.end];
  final low = levels.reduce((a, b) => a < b ? a : b);
  final high = levels.reduce((a, b) => a > b ? a : b);
  final range = high - low;
  final pad = range == 0
      ? (high.abs() * 0.05).clamp(1.0, double.infinity)
      : range * 0.25;
  final floor = low - pad;
  final span = high + pad - floor;
  final plotTop = _waterfallAmountRoom;
  final plotHeight = size.height - plotTop;
  double yAt(double value) =>
      plotTop + plotHeight - (value - floor) / span * plotHeight;

  final slot = size.width / 4;
  final barWidth = slot * 0.6;
  Rect bar(int i, double from, double to) {
    final top = yAt(from > to ? from : to);
    final bottom = yAt(from < to ? from : to);
    // A move of zero would otherwise vanish.
    final height = (bottom - top) < 2 ? 2.0 : bottom - top;
    final left = slot * i + (slot - barWidth) / 2;
    return Rect.fromLTWH(left, bottom - height, barWidth, height);
  }

  return [
    bar(0, floor, move.start),
    bar(1, move.start, afterSaving),
    bar(2, afterSaving, move.end),
    bar(3, floor, move.end),
  ];
}

/// One month's move as four columns: where it started, what was saved, what
/// the market added, and where it ended. Each bar carries its amount.
class WealthWaterfall extends StatelessWidget {
  final MonthMove move;
  final List<String> labels;
  final AppColors colors;
  final double height;
  final String Function(double) formatAmount;
  final String Function(double) formatSignedAmount;

  const WealthWaterfall({
    super.key,
    required this.move,
    required this.labels,
    required this.colors,
    required this.formatAmount,
    required this.formatSignedAmount,
    this.height = 180,
  }) : assert(labels.length == 4);

  @override
  Widget build(BuildContext context) {
    final barColors = [
      colors.chartLine,
      move.saved >= 0 ? colors.moneyKept : colors.moneyOut,
      move.market >= 0 ? colors.moneyIn : colors.danger,
      colors.chartLine,
    ];
    final amounts = [
      formatAmount(move.start),
      formatSignedAmount(move.saved),
      formatSignedAmount(move.market),
      formatAmount(move.end),
    ];

    final labelStyle = TextStyle(fontSize: 12, color: colors.text2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          key: const Key('wealth-waterfall'),
          height: height,
          child: LayoutBuilder(
            builder: (context, box) {
              final rects = waterfallRects(move, Size(box.maxWidth, height));
              return Stack(
                children: [
                  for (var i = 0; i < 4; i++) ...[
                    Positioned.fromRect(
                      rect: rects[i],
                      child: DecoratedBox(
                        key: Key('wealth-waterfall-bar-$i'),
                        decoration: BoxDecoration(color: barColors[i]),
                      ),
                    ),
                    Positioned(
                      left: rects[i].center.dx - box.maxWidth / 8,
                      width: box.maxWidth / 4,
                      top: rects[i].top - 18,
                      child: Text(
                        amounts[i],
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: colors.text,
                        ),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (final label in labels)
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: labelStyle,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
