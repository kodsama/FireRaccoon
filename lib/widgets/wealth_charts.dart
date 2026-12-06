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

/// One month's move as four columns: where it started, what was saved, what
/// the market added, and where it ended.
class WealthWaterfall extends StatelessWidget {
  final MonthMove move;
  final List<String> labels;
  final AppColors colors;
  final double height;

  const WealthWaterfall({
    super.key,
    required this.move,
    required this.labels,
    required this.colors,
    this.height = 180,
  }) : assert(labels.length == 4);

  @override
  Widget build(BuildContext context) {
    final afterSaving = move.start + move.saved;
    final bars = [
      _Bar(0, move.start, colors.chartLine),
      _Bar(move.start, afterSaving, colors.moneyKept),
      _Bar(
        afterSaving,
        move.end,
        move.market >= 0 ? colors.moneyIn : colors.danger,
      ),
      _Bar(0, move.end, colors.chartLine),
    ];

    final labelStyle = TextStyle(fontSize: 12, color: colors.text2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: height,
          child: CustomPaint(
            key: const Key('wealth-waterfall'),
            painter: _WaterfallPainter(bars: bars, colors: colors),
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

class _Bar {
  final double from;
  final double to;
  final Color color;

  const _Bar(this.from, this.to, this.color);
}

class _WaterfallPainter extends CustomPainter {
  final List<_Bar> bars;
  final AppColors colors;

  _WaterfallPainter({required this.bars, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    var floor = 0.0;
    var ceiling = 0.0;
    for (final bar in bars) {
      floor = floor < _lower(bar) ? floor : _lower(bar);
      ceiling = ceiling > _upper(bar) ? ceiling : _upper(bar);
    }
    final span = (ceiling - floor) == 0 ? 1.0 : ceiling - floor;
    double yAt(double value) =>
        size.height - (value - floor) / span * size.height;

    final slot = size.width / bars.length;
    final barWidth = slot * 0.6;
    final zero = yAt(0);
    canvas.drawLine(
      Offset(0, zero),
      Offset(size.width, zero),
      Paint()
        ..color = colors.border
        ..strokeWidth = 1,
    );

    for (var i = 0; i < bars.length; i++) {
      final bar = bars[i];
      final left = slot * i + (slot - barWidth) / 2;
      final top = yAt(_upper(bar));
      final bottom = yAt(_lower(bar));
      canvas.drawRect(
        Rect.fromLTRB(left, top, left + barWidth, bottom),
        Paint()..color = bar.color,
      );
    }
  }

  double _lower(_Bar bar) => bar.from < bar.to ? bar.from : bar.to;

  double _upper(_Bar bar) => bar.from > bar.to ? bar.from : bar.to;

  @override
  bool shouldRepaint(_WaterfallPainter oldDelegate) {
    return oldDelegate.bars != bars || oldDelegate.colors != colors;
  }
}
