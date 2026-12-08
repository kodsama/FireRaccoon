import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';

/// Asks for an amount above zero, and at most [max] when given.
Future<double?> showJarAmountDialog(
  BuildContext context, {
  required String title,
  double? max,
}) {
  return showDialog<double>(
    context: context,
    builder: (_) => _JarAmountDialog(title: title, max: max),
  );
}

class _JarAmountDialog extends StatefulWidget {
  final String title;
  final double? max;

  const _JarAmountDialog({required this.title, this.max});

  @override
  State<_JarAmountDialog> createState() => _JarAmountDialogState();
}

class _JarAmountDialogState extends State<_JarAmountDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double? get _value {
    final v = double.tryParse(_controller.text.trim().replaceAll(',', '.'));
    if (v == null || v <= 0) return null;
    final max = widget.max;
    if (max != null && v > max) return null;
    return v;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: l10n.amount),
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) {
          final v = _value;
          if (v != null) Navigator.of(context).pop(v);
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _value == null
              ? null
              : () => Navigator.of(context).pop(_value),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
