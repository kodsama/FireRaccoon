import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../l10n/l10n_extensions.dart';
import '../providers/data_providers.dart';
import '../providers/undo_history_provider.dart';
import '../providers/transaction_list_refresh.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/app_feedback.dart';
import '../utils/file_type_groups.dart';
import '../utils/locale_formatting.dart';
import '../utils/xlsx_table.dart';
import 'transaction_entity_card.dart';

/// Opens the statement import for [account], or for whichever account the
/// export names when [account] is null. Resolves true once lines were written.
Future<bool?> showStatementImportDialog({
  required BuildContext context,
  Account? account,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => _StatementImportDialog(initialAccount: account),
  );
}

/// Days before the first line the history reaches, so the payment a line
/// resembles is found even when it was a year ago.
const _historyLookback = Duration(days: 370);

/// Days after the last line, the widest window the matcher pairs across.
const _historyLookahead = Duration(days: 7);

class _Review {
  const _Review({required this.lines, required this.skipped});

  final List<StatementImportLine> lines;

  /// Lines left out of the review: pending, another currency, or with an
  /// amount the export does not settle.
  final int skipped;

  Iterable<StatementImportLine> get fresh =>
      lines.where((line) => !line.alreadyInFirefly);

  int get existing => lines.length - fresh.length;
}

class _StatementImportDialog extends ConsumerStatefulWidget {
  const _StatementImportDialog({this.initialAccount});

  final Account? initialAccount;

  @override
  ConsumerState<_StatementImportDialog> createState() =>
      _StatementImportDialogState();
}

