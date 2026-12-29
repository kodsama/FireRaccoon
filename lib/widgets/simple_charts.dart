import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'chart_zero_line.dart';

import 'dart:math';

class GroupedBarChart extends StatefulWidget {
  final List<String> labels;
  final List<double> incomeValues;
  final List<double> spendingValues;
  final Color incomeColor;
  final Color spendingColor;
  final double height;
  final int? highlightedGroupIndex;

  /// The group being read, whether the pointer is over it or it was tapped,
  /// which is the only way to pick one by touch. Null when neither.
  final ValueChanged<int?>? onGroupHover;

  const GroupedBarChart({
    super.key,
    required this.labels,
    required this.incomeValues,
    required this.spendingValues,
    required this.incomeColor,
    required this.spendingColor,
    this.height = 190,
    this.highlightedGroupIndex,
    this.onGroupHover,
  });

  @override
  State<GroupedBarChart> createState() => _GroupedBarChartState();
}

class _GroupedBarChartState extends State<GroupedBarChart> {
  int? _tapped;

  void _tap(int? index) {
    final next = index == _tapped ? null : index;
    setState(() => _tapped = next);
    widget.onGroupHover?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final GroupedBarChart(
      :labels,
      :incomeValues,
      :spendingValues,
      :incomeColor,
      :spendingColor,
      :height,
      :highlightedGroupIndex,
      :onGroupHover,
    ) = widget;
    if (labels.isEmpty) return SizedBox(height: height);

    const labelAreaHeight = 24.0;
    final barAreaHeight = height - labelAreaHeight;
    final maxVal = [
      ...incomeValues,
      ...spendingValues,
    ].fold(0.0, (current, value) => max(current, value));

    final chart = SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(labels.length, (index) {
          final income = index < incomeValues.length
              ? incomeValues[index]
              : 0.0;
          final spending = index < spendingValues.length
              ? spendingValues[index]
              : 0.0;
          final incomeHeight = maxVal == 0
              ? 0.0
              : (income / maxVal) * barAreaHeight;
          final spendingHeight = maxVal == 0
              ? 0.0
              : (spending / maxVal) * barAreaHeight;
          final isHighlighted =
              highlightedGroupIndex == null || highlightedGroupIndex == index;
          final barOpacity = isHighlighted ? 1.0 : 0.35;

          return Expanded(
            child: MouseRegion(
              onEnter: (_) => onGroupHover?.call(index),
              onExit: (_) => onGroupHover?.call(_tapped),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                // A chart nobody listens to leaves the tap to whatever holds it.
                onTap: onGroupHover == null ? null : () => _tap(index),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      SizedBox(
                        height: barAreaHeight,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Container(
                                height: incomeHeight,
                                margin: const EdgeInsets.only(right: 2),
                                decoration: BoxDecoration(
                                  color: incomeColor.withValues(
                                    alpha: barOpacity,
                                  ),
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(4),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Container(
                                height: spendingHeight,
                                margin: const EdgeInsets.only(left: 2),
                                decoration: BoxDecoration(
                                  color: spendingColor.withValues(
                                    alpha: barOpacity,
                                  ),
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(4),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        labels[index],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: AppTypography.headingFont,
                          fontSize: 10,
                          color: context.colors.text3.withValues(
                            alpha: isHighlighted ? 1 : 0.45,
                          ),
                          fontWeight: isHighlighted
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
    return TapRegion(
      onTapOutside: _tapped == null ? null : (_) => _tap(null),
      child: chart,
    );
  }
}

class SimpleBarChart extends StatelessWidget {
  final List<double> values;
  final double height;

  const SimpleBarChart({super.key, required this.values, this.height = 190});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (values.isEmpty) return SizedBox(height: height);

    final maxVal = values.reduce(max);

    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: values.map((val) {
          final p = maxVal == 0 ? 0.0 : val / maxVal;
          return Flexible(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: Container(
                height: height * p,
                decoration: BoxDecoration(
                  color: colors.accent.acc,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(6),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class SimpleSparkline extends StatelessWidget {
  final List<double> values;
  final Color color;
  final double height;
  final double width;

  /// Colour of the dashed zero line, drawn when the values cross zero.
  /// Defaults to a faded [color].
  final Color? zeroLineColor;

  const SimpleSparkline({
    super.key,
    required this.values,
    required this.color,
    this.height = 40,
    this.width = 100,
    this.zeroLineColor,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          painter: _SparklinePainter(
            values: values,
            color: color,
            zeroLineColor: zeroLineColor ?? color.withValues(alpha: 0.5),
          ),
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<double> values;
  final Color color;
  final Color zeroLineColor;

  _SparklinePainter({
    required this.values,
    required this.color,
    required this.zeroLineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final (low: minVal, high: maxVal) = boundsWithZero(
      values.reduce(min),
      values.reduce(max),
    );
    final range = maxVal - minVal;
    double yFor(double value) =>
        size.height - ((value - minVal) / range) * size.height;

    paintZeroLine(
      canvas,
      low: minVal,
      high: maxVal,
      yFor: yFor,
      left: 0,
      right: size.width,
      color: zeroLineColor,
    );

    final path = Path();
    final stepX = size.width / (values.length - 1);

    for (int i = 0; i < values.length; i++) {
      final x = i * stepX;
      final y = yFor(values[i]);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) {
    return color != oldDelegate.color ||
        zeroLineColor != oldDelegate.zeroLineColor ||
        !listEquals(values, oldDelegate.values);
  }
}
