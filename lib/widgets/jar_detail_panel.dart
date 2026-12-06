import 'dart:math' as math;

import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../providers/data_providers.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/app_feedback.dart';
import '../utils/jar_projection.dart';
import '../utils/locale_formatting.dart';
import 'entity_header_actions.dart';
import 'jar_card.dart';
import 'jar_goal_plan.dart';

/// Moves shown in the panel, newest first.
const _movesShown = 10;

/// Side panel for one savings jar: the saving chart, what it is projected to
/// fill by, and its latest moves. Add, take out, edit and delete are passed in
/// so the screen owns the flows that also drive the undo history.
class JarDetailPanel extends ConsumerWidget {
  final PiggyBank piggyBank;
  final int index;
  final VoidCallback onAddMoney;
  final VoidCallback onTakeOut;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onShowTransactions;

  /// Closes the sheet this panel sits in, when it is not a side panel.
  final VoidCallback? onClose;

  const JarDetailPanel({
    super.key,
    required this.piggyBank,
    required this.index,
    required this.onAddMoney,
    required this.onTakeOut,
    required this.onEdit,
    required this.onDelete,
    required this.onShowTransactions,
    this.onClose,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final format = ref.watch(localeFormattingProvider);
    final now = DateTime.now();
    final eventsAsync = ref.watch(piggyBankEventsProvider(piggyBank.id));
    final events = [...?eventsAsync.value]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final projection = jarProjection(jar: piggyBank, events: events, now: now);
    final fill = jarFillColor(colors, index);
    final symbol = piggyBank.currencySymbol;
    String money(double v) => format.formatMoney(v, symbol);

    final history = <_JarPoint>[];
    if (events.isNotEmpty) {
      var balance =
          piggyBank.currentAmount -
          events.fold(0.0, (sum, e) => sum + e.amount);
      history.add((at: events.first.createdAt, value: balance));
      for (final event in events) {
        balance += event.amount;
        history.add((at: event.createdAt, value: balance));
      }
    }
    history.add((at: now, value: piggyBank.currentAmount));

    final filled = projection.filledMonth;
    final moves = events.reversed.take(_movesShown).toList();

    Widget fact(String label, String value) => ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 130),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colors.pageBg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: colors.text2,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontFamily: AppTypography.figureFont,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: colors.text,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );

    final hasAccounts = piggyBank.accounts.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: fill.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(LucideIcons.piggyBank, color: colors.text),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      piggyBank.name,
                      style: TextStyle(
                        fontFamily: AppTypography.headingFont,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: colors.text,
                      ),
                    ),
                    if (hasAccounts)
                      Text(
                        piggyBank.accounts.map((a) => a.name).join(', '),
                        style: TextStyle(fontSize: 13, color: colors.text2),
                      ),
                  ],
                ),
              ),
              EntityHeaderActions(onEdit: onEdit, onDelete: onDelete),
              if (onClose != null)
                IconButton(
                  tooltip: l10n.jarClosePanel,
                  icon: Icon(LucideIcons.x, color: colors.text2),
                  onPressed: onClose,
                ),
            ],
          ),
          const SizedBox(height: 16),
          Semantics(
            label: l10n.jarChartLabel(
              piggyBank.name,
              money(piggyBank.currentAmount),
              money(piggyBank.targetAmount),
            ),
            image: true,
            child: SizedBox(
              height: 160,
              width: double.infinity,
              child: CustomPaint(
                painter: _JarHistoryPainter(
                  history: history,
                  now: now,
                  current: piggyBank.currentAmount,
                  goal: piggyBank.targetAmount,
                  filled: filled,
                  line: fill,
                  goalLine: colors.text3,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              fact(l10n.jarSavedSoFar, money(piggyBank.currentAmount)),
              fact(l10n.jarGoal, money(piggyBank.targetAmount)),
              fact(
                l10n.jarLeftToSave,
                money(
                  math.max(0, piggyBank.targetAmount - piggyBank.currentAmount),
                ),
              ),
              if (projection.monthlyPace != null)
                fact(
                  l10n.jarPace,
                  l10n.jarMonthlyAmount(money(projection.monthlyPace!)),
                ),
            ],
          ),
          if (piggyBank.targetDate != null) ...[
            const SizedBox(height: 12),
            Center(
              child: JarGoalPlanView(
                piggyBank: piggyBank,
                events: events,
                showPaceDate: false,
              ),
            ),
          ],
          const SizedBox(height: 12),
          _StatusChip(
            icon: filled == null ? null : LucideIcons.calendar,
            label: filled == null
                ? l10n.jarNoPace
                : l10n.jarFilledIn(format.formatMonthYear(filled)),
            colors: colors,
          ),
          if (hasAccounts) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton(
                  onPressed: onAddMoney,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(l10n.jarAddMoney),
                ),
                OutlinedButton(
                  onPressed: piggyBank.currentAmount > 0 ? onTakeOut : null,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    shape: const StadiumBorder(),
                    side: BorderSide(color: colors.trackStrong, width: 1.5),
                  ),
                  child: Text(l10n.jarTakeOut),
                ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          TextButton(
            onPressed: onShowTransactions,
            child: Text(l10n.jarShowTransactions),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.jarMovesTitle,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: colors.text2,
            ),
          ),
          if (eventsAsync.hasError)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l10n.jarHistoryUnavailable(readableError(eventsAsync.error!)),
                style: TextStyle(fontSize: 13, color: colors.moneyOutText),
              ),
            )
          else if (eventsAsync.hasValue && moves.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l10n.jarNoMoves,
                style: TextStyle(fontSize: 13, color: colors.text2),
              ),
            )
          else
            for (final event in moves)
              _MoveRow(
                date: format.formatMediumDate(event.createdAt),
                label: event.amount >= 0 ? l10n.jarMoveIn : l10n.jarMoveOut,
                amount: event.amount,
                money: money,
                colors: colors,
              ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final IconData? icon;
  final String label;
  final AppColors colors;

  const _StatusChip({
    required this.icon,
    required this.label,
    required this.colors,
  });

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

class _MoveRow extends StatelessWidget {
  final String date;
  final String label;
  final double amount;
  final String Function(double) money;
  final AppColors colors;

  const _MoveRow({
    required this.date,
    required this.label,
    required this.amount,
    required this.money,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final sign = amount >= 0 ? '+' : '−';
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.divider)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 92,
            child: Text(
              date,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: colors.text2,
              ),
            ),
          ),
          Expanded(
            child: Text(label, style: TextStyle(color: colors.text)),
          ),
          Text(
            '$sign${money(amount.abs())}',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: amount >= 0 ? colors.moneyKeptText : colors.moneyOutText,
            ),
          ),
        ],
      ),
    );
  }
}