class _StatementImportDialogState
    extends ConsumerState<_StatementImportDialog> {
  String? _fileName;
  List<List<String>>? _table;
  BankExport? _export;
  bool _unrecognised = false;

  Account? _account;
  Future<_Review>? _review;

  /// Row ids of the new lines the person unticked. Every new line starts
  /// ticked, so only the exceptions are kept.
  Set<String> _unticked = {};
  bool _adding = false;

  bool _isTicked(StatementImportLine line) =>
      !line.alreadyInFirefly && !_unticked.contains(line.row.rowId);

  @override
  void initState() {
    super.initState();
    _account = widget.initialAccount;
    if (_account != null) _reloadReview();
  }

  Future<void> _chooseFile() async {
    final file = await openFile(
      acceptedTypeGroups: [bankExportFiles(context.l10n)],
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    final isWorkbook = file.name.toLowerCase().endsWith('.xlsx');
    final List<List<String>> table;
    try {
      table = isWorkbook
          ? readXlsxTable(bytes)
          : parseDelimitedTable(utf8.decode(bytes, allowMalformed: true));
    } on FormatException {
      _setFile(file.name, null, null);
      return;
    }
    final export = readBankExport(table);
    _setFile(file.name, table, export);
    if (export == null) return;

    final accounts = await ref.read(accountsProvider.future);
    final preselected = preselectStatementAccount(
      accounts: accounts,
      fileName: file.name,
      accountDigits: export.accountDigits,
    );
    if (!mounted) return;
    setState(() => _account = preselected ?? _account);
    _reloadReview();
  }

  void _setFile(String name, List<List<String>>? table, BankExport? export) {
    if (!mounted) return;
    setState(() {
      _fileName = name;
      _table = table;
      _export = export;
      _unrecognised = export == null;
      _review = null;
      _unticked = {};
    });
  }

  void _pickAccount(Account account) {
    setState(() => _account = account);
    _reloadReview();
  }

  void _reloadReview() {
    final account = _account;
    final table = _table;
    if (account == null || table == null) return;
    final export = readBankExport(table, currencyCode: account.currencyCode);
    if (export == null) return;
    setState(() {
      _export = export;
      _review = _loadReview(account, export);
      _unticked = {};
    });
  }

  Future<_Review> _loadReview(Account account, BankExport export) async {
    final parsed = parseStatementRows(
      rows: export.rows,
      amountFormat: export.grammar,
    );
    final statement = switch (parsed) {
      StatementParsed() => parsed,
      StatementParseFailure(:final message) => throw FormatException(message),
    };
    final rows = statement.rows;
    final skipped = export.skipped + statement.needsInput.length;
    if (rows.isEmpty) return _Review(lines: const [], skipped: skipped);

    final service = ref.read(apiServiceProvider);
    if (service == null) throw const FireflyNotConnectedException();
    final first = rows.map((row) => row.date).reduce(_earlier);
    final last = rows.map((row) => row.date).reduce(_later);
    final history = await service.getAccountTransactions(
      account.id,
      start: first.subtract(_historyLookback),
      end: last.add(_historyLookahead),
    );
    final lines = planStatementImport(
      accountId: account.id,
      currencyCode: account.currencyCode,
      rows: rows,
      history: history,
    );
    return _Review(lines: lines, skipped: skipped);
  }

  Future<void> _addNew(Account account, _Review review) async {
    final service = ref.read(apiServiceProvider);
    final l10n = context.l10n;
    if (service == null) return;
    final chosen = [
      for (final line in review.fresh)
        if (_isTicked(line)) line,
    ];

    setState(() => _adding = true);
    // Held here because the dialog can be gone before the last row is saved.
    final container = ref.container;
    final added = <Transaction>[];
    String? failure;
    for (final line in chosen) {
      try {
        final created = await service.createTransaction(
          newTransactionForStatementRow(
            row: line.row,
            account: account,
            suggestion: line.suggestion,
          ),
        );
        container
            .read(undoHistoryProvider.notifier)
            .record(
              title: container.l10n.undoActionTypeTransactionCreate,
              details: container.l10n.historyDetailTransactionCreated(
                created.description,
              ),
              type: UndoActionType.transactionCreate,
              undoPayload: {'transactionId': created.id},
              redoPayload: transactionUndoPayload(created),
            );
        added.add(created);
      } catch (error) {
        failure = readableError(error);
        break;
      }
    }

    if (added.isNotEmpty) {
      await refreshTransactionListsIn(container, null, upserts: added);
    }
    if (!mounted) return;
    setState(() => _adding = false);
    if (failure != null) {
      reportError(
        context,
        l10n.importStatementStopped(added.length, failure),
        error: failure,
      );
    } else {
      showInfoToast(context, l10n.importStatementAdded(added.length));
    }
    if (added.isNotEmpty) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final accounts = ref.watch(accountsProvider).value ?? const <Account>[];
    final candidates = [
      for (final account in accounts)
        if (account.type == 'asset' || account.type == 'liability') account,
    ];

    return Dialog(
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860, maxHeight: 780),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: colors.accent.acc.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      LucideIcons.fileUp,
                      color: colors.accent.acc,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      l10n.importStatement,
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (_fileName != null)
                    Flexible(
                      child: Text(
                        _fileName!,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: colors.text3, fontSize: 12),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: _chooseFile,
                icon: const Icon(LucideIcons.folderOpen, size: 16),
                label: Text(l10n.importStatementChooseFile),
              ),
              if (_unrecognised) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.importStatementNotRecognised,
                  style: TextStyle(color: colors.danger, fontSize: 13),
                ),
              ],
              if (_export != null) ...[
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  key: ValueKey('account-${_account?.id}'),
                  initialValue: _account?.id,
                  decoration: InputDecoration(
                    labelText: l10n.importStatementAccount,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: [
                    for (final account in candidates)
                      DropdownMenuItem(
                        value: account.id,
                        child: Text(account.name),
                      ),
                  ],
                  onChanged: (id) {
                    final picked = candidates.where((a) => a.id == id);
                    if (picked.isNotEmpty) _pickAccount(picked.first);
                  },
                ),
              ],
              const SizedBox(height: 16),
              Flexible(child: _body(l10n, colors)),
              const SizedBox(height: 16),
              _footer(l10n),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(AppLocalizations l10n, AppColors colors) {
    final review = _review;
    if (review == null) return const SizedBox.shrink();
    return FutureBuilder<_Review>(
      future: review,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Text(
            readableError(snapshot.error!),
            style: TextStyle(color: colors.danger),
          );
        }
        return _reviewList(snapshot.requireData, l10n, colors);
      },
    );
  }

  Widget _reviewList(_Review review, AppLocalizations l10n, AppColors colors) {
    final account = _account!;
    final format = ref.watch(localeFormattingProvider);
    final lines = review.lines;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.importStatementCounts(review.existing, review.fresh.length),
          style: TextStyle(color: colors.text3, fontSize: 13),
        ),
        if (review.skipped > 0) ...[
          const SizedBox(height: 4),
          Text(
            l10n.importStatementSkipped(review.skipped),
            style: TextStyle(color: colors.text3, fontSize: 12),
          ),
        ],
        const SizedBox(height: 12),
        if (lines.isEmpty)
          Text(l10n.importStatementNothingNew)
        else
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: lines.length,
              separatorBuilder: (_, _) => Divider(color: colors.border),
              itemBuilder: (context, index) {
                final line = lines[index];
                return _ReviewRow(
                  line: line,
                  account: account,
                  format: format,
                  ticked: _isTicked(line),
                  busy: _adding,
                  onToggle: (value) => setState(() {
                    final id = line.row.rowId;
                    if (value) {
                      _unticked.remove(id);
                    } else {
                      _unticked.add(id);
                    }
                  }),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _footer(AppLocalizations l10n) {
    final colors = context.colors;
    final review = _review;
    final account = _account;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton(
          onPressed: _adding ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        const SizedBox(width: 8),
        FutureBuilder<_Review>(
          future: review,
          builder: (context, snapshot) {
            final loaded = snapshot.data;
            final count = loaded == null
                ? 0
                : loaded.fresh.where(_isTicked).length;
            final enabled = !_adding && account != null && count > 0;
            return ElevatedButton(
              onPressed: enabled ? () => _addNew(account, loaded!) : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.accent.acc,
                foregroundColor: Colors.white,
              ),
              child: _adding
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(l10n.importStatementAddNew(count)),
            );
          },
        ),
      ],
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({
    required this.line,
    required this.account,
    required this.format,
    required this.ticked,
    required this.busy,
    required this.onToggle,
  });

  final StatementImportLine line;
  final Account account;
  final LocaleFormatting format;
  final bool ticked;
  final bool busy;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final row = line.row;
    final suggestion = line.suggestion;
    final fresh = !line.alreadyInFirefly;
    final subtitle = !fresh
        ? null
        : suggestion == null
        ? l10n.importStatementNoSuggestion
        : l10n.importStatementLikePayee(
            suggestion.destinationName.isNotEmpty
                ? suggestion.destinationName
                : suggestion.sourceName,
          );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: fresh
                ? Checkbox(
                    value: ticked,
                    onChanged: busy
                        ? null
                        : (value) => onToggle(value ?? false),
                  )
                : null,
          ),
          SizedBox(
            width: 84,
            child: Text(
              format.formatMediumDate(row.date),
              style: TextStyle(color: colors.text3, fontSize: 13),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (row.text ?? '').isEmpty ? '-' : row.text!,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: colors.text, fontSize: 14),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: colors.text3, fontSize: 12),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            format.formatSignedMoney(row.amount, account.currencySymbol),
            style: TextStyle(color: colors.text, fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 140,
            child: Text(
              fresh
                  ? l10n.importStatementNew
                  : l10n.importStatementAlreadyInFirefly,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: fresh ? colors.accent.acc : colors.text3,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

DateTime _earlier(DateTime a, DateTime b) => a.isBefore(b) ? a : b;

DateTime _later(DateTime a, DateTime b) => a.isAfter(b) ? a : b;
