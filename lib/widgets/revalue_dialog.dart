import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/app_feedback.dart';

import '../l10n/l10n_extensions.dart';
import '../providers/data_providers.dart';
import '../providers/firefly_data_refresh.dart';

/// Asks for a new value for an investment or property account. Resolves to the
/// amount typed, or null when cancelled or when the text is not a number.
Future<double?> showValueDialog({
  required BuildContext context,
  required String title,
  required double current,
}) {
  return showDialog<double>(
    context: context,
    builder: (ctx) => _ValueDialog(title: title, current: current),
  );
}

class _ValueDialog extends StatefulWidget {
  const _ValueDialog({required this.title, required this.current});

  final String title;
  final double current;

  @override
  State<_ValueDialog> createState() => _ValueDialogState();
}

class _ValueDialogState extends State<_ValueDialog> {
  late final TextEditingController _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.current.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = parseBalanceAmount(_controller.text);
    if (value == null) {
      setState(() => _error = context.l10n.balanceCheckInvalidAmount);
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(
          decimal: true,
          signed: true,
        ),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9,.\- ]')),
        ],
        decoration: InputDecoration(
          labelText: l10n.investmentNewValue,
          errorText: _error,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.save)),
      ],
    );
  }
}

/// Asks before anything is posted to the ledger. Resolves true only on confirm.
Future<bool> confirmRevaluation({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(ctx.l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// Writes the change from [account]'s balance to [target] and refreshes what
/// reads balances. Says so in a snackbar, since the caller may already be
/// gone by the time the write returns.
Future<void> postRevaluation({
  required BuildContext context,
  required WidgetRef ref,
  required Account account,
  required double target,
}) async {
  final api = ref.read(apiServiceProvider);
  final l10n = context.l10n;
  if (api == null) return;
  final written = await RevaluationService(api)
      .store(account: account, target: target, date: clock.now());
  if (!context.mounted) return;
  await refreshFireflyData(ProviderScope.containerOf(context));
  if (!context.mounted) return;
  showInfoToast(
    context,
    written == null
        ? l10n.investmentAlreadyAtValue
        : l10n.investmentValueUpdated,
  );
}
