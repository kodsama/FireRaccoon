import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../l10n/l10n_extensions.dart';
import '../providers/data_providers.dart';
import '../providers/firefly_data_refresh.dart';
import '../providers/undo_history_provider.dart';
import '../widgets/confirmation_dialog.dart';
import 'deletion_payload.dart';

/// Deletes an account and records what it takes to bring it back, with the
/// transactions, rules and files Firefly deletes along with it.
///
/// Takes the container, which outlives the screen: leaving mid-request still
/// records the undo.
///
/// Asks [accept] first when some of it is too much to keep, with what that is.
/// Answers whether the account was deleted.
Future<bool> deleteAccountWithUndo(
  ProviderContainer container,
  Account account, {
  required String title,
  required String details,
  required Future<bool> Function(String message) accept,
}) async {
  final service = container.read(apiServiceProvider);
  if (service == null) throw StateError(container.l10n.undoNotConnected);
  final undoPayload = await accountDeletionPayload(service, account.id);
  final loss = deletionLoss(undoPayload, container.l10n);
  if (loss != null && !await accept(loss)) return false;
  await service.deleteAccount(account.id);
  container
      .read(undoHistoryProvider.notifier)
      .record(
        title: title,
        details: details,
        type: UndoActionType.accountDelete,
        undoPayload: undoPayload,
        redoPayload: {'accountId': account.id},
      );
  refreshFireflyData(container).ignore();
  return true;
}

/// What the history could not bring back of the deletion [payload] is for.
String? deletionLoss(Map<String, Object?> payload, AppLocalizations l10n) {
  if (payload['rowsLeftOut'] case final int rows) {
    return l10n.deletionLosesRows(rows);
  }
  final files = filesLeftOut(payload);
  return files.isEmpty ? null : l10n.deletionLosesFiles(files.join(', '));
}

/// Asks whether to delete all the same. Nobody left to ask counts as no.
Future<bool> Function(String message) askToLose(BuildContext context) =>
    (message) async =>
        context.mounted &&
        await showConfirmationDialog(
              context: context,
              title: context.l10n.deletionLosesTitle,
              message: message,
              confirmLabel: context.l10n.delete,
            ) ==
            true;
