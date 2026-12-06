import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/locale_formatting.dart';
import 'entity_header_actions.dart';
import 'jar_goal_plan.dart';

/// Columns of at least [minCardWidth], sharing the row evenly; one column on a phone.
class JarGrid extends StatelessWidget {
  static const double minCardWidth = 300;
  static const double gap = 20;

  final List<Widget> children;

  const JarGrid({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = ((width + gap) / (minCardWidth + gap)).floor().clamp(
          1,
          children.length,
        );
        final cardWidth = (width - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final child in children)
              SizedBox(width: cardWidth, child: child),
          ],
        );
      },
    );
  }
}

/// Fill colours rotate through the meaning-bearing tokens so neighbours differ.
Color jarFillColor(AppColors colors, int index) {
  final palette = [
    colors.moneyKept,
    colors.moneyIn,
    colors.moneyOut,
    colors.accent.acc,
  ];
  return palette[index % palette.length];
}

bool jarIsFull(PiggyBank p) =>
    p.targetAmount > 0 && p.currentAmount >= p.targetAmount;

/// Per-account amounts after moving [delta] in (positive, onto the first
/// account) or out (negative, drawn from the accounts in order, never below 0).
Map<String, double> jarAmountsAfter(PiggyBank p, double delta) {
  final amounts = {for (final a in p.accounts) a.accountId: a.currentAmount};
  if (amounts.isEmpty) return amounts;
  if (delta >= 0) {
    final first = p.accounts.first.accountId;
    amounts[first] = amounts[first]! + delta;
    return amounts;
  }
  var remaining = -delta;
  for (final id in amounts.keys) {
    final taken = remaining < amounts[id]! ? remaining : amounts[id]!;
    amounts[id] = amounts[id]! - taken;
    remaining -= taken;
  }
  return amounts;
}

/// Total saved and target per currency, one entry per currency.
Map<String, ({double saved, double target, String symbol})> jarTotals(
  List<PiggyBank> banks,
) {
  final totals = <String, ({double saved, double target, String symbol})>{};
  for (final b in banks) {
    final t = totals[b.currencyCode];
    totals[b.currencyCode] = (
      saved: (t?.saved ?? 0) + b.currentAmount,
      target: (t?.target ?? 0) + b.targetAmount,
      symbol: b.currencySymbol,
    );
  }
  return totals;
}

class JarCard extends ConsumerWidget {
  final PiggyBank piggyBank;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onAddMoney;
  final VoidCallback onTakeOut;
  final int index;

  const JarCard({
    super.key,
    required this.piggyBank,
    required this.index,
    required this.onAddMoney,
    required this.onTakeOut,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final format = ref.watch(localeFormattingProvider);
    final ratio = piggyBank.targetAmount > 0
        ? (piggyBank.currentAmount / piggyBank.targetAmount).clamp(0.0, 1.0)
        : 0.0;
    final pct = piggyBank.percentage ?? (ratio * 100).round();
    final date = piggyBank.targetDate;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: colors.border, width: 2),
          ),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: EntityHeaderActions(onEdit: onEdit, onDelete: onDelete),
              ),
              Semantics(
                label: '${piggyBank.name}, $pct%',
                excludeSemantics: true,
                child: SizedBox(
                  width: 150,
                  height: 170,
                  child: CustomPaint(
                    painter: _JarPainter(
                      ratio: ratio,
                      fill: jarFillColor(colors, index),
                      lid: colors.trackStrong,
                      glass: colors.surface2,
                      outline: colors.border,
                    ),
                    child: Align(
                      alignment: const Alignment(0, 0.35),
                      child: Text(
                        '$pct%',
                        style: TextStyle(
                          color: colors.text,
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                piggyBank.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: AppTypography.headingFont,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.piggyBankProgress(
                  format.formatMoney(
                    piggyBank.currentAmount,
                    piggyBank.currencySymbol,
                  ),
                  format.formatMoney(
                    piggyBank.targetAmount,
                    piggyBank.currencySymbol,
                  ),
                ),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTypography.figureFont,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (jarIsFull(piggyBank)) ...[
                const SizedBox(height: 12),
                _JarChip(
                  icon: LucideIcons.check,
                  label: l10n.jarFull,
                  colors: colors,
                ),
              ] else if (date != null) ...[
                const SizedBox(height: 12),
                _JarChip(
                  label: '${l10n.targetDate}: ${format.formatMediumDate(date)}',
                  colors: colors,
                ),
              ],
              const SizedBox(height: 12),
              JarGoalPlanView(piggyBank: piggyBank),
              if (piggyBank.accounts.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  piggyBank.accounts.map((a) => a.name).join(', '),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.text2, fontSize: 14),
                ),
              ],
              if (piggyBank.accounts.isNotEmpty) ...[
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton(
                      onPressed: onAddMoney,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        shape: const StadiumBorder(),
                      ),
                      child: Text(l10n.jarAddMoney),
                    ),
                    OutlinedButton(
                      onPressed: piggyBank.currentAmount > 0 ? onTakeOut : null,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        shape: const StadiumBorder(),
                        side: BorderSide(color: colors.trackStrong, width: 1.5),
                      ),
                      child: Text(l10n.jarTakeOut),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _JarChip extends StatelessWidget {
  final IconData? icon;
  final String label;
  final AppColors colors;

  const _JarChip({this.icon, required this.label, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: colors.moneyKeptSoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: colors.moneyKeptText),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: colors.moneyKeptText,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _JarPainter extends CustomPainter {
  final double ratio;
  final Color fill;
  final Color lid;
  final Color glass;
  final Color outline;

  const _JarPainter({
    required this.ratio,
    required this.fill,
    required this.lid,
    required this.glass,
    required this.outline,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 150);
    final body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(24, 30, 102, 130),
      const Radius.circular(18),
    );
    canvas.drawRRect(body, Paint()..color = glass);
    canvas.save();
    canvas.clipRRect(body);
    canvas.drawRect(
      Rect.fromLTRB(24, 160 - ratio * 122, 126, 160),
      Paint()..color = fill,
    );
    canvas.restore();
    canvas.drawRRect(
      body,
      Paint()
        ..color = outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(46, 12, 58, 18),
        const Radius.circular(7),
      ),
      Paint()..color = lid,
    );
  }

  @override
  bool shouldRepaint(_JarPainter old) =>
      old.ratio != ratio ||
      old.fill != fill ||
      old.lid != lid ||
      old.glass != glass ||
      old.outline != outline;
}
