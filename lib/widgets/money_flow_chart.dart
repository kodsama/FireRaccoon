import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// One labelled stream, worded and coloured by the caller.
class MoneyFlowEntry {
  const MoneyFlowEntry({
    required this.label,
    required this.amountText,
    required this.amount,
    required this.color,
  });

  final String label;
  final String amountText;
  final double amount;
  final Color color;
}

/// The stream a tap on the chart landed on: [fromSource] says which side,
/// [index] its place in that side's list.
class MoneyFlowHit {
  const MoneyFlowHit({required this.fromSource, required this.index});

  final bool fromSource;
  final int index;

  @override
  bool operator ==(Object other) =>
      other is MoneyFlowHit &&
      other.fromSource == fromSource &&
      other.index == index;

  @override
  int get hashCode => Object.hash(fromSource, index);
}

/// Sources on the left feed one bar in the middle, which splits into uses on
/// the right; a stream's width is its share of the money.
class MoneyFlowChart extends StatefulWidget {
  const MoneyFlowChart({
    super.key,
    required this.sources,
    required this.uses,
    required this.semanticLabel,
    this.height = 300,
    this.showLabels = true,
    this.onSelect,
  });

  final List<MoneyFlowEntry> sources;
  final List<MoneyFlowEntry> uses;
  final String semanticLabel;
  final double height;

  /// Off on narrow screens, where the list beside the chart names each stream.
  final bool showLabels;

  /// Called with the stream under a tap, whether that is a node or its ribbon.
  final ValueChanged<MoneyFlowHit>? onSelect;

  @override
  State<MoneyFlowChart> createState() => _MoneyFlowChartState();
}

class _MoneyFlowChartState extends State<MoneyFlowChart> {
  MoneyFlowHit? _hover;

  void _hoverAt(MoneyFlowHit? hit) {
    if (hit != _hover) setState(() => _hover = hit);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final height = widget.height;
    final painter = MoneyFlowPainter(
      sources: widget.sources,
      uses: widget.uses,
      highlight: _hover,
      hub: colors.text,
      labelColor: colors.text,
      leaderColor: colors.trackStrong,
      textScaler: MediaQuery.textScalerOf(context),
      showLabels: widget.showLabels,
    );
    return Semantics(
      label: widget.semanticLabel,
      image: true,
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, height);
          final select = widget.onSelect;
          MoneyFlowHit? hitAt(Offset p) => painter.layout(size)?.hitTest(p);
          final chart = GestureDetector(
            onTapUp: select == null
                ? null
                : (details) {
                    final hit = hitAt(details.localPosition);
                    if (hit != null) select(hit);
                  },
            child: SizedBox(
              height: height,
              width: double.infinity,
              child: CustomPaint(painter: painter),
            ),
          );
          return MouseRegion(
            cursor: _hover != null && select != null
                ? SystemMouseCursors.click
                : MouseCursor.defer,
            onHover: (event) => _hoverAt(hitAt(event.localPosition)),
            onExit: (_) => _hoverAt(null),
            child: chart,
          );
        },
      ),
    );
  }
}

/// Where each stream sits on a given canvas, and the shapes that draw it.
/// Kept so a tap can be matched to the stream it lands on.
class MoneyFlowLayout {
  const MoneyFlowLayout({
    required this.sourceNodes,
    required this.useNodes,
    required this.sourceRibbons,
    required this.useRibbons,
    required this.hub,
    required this.sourceLabels,
    required this.useLabels,
    required this.lineH,
    required this.leftLabelEnd,
    required this.rightLabelStart,
  });

  final List<Rect> sourceNodes;
  final List<Rect> useNodes;
  final List<Path> sourceRibbons;
  final List<Path> useRibbons;
  final Rect hub;
  final List<TextPainter> sourceLabels;
  final List<TextPainter> useLabels;
  final double lineH;
  final double leftLabelEnd;
  final double rightLabelStart;

  /// The node under [point] wins over the ribbon behind it. The node test
  /// reaches a few pixels past the bar, so thin streams stay tappable.
  MoneyFlowHit? hitTest(Offset point) {
    for (var i = 0; i < sourceNodes.length; i++) {
      if (sourceNodes[i].inflate(4).contains(point)) {
        return MoneyFlowHit(fromSource: true, index: i);
      }
    }
    for (var i = 0; i < useNodes.length; i++) {
      if (useNodes[i].inflate(4).contains(point)) {
        return MoneyFlowHit(fromSource: false, index: i);
      }
    }
    for (var i = 0; i < sourceRibbons.length; i++) {
      if (sourceRibbons[i].contains(point)) {
        return MoneyFlowHit(fromSource: true, index: i);
      }
    }
    for (var i = 0; i < useRibbons.length; i++) {
      if (useRibbons[i].contains(point)) {
        return MoneyFlowHit(fromSource: false, index: i);
      }
    }
    return null;
  }
}

