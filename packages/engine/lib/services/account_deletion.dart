import '../models/piggy_bank.dart';
import '../models/transaction.dart';
import 'data_export_service.dart';
import 'firefly_api_exception.dart';
import 'firefly_service.dart';
import 'restore_planner.dart';
import 'restore_runner.dart';

/// What Firefly writes by itself for an account, and so again for one that is
/// put back with the same opening balance.
const _ownRows = {'opening balance', 'liability credit'};

/// The account and everything Firefly deletes along with it, for
/// [bringAccountBack].
Future<FireflyDataExport> captureAccount(
  FireflyService api,
  String accountId,
) async {
  final reading = (
    api.getAccount(accountId),
    api.getAccountTransactions(accountId),
    // Firefly leaves these out of the list unless they are asked for.
    api.getAccountTransactions(accountId, type: 'reconciliation'),
    api.getRecurrences(),
    api.getPiggyBanks(),
    api.getAttachments(),
  );
  // Waited for as a list, which fails with what Firefly said rather than with
  // a count of what went wrong.
  await Future.wait([
    reading.$1,
    reading.$2,
    reading.$3,
    reading.$4,
    reading.$5,
    reading.$6,
  ]);
  final (account, listed, corrections, recurrences, piggyBanks, files) =
      await reading.wait;

  final transactions = <String, Transaction>{
    for (final row in [...listed, ...corrections])
      if (!_ownRows.contains(row.type)) row.id: row,
  };
  // The list of one account holds only the lines that touch it.
  final partial = [
    for (final row in transactions.values)
      if (row.mayMissLegs) row.id,
  ];
  for (var i = 0; i < partial.length; i += 5) {
    for (final whole in await Future.wait(
      partial.skip(i).take(5).map(api.getTransaction),
    )) {
      transactions[whole.id] = whole;
    }
  }

  final owners = {
    'accounts/$accountId',
    for (final row in transactions.values)
      for (final leg in row.resolvedSplits())
        if (_touches(leg, accountId)) 'journals/${leg.journalId}',
  };
  return FireflyDataExport(
    takenAt: DateTime.now(),
    accounts: [account],
    transactions: [...transactions.values],
    budgets: const [],
    categories: const [],
    tags: const [],
    bills: const [],
    piggyBanks: [
      for (final piggy in piggyBanks)
        if (piggy.accounts.any((link) => link.accountId == accountId)) piggy,
    ],
    recurrences: [
      for (final rule in recurrences)
        if (rule.transactions.any(
          (line) =>
              line.sourceId == accountId || line.destinationId == accountId,
        ))
          rule,
    ],
    currencies: const [],
    attachments: [
      for (final file in files)
        if (owners.contains(attachmentOwner(file.toRow()))) file,
    ],
  );
}

bool _touches(Transaction leg, String accountId) =>
    leg.sourceId == accountId || leg.destinationId == accountId;

/// How far [bringAccountBack] got.
class AccountComeback {
  const AccountComeback({
    required this.remapped,
    required this.left,
    required this.errors,
  });

  /// What each row put back is called now, by type and then by the id it had.
  final Map<String, Map<String, String>> remapped;

  /// The rows still missing, as `type/id`, for another try.
  final Set<String> left;
  final List<String> errors;
}