/// A balance at a moment: a move's date, or now for the current balance.
typedef _JarPoint = ({DateTime at, double value});

/// Saved-so-far as a solid line, the projected climb as a dotted line, and the
/// goal as a dashed rule across the top of the jar's range.
class _JarHistoryPainter extends CustomPainter {
  final List<_JarPoint> history;
  final DateTime now;
  final double current;
  final double goal;
  final DateTime? filled;
  final Color line;
  final Color goalLine;

  const _JarHistoryPainter({
    required this.history,
    required this.now,
    required this.current,
    required this.goal,
    required this.filled,
    required this.line,
    required this.goalLine,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final ahead = filled != null && filled!.isAfter(now) ? filled : null;
    final first = history.isEmpty ? now : history.first.at;
    var last = ahead ?? now;
    if (!last.isAfter(first)) last = first.add(const Duration(days: 1));
    final span = last.difference(first).inMicroseconds;

    var top = math.max(goal, current);
    for (final p in history) {
      top = math.max(top, p.value);
    }
    if (top <= 0) top = 1;

    Offset at(DateTime t, double v) => Offset(
      size.width * t.difference(first).inMicroseconds / span,
      size.height - size.height * (v / top),
    );

    final solid = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final rule = Paint()
      ..color = goalLine
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final goalY = size.height - size.height * (goal / top);
    _dashed(canvas, Offset(0, goalY), Offset(size.width, goalY), rule, 6, 6);

    if (history.length > 1) {
      final path = Path()
        ..moveTo(
          at(history.first.at, history.first.value).dx,
          at(history.first.at, history.first.value).dy,
        );
      for (final p in history.skip(1)) {
        final o = at(p.at, p.value);
        path.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(path, solid);
    } else {
      canvas.drawCircle(at(now, current), 5, Paint()..color = line);
    }

    if (ahead != null) {
      _dashed(
        canvas,
        at(now, current),
        at(ahead, goal),
        solid..strokeWidth = 3,
        2,
        8,
      );
    }
  }

  void _dashed(
    Canvas canvas,
    Offset a,
    Offset b,
    Paint paint,
    double dash,
    double gap,
  ) {
    final length = (b - a).distance;
    if (length == 0) return;
    final step = (b - a) / length;
    for (var d = 0.0; d < length; d += dash + gap) {
      canvas.drawLine(
        a + step * d,
        a + step * math.min(d + dash, length),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_JarHistoryPainter old) => true;
}