class MoneyFlowPainter extends CustomPainter {
  MoneyFlowPainter({
    required this.sources,
    required this.uses,
    required this.hub,
    required this.labelColor,
    required this.leaderColor,
    required this.textScaler,
    required this.showLabels,
    this.highlight,
  });

  /// The stream under the pointer. It stays bright while the rest fade back.
  final MoneyFlowHit? highlight;

  final List<MoneyFlowEntry> sources;
  final List<MoneyFlowEntry> uses;
  final Color hub;
  final Color labelColor;
  final Color leaderColor;
  final TextScaler textScaler;
  final bool showLabels;

  static const double _node = 12;
  static const double _gap = 10;
  static const double _labelGap = 8;

  TextPainter _label(MoneyFlowEntry e) {
    return TextPainter(
      text: TextSpan(
        style: TextStyle(
          fontFamily: AppTypography.bodyFont,
          fontSize: 14,
          color: labelColor,
        ),
        // Names only: the amounts sit in the list beside the chart, and a
        // label cut short helps nobody.
        children: [
          TextSpan(
            text: e.label,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ],
      ),
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
      maxLines: 1,
      ellipsis: '…',
    );
  }

  /// Null when there is no money to draw.
  MoneyFlowLayout? layout(Size size) {
    final total = math.max(
      sources.fold(0.0, (s, e) => s + e.amount),
      uses.fold(0.0, (s, e) => s + e.amount),
    );
    if (total <= 0) return null;

    final leftLabels = [for (final e in sources) _label(e)];
    final rightLabels = [for (final e in uses) _label(e)];
    final labelRoom = showLabels ? size.width * 0.32 : 0.0;
    for (final l in [...leftLabels, ...rightLabels]) {
      l.layout(maxWidth: math.max(0, labelRoom - _labelGap));
    }
    final leftW = showLabels
        ? leftLabels.fold(0.0, (m, l) => math.max(m, l.width)) + _labelGap
        : 0.0;
    final rightW = showLabels
        ? rightLabels.fold(0.0, (m, l) => math.max(m, l.width)) + _labelGap
        : 0.0;

    final xl = leftW;
    final xr = size.width - rightW - _node;
    final xc = (xl + xr) / 2;
    final lineH = leftLabels.isEmpty && rightLabels.isEmpty
        ? 0.0
        : [...leftLabels, ...rightLabels].first.height;

    double scale(int count) =>
        (size.height - _gap * math.max(0, count - 1)) / total;
    final k = math.min(scale(sources.length), scale(uses.length));
    final hubH = total * k;
    final hubTop = (size.height - hubH) / 2;

    List<Rect> stack(List<MoneyFlowEntry> list, double x) {
      final used = list.fold(0.0, (s, e) => s + e.amount) * k;
      final gap = list.length > 1
          ? (size.height - used) / (list.length - 1)
          : 0.0;
      var y = list.length > 1 ? 0.0 : (size.height - used) / 2;
      return [
        for (final e in list)
          () {
            final h = math.max(e.amount * k, 2.0);
            final r = Rect.fromLTWH(x, y, _node, h);
            y += e.amount * k + gap;
            return r;
          }(),
      ];
    }

    final left = stack(sources, xl);
    final right = stack(uses, xr);

    final leftRibbons = <Path>[];
    var hy = hubTop;
    for (var i = 0; i < sources.length; i++) {
      final h = sources[i].amount * k;
      leftRibbons.add(
        _ribbon(xl + _node, left[i].top, left[i].top + h, xc, hy, hy + h),
      );
      hy += h;
    }
    final rightRibbons = <Path>[];
    hy = hubTop;
    for (var i = 0; i < uses.length; i++) {
      final h = uses[i].amount * k;
      rightRibbons.add(
        _ribbon(xc + _node, hy, hy + h, xr, right[i].top, right[i].top + h),
      );
      hy += h;
    }

    return MoneyFlowLayout(
      sourceNodes: left,
      useNodes: right,
      sourceRibbons: leftRibbons,
      useRibbons: rightRibbons,
      hub: Rect.fromLTWH(xc, hubTop, _node, hubH),
      sourceLabels: leftLabels,
      useLabels: rightLabels,
      lineH: lineH,
      leftLabelEnd: xl - _labelGap / 2,
      rightLabelStart: xr + _node + _labelGap / 2,
    );
  }

  static Path _ribbon(
    double x0,
    double a0,
    double b0,
    double x1,
    double a1,
    double b1,
  ) {
    final xm = (x0 + x1) / 2;
    return Path()
      ..moveTo(x0, a0)
      ..cubicTo(xm, a0, xm, a1, x1, a1)
      ..lineTo(x1, b1)
      ..cubicTo(xm, b1, xm, b0, x0, b0)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final layout = this.layout(size);
    if (layout == null) return;

    final lit = highlight;
    bool isLit(bool fromSource, int i) =>
        lit != null && lit.fromSource == fromSource && lit.index == i;
    double ribbonAlpha(bool fromSource, int i, double rest) =>
        lit == null ? rest : (isLit(fromSource, i) ? 0.6 : 0.12);
    Color nodeColor(bool fromSource, int i, Color c) =>
        lit == null || isLit(fromSource, i) ? c : c.withValues(alpha: 0.35);

    final fill = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < sources.length; i++) {
      canvas.drawPath(
        layout.sourceRibbons[i],
        fill
          ..color = sources[i].color.withValues(
            alpha: ribbonAlpha(true, i, 0.3),
          ),
      );
    }
    for (var i = 0; i < uses.length; i++) {
      canvas.drawPath(
        layout.useRibbons[i],
        fill
          ..color = uses[i].color.withValues(
            alpha: ribbonAlpha(false, i, 0.32),
          ),
      );
    }

    const round = Radius.circular(4);
    for (var i = 0; i < sources.length; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(layout.sourceNodes[i], round),
        fill..color = nodeColor(true, i, sources[i].color),
      );
    }
    for (var i = 0; i < uses.length; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(layout.useNodes[i], round),
        fill..color = nodeColor(false, i, uses[i].color),
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(layout.hub, round),
      fill..color = hub,
    );

