import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n_extensions.dart';
import '../models/people_models.dart';
import '../providers/people_providers.dart';
import '../theme/app_theme.dart';

/// Asks for [person]'s password before switching to them. Resolves true once
/// the password verifies and the session has moved to [person].
Future<bool> showPersonPasswordDialog(
  BuildContext context,
  WidgetRef ref,
  Person person,
) async {
  final l10n = context.l10n;
  final controller = TextEditingController();
  var switched = false;
  String? error;

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (context, setState) {
        Future<void> submit() async {
          final verified = await ref
              .read(peopleProvider.notifier)
              .selectPersonWithPassword(person.id, controller.text);
          if (verified == null) {
            setState(() => error = l10n.loginInvalidCredentials);
            return;
          }
          switched = true;
          if (ctx.mounted) Navigator.of(ctx).pop();
        }

        return AlertDialog(
          title: Text(l10n.enterPersonPassword(person.name)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                obscureText: true,
                autofocus: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => submit(),
                decoration: InputDecoration(labelText: l10n.password),
              ),
              if (error != null) ...[
                const SizedBox(height: 12),
                Text(error!, style: TextStyle(color: context.colors.danger)),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(onPressed: submit, child: Text(l10n.login)),
          ],
        );
      },
    ),
  );
  return switched;
}
