import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import '../theme/app_theme.dart';

/// Money in, money out and money moved into piggy banks across
/// [transactions], signed from [accountName]'s side when one is given. A
/// transfer between own accounts is neither in nor out. A transaction tied to
/// a piggy bank is set aside rather than spent, so it counts only toward the
/// jars total, whatever its type.
({
  double moneyIn,
  double moneyOut,
  double movedToJars,
  int inCount,
  int outCount,
  int jarCount,
})
tallyMoneyInOut(List<Transaction> transactions, {String? accountName}) {
  var moneyIn = 0.0;
  var moneyOut = 0.0;
  var movedToJars = 0.0;
  var inCount = 0;
  var outCount = 0;
  var jarCount = 0;
  for (final transaction in transactions) {
    final piggyBankId = transaction.piggyBankId;
    if (piggyBankId != null && piggyBankId.isNotEmpty) {
      movedToJars += transaction.totalAmount.abs();
      jarCount++;
      continue;
    }
    if (transaction.type == 'transfer') continue;
    final signed = signedListAmount(transaction, accountName: accountName);
    if (signed >= 0) {
      moneyIn += signed;
      inCount++;
    } else {
      moneyOut -= signed;
      outCount++;
    }
  }
  return (
    moneyIn: moneyIn,
    moneyOut: moneyOut,
    movedToJars: movedToJars,
    inCount: inCount,
    outCount: outCount,
    jarCount: jarCount,
  );
}

/// A 48px round icon button, the phone header's search and filter controls.
class PhoneRoundButton extends StatelessWidget {
  const PhoneRoundButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        selected: selected,
        label: tooltip,
        child: Material(
          color: selected
              ? colors.accent.acc.withValues(alpha: 0.12)
              : colors.surface,
          shape: CircleBorder(
            side: BorderSide(color: colors.border, width: 1.5),
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Icon(icon, size: 22, color: colors.text),
            ),
          ),
        ),
      ),
    );
  }
}

/// The In, Out and Into the jars totals for the list on screen, each with a
/// short note. Side by side when there is room, stacked on a phone.
class TransactionTallyRow extends StatelessWidget {
  const TransactionTallyRow({
    super.key,
    required this.inLabel,
    required this.inValue,
    required this.inNote,
    required this.outLabel,
    required this.outValue,
    required this.outNote,
    required this.jarsLabel,
    required this.jarsValue,
    required this.jarsNote,
  });

  final String inLabel;
  final String inValue;
  final String inNote;
  final String outLabel;
  final String outValue;
  final String outNote;
  final String jarsLabel;
  final String jarsValue;
  final String jarsNote;

  static const _sideBySideMinWidth = 560.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final cards = [
      _TallyCard(
        icon: LucideIcons.arrowDownLeft,
        label: inLabel,
        value: inValue,
        note: inNote,
        color: colors.moneyInText,
      ),
      _TallyCard(
        icon: LucideIcons.arrowUpRight,
        label: outLabel,
        value: outValue,
        note: outNote,
        color: colors.moneyOutText,
      ),
      _TallyCard(
        icon: LucideIcons.piggyBank,
        label: jarsLabel,
        value: jarsValue,
        note: jarsNote,
        color: colors.moneyKeptText,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < _sideBySideMinWidth) {
          return Column(
            children: [
              for (var i = 0; i < cards.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                cards[i],
              ],
            ],
          );
        }
        return Row(
          children: [
            for (var i = 0; i < cards.length; i++) ...[
              if (i > 0) const SizedBox(width: 12),
              Expanded(child: cards[i]),
            ],
          ],
        );
      },
    );
  }
}

class _TallyCard extends StatelessWidget {
  const _TallyCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.note,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final String note;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(fontWeight: FontWeight.w700, color: color),
              ),
            ],
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(note, style: TextStyle(fontSize: 14, color: colors.text3)),
        ],
      ),
    );
  }
}

/// One quick filter in [TransactionFilterChips].
class TransactionFilterOption {
  const TransactionFilterOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
}

/// A row of pill filters that scrolls sideways when it runs out of width.
class TransactionFilterChips extends StatelessWidget {
  const TransactionFilterChips({super.key, required this.options});

  final List<TransactionFilterOption> options;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final option in options) ...[
            Material(
              color: option.selected
                  ? colors.accent.acc.withValues(alpha: 0.12)
                  : colors.surface,
              shape: StadiumBorder(
                side: BorderSide(
                  color: option.selected ? colors.accent.acc : colors.border,
                  width: 1.5,
                ),
              ),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: option.onTap,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  child: Text(
                    option.label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: option.selected
                          ? FontWeight.w700
                          : FontWeight.w600,
                      color: option.selected ? colors.accent.deep : colors.text,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

/// Opens the upcoming transactions. One line names how many there are and
/// the next one, so the screen does not carry a whole future list by default.
class ComingUpLink extends StatelessWidget {
  const ComingUpLink({
    super.key,
    required this.label,
    required this.nextLabel,
    required this.expanded,
    required this.onTap,
  });

  final String label;
  final String nextLabel;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return CustomPaint(
      foregroundPainter: _DashedRRectPainter(color: colors.border, radius: 18),
      child: Material(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 52),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                Icon(LucideIcons.calendarDays, size: 18, color: colors.text),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: colors.text,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    nextLabel,
                    maxLines: 1,
                    textAlign: TextAlign.end,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: colors.text2),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  expanded ? LucideIcons.chevronDown : LucideIcons.chevronRight,
                  size: 18,
                  color: colors.text2,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  const _DashedRRectPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(paint.strokeWidth / 2),
          Radius.circular(radius),
        ),
      );
    const dash = 6.0;
    const gap = 4.0;
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += dash + gap) {
        canvas.drawPath(metric.extractPath(d, d + dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRRectPainter old) =>
      old.color != color || old.radius != radius;
}

/// Search box for the phone header. It writes the query after a short pause,
/// so typing does not navigate on every key.
class PhoneSearchField extends StatefulWidget {
  const PhoneSearchField({
    super.key,
    required this.initialQuery,
    required this.hint,
    required this.onChanged,
  });

  final String initialQuery;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  State<PhoneSearchField> createState() => _PhoneSearchFieldState();
}

class _PhoneSearchFieldState extends State<PhoneSearchField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialQuery,
  );
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _schedule(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) widget.onChanged(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(999),
      borderSide: BorderSide(color: colors.border, width: 1.5),
    );
    return TextField(
      controller: _controller,
      autofocus: true,
      onChanged: _schedule,
      decoration: InputDecoration(
        hintText: widget.hint,
        prefixIcon: Icon(LucideIcons.search, color: colors.text2),
        filled: true,
        fillColor: colors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border,
      ),
    );
  }
}