/// Puts back what [captureAccount] found, given as the rows of its JSON.
///
/// [remapped] says what rows of the capture are called now where that changed
/// since. [only] narrows it to what an earlier try left over. Throws when the
/// account itself is refused, since nothing else can go anywhere without it.
Future<AccountComeback> bringAccountBack(
  FireflyService api,
  Map<String, Object?> rows, {
  Future<List<int>?> Function(String name)? readFile,
  Map<String, Map<String, String>> remapped = const {},
  Set<String>? only,
}) async {
  final runner = RestoreRunner(api, readFile: readFile, remapped: remapped);
  final left = <String>{};
  final errors = <String>[];

  Iterable<Map<String, Object?>> missing(String type) => [
    for (final row in rows[type] as List? ?? const [])
      if (row is Map && (only?.contains('$type/${row['id']}') ?? true))
        row.cast<String, Object?>(),
  ];
  void failed(String type, Object? id, Object error) {
    left.add('$type/$id');
    errors.add('$error');
  }

  Future<void> put(String type, Iterable<RestoreStep> steps) async {
    final outcomes = await runner.apply(
      RestorePlan(steps: [...steps], unrestorable: const []),
    );
    for (final outcome in outcomes) {
      if (!outcome.applied) failed(type, outcome.step.id, outcome.error!);
    }
  }

  RestoreStep create(String type, Map<String, Object?> row) => RestoreStep(
    type: type,
    action: RestoreAction.create,
    id: '${row['id']}',
    label: '${row['name'] ?? row['title'] ?? ''}',
    row: row,
  );

  await put('accounts', [
    for (final row in missing('accounts')) create('accounts', row),
  ]);
  if (left.isNotEmpty) throw StateError(errors.first);

  await put('recurrences', [
    for (final row in missing('recurrences')) create('recurrences', row),
  ]);

  final accountIds = {
    for (final row in rows['accounts'] as List? ?? const [])
      if (row is Map) '${row['id']}',
  };
  for (final row in missing('transactions')) {
    try {
      await put('transactions', [
        await _survivor(api, row, accountIds, runner.remappedIds) ??
            create('transactions', row),
      ]);
    } on Object catch (error) {
      failed('transactions', row['id'], error);
    }
  }

  await put('attachments', [
    for (final row in missing('attachments')) create('attachments', row),
  ]);

  // Last, since a transaction filed under a piggy bank moves money in it.
  final savings = missing('piggy_banks');
  if (savings.isNotEmpty) {
    try {
      final live = {
        for (final piggy in await api.getPiggyBanks()) piggy.id: piggy,
      };
      for (final row in savings) {
        final now =
            live[runner.remappedIds['piggy_banks']?['${row['id']}'] ??
                '${row['id']}'];
        if (now == null) {
          await put('piggy_banks', [create('piggy_banks', row)]);
          continue;
        }
        try {
          await api.updatePiggyBank(
            now.id,
            _linkedAgain(now, row, accountIds, runner.remappedIds),
          );
        } on Object catch (error) {
          failed('piggy_banks', row['id'], error);
        }
      }
    } on Object catch (error) {
      for (final row in savings) {
        failed('piggy_banks', row['id'], error);
      }
    }
  }

  return AccountComeback(
    remapped: runner.remappedIds,
    left: left,
    errors: errors,
  );
}

/// The step that adds the lost lines of [row] to what is left of it, or null
/// when none of it is. Firefly deletes the lines of a split that touch the
/// account and keeps the others.
Future<RestoreStep?> _survivor(
  FireflyService api,
  Map<String, Object?> row,
  Set<String> accountIds,
  Map<String, Map<String, String>> remapped,
) async {
  bool lost(Object? leg) =>
      leg is Map &&
      (accountIds.contains('${leg['source_id']}') ||
          accountIds.contains('${leg['destination_id']}'));
  final legs = row['splits'] as List? ?? const [];
  if (legs.every(lost)) return null;
  final id = remapped['transactions']?['${row['id']}'] ?? '${row['id']}';
  final Transaction live;
  try {
    live = await api.getTransaction(id);
  } on FireflyApiException catch (error) {
    if (error.statusCode == 404) return null;
    rethrow;
  }
  // An earlier try can have written the lines and failed after that. Added once
  // more, the same money would be in the ledger twice.
  final liveIds = {for (final leg in live.resolvedSplits()) leg.journalId};
  final back = {
    for (final leg in legs.where(lost))
      if (remapped['journals']?['${(leg as Map)['journal_id']}'] case final now?
          when liveIds.contains(now))
        now: leg,
  };
  return RestoreStep(
    type: 'transactions',
    action: RestoreAction.update,
    id: id,
    label: '${row['group_title'] ?? ''}',
    row: {
      ...row,
      'splits': [
        for (final leg in transactionRow(live)['splits']! as List)
          if (back['${(leg as Map)['journal_id']}'] case final kept?)
            {...kept, 'journal_id': leg['journal_id']}
          else
            leg,
        for (final leg in legs.where(lost))
          if (!back.containsValue(leg)) leg,
      ],
    },
  );
}

/// [live] with the accounts [row] names back on it, holding what they held.
PiggyBankInput _linkedAgain(
  PiggyBank live,
  Map<String, Object?> row,
  Set<String> accountIds,
  Map<String, Map<String, String>> remapped,
) {
  final held = {
    for (final link in live.accounts) link.accountId: link.currentAmount,
  };
  for (final link in row['accounts'] as List? ?? const []) {
    final id = link is Map ? '${link['account_id']}' : '';
    if (!accountIds.contains(id)) continue;
    held[remapped['accounts']?[id] ?? id] =
        ((link as Map)['current_amount'] as num?)?.toDouble() ?? 0;
  }
  return PiggyBankInput(
    name: live.name,
    targetAmount: live.targetAmount,
    currencyCode: live.currencyCode,
    accountIds: [...held.keys],
    currentAmounts: held,
    startDate: live.startDate,
    targetDate: live.targetDate,
    notes: live.notes,
    objectGroupTitle: live.objectGroupTitle,
  );
}