    if (!showLabels) return;
    _drawLabels(
      canvas,
      size,
      layout.sourceLabels,
      layout.sourceNodes,
      layout.lineH,
      end: layout.leftLabelEnd,
    );
    _drawLabels(
      canvas,
      size,
      layout.useLabels,
      layout.useNodes,
      layout.lineH,
      start: layout.rightLabelStart,
    );
  }

  /// Small streams sit closer together than a line of text, so labels are
  /// pushed apart to a readable gap and tied back to their stream.
  void _drawLabels(
    Canvas canvas,
    Size size,
    List<TextPainter> labels,
    List<Rect> nodes,
    double lineH, {
    double? start,
    double? end,
  }) {
    if (labels.isEmpty) return;
    final want = [for (final r in nodes) r.center.dy];
    final at = [...want];
    final gap = lineH + 4;
    for (var i = 1; i < at.length; i++) {
      at[i] = math.max(at[i], at[i - 1] + gap);
    }
    final over = at.last + lineH / 2 - size.height;
    if (over > 0) {
      at[at.length - 1] -= over;
      for (var i = at.length - 2; i >= 0; i--) {
        at[i] = math.min(at[i], at[i + 1] - gap);
      }
    }
    final leader = Paint()
      ..color = leaderColor
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < labels.length; i++) {
      final l = labels[i];
      final x = start ?? (end! - l.width);
      l.paint(canvas, Offset(x, at[i] - l.height / 2));
      if ((at[i] - want[i]).abs() > 3) {
        final nodeX = start != null ? nodes[i].right : nodes[i].left;
        final textX = start != null ? x - 2 : end! + 2;
        canvas.drawPath(
          Path()
            ..moveTo(nodeX, want[i])
            ..lineTo((nodeX + textX) / 2, want[i])
            ..lineTo(textX, at[i]),
          leader,
        );
      }
    }
  }

  @override
  bool shouldRepaint(MoneyFlowPainter old) =>
      old.sources != sources ||
      old.uses != uses ||
      old.hub != hub ||
      old.textScaler != textScaler ||
      old.showLabels != showLabels ||
      old.highlight != highlight;
}
