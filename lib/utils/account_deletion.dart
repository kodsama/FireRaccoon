import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/data_providers.dart';
import '../providers/firefly_data_refresh.dart';
import '../providers/undo_history_provider.dart';
import 'deletion_payload.dart';

/// Deletes an account and records what it takes to bring it back, with the
/// transactions, rules and files Firefly deletes along with it.
///
/// Takes the container, which outlives the screen: leaving mid-request still
/// records the undo.
Future<void> deleteAccountWithUndo(
  ProviderContainer container,
  Account account, {
  required String title,
  required String details,
}) async {
  final service = container.read(apiServiceProvider);
  if (service == null) return;
  final undoPayload = await accountDeletionPayload(service, account.id);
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
}
