import 'dart:convert';
import 'dart:math' show min;

import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:http/http.dart' as http;

/// Whether a response is a Cosmos Cloud route turning the caller away to sign
/// in.
///
/// Recognised by the two paths Cosmos itself builds, matched on the path rather
/// than anywhere in the string, and the OpenID form must carry the
/// auto-provisioned `__route_` client. This decides whether an agent is told to
/// sign in or told the server is down, so a substring match would send it after
/// the wrong thing.
bool isProxyLoginRedirect(int statusCode, Map<String, String> headers) {
  if (statusCode < 300 || statusCode >= 400) return false;
  final location = headers['location'] ?? headers['Location'] ?? '';
  if (location.isEmpty) return false;
  final target = Uri.tryParse(location);
  if (target == null) return false;
  if (target.path == '/cosmos-ui/login') return true;
  if (target.path != '/cosmos-ui/openid') return false;
  return (target.queryParameters['client_id'] ?? '').startsWith('__route_');
}

/// Adds the reverse-proxy session to every request bound for the target.
http.Client _proxyClient(http.Client? inner, FireflyTarget target) {
  final base = inner ?? http.Client();
  final cookie = target.proxyCookie;
  if (cookie == null || cookie.isEmpty) return base;
  return _CookieClient(base, cookie);
}

class _CookieClient extends http.BaseClient {
  _CookieClient(this._inner, this._cookie);

  final http.Client _inner;
  final String _cookie;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    final existing = request.headers['Cookie'] ?? request.headers['cookie'];
    request.headers['Cookie'] = existing == null || existing.isEmpty
        ? _cookie
        : '$existing; $_cookie';
    return _inner.send(request);
  }

  @override
  void close() => _inner.close();
}

/// One MCP tool: name, description, JSON Schema, and executor.
class McpTool {
  const McpTool({
    required this.name,
    required this.description,
    required this.inputSchema,
    required this.run,
    this.writes = false,
  });

  final String name;
  final String description;
  final Map<String, Object?> inputSchema;
  final Future<Map<String, Object?>> Function(Map<String, Object?> args) run;

  /// Mutates Firefly data, so it needs an agent key bound to a person who can
  /// write. Viewer keys get these listed but refused.
  final bool writes;
}

const _mcpVersion = '1.0.0';

/// Tools gated on write access, named here so `get_capabilities` can advertise
/// the gate without an agent having to probe for it.
const List<String> _writeToolNames = [
  'set_primary_currency',
  'set_transaction_reconciled',
  'store_reconciliation',
  'create_transaction',
  'update_transaction',
  'duplicate_transaction',
  'delete_transaction',
  'update_account',
  'update_budget',
  'delete_budget',
  'create_category',
  'update_category',
  'delete_category',
  'create_tag',
  'update_tag',
  'delete_tag',
  'merge_tags',
  'create_account',
  'delete_account',
  'create_budget',
  'create_budget_limit',
  'update_budget_limit',
  'delete_budget_limit',
  'create_bill',
  'update_bill',
  'delete_bill',
  'create_piggy_bank',
  'update_piggy_bank',
  'delete_piggy_bank',
  'create_recurrence',
  'update_recurrence',
  'delete_recurrence',
  'create_liability',
  'create_backup',
  'delete_backup',
  'delete_backups',
  'restore_backup',
];

/// The transaction types find_incomplete_transactions can be asked about.
const kIncompleteTypes = ['withdrawal', 'deposit', 'transfer'];

List<String> _strList(Object? value) =>
    value is List ? value.map((e) => '$e').toList() : const [];

/// [args] as [schema] asks for them, or what is wrong with them.
///
/// An id written as a number is meant as the id. Anything else of the wrong
/// kind is refused by name: a tag given as text rather than a list was dropped
/// and the row reported as stored.
({Map<String, Object?> args, String? error}) _asDeclared(
  Map<String, Object?> args,
  Map<String, Object?> schema,
) {
  final properties = schema['properties'];
  if (properties is! Map) return (args: args, error: null);
  final checked = {...args};
  for (final MapEntry(:key, :value) in args.entries) {
    final declared = properties[key];
    if (value == null || declared is! Map) continue;
    final (fits, wanted) = switch (declared['type']) {
      'string' => (value is String || value is num, 'text'),
      'array' => (value is List, 'a list'),
      'boolean' => (value is bool, 'true or false'),
      'integer' || 'number' => (value is num, 'a number'),
      'object' => (value is Map, 'an object'),
      _ => (true, ''),
    };
    if (!fits) return (args: args, error: '$key must be $wanted');
    if (declared['type'] == 'string' && value is num) checked[key] = '$value';
  }
  return (args: checked, error: null);
}

Map<String, Object?> _movementJson(CashMovement movement) => {
  'date': _dateOnly(movement.date),
  'description': movement.description,
  'amount': movement.amount,
  'source': movement.source.name,
  'balance_after': movement.balanceAfter,
};

/// A top-up as an agent reads it: how much, by when, and why.
Map<String, Object?> _topUpJson(TopUpNeed need) => {
  'account_id': need.forecast.accountId,
  'name': need.forecast.accountName,
  'currency': need.forecast.currencySymbol,
  'amount': need.amount,
  'before': _dateOnly(need.shortOn),
  'low_balance': need.forecast.lowBalance,
  'low_date': _dateOnly(need.forecast.lowDate),
  'causes': [for (final movement in need.causes) _movementJson(movement)],
  'next_inflow': switch (need.nextInflow) {
    final inflow? => _movementJson(inflow),
    null => null,
  },
};

Map<String, Object?> _badInput(String message) => {
  'ok': false,
  'code': 'bad_input',
  'error': message,
};

/// Answer for a tool that needed Firefly and had no server to ask.
///
/// Distinct from a tool failure on purpose. An agent that reads `tool_error`
/// with a socket message underneath tends to retry, or to tell the person their
/// data is corrupt; `not_connected` says the one true thing, which is that
/// nobody has connected a server yet.
Map<String, Object?> _notConnected(FireflyNotConnectedException error) => {
  'ok': false,
  'code': 'not_connected',
  'connected': false,
  'error': '$error',
  'remedy':
      'Connect a Firefly III server in FireRaccoon Settings, or start the '
      'server with FIRERACCOON_URL and FIRERACCOON_API_KEY.',
};

/// Answer for a Firefly server that is configured but did not answer.
///
/// A write that got no answer may have been stored all the same. An agent told
/// only that the server was not reached sends it again, and the row is there
/// twice.
Map<String, Object?> _unreachable(
  FireflyApiException error,
  String url, {
  required bool wrote,
}) => {
  'ok': false,
  'code': 'backend_unreachable',
  'connected': false,
  'backend_url': url,
  'error': '$error',
  'remedy':
      'FireRaccoon knows where Firefly III is but could not reach it. Check '
      'the server is running and the URL resolves from this machine.'
      '${wrote ? ' The change may still have been stored: look it up before '
                'sending it again.' : ''}',
};

/// Answer for a Firefly server that answered by refusing the credential.
Map<String, Object?> _unauthorized(FireflyApiException error, String url) => {
  'ok': false,
  'code': 'backend_unauthorized',
  'connected': true,
  'backend_url': url,
  'error': '$error',
  'remedy':
      'Firefly III answered but rejected the token. Reissue the personal '
      'access token and reconnect in FireRaccoon Settings.',
};

Map<String, Object?> _notFound(String message) => {
  'ok': false,
  'code': 'not_found',
  'error': message,
};

/// Answer for a backup tool on a connection with nowhere to keep backups.
///
/// Refused rather than hidden: an agent that cannot find `create_backup` in the
/// catalog concludes backups are not a thing FireRaccoon does, and goes on to
/// change the ledger without one.
/// Answer for a sealed backup nobody supplied the password for.
Map<String, Object?> _sealed(BackupPasswordException error) => {
  'ok': false,
  'code': 'password_required',
  'error': '$error',
};

/// A manifest as a tool reports it: its own fields, with the id left to
/// `backup_id` beside them.
///
/// `list_backups` keeps whole manifests in its rows, since a list of them
/// cannot be flattened, and that is the one place `id` stays.
Map<String, Object?> _manifestFields(BackupManifest manifest) =>
    manifest.toJson()..remove('id');

Map<String, Object?> _backupsUnavailable() => {
  'ok': false,
  'code': 'unavailable',
  'error':
      'This connection has nowhere to keep backups. The desktop app stores them '
      'beside its own data and a server stores them in DATA_DIR; a client '
      'reaching Firefly directly has neither.',
};

/// Fields `update_account` forwards, in the order it reports them back. Named
/// once so the at-least-one guard and the `updated_fields` report cannot drift.
const List<String> _accountUpdateFields = [
  'name',
  'type',
  'iban',
  'bic',
  'account_number',
  'notes',
  'active',
  'account_role',
  'currency_code',
  'liability_type',
  'liability_direction',
  'include_net_worth',
  'opening_balance',
  'opening_balance_date',
  'virtual_balance',
  'interest',
  'interest_period',
];

Map<String, Object?> _decodeBody(String body) {
  try {
    final decoded = jsonDecode(body);
    return decoded is Map ? decoded.cast<String, Object?>() : const {};
  } on FormatException {
    return const {};
  }
}

/// What Firefly III says about itself. The `data` envelope is what the API
/// returns; the flat form is what a proxy in front of it sometimes hands back.
///
/// Every field here is read with a type test rather than a cast. This runs
/// inside the status probe, which is the one call that has to keep answering
/// while everything else is going wrong, so an unexpected shape has to narrow
/// what it reports rather than throw.
Map<String, Object?> _aboutJson(String body) {
  final decoded = _decodeBody(body);
  final data = decoded['data'] is Map
      ? (decoded['data']! as Map).cast<String, Object?>()
      : decoded;
  return {
    'firefly_version': data['version'],
    'firefly_api_version': data['api_version'],
    'firefly_os': data['os'],
  };
}

Map<String, Object?>? _currentUserJson(http.Response? response) {
  if (response == null || response.statusCode != 200) return null;
  final data = _decodeBody(response.body)['data'];
  if (data is! Map) return null;
  final attributes = data['attributes'];
  if (data['id'] is! String || attributes is! Map) return null;
  final user = FireflyUser.fromJson(data.cast<String, dynamic>());
  return {'id': user.id, 'email': user.email, 'display_name': user.displayName};
}

/// How many users the Firefly instance holds, or null where this token may not
/// ask. `/api/v1/users` is owner-only, and a viewer being refused it says
/// nothing about the connection.
int? _userCount(http.Response? response) {
  if (response == null || response.statusCode != 200) return null;
  final decoded = _decodeBody(response.body);
  final meta = decoded['meta'];
  final pagination = meta is Map ? meta['pagination'] : null;
  final total = pagination is Map ? pagination['total'] : null;
  if (total is num) return total.toInt();
  final data = decoded['data'];
  return data is List ? data.length : null;
}

Map<String, Object?> _accountJson(Account account) => {
  'id': account.id,
  'name': account.name,
  'type': account.type,
  'role': account.role,
  'current_balance': account.currentBalance,
  'currency_symbol': account.currencySymbol,
  'currency_code': account.currencyCode,
  'active': account.active,
  // find_account matches on these and update_account sets them, so leaving
  // them out meant an identifier could be written and matched but never read
  // back, and the only way to tell whether one was set at all was the
  // has_account_number flag on a search result.
  'account_number': account.accountNumber,
  'iban': account.iban,
  // A liability's own terms. update_account writes all four and
  // export_firefly_data carries them, but reading one account did not, so
  // every liability read as one nobody had configured: the obvious answer was
  // to set the fields, which answered ok and changed nothing because nothing
  // was wrong. Checking how a liability stands took a whole-ledger export.
  'liability_type': account.liabilityType,
  'liability_direction': account.liabilityDirection,
  'opening_balance': account.openingBalance,
  'opening_balance_date': account.openingBalanceDate == null
      ? null
      : _dateOnly(account.openingBalanceDate!),
};

/// One leg of a split group, in the shape the write tools accept back.
///
/// Deliberately mirrors an entry of the `splits` argument, so a caller can read
/// a group and hand the same legs to `create_transaction` unchanged.
Map<String, Object?> _transactionSplitJson(Transaction split) => {
  'journal_id': split.journalId,
  'type': split.type,
  'amount': split.amount,
  'description': split.description,
  'source_id': split.sourceId,
  'source_name': split.sourceName,
  'destination_id': split.destinationId,
  'destination_name': split.destinationName,
  'category_id': split.categoryId,
  'category_name': split.categoryName,
  'budget_id': split.budgetId,
  'bill_id': split.billId,
  'tags': split.tags,
  'notes': split.notes,
  'reconciled': split.reconciled,
};

/// [withSplits] adds the legs of a split group.
///
/// On a group, `amount` is the total while the other top-level fields belong to
/// the first leg, so a three-leg mortgage otherwise reads as one payment of the
/// whole amount described as its amortisation line. Listings stay lean and say
/// only how many legs there are; a caller that means to copy one fetches it.
Map<String, Object?> _transactionJson(
  Transaction transaction, {
  bool withSplits = false,
}) {
  // What a card payback settles, read from the link note each of its legs
  // carries. Only a payback has any, so the key is left off everything else.
  final settles = paybackSettledIds(transaction);
  return {
    'id': transaction.id,
    // One leg of a split is only addressable by its journal id; the group id
    // reaches the whole group. match_statement reports a leg, so a caller acting
    // on its output needs the id that identifies one.
    'journal_id': transaction.journalId,
    'type': transaction.type,
    'date': _dateOnly(transaction.date),
    'amount': transaction.totalAmount,
    // A group's title, not whichever leg Firefly happened to return first.
    // The order is not stable between reads, so this changed on its own and
    // looked briefly as though a write had corrupted the row. The legs carry
    // their own descriptions in `splits`.
    'description': transaction.isSplitGroup
        ? (transaction.groupTitle ?? transaction.description)
        : transaction.description,
    'group_title': transaction.groupTitle,
    'source_id': transaction.sourceId,
    'source_name': transaction.sourceName,
    'destination_id': transaction.destinationId,
    'destination_name': transaction.destinationName,
    'category_id': transaction.categoryId,
    'category_name': transaction.categoryName,
    'budget_id': transaction.budgetId,
    'budget_name': transaction.budgetName,
    'bill_id': transaction.billId,
    'bill_name': transaction.billName,
    'tags': transaction.tags,
    // Deliberately carried, unlike on an account. A transaction note is what
    // records where a row came from, such as the raw bank text an import kept so
    // the origin stays traceable, and an agent reading transactions needs it.
    // Account notes are unbounded free text on an entity that appears in every
    // payee row, which is why _accountJson does not carry them.
    'notes': transaction.notes,
    'currency_symbol': transaction.currencySymbol,
    'currency_code': transaction.currencyCode,
    'foreign_amount': transaction.foreignAmount,
    'foreign_currency_code': transaction.foreignCurrencyCode,
    'split_count': transaction.resolvedSplits().length,
    if (withSplits && transaction.isSplitGroup)
      'splits': [
        for (final split in transaction.resolvedSplits())
          _transactionSplitJson(split),
      ],
    'reconciled': transaction.isReconciled,
    'partially_reconciled': transaction.isPartiallyReconciled,
    if (settles.isNotEmpty) 'settles': settles,
  };
}

ReconciledFilter _reconciledFilterFromArgs(Map<String, Object?> args) {
  final raw = args['reconciled'];
  if (raw == null) return ReconciledFilter.all;
  if (raw is bool) {
    return raw ? ReconciledFilter.reconciled : ReconciledFilter.unreconciled;
  }
  return switch ('$raw'.toLowerCase()) {
    'true' || 'reconciled' => ReconciledFilter.reconciled,
    'false' || 'unreconciled' => ReconciledFilter.unreconciled,
    'all' => ReconciledFilter.all,
    _ => throw ArgumentError(
      'Invalid reconciled filter "$raw". '
      'Expected all, true/reconciled, or false/unreconciled.',
    ),
  };
}

List<Transaction> _filterByReconciled(
  List<Transaction> transactions,
  ReconciledFilter filter,
) {
  if (filter == ReconciledFilter.all) return transactions;
  return transactions
      .where((transaction) => matchesReconciledFilter(transaction, filter))
      .toList();
}

/// Firefly leaves a budget's auto-budget currency unset unless somebody chose
/// one, and reports nothing for it. The amounts are in the ledger's primary
/// currency then, so that is what gets reported: a budget list that claimed
/// euro against a krona ledger was actively misleading.
/// The enabled currency carrying [code], or null when none does.
///
/// Firefly accepts `auto_budget_currency_code` on a budget and stores nothing
/// from it; the id is the field it reads. A code the caller gave has to be
/// resolved before it can move a budget off the currency it is on.
Future<FireflyCurrency?> _currencyByCode(
  FireflyService api,
  String code,
) async {
  final wanted = code.trim().toUpperCase();
  if (wanted.isEmpty) return null;
  return (await api.getCurrencies())
      .where((currency) => currency.code.toUpperCase() == wanted)
      .firstOrNull;
}

/// The tag in [tags] that [value] names, by id or by name, or null for none.
///
/// Firefly's own tag routes take either in the same path segment, and somebody
/// reconciling two tags is thinking of their names, not their ids.
Tag? _tagNamed(List<Tag> tags, String value) {
  final wanted = value.trim();
  if (wanted.isEmpty) return null;
  return tags.where((tag) => tag.id == wanted).firstOrNull ??
      tags
          .where((tag) => tag.name.toLowerCase() == wanted.toLowerCase())
          .firstOrNull;
}

Map<String, Object?> _budgetJson(Budget budget, {FireflyCurrency? primary}) => {
  'id': budget.id,
  'name': budget.name,
  'active': budget.active,
  'notes': budget.notes,
  'spent': budget.spent,
  'auto_budget_amount': budget.autoBudgetAmount,
  'auto_budget_type': budget.autoBudgetType.apiValue,
  'auto_budget_period': budget.autoBudgetPeriod?.apiValue,
  'currency_symbol': budget.currencySymbol ?? primary?.symbol,
  'currency_code': budget.currencyCode ?? primary?.code,
};

/// Formats the calendar date, not the UTC one.
///
/// `toIso8601String().substring(0, 10)` reports the UTC day: local midnight at
/// +02:00 is 22:00 the previous day in UTC, so a budget period starting 1 August
/// came back as 31 July.
String _dateOnly(DateTime date) {
  final local = date.isUtc ? date.toLocal() : date;
  return '${local.year.toString().padLeft(4, '0')}-'
      '${local.month.toString().padLeft(2, '0')}-'
      '${local.day.toString().padLeft(2, '0')}';
}

/// Parses a `YYYY-MM-DD` (or full ISO-8601) argument, or null when absent.
/// The end the engine's range query wants for a period that takes in
/// [inclusive]. By the calendar: 24 hours after midnight is still the same day
/// where the clocks go back, and the last day asked for fell out.
DateTime? _dayAfter(DateTime? inclusive) =>
    inclusive == null ? null : addCalendarDays(inclusive, 1);

DateTime? _optionalDate(Object? raw, String field) {
  if (raw == null) return null;
  final text = '$raw'.trim();
  if (text.isEmpty) return null;
  final parsed = DateTime.tryParse(text);
  // tryParse rolls 2026-02-30 over to March instead of refusing it.
  final day = RegExp(r'^\d{4}-\d{2}-(\d{2})').firstMatch(text)?.group(1);
  if (parsed == null ||
      (day != null &&
          DateTime.parse(text.substring(0, 10)).day != int.parse(day))) {
    throw ArgumentError('$field must be a date like 2026-08-19, got "$text"');
  }
  return parsed;
}

/// One page of [all] and the pagination describing it, for endpoints Firefly
/// cannot window server-side.
///
/// Separate from [_paginateClientSide] because a caller that annotates each row
/// needs the transactions, not a finished response.
({List<Transaction> items, Map<String, Object?> pagination}) _pageOf(
  List<Transaction> all, {
  required int page,
  required int limit,
}) {
  final total = all.length;
  final totalPages = total == 0 ? 0 : ((total + limit - 1) ~/ limit);
  final start = (page - 1) * limit;
  return (
    items: start >= total
        ? const <Transaction>[]
        : all.sublist(start, min(start + limit, total)),
    pagination: {
      'current_page': page,
      'total_pages': totalPages,
      'total': total,
      'filtered_client_side': true,
    },
  );
}

/// Slices [all] into a page, for endpoints Firefly cannot window server-side.
Map<String, Object?> _paginateClientSide(
  List<Transaction> all, {
  required int page,
  required int limit,
}) {
  final slice = _pageOf(all, page: page, limit: limit);
  return {
    'ok': true,
    'pagination': slice.pagination,
    'transactions': slice.items.map(_transactionJson).toList(),
  };
}

/// Builds a Transaction from tool arguments, reusing [base] for anything the
/// caller did not supply. [base] is null on create.
/// One leg the caller stated, falling back to the group's arguments for
/// anything it left out.
///
/// So an account or a currency is given once for the whole group and only the
/// amount, description and category vary per leg, which is how a loan payment
/// or a card bill is actually written.
/// Statement rows one `match_statement` call will take.
///
/// The old ceiling of 1000 was below what a real account produces: a single
/// currency pocket of a multi-currency wallet can hold several thousand rows
/// across years of history, so the one export that most needed checking was the
/// one that could not be. The matcher is quadratic in rows times legs but bails
/// on an amount comparison, and 8,000 against 8,000 finished in well under a
/// second, so the binding constraint is the size of the response rather than the
/// time to compute it.
const int kStatementMaxRows = 10000;

/// True for the empty string and the empty list, which is how a caller asks for
/// a field to be removed rather than left alone.
bool _isEmptyValue(Object? value) {
  if (value is String) return value.trim().isEmpty;
  if (value is List) return value.isEmpty;
  return false;
}

/// Fields an empty value erases rather than leaves alone.
///
/// An empty string, or an empty tag list, is how a caller says "remove this".
/// Left to the ordinary path it was indistinguishable from not mentioning the
/// field at all, so a note could be set but never taken away.
const _clearableFields = {
  'notes',
  'category_name',
  'category_id',
  'budget_name',
  'budget_id',
  'bill_id',
  'piggy_bank_id',
  'tags',
};

/// The other half of a name and id pair naming one thing.
///
/// Firefly resolves whichever half still carries a value, so emptying one and
/// sending the stored other back removed nothing and answered ok: a category
/// could be changed but not taken off. Emptying either half clears both.
const _pairedField = {
  'category_name': 'category_id',
  'category_id': 'category_name',
};

/// Which of [_clearableFields] the caller emptied, for a group or for one leg.
Set<String> _statedClears(Map<String, Object?> args) => {
  for (final field in _clearableFields)
    if (args.containsKey(field) && _isEmptyValue(args[field])) field,
};

/// What an empty value has to erase on the wire, the other half of a pair
/// included.
Set<String> _clearedFields(Map<String, Object?> args) => {
  for (final field in _statedClears(args)) ...[field, ?_pairedField[field]],
};

/// Whether [saved] still carries [field] after a call asked for it to go.
bool _stillCarries(String field, Transaction saved) => switch (field) {
  'category_name' => saved.categoryName.trim().isNotEmpty,
  'category_id' => (saved.categoryId ?? '').isNotEmpty,
  'budget_name' => (saved.budgetName ?? '').trim().isNotEmpty,
  'budget_id' => (saved.budgetId ?? '').isNotEmpty,
  'bill_id' => (saved.billId ?? '').isNotEmpty,
  'piggy_bank_id' => (saved.piggyBankId ?? '').isNotEmpty,
  'notes' => (saved.notes ?? '').trim().isNotEmpty,
  'tags' => saved.tags.isNotEmpty,
  _ => false,
};

/// Fields belonging to a leg rather than to the group around it.
///
/// An update states one of these at the top level to reach every leg, or
/// inside `splits` to reach the leg it names. Both in the same call would have
/// to mean both.
const _legOwnedFields = [
  'description',
  'amount',
  'currency_code',
  'foreign_amount',
  'foreign_currency_code',
  'source_id',
  'source_name',
  'destination_id',
  'destination_name',
  'category_id',
  'category_name',
  'budget_id',
  'bill_id',
  'notes',
  'tags',
  'reconciled',
];

/// Whether [args] states [stated] as the replacement for [replaced], the other
/// half of the name and id pair naming one thing.
///
/// Firefly tries the id first but falls through to the name when the id names
/// an account the transaction type will not take, so whichever half the caller
/// left out has to be dropped rather than sent along from what is stored. Sent
/// along, the stored half either wins outright or turns a refusal into one
/// naming an account nobody mentioned. An empty value is a clear, which the
/// cleared-fields path handles instead.
bool _replaces(Map<String, Object?> args, String stated, String replaced) =>
    args.containsKey(stated) &&
    !_isEmptyValue(args[stated]) &&
    !args.containsKey(replaced);

/// Fields the caller stated that the stored transaction does not carry.
///
/// Firefly answers 200 to a write it declined in part. A reconciled journal
/// keeps its amounts, a category named beside an id keeps the id, and some
/// fields on a split group only ever land on its legs. An echo of the request
/// cannot tell any of that from a change, so what came back is what gets
/// compared: thirteen rows once stayed behind a run that reported all of them
/// moved and none failed.
List<String> _unappliedTransactionFields(
  Map<String, Object?> args,
  Transaction saved,
) {
  // A call that named legs is compared leg by leg: the top-level fields mirror
  // the first leg, so they say nothing about the rest.
  final legs = args['splits'];
  if (legs is List) return _unappliedSplitFields(legs, saved);

  bool stated(String key) => args.containsKey(key) && !_isEmptyValue(args[key]);
  String text(String key) => '${args[key]}'.trim();

  final missed = <String>[
    // On a group a description is the group title, and the legs keep their
    // own. Skipping the check entirely let a group-level rename answer ok
    // while nothing moved.
    if (stated('description') &&
        (saved.isSplitGroup
                ? (saved.groupTitle ?? '').trim()
                : saved.description.trim()) !=
            text('description'))
      'description',
    if (stated('category_name') &&
        saved.categoryName.toLowerCase() != text('category_name').toLowerCase())
      'category_name',
    if (stated('category_id') && saved.categoryId != text('category_id'))
      'category_id',
    if (stated('source_name') &&
        saved.sourceName.toLowerCase() != text('source_name').toLowerCase())
      'source_name',
    if (stated('source_id') && saved.sourceId != text('source_id')) 'source_id',
    if (stated('destination_name') &&
        saved.destinationName.toLowerCase() !=
            text('destination_name').toLowerCase())
      'destination_name',
    if (stated('destination_id') &&
        saved.destinationId != text('destination_id'))
      'destination_id',
    if (stated('budget_id') && saved.budgetId != text('budget_id')) 'budget_id',
    if (stated('notes') && (saved.notes ?? '').trim() != text('notes')) 'notes',
    if (args['amount'] is num &&
        ((args['amount'] as num).toDouble() - saved.amount).abs() > 0.005)
      'amount',
    if (stated('currency_code') &&
        saved.currencyCode.toUpperCase() != text('currency_code').toUpperCase())
      'currency_code',
    if (args['reconciled'] is bool && saved.reconciled != args['reconciled'])
      'reconciled',
    // A removal is stated by emptying a field, so the checks above skip it.
    // What came back still carrying the value is the same kind of silent
    // refusal, and worth the same report.
    for (final field in _statedClears(args))
      if (_stillCarries(field, saved)) field,
  ];

  if (stated('date')) {
    final asked = _optionalDate(args['date'], 'date');
    if (asked != null && _dateOnly(asked) != _dateOnly(saved.date)) {
      missed.add('date');
    }
  }
  return missed;
}

/// The same readback for legs the caller named, against the legs that came
/// back, reported as `splits[i].field`.
///
/// A budget on a deposit is the standing example: Firefly answers 200, stores
/// nothing, and only the leg itself says so.
List<String> _unappliedSplitFields(List<Object?> legs, Transaction saved) {
  final byJournal = {
    for (final split in saved.resolvedSplits()) split.journalId: split,
  };
  final missed = <String>[];
  for (final (index, leg) in legs.indexed) {
    if (leg is! Map<String, Object?>) continue;
    final split = byJournal['${leg['journal_id'] ?? ''}'.trim()];
    if (split == null) {
      // The group came back without the leg the call named at all, which is
      // what a group rebuilt under new ids looks like from here.
      missed.add('splits[$index]');
      continue;
    }
    bool stated(String key) => leg.containsKey(key) && !_isEmptyValue(leg[key]);
    String text(String key) => '${leg[key]}'.trim();
    void check(String key, bool applied) {
      if (stated(key) && !applied) missed.add('splits[$index].$key');
    }

    check('description', split.description.trim() == text('description'));
    check(
      'category_name',
      split.categoryName.toLowerCase() == text('category_name').toLowerCase(),
    );
    check('category_id', split.categoryId == text('category_id'));
    check(
      'source_name',
      split.sourceName.toLowerCase() == text('source_name').toLowerCase(),
    );
    check('source_id', split.sourceId == text('source_id'));
    check(
      'destination_name',
      split.destinationName.toLowerCase() ==
          text('destination_name').toLowerCase(),
    );
    check('destination_id', split.destinationId == text('destination_id'));
    check('budget_id', split.budgetId == text('budget_id'));
    check('notes', (split.notes ?? '').trim() == text('notes'));
    if (leg['amount'] is num &&
        ((leg['amount'] as num).toDouble() - split.amount).abs() > 0.005) {
      missed.add('splits[$index].amount');
    }
    if (leg['reconciled'] is bool && split.reconciled != leg['reconciled']) {
      missed.add('splits[$index].reconciled');
    }
    for (final field in _statedClears(leg)) {
      if (_stillCarries(field, split)) missed.add('splits[$index].$field');
    }
  }
  return missed;
}

Transaction _splitFromArgs(
  Map<String, Object?> leg,
  Map<String, Object?> args, {
  required String type,
  required DateTime date,
  required String currencyCode,
  required String currencySymbol,
  required int index,
}) {
  String? pick(String key) => (leg[key] as String?) ?? (args[key] as String?);

  // A leg naming its own category or account by one half must not inherit the
  // group's other half, which Firefly would resolve in its place.
  String? pickPaired(String stated, String replaced) =>
      (leg[replaced] as String?) ??
      (_replaces(leg, stated, replaced) ? null : args[replaced] as String?);

  final amount = (leg['amount'] as num?)?.toDouble();
  if (amount == null || amount <= 0) {
    throw ArgumentError('splits[$index].amount must be greater than zero');
  }
  final description =
      (leg['description'] as String?) ?? (args['description'] as String?) ?? '';
  if (description.trim().isEmpty) {
    throw ArgumentError('splits[$index].description is required');
  }
  return Transaction(
    id: '0',
    type: (leg['type'] as String?) ?? type,
    date: date,
    amount: amount,
    description: description,
    sourceName: pickPaired('source_id', 'source_name') ?? '',
    destinationName: pickPaired('destination_id', 'destination_name') ?? '',
    categoryName: pickPaired('category_id', 'category_name') ?? '',
    currencySymbol: currencySymbol,
    currencyCode: (leg['currency_code'] as String?) ?? currencyCode,
    sourceId: pickPaired('source_name', 'source_id'),
    destinationId: pickPaired('destination_name', 'destination_id'),
    categoryId: pickPaired('category_name', 'category_id'),
    budgetId: pick('budget_id'),
    billId: pick('bill_id'),
    notes: pick('notes'),
    foreignAmount:
        (leg['foreign_amount'] as num?)?.toDouble() ??
        (args['foreign_amount'] as num?)?.toDouble(),
    foreignCurrencyCode: pick('foreign_currency_code'),
    reconciled:
        (leg['reconciled'] as bool?) ?? (args['reconciled'] as bool?) ?? false,
    tags: leg.containsKey('tags')
        ? _strList(leg['tags'])
        : (args.containsKey('tags') ? _strList(args['tags']) : const []),
  );
}

/// Whether [args] state `reconciled` anywhere an update reads it.
bool _statesReconciled(Map<String, Object?> args) =>
    args.containsKey('reconciled') ||
    (args['splits'] is List &&
        (args['splits'] as List).any(
          (leg) => leg is Map && leg.containsKey('reconciled'),
        ));

/// [args] with `reconciled: false` on whatever the update writes: each leg
/// named in `splits`, or the whole transaction. A leg the list leaves out
/// keeps its flag, since nothing about it changes.
Map<String, Object?> _releasedArgs(Map<String, Object?> args) {
  final released = {...args}..remove('keep_reconciled');
  final legs = args['splits'];
  if (legs is List) {
    released['splits'] = [
      for (final leg in legs)
        if (leg is Map<String, Object?>) {...leg, 'reconciled': false} else leg,
    ];
  } else {
    released['reconciled'] = false;
  }
  return released;
}

bool _reconciledFlagsDiffer(Transaction a, Transaction b) {
  final legsA = a.resolvedSplits();
  final legsB = b.resolvedSplits();
  if (legsA.length != legsB.length) return true;
  for (var i = 0; i < legsA.length; i++) {
    if (legsA[i].reconciled != legsB[i].reconciled) return true;
  }
  return false;
}

/// The legs of [base] with each patch in [legs] applied to the one it names.
///
/// Every leg goes back out, changed or not. Firefly reads the list it is sent
/// as the whole group and deletes any journal missing from it, so a call
/// carrying only the leg it edits would take the rest of the group with it.
List<Transaction> _patchedSplits(
  Transaction base,
  List<Object?> legs, {
  required DateTime date,
}) {
  final existing = base.resolvedSplits();
  final patches = <String, (int, Map<String, Object?>)>{};
  for (final (index, leg) in legs.indexed) {
    if (leg is! Map<String, Object?>) {
      throw ArgumentError('splits[$index] must be an object');
    }
    final journalId = '${leg['journal_id'] ?? ''}'.trim();
    if (journalId.isEmpty) {
      throw ArgumentError(
        'splits[$index].journal_id is required: an update names the leg it '
        'changes, and get_transaction reports one id per leg under splits',
      );
    }
    if (!existing.any((split) => split.journalId == journalId)) {
      throw ArgumentError(
        'splits[$index].journal_id $journalId is not a leg of transaction '
        '${base.id}; its legs are '
        '${existing.map((split) => split.journalId).join(', ')}',
      );
    }
    if (patches.containsKey(journalId)) {
      throw ArgumentError('splits names journal $journalId more than once');
    }
    patches[journalId] = (index, leg);
  }

  final patched = <Transaction>[];
  for (final split in existing) {
    final patch = patches[split.journalId];
    patched.add(
      patch == null
          ? split.copyWith(date: date)
          : _patchSplit(split, patch.$2, index: patch.$1, date: date),
    );
  }
  return patched;
}

/// One leg with the fields [patch] states written over it.
///
/// A leg of a create inherits what it omits from the group's arguments. A leg
/// of an update keeps what it already has instead: the caller is naming the
/// one thing to change, not restating the row.
Transaction _patchSplit(
  Transaction split,
  Map<String, Object?> patch, {
  required int index,
  required DateTime date,
}) {
  final amount = (patch['amount'] as num?)?.toDouble();
  if (patch.containsKey('amount') && (amount == null || amount <= 0)) {
    throw ArgumentError('splits[$index].amount must be greater than zero');
  }
  final foreignAmount = (patch['foreign_amount'] as num?)?.toDouble();
  if (patch.containsKey('foreign_amount') &&
      (foreignAmount == null || foreignAmount <= 0)) {
    throw ArgumentError(
      'splits[$index].foreign_amount must be greater than zero',
    );
  }
  // Firefly refuses a leg with no description, and an empty one here reads as
  // an attempt to clear a field that cannot be cleared.
  if (patch.containsKey('description') &&
      '${patch['description'] ?? ''}'.trim().isEmpty) {
    throw ArgumentError('splits[$index].description cannot be emptied');
  }

  // Firefly will not move the money on a reconciled journal, and toSplitJson
  // drops those fields rather than arguing, so the change would report success
  // and do nothing at all.
  final reconciled = (patch['reconciled'] as bool?) ?? split.reconciled;
  if (reconciled) {
    final touched = const [
      'amount',
      'foreign_amount',
      'currency_code',
      'source_id',
      'source_name',
      'destination_id',
      'destination_name',
    ].where(patch.containsKey).toList();
    if (touched.isNotEmpty) {
      throw ArgumentError(
        'splits[$index] is reconciled, so ${touched.join(', ')} cannot change; '
        'pass reconciled:false on the same leg to release it first',
      );
    }
  }
  // Nobody can derive the rate from the local amount alone, so pairing a new
  // figure with the stored foreign one would invent one and record it as fact.
  if (amount != null &&
      foreignAmount == null &&
      split.foreignAmount != null &&
      amount != split.amount) {
    final was = [
      amountText(split.foreignAmount!),
      ?split.foreignCurrencyCode,
    ].join(' ');
    throw ArgumentError(
      'splits[$index].amount overrides a leg carrying a foreign amount of '
      '$was; pass foreign_amount too, since the rate cannot be derived',
    );
  }

  // What the second half should carry, given the first may stand in for it.
  // Empty rather than null: toSplitJson leaves an empty value out, so Firefly
  // resolves the half the caller gave instead of the half it replaces, which
  // the leg would otherwise keep from what is stored.
  String? replacing(String stated, String replaced) =>
      _replaces(patch, stated, replaced) ? '' : patch[replaced] as String?;

  return split.copyWith(
    date: date,
    amount: amount,
    description: patch['description'] as String?,
    sourceId: replacing('source_name', 'source_id'),
    sourceName: replacing('source_id', 'source_name'),
    destinationId: replacing('destination_name', 'destination_id'),
    destinationName: replacing('destination_id', 'destination_name'),
    categoryName: replacing('category_id', 'category_name'),
    categoryId: replacing('category_name', 'category_id'),
    budgetId: patch['budget_id'] as String?,
    billId: patch['bill_id'] as String?,
    notes: patch['notes'] as String?,
    currencyCode: patch['currency_code'] as String?,
    foreignAmount: foreignAmount,
    foreignCurrencyCode: patch['foreign_currency_code'] as String?,
    reconciled: patch['reconciled'] as bool?,
    tags: patch.containsKey('tags') ? _strList(patch['tags']) : null,
    clearedFields: _clearedFields(patch),
  );
}

Transaction _transactionFromArgs(
  Map<String, Object?> args, {
  Transaction? base,
  String id = '0',
  bool isUpdate = false,
}) {
  final type = (args['type'] as String?) ?? base?.type;
  if (type == null ||
      !const ['withdrawal', 'deposit', 'transfer'].contains(type)) {
    throw ArgumentError(
      'type must be withdrawal, deposit, or transfer, got "$type"',
    );
  }
  final date = _optionalDate(args['date'], 'date') ?? base?.date;
  if (date == null) {
    throw ArgumentError('date is required');
  }

  final statedLegs = args['splits'];
  if (statedLegs != null && statedLegs is! List) {
    throw ArgumentError('splits must be a list of legs');
  }
  final legs = statedLegs is List ? statedLegs : const [];
  final copyingGroup = legs.isEmpty && (base?.isSplitGroup ?? false);

  // A field either reaches every leg or names one, and an update stating both
  // would have to mean both.
  if (isUpdate && legs.isNotEmpty) {
    final overlapping = _legOwnedFields.where(args.containsKey).toList();
    if (overlapping.isNotEmpty) {
      throw ArgumentError(
        '${overlapping.join(', ')} cannot be passed beside splits; state each '
        'on the legs it belongs to. date, type and group_title still apply to '
        'the whole group',
      );
    }
  }

  // A single amount says nothing about how to divide it across legs, and
  // guessing is how a mortgage's fixed amortisation gets scaled along with its
  // interest. The caller restates the legs or leaves them alone.
  if (copyingGroup && args.containsKey('amount')) {
    throw ArgumentError(
      'amount cannot override a group of ${base!.resolvedSplits().length} '
      'legs; pass splits to restate them',
    );
  }

  // Neither has one meaning for several legs, and left out they were reported
  // as stored.
  if (copyingGroup) {
    for (final field in const ['type', 'foreign_amount']) {
      if (args.containsKey(field) &&
          !(field == 'type' && args['type'] == base!.type)) {
        throw ArgumentError(
          '$field cannot be set for a group of '
          '${base!.resolvedSplits().length} legs; pass splits to state it on '
          'each',
        );
      }
    }
  }

  final currencyCode =
      (args['currency_code'] as String?) ?? base?.currencyCode ?? '';
  final currencySymbol = base?.currencySymbol ?? '';

  final cleared = _clearedFields(args);

  if (!isUpdate && legs.length > 1) {
    if (args.containsKey('foreign_amount')) {
      throw ArgumentError(
        'foreign_amount says nothing about how to divide it over '
        '${legs.length} legs; state it on each',
      );
    }
  }

  final splits = <Transaction>[
    if (isUpdate && legs.isNotEmpty)
      ..._patchedSplits(base!, legs, date: date)
    else if (legs.isNotEmpty)
      for (final (index, leg) in legs.indexed)
        _splitFromArgs(
          leg is Map<String, Object?>
              ? leg
              : throw ArgumentError('splits[$index] must be an object'),
          args,
          type: type,
          date: date,
          currencyCode: currencyCode,
          currencySymbol: currencySymbol,
          index: index,
        )
    else if (copyingGroup)
      // A copy is not reconciled: nothing has been checked against a statement
      // yet, whatever was true of the original.
      //
      // Bookkeeping the caller stated for the group is applied to every leg.
      // It used to resolve into the returned object's top-level fields only,
      // where serialisation never looked: toApiPayload sends the legs, and a
      // group's top-level fields merely mirror the first of them. copyWith
      // keeps what it is passed null for, so an unmentioned field is left
      // exactly as it was.
      for (final split in base!.resolvedSplits())
        split.copyWith(
          id: '0',
          date: date,
          // An update carries each leg's own flag unless the call states one
          // for the group, which is what makes `reconciled: false` release a
          // split group before its money moves. A copy is never reconciled,
          // whatever the original was.
          reconciled: isUpdate
              ? (args['reconciled'] as bool?) ?? split.reconciled
              : false,
          sourceId: _replaces(args, 'source_name', 'source_id')
              ? ''
              : args['source_id'] as String?,
          sourceName: _replaces(args, 'source_id', 'source_name')
              ? ''
              : args['source_name'] as String?,
          destinationId: _replaces(args, 'destination_name', 'destination_id')
              ? ''
              : args['destination_id'] as String?,
          destinationName: _replaces(args, 'destination_id', 'destination_name')
              ? ''
              : args['destination_name'] as String?,
          currencyCode: args['currency_code'] as String?,
          foreignCurrencyCode: args['foreign_currency_code'] as String?,
          // Empty rather than null: toSplitJson leaves an empty value out, so
          // Firefly resolves the half the caller gave instead of the half it
          // replaces, which the leg would otherwise keep from what is stored.
          categoryName: _replaces(args, 'category_id', 'category_name')
              ? ''
              : args['category_name'] as String?,
          categoryId: _replaces(args, 'category_name', 'category_id')
              ? ''
              : args['category_id'] as String?,
          budgetId: args['budget_id'] as String?,
          notes: args['notes'] as String?,
          billId: args['bill_id'] as String?,
          tags: args.containsKey('tags') ? _strList(args['tags']) : null,
          clearedFields: cleared,
        ),
  ];

  final total = (args['amount'] as num?)?.toDouble();
  if (!isUpdate && legs.length > 1 && total != null) {
    final sum = splits.fold<double>(0, (sum, leg) => sum + leg.amount);
    if ((total - sum).abs() > 0.005) {
      throw ArgumentError(
        'amount is ${amountText(total)} and the splits add up to '
        '${amountText(sum)}; they have to agree',
      );
    }
  }

  final leadingLeg = splits.isEmpty ? null : splits.first;
  final amount =
      leadingLeg?.amount ??
      (args['amount'] as num?)?.toDouble() ??
      base?.amount;
  if (amount == null || amount <= 0) {
    throw ArgumentError('amount must be greater than zero');
  }

  final statedForeign = (args['foreign_amount'] as num?)?.toDouble();
  if (statedForeign != null && statedForeign <= 0) {
    throw ArgumentError('foreign_amount must be greater than zero');
  }
  // Carrying the original's foreign amount alongside a new local one would
  // pair this month's figure with last month's rate. Nobody can derive the
  // rate from the local amount alone, so the caller states it or nothing is
  // written: scaling it would invent an exchange rate and record it as fact.
  if (leadingLeg == null &&
      statedForeign == null &&
      args.containsKey('amount') &&
      base?.foreignAmount != null &&
      amount != base!.amount) {
    final was = [
      amountText(base.foreignAmount!),
      ?base.foreignCurrencyCode,
    ].join(' ');
    throw ArgumentError(
      'amount overrides a transaction carrying a foreign amount of $was; '
      'pass foreign_amount too, since the rate cannot be derived',
    );
  }
  // An update that never mentions the flag must not clear it. Leaving it out
  // sent the model default of false, so every edit silently threw away the
  // reconciliation the person had asserted, and a refresh was the first they
  // heard of it.

  final reconciled =
      (args['reconciled'] as bool?) ??
      (isUpdate ? base?.reconciled ?? false : false);

  // Firefly will not move the money on a reconciled transaction, and
  // toSplitJson drops those fields rather than arguing, so the change would
  // report success and do nothing at all.
  if (reconciled && isUpdate) {
    final touched = const [
      'amount',
      'foreign_amount',
      'currency_code',
      'source_id',
      'source_name',
      'destination_id',
      'destination_name',
    ].where(args.containsKey).toList();
    if (touched.isNotEmpty) {
      throw ArgumentError(
        'this transaction is reconciled, so ${touched.join(', ')} cannot '
        'change; pass reconciled:false in the same call to release it first',
      );
    }
  }

  final foreignAmount =
      leadingLeg?.foreignAmount ?? statedForeign ?? base?.foreignAmount;
  final foreignCurrencyCode =
      leadingLeg?.foreignCurrencyCode ??
      (args['foreign_currency_code'] as String?) ??
      base?.foreignCurrencyCode;
  final description =
      leadingLeg?.description ??
      (args['description'] as String?) ??
      base?.description ??
      '';
  if (description.trim().isEmpty) {
    throw ArgumentError('description is required');
  }
  return Transaction(
    id: id,
    journalId: id.isEmpty ? null : leadingLeg?.journalId ?? base?.journalId,
    type: type,
    date: date,
    amount: amount,
    description: description,
    splits: splits,
    // A stated description outranks the stored title: on a group it is the
    // only thing a description can mean, and losing to base?.groupTitle made
    // renaming one silently impossible.
    groupTitle: splits.length > 1
        ? (args['group_title'] as String?) ??
              (args['description'] as String?) ??
              base?.groupTitle ??
              description
        : null,
    // The model keeps the first leg in the top-level fields, so they mirror it
    // when there are legs. Serialisation reads the legs either way; this is
    // what makes the returned object describe itself the way a fetched one
    // does.
    //
    // An id the caller stated wins over the name it replaces, the same way a
    // stated name wins over the id below. Sending the stored name beside the
    // new id made the two halves asymmetric: a name replaced an id, an id lost
    // to a name. Firefly falls through to the name when the id names an
    // account the type will not take, so moving a row to an account by id
    // either landed on the name's account instead or was refused for one the
    // caller had never mentioned. An empty string is how the model spells
    // "send nothing": toSplitJson leaves it out.
    sourceName:
        leadingLeg?.sourceName ??
        (args['source_name'] as String?) ??
        (_replaces(args, 'source_id', 'source_name') ? '' : base?.sourceName) ??
        '',
    destinationName:
        leadingLeg?.destinationName ??
        (args['destination_name'] as String?) ??
        (_replaces(args, 'destination_id', 'destination_name')
            ? ''
            : base?.destinationName) ??
        '',
    categoryName:
        leadingLeg?.categoryName ??
        (args['category_name'] as String?) ??
        (_replaces(args, 'category_id', 'category_name')
            ? ''
            : base?.categoryName) ??
        '',
    currencySymbol: currencySymbol,
    currencyCode: leadingLeg?.currencyCode ?? currencyCode,
    // A name the caller stated wins over the id it replaces. Sending the new
    // name beside the old id left Firefly resolving the id and discarding the
    // name, so recategorising by name reported success and changed nothing,
    // and so did moving a payee by name: the stored id rode along and won.
    sourceId:
        leadingLeg?.sourceId ??
        (args['source_id'] as String?) ??
        (_replaces(args, 'source_name', 'source_id') ? null : base?.sourceId),
    destinationId:
        leadingLeg?.destinationId ??
        (args['destination_id'] as String?) ??
        (_replaces(args, 'destination_name', 'destination_id')
            ? null
            : base?.destinationId),
    categoryId:
        leadingLeg?.categoryId ??
        (args['category_id'] as String?) ??
        (_replaces(args, 'category_name', 'category_id')
            ? null
            : base?.categoryId),
    budgetId:
        leadingLeg?.budgetId ??
        (args['budget_id'] as String?) ??
        base?.budgetId,
    notes: leadingLeg?.notes ?? (args['notes'] as String?) ?? base?.notes,
    foreignAmount: foreignAmount,
    foreignCurrencyCode: foreignCurrencyCode,
    reconciled: leadingLeg?.reconciled ?? reconciled,
    clearedFields: cleared,
    tags: leadingLeg != null
        ? leadingLeg.tags
        : (args.containsKey('tags')
              ? _strList(args['tags'])
              : (base?.tags ?? const [])),
    billId: leadingLeg?.billId ?? (args['bill_id'] as String?) ?? base?.billId,
  );
}

/// What one leg carries, shared by the create and the update leg schemas.
Map<String, Object?> _splitLegProperties() => {
  'amount': {'type': 'number', 'exclusiveMinimum': 0},
  'description': {'type': 'string'},
  'currency_code': {'type': 'string'},
  'foreign_amount': {'type': 'number', 'exclusiveMinimum': 0},
  'foreign_currency_code': {'type': 'string'},
  'source_id': {'type': 'string'},
  'source_name': {'type': 'string'},
  'destination_id': {'type': 'string'},
  'destination_name': {'type': 'string'},
  'category_id': {'type': 'string'},
  'category_name': {'type': 'string'},
  'budget_id': {'type': 'string'},
  'bill_id': {'type': 'string'},
  'notes': {'type': 'string'},
  'tags': {
    'type': 'array',
    'items': {'type': 'string'},
  },
  'reconciled': {'type': 'boolean'},
};

/// The `splits` argument create and duplicate accept.
///
/// A leg takes the group's values for anything it omits, so the account and the
/// currency are given once and only the amount, description and category vary,
/// which is how a loan payment or a card bill is written.
Map<String, Object?> _splitsFieldSchema() => {
  'group_title': {
    'type': 'string',
    'description':
        'Title for a multi-leg group. Defaults to the top-level description.',
  },
  'splits': {
    'type': 'array',
    'minItems': 1,
    'description':
        'Legs of a split transaction, such as the amortisation, interest and '
        'fee of one loan payment. Omit for a single-leg transaction. Each leg '
        'inherits any field it does not set from the top-level arguments.',
    'items': {
      'type': 'object',
      'required': ['amount'],
      'properties': {
        ..._splitLegProperties(),
        'type': {
          'type': 'string',
          'enum': ['withdrawal', 'deposit', 'transfer'],
        },
      },
    },
  },
};

/// The `splits` argument an update accepts, which names legs rather than
/// restating them.
///
/// Bookkeeping stated for a group lands on every leg of it, which is right for
/// a card bill and wrong for a loan whose amortisation and interest belong to
/// different categories, or for a split that pays for someone else and must
/// carry no budget. Naming the leg is how those are written.
Map<String, Object?> _updateSplitsFieldSchema() => {
  'splits': {
    'type': 'array',
    'minItems': 1,
    'description':
        'Legs to change, each naming itself by the journal_id get_transaction '
        'reports for it. A leg the list leaves out keeps everything it has, '
        'and so does any field a named leg does not mention. Legs cannot be '
        'added or removed this way.',
    'items': {
      'type': 'object',
      'required': ['journal_id'],
      'properties': {
        'journal_id': {
          'type': 'string',
          'description':
              "The leg's own id, as splits[].journal_id on get_transaction "
              'reports it. Not the group id.',
        },
        ..._splitLegProperties(),
      },
    },
  },
};

/// Shared schema for the fields create, update, and duplicate all accept.
Map<String, Object?> _transactionFieldSchema() => {
  'type': {
    'type': 'string',
    'enum': ['withdrawal', 'deposit', 'transfer'],
  },
  'date': {'type': 'string', 'description': 'YYYY-MM-DD or full ISO-8601.'},
  'amount': {'type': 'number', 'exclusiveMinimum': 0},
  'description': {'type': 'string'},
  'currency_code': {'type': 'string'},
  'foreign_amount': {
    'type': 'number',
    'exclusiveMinimum': 0,
    'description':
        'What the other side received, when the two accounts hold different '
        'currencies. Firefly requires it on such a transfer and refuses the '
        'write without it.',
  },
  'foreign_currency_code': {
    'type': 'string',
    'description': 'Currency of foreign_amount. Defaults to the other side.',
  },
  'reconciled': {
    'type': 'boolean',
    'description':
        'Whether the transaction is reconciled. An update keeps the current '
        'value when this is omitted. A copy is never reconciled.',
  },
  'source_id': {'type': 'string'},
  'source_name': {'type': 'string'},
  'destination_id': {'type': 'string'},
  'destination_name': {'type': 'string'},
  'category_id': {'type': 'string'},
  'category_name': {'type': 'string'},
  'budget_id': {'type': 'string'},
  'bill_id': {'type': 'string'},
  'notes': {'type': 'string'},
  'tags': {
    'type': 'array',
    'items': {'type': 'string'},
  },
};

Map<String, Object?> _budgetLimitJson(BudgetLimit limit) => {
  'id': limit.id,
  'budget_id': limit.budgetId,
  'start': _dateOnly(limit.start),
  'end': _dateOnly(limit.end),
  'amount': limit.amount,
  'currency_code': limit.currencyCode,
  'notes': limit.notes,
};

/// Shared by create and update: both take the same period and amount.
Future<BudgetLimitInput> _budgetLimitInput(
  Map<String, Object?> args,
  FireflyService api, {
  Future<BudgetLimit?> Function()? stored,
}) async {
  final start = _optionalDate(args['start_date'], 'start_date');
  final inclusiveEnd = _optionalDate(args['end_date'], 'end_date');
  if (start == null) throw ArgumentError('start_date is required');
  if (inclusiveEnd == null) throw ArgumentError('end_date is required');
  if (inclusiveEnd.isBefore(start)) {
    throw ArgumentError('end_date must not precede start_date');
  }
  final amount = (args['amount'] as num?)?.toDouble();
  if (amount == null || amount <= 0) {
    throw ArgumentError('amount must be greater than zero');
  }
  return BudgetLimitInput(
    start: start,
    end: inclusiveEnd,
    amount: amount,
    // On an update the limit's own, or naming none would move a limit set in
    // another currency onto the primary one.
    currencyCode:
        args['currency_code'] as String? ??
        (await stored?.call())?.currencyCode ??
        (await api.getPrimaryCurrency()).code,
    notes: args['notes'] as String?,
  );
}

Map<String, Object?> _billJson(Bill bill) => {
  'id': bill.id,
  'name': bill.name,
  'amount_min': bill.amountMin,
  'amount_max': bill.amountMax,
  'currency_code': bill.currencyCode,
  'date': _dateOnly(bill.date),
  'end_date': bill.endDate == null ? null : _dateOnly(bill.endDate!),
  'repeat_frequency': bill.repeatFrequency.apiValue,
  'skip': bill.skip,
  'active': bill.active,
};

Map<String, Object?> _billFieldSchema() => {
  'name': {'type': 'string'},
  'amount_min': {'type': 'number', 'exclusiveMinimum': 0},
  'amount_max': {'type': 'number', 'exclusiveMinimum': 0},
  'currency_code': {'type': 'string'},
  'date': {'type': 'string', 'description': 'First due date, YYYY-MM-DD.'},
  'end_date': {'type': 'string'},
  'repeat_frequency': {
    'type': 'string',
    'enum': ['weekly', 'monthly', 'quarterly', 'half-year', 'yearly'],
  },
  'skip': {'type': 'integer', 'minimum': 0},
  'active': {'type': 'boolean'},
  'notes': {'type': 'string'},
};

Future<BillInput> _billInput(
  Map<String, Object?> args,
  FireflyService api, {
  Bill? base,
}) async {
  final name = (args['name'] as String?)?.trim() ?? base?.name;
  if (name == null || name.isEmpty) throw ArgumentError('name is required');
  final min = (args['amount_min'] as num?)?.toDouble() ?? base?.amountMin;
  final max = (args['amount_max'] as num?)?.toDouble() ?? base?.amountMax;
  if (min == null || max == null) {
    throw ArgumentError('amount_min and amount_max are required');
  }
  if (min <= 0 || max <= 0) {
    throw ArgumentError('amounts must be greater than zero');
  }
  if (max < min) throw ArgumentError('amount_max must not be below amount_min');
  final date = _optionalDate(args['date'], 'date') ?? base?.date;
  if (date == null) throw ArgumentError('date is required');
  final kept = [
    if (args['notes'] == '' && (base?.notes ?? '').isNotEmpty) 'notes',
    if (args['end_date'] == '' && base?.endDate != null) 'end_date',
  ];
  if (kept.isNotEmpty) {
    throw ArgumentError(
      'Firefly III cannot empty ${kept.join(' or ')} of a bill through its '
      'API, so nothing was saved. Remove it in the Firefly III interface.',
    );
  }
  return BillInput(
    name: name,
    amountMin: min,
    amountMax: max,
    currencyCode:
        args['currency_code'] as String? ??
        base?.currencyCode ??
        (await api.getPrimaryCurrency()).code,
    date: date,
    repeatFrequency: args.containsKey('repeat_frequency')
        ? _requireEnum(
            BillRepeatFrequency.values,
            args['repeat_frequency'] as String?,
            (v) => v.apiValue,
            'repeat_frequency',
          )
        : (base?.repeatFrequency ?? BillRepeatFrequency.monthly),
    skip: (args['skip'] as num?)?.toInt() ?? base?.skip ?? 0,
    active: args['active'] as bool? ?? base?.active ?? true,
    endDate: _optionalDate(args['end_date'], 'end_date') ?? base?.endDate,
    notes: args['notes'] as String?,
  );
}

Map<String, Object?> _piggyJson(PiggyBank piggy) => {
  'id': piggy.id,
  'name': piggy.name,
  'target_amount': piggy.targetAmount,
  'current_amount': piggy.currentAmount,
  'percentage': piggy.percentage,
  'left_to_save': piggy.leftToSave,
  'currency_code': piggy.currencyCode,
  'start_date': _dateOnly(piggy.startDate),
  // Never reported, which is why five piggy banks with target dates set all
  // looked as though they had none. The model has parsed it all along.
  'target_date': piggy.targetDate == null ? null : _dateOnly(piggy.targetDate!),
  'notes': piggy.notes,
};

Map<String, Object?> _piggyFieldSchema() => {
  'name': {'type': 'string'},
  'target_amount': {'type': 'number', 'exclusiveMinimum': 0},
  'account_ids': {
    'type': 'array',
    'items': {'type': 'string'},
    'description': 'Asset accounts the piggy bank saves from.',
  },
  'start_date': {'type': 'string', 'description': 'YYYY-MM-DD.'},
  'target_date': {
    'type': 'string',
    'description': 'YYYY-MM-DD. Empty removes it.',
  },
  'currency_code': {'type': 'string'},
  'notes': {'type': 'string', 'description': 'Empty removes them.'},
};

Future<PiggyBankInput> _piggyInput(
  Map<String, Object?> args,
  FireflyService api, {
  PiggyBank? base,
}) async {
  final name = (args['name'] as String?)?.trim() ?? base?.name;
  if (name == null || name.isEmpty) throw ArgumentError('name is required');
  final target =
      (args['target_amount'] as num?)?.toDouble() ?? base?.targetAmount;
  if (target == null || target <= 0) {
    throw ArgumentError('target_amount must be greater than zero');
  }
  final accountIds = args.containsKey('account_ids')
      ? _strList(args['account_ids'])
      : <String>[
          for (final account
              in base?.accounts ?? const <PiggyBankAccountLink>[])
            account.accountId,
        ];
  if (accountIds.isEmpty) {
    throw ArgumentError('account_ids must name at least one account');
  }
  final start =
      _optionalDate(args['start_date'], 'start_date') ?? base?.startDate;
  if (start == null) throw ArgumentError('start_date is required');
  return PiggyBankInput(
    name: name,
    targetAmount: target,
    currencyCode:
        args['currency_code'] as String? ??
        base?.currencyCode ??
        (await api.getPrimaryCurrency()).code,
    accountIds: accountIds,
    startDate: start,
    // Both fall back to what is already there. Without it an update that
    // never mentioned them wiped them, against this tool's own promise that an
    // omitted field keeps its value. An empty string is how one is emptied.
    targetDate: args['target_date'] == ''
        ? null
        : _optionalDate(args['target_date'], 'target_date') ?? base?.targetDate,
    notes: args['notes'] as String? ?? base?.notes,
  );
}

/// Finds an enum value by its Firefly API string, or null when unmatched.
T? _enumByApiValue<T>(
  List<T> values,
  String? raw,
  String Function(T) apiValue,
) {
  if (raw == null || raw.isEmpty) return null;
  for (final value in values) {
    if (apiValue(value) == raw) return value;
  }
  return null;
}

/// Like [_enumByApiValue] but refuses an unknown value instead of returning
/// null. The engine's own `fromApi` constructors fall back to a default, which
/// is right when parsing whatever Firefly sends but wrong for agent input: it
/// would turn `type: 'refund'` into a withdrawal and create it without comment.
T _requireEnum<T>(
  List<T> values,
  String? raw,
  String Function(T) apiValue,
  String field,
) {
  final match = _enumByApiValue(values, raw, apiValue);
  if (match != null) return match;
  throw ArgumentError(
    '$field must be one of ${values.map(apiValue).join(', ')}',
  );
}

Map<String, Object?> _pageJson(TransactionPageResult result) => {
  'ok': true,
  'pagination': {
    'current_page': result.currentPage,
    'total_pages': result.totalPages,
    // Firefly counts journals here while the rows are groups, so a split
    // group of three legs counts three and returns one. `count` is the rows
    // in this response, which is what a caller comparing the two wants: the
    // difference reads like a truncated page and is not one.
    'count': result.transactions.length,
    'total': result.total,
    'total_counts_journals': true,
  },
  'transactions': result.transactions.map(_transactionJson).toList(),
};

/// One line of a recurring rule: what it moves, between which accounts, and the
/// bookkeeping a transaction created from it inherits.
Map<String, Object?> _recurrenceLineJson(RecurrenceTransactionLine line) => {
  'description': line.description,
  'amount': line.amount,
  'currency_code': line.currencyCode,
  'foreign_amount': line.foreignAmount,
  'foreign_currency_code': line.foreignCurrencyCode,
  'source_id': line.sourceId,
  'source_name': line.sourceName,
  'destination_id': line.destinationId,
  'destination_name': line.destinationName,
  'category_id': line.categoryId,
  'category_name': line.categoryName,
  'budget_id': line.budgetId,
  'budget_name': line.budgetName,
  'bill_id': line.billId,
  'bill_name': line.billName,
  'tags': line.tags,
};

Map<String, Object?> _recurrenceRepetitionJson(
  RecurrenceRepetition repetition,
) => {
  'type': repetition.type.apiValue,
  'moment': repetition.moment,
  'skip': repetition.skip,
  'weekend': repetition.weekend.name,
};

/// A recurring rule with the lines it creates.
///
/// The lines are what make two rules telling apart: a title carries no accounts
/// and no amount, so a ledger with one standing transfer per person offers only
/// identical titles to choose between. Without them a caller cannot say which
/// rule to correct, and `find_account` cannot be pointed at the payee a rule
/// already names.
Map<String, Object?> _recurrenceJson(Recurrence recurrence) => {
  'id': recurrence.id,
  'title': recurrence.title,
  'type': recurrence.type.apiValue,
  'description': recurrence.description,
  'active': recurrence.active,
  'apply_rules': recurrence.applyRules,
  'notes': recurrence.notes,
  'first_date': _dateOnly(recurrence.firstDate),
  'latest_date': recurrence.latestDate == null
      ? null
      : _dateOnly(recurrence.latestDate!),
  'repeat_until': recurrence.repeatUntil == null
      ? null
      : _dateOnly(recurrence.repeatUntil!),
  'nr_of_repetitions': recurrence.nrOfRepetitions,
  'schedule_rule': recurrence.scheduleRule?.ruleValue,
  'repetitions': [
    for (final r in recurrence.repetitions) _recurrenceRepetitionJson(r),
  ],
  'transactions': [
    for (final line in recurrence.transactions) _recurrenceLineJson(line),
  ],
};

Map<String, Object?> _recurrenceFieldSchema() => {
  'title': {'type': 'string'},
  'description': {'type': 'string'},
  'first_date': {'type': 'string', 'description': 'YYYY-MM-DD.'},
  'repeat_until': {'type': 'string'},
  'nr_of_repetitions': {'type': 'integer', 'minimum': 1},
  'active': {'type': 'boolean', 'default': true},
  'apply_rules': {'type': 'boolean', 'default': true},
  'notes': {'type': 'string'},
  'repetition_type': {
    'type': 'string',
    'enum': ['daily', 'weekly', 'ndom', 'monthly', 'yearly'],
    'default': 'monthly',
  },
  'moment': {
    'type': 'string',
    'description':
        'Which point in the period: day of month for monthly, 1-7 for weekly, '
        '"week,weekday" for ndom (2,3 is the 2nd Wednesday), MM-DD for yearly, '
        'empty for daily.',
  },
  'skip': {'type': 'integer', 'minimum': 0, 'default': 0},
  'schedule_rule': {
    'type': 'string',
    'description':
        'A monthly rule FireRaccoon keeps alongside the Firefly repetition and '
        'uses for its own projection and write-ahead, for schedules Firefly '
        'cannot state. '
        '"anchor=day:31;adjust=previous-banking;calendar=SE" is the last '
        'banking day of the month; '
        '"anchor=day:25;adjust=previous-banking;calendar=SE" the ordinary '
        'Swedish salary date; "anchor=weekday:-1,4;adjust=none" the last '
        'Thursday. anchor takes day:1-31, clamping down in a short month, or '
        'weekday:<n>,<1-7> where a negative n counts from the end. adjust '
        'takes none, previous-banking or next-banking. calendar takes weekend '
        '(Saturday and Sunday only) or SE (Swedish bank holidays, the three '
        'eves included). Pass an empty string to drop the rule and go back to '
        'the Firefly repetition.',
  },
  'weekend': {
    'type': 'string',
    'enum': ['createAnyway', 'skipWeekend', 'previousFriday', 'nextMonday'],
    'description':
        'What happens when an occurrence lands on a Saturday or Sunday.',
    'default': 'createAnyway',
  },
  'type': {
    'type': 'string',
    'enum': ['withdrawal', 'deposit', 'transfer'],
  },
  'amount': {'type': 'number', 'exclusiveMinimum': 0},
  'foreign_amount': {'type': 'number', 'exclusiveMinimum': 0},
  'foreign_currency_code': {'type': 'string'},
  'source_id': {'type': 'string'},
  'destination_id': {'type': 'string'},
  'category_id': {'type': 'string'},
  'budget_id': {'type': 'string'},
  'bill_id': {'type': 'string'},
  'currency_code': {'type': 'string'},
  'tags': {
    'type': 'array',
    'items': {'type': 'string'},
  },
  'splits': {
    'type': 'array',
    'minItems': 1,
    'description':
        'The legs of the rule, every one of them, for a rule that pays out '
        'as one group of several lines. Each leg takes what it states and '
        'falls back to the top-level field, except amount, foreign_amount and '
        'description, which each leg states itself; the top-level description '
        'then describes the rule.',
    'items': {
      'type': 'object',
      'required': ['amount', 'description'],
      'properties': {
        'description': {'type': 'string'},
        'amount': {'type': 'number', 'exclusiveMinimum': 0},
        'foreign_amount': {'type': 'number', 'exclusiveMinimum': 0},
        'foreign_currency_code': {'type': 'string'},
        'currency_code': {'type': 'string'},
        'source_id': {'type': 'string'},
        'destination_id': {'type': 'string'},
        'category_id': {'type': 'string'},
        'budget_id': {'type': 'string'},
        'bill_id': {'type': 'string'},
        'tags': {
          'type': 'array',
          'items': {'type': 'string'},
        },
      },
    },
  },
};

/// How far ahead a recurrence's own rows are looked for.
///
/// The app writes ahead at most 90 days, so half a year covers any horizon
/// anyone has set and still reads one window rather than the whole ledger.
const _futureRowHorizonDays = 183;

/// The rows FireRaccoon has already written ahead for [recurrence].
///
/// Firefly records no link from a written-ahead row back to the rule that
/// produced it, so the marker in the note is the only handle there is.
Future<List<Transaction>> _futureRowsFor(
  FireflyService api,
  Recurrence recurrence,
) async {
  final now = DateTime.now();
  final start = DateTime(now.year, now.month, now.day);
  final rows = await api.getTransactions(
    start: start,
    end: addCalendarDays(start, _futureRowHorizonDays),
  );
  return writeAheadRowsFor(recurrence: recurrence, transactions: rows);
}

/// [row] rewritten to say what [recurrence] now says, on [date].
///
/// [date] is null when the schedule did not move, or moved somewhere this row
/// has no occurrence left in, and the row then stays where it is: a row
/// somebody dated by hand keeps that date, and a rule that no longer covers a
/// row is not grounds for guessing a new one.
Transaction _rowFromRecurrence(
  Transaction row,
  Recurrence recurrence, {
  DateTime? date,
}) {
  final planned = writeAheadTransaction(recurrence, date ?? row.date);
  final rowLegs = row.resolvedSplits();
  // Legs pair with the row's journals by position. Firefly deletes a journal
  // the update leaves out and creates one it has no id for, so a rule that
  // gained or lost a line reshapes the row to match.
  final legs = [
    for (final (index, leg) in planned.resolvedSplits().indexed)
      leg.copyWith(
        id: row.id,
        journalId: index < rowLegs.length ? rowLegs[index].journalId : null,
        currencySymbol: row.currencySymbol,
        // What somebody wrote on the row, with the marker that is in it.
        notes: index < rowLegs.length ? rowLegs[index].notes : null,
        reconciled: index < rowLegs.length ? rowLegs[index].reconciled : false,
        // Firefly keeps what it has when a field is merely absent, so a rule
        // that dropped its budget has to say so.
        clearedFields: {
          if (leg.categoryId == null && leg.categoryName.isEmpty) ...[
            'category_id',
            'category_name',
          ],
          if (leg.budgetId == null && (leg.budgetName ?? '').isEmpty) ...[
            'budget_id',
            'budget_name',
          ],
          if (leg.billId == null) 'bill_id',
          if (leg.tags.isEmpty) 'tags',
        },
      ),
  ];
  return legs.length == 1
      ? legs.single
      : legs.first.copyWith(splits: legs, groupTitle: recurrence.title);
}

/// What a recurrence write did, or could have done, to the rows it had already
/// written ahead.
///
/// Reported whether or not the caller asked for them, because a caller that
/// declines still needs to know which rows are now out of step with the rule.
/// [action] is `update` or `delete`, naming both the key that counts what was
/// done and the parameter that would have asked for it.
Map<String, Object?> _futureRowsJson(
  List<Transaction> rows, {
  required String action,
  required int changed,
  required List<String> failed,
  Map<String, DateTime?> moves = const {},
}) => {
  'count': rows.length,
  '${action}d': changed,
  'transactions': [
    for (final row in rows)
      {
        'id': row.id,
        // The date the row was read on. Where the schedule moved, moves_to is
        // where it goes, and the count above says whether it went.
        'date': _dateOnly(row.date),
        if (moves[row.id] != null) 'moves_to': _dateOnly(moves[row.id]!),
        if (moves.containsKey(row.id) && moves[row.id] == null)
          'no_longer_scheduled': true,
        'description': row.description,
        'amount': row.totalAmount,
      },
  ],
  if (failed.isNotEmpty) 'failed_transaction_ids': failed,
  if (rows.isNotEmpty && changed == 0)
    'note':
        'FireRaccoon wrote these rows ahead from this rule and left them as '
        'they are.'
        '${moves.isEmpty ? '' : ' The schedule moved, so each row carries the '
                  'date it would take.'}'
        ' Pass ${action}_future_transactions: true to bring them along.',
};

/// An argument read over what is stored: an absent key keeps [stored], while a
/// key that is present wins even when it trims to nothing. That is what keeps
/// `title: ""` a refusal rather than a silent no-op.
String? _mergedText(Map<String, Object?> args, String key, String? stored) {
  if (!args.containsKey(key)) return stored;
  return (args[key] as String?)?.trim();
}

/// The lines of the rule, one per leg.
///
/// `splits` restates every leg: each takes what it states, then the top-level
/// field. Without it the legs are the stored ones, or one new leg, and a
/// top-level field reaches every leg over what it had stored. An amount or a
/// line description only ever belongs to one leg, so they reach the legs from
/// the top level only on a rule of one.
Future<List<RecurrenceTransactionInput>> _recurrenceLegs(
  Map<String, Object?> args,
  FireflyService api, {
  Recurrence? current,
}) async {
  final stored = current?.transactions ?? const <RecurrenceTransactionLine>[];
  final splits = args['splits'];
  final List<Map<String, Object?>> own;
  final List<RecurrenceTransactionLine?> bases;
  if (splits != null) {
    if (splits is! List || splits.isEmpty) {
      throw ArgumentError('splits must be a non-empty array');
    }
    for (final key in const ['amount', 'foreign_amount']) {
      if (args.containsKey(key)) {
        throw ArgumentError('$key goes on each leg in splits, not beside them');
      }
    }
    own = [
      for (final (index, leg) in splits.indexed)
        if (leg is Map<String, Object?>)
          leg
        else
          throw ArgumentError('splits[$index] must be an object'),
    ];
    bases = List.filled(own.length, null);
  } else {
    if (stored.length > 1) {
      for (final key in const ['amount', 'foreign_amount']) {
        if (args.containsKey(key)) {
          throw ArgumentError(
            'This rule has ${stored.length} legs and one $key does not say '
            'how to divide it. Pass splits to restate the legs.',
          );
        }
      }
    }
    bases = stored.isEmpty ? [null] : stored;
    own = [for (final _ in bases) const {}];
  }
  final single = splits == null && bases.length == 1;
  // Firefly pairs submitted legs with stored ones by id, and drops every
  // update when any leg on either side is left unpaired. Ids go out only when
  // the counts match; otherwise none do, and it replaces the lines whole.
  final keepIds = own.length == stored.length;

  String? primary;
  final legs = <RecurrenceTransactionInput>[];
  for (final (index, leg) in own.indexed) {
    final base = bases[index];
    final label = splits == null ? '' : 'splits[$index].';
    bool has(String key) =>
        leg.containsKey(key) ||
        (args.containsKey(key) &&
            (single ||
                !const {
                  'amount',
                  'foreign_amount',
                  'description',
                }.contains(key)));
    Object? read(String key) => leg.containsKey(key) ? leg[key] : args[key];
    String? text(String key, String? storedValue) =>
        has(key) ? (read(key) as String?)?.trim() : storedValue;

    final amount = has('amount')
        ? (read('amount') as num?)?.toDouble()
        : base?.amount;
    if (amount == null || amount <= 0) {
      throw ArgumentError('${label}amount must be greater than zero');
    }
    final description = text('description', base?.description);
    if (description == null || description.isEmpty) {
      throw ArgumentError('${label}description is required');
    }
    final sourceId = text('source_id', base?.sourceId);
    if (sourceId == null || sourceId.isEmpty) {
      throw ArgumentError('${label}source_id is required');
    }
    final destinationId = text('destination_id', base?.destinationId);
    if (destinationId == null || destinationId.isEmpty) {
      throw ArgumentError('${label}destination_id is required');
    }
    var currency = text('currency_code', base?.currencyCode);
    if (currency == null || currency.isEmpty) {
      currency = primary ??= (await api.getPrimaryCurrency()).code;
    }
    legs.add(
      RecurrenceTransactionInput(
        id: keepIds ? stored[index].id : null,
        description: description,
        amount: amount,
        currencyCode: currency,
        foreignAmount: has('foreign_amount')
            ? (read('foreign_amount') as num?)?.toDouble()
            : base?.foreignAmount,
        foreignCurrencyCode: text(
          'foreign_currency_code',
          base?.foreignCurrencyCode,
        ),
        sourceId: sourceId,
        destinationId: destinationId,
        budgetId: has('budget_id')
            ? read('budget_id') as String?
            : base?.budgetId,
        categoryId: has('category_id')
            ? read('category_id') as String?
            : base?.categoryId,
        billId: has('bill_id') ? read('bill_id') as String? : base?.billId,
        tags: has('tags') ? _strList(read('tags')) : base?.tags ?? const [],
      ),
    );
  }
  return legs;
}

/// The schedule [args] ask for over the [stored] one.
///
/// The arguments describe a single repetition, so they change the first. Any
/// other the rule has is carried as it is, or the update would drop it.
List<RecurrenceRepetitionInput> _repetitions(
  Map<String, Object?> args,
  List<RecurrenceRepetition> stored,
) {
  final first = stored.firstOrNull;
  return [
    RecurrenceRepetitionInput(
      type: args.containsKey('repetition_type')
          ? _requireEnum(
              RecurrenceRepetitionType.values,
              args['repetition_type'] as String?,
              (v) => v.apiValue,
              'repetition_type',
            )
          : first?.type ?? RecurrenceRepetitionType.monthly,
      moment: (args['moment'] as String?) ?? first?.moment ?? '',
      skip: (args['skip'] as num?)?.toInt() ?? first?.skip ?? 0,
      weekend: args.containsKey('weekend')
          ? _requireEnum(
              RecurrenceWeekendMode.values,
              args['weekend'] as String?,
              (v) => v.name,
              'weekend',
            )
          : first?.weekend ?? RecurrenceWeekendMode.createAnyway,
    ),
    for (final other in stored.skip(1)) other.toInput(),
  ];
}

/// Builds the complete rule Firefly wants from the arguments and, on an update,
/// from [current].
///
/// Firefly replaces a recurrence wholesale: every field missing from the request
/// comes back reset, whether or not the caller meant to touch it. So an update
/// merges over the stored rule, and only a create starts from nothing.
Future<RecurrenceInput> _recurrenceInput(
  Map<String, Object?> args,
  FireflyService api, {
  Recurrence? current,
}) async {
  final title = _mergedText(args, 'title', current?.title);
  if (title == null || title.isEmpty) throw ArgumentError('title is required');
  final firstDate =
      _optionalDate(args['first_date'], 'first_date') ?? current?.firstDate;
  if (firstDate == null) throw ArgumentError('first_date is required');
  final transactions = await _recurrenceLegs(args, api, current: current);

  var notes = args.containsKey('notes')
      ? args['notes'] as String?
      : current?.notes;
  if (args.containsKey('schedule_rule')) {
    final raw = (args['schedule_rule'] as String?)?.trim() ?? '';
    RecurrenceScheduleRule? rule;
    if (raw.isNotEmpty) {
      try {
        rule = RecurrenceScheduleRule.parse(raw);
      } on FormatException catch (error) {
        throw ArgumentError('schedule_rule: ${error.message}');
      }
    }
    notes = notesWithScheduleRule(notes, rule);
  } else if (args.containsKey('notes')) {
    // A rule the caller did not name survives a notes rewrite, the way every
    // other field they did not name does. One written into the notes by hand
    // wins, since naming it there is naming it.
    notes = notesWithScheduleRule(
      notes,
      scheduleRuleFromNotes(notes) ?? current?.scheduleRule,
    );
  }

  if (args['description'] == '' && (current?.description ?? '').isNotEmpty) {
    throw ArgumentError(
      'Firefly III cannot empty the description of a recurring transaction '
      'through its API, so nothing was saved.',
    );
  }

  return RecurrenceInput(
    type: args.containsKey('type') || current == null
        ? _requireEnum(
            RecurrenceTransactionType.values,
            args['type'] as String?,
            (v) => v.apiValue,
            'type',
          )
        : current.type,
    title: title,
    description: args.containsKey('description')
        ? args['description'] as String?
        : current?.description,
    firstDate: firstDate,
    repeatUntil: args.containsKey('repeat_until')
        ? _optionalDate(args['repeat_until'], 'repeat_until')
        : current?.repeatUntil,
    nrOfRepetitions: args.containsKey('nr_of_repetitions')
        ? (args['nr_of_repetitions'] as num?)?.toInt()
        : current?.nrOfRepetitions,
    applyRules: args['apply_rules'] as bool? ?? current?.applyRules ?? true,
    active: args['active'] as bool? ?? current?.active ?? true,
    // Null is left as it is, and a rule just dropped may have been all of it.
    notes: notes ?? '',
    repetitions: _repetitions(args, current?.repetitions ?? const []),
    transactions: transactions,
  );
}

ProjectionType _projectionType(String? raw) {
  final name = raw ?? 'savings';
  for (final value in ProjectionType.values) {
    if (value.name == name) return value;
  }
  throw ArgumentError(
    'Invalid projection_type "$name". '
    'Expected one of: ${ProjectionType.values.map((e) => e.name).join(', ')}.',
  );
}

DashboardPeriod _dashboardPeriod(String? raw) {
  final name = raw ?? 'thisMonth';
  for (final value in DashboardPeriod.values) {
    if (value.name == name) return value;
  }
  throw ArgumentError(
    'Invalid period "$name". '
    'Expected one of: ${DashboardPeriod.values.map((e) => e.name).join(', ')}.',
  );
}

/// Where an MCP server sends Firefly traffic, and with what bearer.
///
/// In server mode [baseUrl] is the BFF proxy (`<host>/api/firefly`) and [bearer]
/// is the caller's agent key, so the Firefly PAT never enters this process. On
/// desktop it is the app's own saved Firefly connection.
class FireflyTarget {
  const FireflyTarget({
    required this.baseUrl,
    required this.bearer,
    this.proxyCookie,
  });

  const FireflyTarget.unconfigured()
    : baseUrl = '',
      bearer = '',
      proxyCookie = null;

  final String baseUrl;
  final String bearer;

  /// A reverse proxy session the app signed in for, sent as a Cookie header.
  ///
  /// Cosmos Cloud gates a route on its own cookie and strips it before
  /// forwarding, so without this an agent reaches the sign-in page rather than
  /// the ledger, whatever the Firefly token says.
  final String? proxyCookie;

  bool get isConfigured => baseUrl.isNotEmpty && bearer.isNotEmpty;

  String get normalizedBaseUrl => baseUrl.endsWith('/')
      ? baseUrl.substring(0, baseUrl.length - 1)
      : baseUrl;
}

/// Builds the FireRaccoon MCP tool catalog.
///
/// Tools take no credentials. [target] is fixed when the server starts, from
/// the agent key the process authenticated with or the desktop app's saved
/// connection, so an agent can never widen its own reach through arguments.

/// A resolver candidate, without the identifier it matched on.
///
/// The matcher needs the IBAN and the account number; the transcript does not.
/// A last-four hint is enough for a person to confirm the right account without
/// putting the identifier itself on the wire.
Map<String, Object?> _accountCandidateJson(AccountCandidate candidate) {
  final account = candidate.account;
  final iban = account.iban?.trim() ?? '';
  final number = account.accountNumber?.trim() ?? '';
  final String? hint;
  if (candidate.matchedOn.contains('account_number') && number.length >= 4) {
    hint = 'account number ending ${number.substring(number.length - 4)}';
  } else if (candidate.matchedOn.any((m) => m.startsWith('iban')) &&
      iban.length >= 4) {
    hint = 'iban ending ${iban.substring(iban.length - 4)}';
  } else {
    hint = null;
  }
  return {
    'account_id': account.id,
    'name': account.name,
    'normalized_name': foldAccountName(account.name),
    'type': account.type,
    'role': account.role,
    'currency_code': account.currencyCode,
    'active': account.active,
    'has_iban': iban.isNotEmpty,
    'has_account_number': number.isNotEmpty,
    'identifier_hint': hint,
    'matched_on': candidate.matchedOn,
    'confidence': candidate.confidence.name,
    'requires_confirmation': candidate.confidence != MatchConfidence.exact,
    'score': candidate.score,
    'reasons': candidate.reasons,
  };
}

Map<String, Object?> _legJson(LedgerLeg leg) => {
  'transaction_id': leg.transactionId,
  'journal_id': leg.journalId,
  'split_index': leg.isSplitGroup ? leg.index : null,
  'date': _dateOnly(leg.date),
  'signed_amount': leg.signedAmount,
  'description': leg.split.description,
};

Map<String, Object?> _statementMatchJson(StatementMatch match) => {
  'row_id': match.row.rowId,
  ..._legJson(match.leg),
  // More than one when a single bank line settled a whole split journal, in
  // which case no individual leg is the match and the sum is what agreed.
  'legs_consumed': match.legsConsumed,
  'group_amount': match.groupAmount,
  'statement_amount': match.row.amount,
  'recorded_amount': match.recordedAmount,
  'amount_delta': match.amountDelta,
  'amount_delta_pct': match.amountDeltaPct,
  'date_delta_days': match.dateDeltaDays,
  'date_field_used': match.dateFieldUsed,
  'reasons': match.reasons,
  'blocked_reason': match.blockedReason,
};

List<McpTool> buildTools({
  required FireflyTarget target,
  http.Client? httpClient,
  AgentIdentity? identity,
  BackupStore? backups,
  String? appVersion,

  /// What a backup sealed through these tools is derived with; only tests
  /// lower it.
  int backupSealIterations = kBackupPbkdf2Iterations,
}) {
  /// [requestTimeout] and [readMaxAttempts] are for a read that walks the
  /// whole ledger, which needs a ceiling the ordinary one would kill. Left
  /// alone for everything else, including every write: a long ceiling on a
  /// write buys nothing and delays the report that it failed.
  FireflyService service({Duration? requestTimeout, int? readMaxAttempts}) {
    if (!target.isConfigured) {
      throw const FireflyNotConnectedException(
        'No Firefly connection: start the server with FIRERACCOON_URL and '
        'FIRERACCOON_API_KEY, or run it from the FireRaccoon desktop app.',
      );
    }
    return FireflyApiService(
      serverUrl: target.normalizedBaseUrl,
      apiToken: target.bearer,
      client: _proxyClient(httpClient, target),
      requestTimeout: requestTimeout ?? kFireflyRequestTimeout,
      readMaxAttempts: readMaxAttempts ?? 3,
    );
  }

  /// A client for a whole-ledger read.
  FireflyService ledgerWalkService() => service(
    requestTimeout: kFireflyLedgerWalkTimeout,
    readMaxAttempts: kFireflyLedgerWalkAttempts,
  );

  /// The forecast the dashboard's top-up notes read, [days] ahead, over the
  /// asset accounts that are not cards. A card's statement is paid from
  /// where its last payback came from, as the app does until one is picked.
  /// [ledger] saves a second read when the caller already holds one that
  /// reaches from a year back through the rows written ahead.
  Future<List<CashForecast>> cashForecastsAhead(
    FireflyService api, {
    int days = kCashForecastDays,
    List<Transaction>? ledger,
  }) async {
    final accounts = await api.getAccounts();
    final transactions = ledger ?? await api.getTransactions();
    final kinds = accountCategoriesFrom(
      await api.getPreference(kAccountClassificationPreferenceKey),
    );
    final now = DateTime.now();
    final prognosis = AccountPrognosisService.compute(
      accounts: accounts,
      transactions: transactions,
      bills: await api.getBills(),
      recurrences: await api.getRecurrences(),
      cardPayments: [
        for (final card in accounts)
          if (card.active && isCreditCardAccount(card))
            if (cardPaybackAccount(
                  card: card,
                  accounts: accounts,
                  transactions: transactions,
                )
                case final payback?)
              ?projectCardPayment(
                card: card,
                paybackAccount: payback,
                transactions: transactions,
                today: now,
              ),
      ],
      options: PrognosisOptions(
        reference: now,
        horizon: PrognosisHorizon.customDate,
        customHorizonDate: DateTime(now.year, now.month, now.day + days),
      ),
    );
    return cashForecasts(
      prognosis,
      accountIds: {
        for (final account in assetAccounts(accounts))
          if (getCategoryForAccount(account, kinds) !=
              AccountCategory.creditCard)
            account.id,
      },
      reference: now,
      days: days,
    );
  }

  /// Null where nothing can keep a backup, which is every client that reaches
  /// Firefly directly rather than through FireRaccoon.
  BackupService? backupService() => backups == null
      ? null
      : BackupService(
          ledgerWalkService(),
          backups,
          sealIterations: backupSealIterations,
        );

  /// One authenticated GET against the configured Firefly, or null when the
  /// server could not be reached at all.
  Future<http.Response?> fetch(http.Client client, String path) async {
    try {
      return await client.get(
        Uri.parse('${target.normalizedBaseUrl}$path'),
        headers: {
          'Authorization': 'Bearer ${target.bearer}',
          'Accept': 'application/json',
          if (target.proxyCookie != null) 'Cookie': target.proxyCookie!,
        },
      );
    } on Object {
      return null;
    }
  }

  /// Live answer to "are we connected, to what, and as whom".
  ///
  /// Never throws. This is the call an agent makes to find out whether the rest
  /// of the catalog can work at all, so a server that is down has to come back
  /// as a reported state rather than as the failure it would be anywhere else.
  Future<Map<String, Object?>> backendStatus() async {
    if (!target.isConfigured) {
      return {
        'configured': false,
        'connected': false,
        'url': null,
        'reason':
            'No Firefly III connection. Connect a server in FireRaccoon '
            'Settings, or start this server with FIRERACCOON_URL and '
            'FIRERACCOON_API_KEY.',
      };
    }
    final url = target.normalizedBaseUrl;
    final client = httpClient ?? http.Client();
    try {
      // Timed here because only FireRaccoon gets past a sign-in gateway: a
      // probe from outside meets the gateway's fast redirect and reports a
      // healthy round trip while Firefly is never touched.
      final clock = Stopwatch()..start();
      final about = await fetch(client, '/api/v1/about');
      clock.stop();
      if (about == null) {
        return {
          'configured': true,
          'connected': false,
          'url': url,
          'reason': 'Firefly III at $url did not answer.',
        };
      }
      if (isProxyLoginRedirect(about.statusCode, about.headers)) {
        return {
          'configured': true,
          'connected': true,
          'authorized': false,
          'url': url,
          'proxy': 'cosmos',
          'reason':
              'A Cosmos Cloud route stands in front of $url and this server '
              'has no session for it. Sign in to Cosmos in the FireRaccoon '
              'app; MCP carries the session the app holds.',
        };
      }
      if (about.statusCode == 401 || about.statusCode == 403) {
        return {
          'configured': true,
          'connected': true,
          'authorized': false,
          'url': url,
          'reason':
              'Firefly III at $url rejected the token (${about.statusCode}).',
        };
      }
      if (about.statusCode != 200) {
        return {
          'configured': true,
          'connected': false,
          'url': url,
          'reason': 'Firefly III at $url answered ${about.statusCode}.',
        };
      }
      // A sign-in gateway answers /about with its login page and a 200. Taking
      // that for Firefly reported a healthy backend while every data call
      // failed, so the version /about owes is the proof the API answered.
      final page = isWebPage(about);
      final version = _aboutJson(about.body);
      if (page || version['firefly_version'] == null) {
        return {
          'configured': true,
          'connected': true,
          'authorized': false,
          'url': url,
          'reason': page
              ? webPageReason(Uri.parse(url).origin)
              : '$url answered /api/v1/about without a Firefly III version, '
                    'so it is not the Firefly III API.',
        };
      }
      // Both are extra colour on a connection already proved by /about, so a
      // refusal here narrows what is reported rather than sinking the whole
      // status: /api/v1/users is owner-only and 403s for everybody else.
      final user = await fetch(client, '/api/v1/about/user');
      final users = await fetch(client, '/api/v1/users');
      return {
        'configured': true,
        'connected': true,
        'authorized': true,
        'url': url,
        ...version,
        'latency_ms': clock.elapsedMilliseconds,
        'request_timeout_ms': kFireflyRequestTimeout.inMilliseconds,
        'via': target.proxyCookie == null ? 'direct' : 'proxy_session',
        'user': _currentUserJson(user),
        'user_count': _userCount(users),
      };
    } finally {
      if (httpClient == null) client.close();
    }
  }

  // Filled once the list below is built, so get_capabilities reports the tools
  // that actually exist rather than a second list someone has to remember.
  final toolNames = <String>[];
  final tools = <McpTool>[
    McpTool(
      name: 'find_account',
      description:
          'Resolve raw bank text to an account. Matches on account number and '
          'IBAN first, then on the name, and returns ranked candidates with '
          'the reason each matched rather than picking one. Identifiers are '
          'never returned, only a last-four hint.',
      inputSchema: {
        'type': 'object',
        'properties': {
          'query': {
            'type': 'string',
            'description':
                "Raw bank text, such as 'Joint Current 12 345 678'. Give this "
                'or queries, not both.',
          },
          'queries': {
            'type': 'array',
            'items': {'type': 'string'},
            'maxItems': 200,
            'description':
                'Several texts resolved against one read of the chart of '
                'accounts. A ledger with a couple of thousand payees takes '
                'seconds to read, so resolving a statement a row at a time '
                'pays that cost once per row.',
          },
          'types': {
            'type': 'array',
            'items': {
              'type': 'string',
              'enum': ['asset', 'liability', 'expense', 'revenue'],
            },
            'description': 'Account types to search. Defaults to all four.',
          },
          'iban': {
            'type': 'string',
            'description': 'An IBAN you already hold, to confirm against.',
          },
          'account_number': {'type': 'string'},
          'limit': {
            'type': 'integer',
            'minimum': 1,
            'maximum': 25,
            'default': 5,
          },
        },
      },
      run: (args) async {
        final single = (args['query'] as String?)?.trim();
        final batch = [
          for (final raw in _strList(args['queries']))
            if (raw.trim().isNotEmpty) raw.trim(),
        ];
        if (single != null && single.isNotEmpty && batch.isNotEmpty) {
          return _badInput('give query or queries, not both');
        }
        final queries = batch.isNotEmpty
            ? batch
            : (single == null || single.isEmpty ? const <String>[] : [single]);
        if (queries.isEmpty) return _badInput('query or queries is required');
        if (queries.length > 200) {
          return _badInput('queries must not exceed 200 entries');
        }
        final requested = _strList(args['types']);
        const known = ['asset', 'liability', 'expense', 'revenue'];
        for (final type in requested) {
          if (!known.contains(type)) {
            return _badInput('unknown account type: $type');
          }
        }
        final types = requested.isEmpty ? known : requested;
        final limit = (args['limit'] as num?)?.toInt() ?? 5;
        if (limit < 1 || limit > 25) {
          return _badInput('limit must be between 1 and 25');
        }

        // Read once, however many texts are being resolved.
        final accounts = await service().getAccounts(types: types);
        final iban = (args['iban'] as String?)?.trim();
        final accountNumber = (args['account_number'] as String?)?.trim();

        Map<String, Object?> resolve(String text) {
          final resolution = resolveAccountCandidates(
            accounts: accounts,
            query: text,
            iban: iban,
            accountNumber: accountNumber,
            limit: limit,
          );
          return {
            'query': text,
            'normalized_query': foldAccountName(text),
            'query_digits': digitsOnly(text),
            'candidate_count': resolution.candidates.length,
            'ambiguous': resolution.ambiguous,
            'skipped_blank_names': resolution.skippedBlankNames,
            'collisions': [
              for (final entry in resolution.collisions.entries)
                {'key': entry.key, 'account_ids': entry.value},
            ],
            'warnings': resolution.warnings,
            'candidates': [
              for (final candidate in resolution.candidates)
                _accountCandidateJson(candidate),
            ],
          };
        }

        final header = {
          'ok': true,
          'searched_types': types,
          'accounts_read': accounts.length,
          'ambiguity_band': kAmbiguityBand,
        };
        // A single query keeps its flat shape so an existing caller is
        // unaffected; a batch reports one entry per text.
        if (batch.isEmpty) return {...header, ...resolve(queries.single)};
        return {
          ...header,
          'results': [for (final text in queries) resolve(text)],
        };
      },
    ),
    McpTool(
      name: 'match_statement',
      description:
          'Match bank statement rows against what is recorded on an account. '
          'Returns matched, near-matched and missing rows with the arithmetic '
          'that proves the classification. Tolerances are fixed and echoed in '
          'the response; a row whose amount cannot be read is returned for a '
          'person to settle rather than guessed.',
      inputSchema: {
        'type': 'object',
        'required': ['account_id', 'start_date', 'end_date', 'rows'],
        'properties': {
          'account_id': {
            'type': 'string',
            'description': 'Account id, never a name. Use find_account first.',
          },
          'start_date': {'type': 'string', 'description': 'YYYY-MM-DD.'},
          'end_date': {
            'type': 'string',
            'description': 'YYYY-MM-DD, inclusive.',
          },
          'opening_balance': {'type': 'string'},
          'closing_balance': {'type': 'string'},
          'amount_format': {
            'type': 'string',
            'enum': ['auto', 'dot', 'comma'],
            'default': 'auto',
          },
          'rows': {
            'type': 'array',
            'minItems': 1,
            'maxItems': kStatementMaxRows,
            'items': {
              'type': 'object',
              'required': ['row_id', 'date', 'amount'],
              'properties': {
                'row_id': {'type': 'string'},
                'date': {'type': 'string'},
                'book_date': {'type': 'string'},
                'amount': {
                  'type': 'string',
                  'description': 'Signed. Raw bank text is accepted.',
                },
                'text': {'type': 'string'},
              },
            },
          },
        },
      },
      run: (args) async {
        final accountId = (args['account_id'] as String?)?.trim();
        if (accountId == null || accountId.isEmpty) {
          return _badInput('account_id is required');
        }
        final DateTime? start;
        final DateTime? inclusiveEnd;
        try {
          start = _optionalDate(args['start_date'], 'start_date');
          inclusiveEnd = _optionalDate(args['end_date'], 'end_date');
        } on ArgumentError catch (e) {
          return _badInput('${e.message}');
        }
        if (start == null) return _badInput('start_date is required');
        if (inclusiveEnd == null) return _badInput('end_date is required');
        if (inclusiveEnd.isBefore(start)) {
          return _badInput('end_date must not precede start_date');
        }

        final rawRows = args['rows'];
        if (rawRows is! List || rawRows.isEmpty) {
          return _badInput('rows must list at least one statement row');
        }
        if (rawRows.length > kStatementMaxRows) {
          return _badInput(
            'rows must not exceed $kStatementMaxRows entries; '
            'split the statement into windows at dates where the balances '
            'already agree, so no pair is cut in half',
          );
        }
        final parsedRows = <RawStatementRow>[];
        for (final entry in rawRows) {
          if (entry is! Map) return _badInput('each row must be an object');
          final row = entry.cast<String, Object?>();
          final rowId = (row['row_id'] as String?)?.trim();
          if (rowId == null || rowId.isEmpty) {
            return _badInput('every row needs a row_id');
          }
          final DateTime? date;
          final DateTime? bookDate;
          try {
            date = _optionalDate(row['date'], 'date');
            bookDate = _optionalDate(row['book_date'], 'book_date');
          } on ArgumentError catch (e) {
            return _badInput('row $rowId: ${e.message}');
          }
          if (date == null) return _badInput('row $rowId needs a date');
          final amount = row['amount'];
          if (amount == null) return _badInput('row $rowId needs an amount');
          parsedRows.add(
            RawStatementRow(
              rowId: rowId,
              date: date,
              bookDate: bookDate,
              rawAmount: '$amount',
              text: row['text'] as String?,
            ),
          );
        }

        final format = (args['amount_format'] as String?) ?? 'auto';
        if (!const ['auto', 'dot', 'comma'].contains(format)) {
          return _badInput('amount_format must be auto, dot or comma');
        }
        final grammar = switch (format) {
          'dot' => AmountGrammar.dotDecimal,
          'comma' => AmountGrammar.commaDecimal,
          _ => null,
        };

        final parsed = parseStatementRows(
          rows: parsedRows,
          openingBalance: args['opening_balance'] as String?,
          closingBalance: args['closing_balance'] as String?,
          amountFormat: grammar,
        );
        if (parsed is StatementParseFailure) {
          return _badInput('${parsed.field}: ${parsed.message}');
        }
        final settled = parsed as StatementParsed;

        final api = service();
        final accounts = await api.getAccounts(
          types: const ['asset', 'liability'],
        );
        final account = accounts.where((a) => a.id == accountId).firstOrNull;
        if (account == null) {
          return _badInput('no asset or liability account with id $accountId');
        }

        // Padded by the widest tolerance the matcher will pair across, at both
        // ends. Padding only the end meant a transaction the ledger dates the
        // day before the statement's first row was never fetched, so it came
        // back as missing and writing it would have duplicated what was
        // already there. Legs outside the period stay matchable and are
        // reported under excluded.fetched_outside_period.
        final recorded = await api.getAccountTransactions(
          accountId,
          start: addCalendarDays(start, -kStatementNearDateToleranceDays),
          end: addCalendarDays(
            inclusiveEnd,
            kStatementNearDateToleranceDays + 1,
          ),
        );

        final plan = matchStatementRows(
          accountId: accountId,
          rows: settled.rows,
          recorded: recorded,
          periodStart: start,
          periodEnd: inclusiveEnd,
          currencyCode: account.currencyCode,
          openingBalance: settled.openingBalance,
          closingBalance: settled.closingBalance,
          needsInput: settled.needsInput,
        );

        final arithmetic = plan.arithmetic;
        return {
          'ok': true,
          'account': {
            'id': account.id,
            'name': account.name,
            'currency_code': account.currencyCode,
          },
          'window': {
            'start': _dateOnly(start),
            'end': _dateOnly(inclusiveEnd),
            'date_tolerance_days': kStatementDateToleranceDays,
            'near_date_tolerance_days': kStatementNearDateToleranceDays,
            'near_amount_tolerance_pct': kStatementNearAmountTolerancePct,
            'amount_equality_tolerance': kAmountEqualityTolerance,
          },
          'parse': {
            'amount_format_used': settled.grammar.name,
            'rows_read': settled.rows.length,
            'rows_needing_input': settled.needsInput.length,
          },
          'matched': [
            for (final match in plan.matched) _statementMatchJson(match),
          ],
          'near_matches': [
            for (final match in plan.near) _statementMatchJson(match),
          ],
          'missing': [
            for (final row in plan.missing)
              {
                'row_id': row.rowId,
                'date': _dateOnly(row.date),
                'amount': row.amount,
                'text': row.text,
              },
          ],
          'needs_input': [
            for (final row in plan.needsInput)
              {
                'row_id': row.rowId,
                'raw_amount': row.rawAmount,
                'reason': row.reason,
                'candidates': row.candidates,
              },
          ],
          'unmatched_recorded': [
            for (final leg in plan.unmatchedRecorded) _legJson(leg),
          ],
          'excluded': {
            'foreign_currency_splits': plan.excludedForeignCurrencySplits,
            'fetched_outside_period': plan.excludedOutsidePeriod,
          },
          'arithmetic': {
            'statement_rows_sum': arithmetic.statementRowsSum,
            'recorded_sum': arithmetic.recordedSum,
            'rows_minus_recorded': arithmetic.rowsMinusRecorded,
            'opening_balance': arithmetic.openingBalance,
            'closing_balance': arithmetic.closingBalance,
            'balance_gap': arithmetic.balanceGap,
            'missing_rows_sum': arithmetic.missingRowsSum,
            'gap_closed_by_plan': arithmetic.gapClosedByPlan,
            'agrees': arithmetic.agrees,
            'disagreement_reason': arithmetic.disagreementReason,
          },
          'statement_self_check': plan.selfCheck == null
              ? null
              : {
                  'opening': plan.selfCheck!.opening,
                  'rows_sum': plan.selfCheck!.rowsSum,
                  'implied_closing': plan.selfCheck!.impliedClosing,
                  'stated_closing': plan.selfCheck!.statedClosing,
                  'agrees': plan.selfCheck!.agrees,
                },
        };
      },
    ),
    McpTool(
      name: 'get_capabilities',
      description:
          'Return FireRaccoon MCP server capabilities, tool names, app version, '
          'and live backend status: whether Firefly III is connected, which '
          'server, which version, and how many users it holds. Call this first; '
          'a disconnected backend is reported here rather than surfacing as a '
          'failure from every other tool.',
      inputSchema: const {'type': 'object', 'properties': {}},
      run: (_) async => {
        'ok': true,
        'version': _mcpVersion,
        'app': {
          'name': 'FireRaccoon',
          // Whether this server can reach a route that stands in front of
          // Firefly, so an agent knows a sign-in is owed before it starts.
          'proxy_session': target.proxyCookie != null,
          // Null off the desktop app and the packaged server, which are the
          // only two hosts that know their own release.
          'version': appVersion,
          'mcp_version': _mcpVersion,
        },
        // Live, so an agent learns the connection is down from the tool it was
        // going to call anyway.
        'backend': await backendStatus(),
        'tools': [...toolNames]..sort(),
        // Sorted so this and the schema's list compare by membership, not by
        // the order two hand-maintained lists happen to be in.
        'write_tools': [..._writeToolNames]..sort(),
        // Who the presented key belongs to. The same block comes back from
        // initialize, and repeating it here means an agent that has been
        // running a while does not have to have kept that first response.
        'identity': identity == null
            ? null
            : {
                'key_id': identity.keyId,
                'person_id': identity.personId,
                'person_name': identity.personName,
                'role': identity.role,
                'can_write': identity.canWrite,
              },
        'auth': {
          'credential': 'FireRaccoon agent key',
          'env': ['FIRERACCOON_URL', 'FIRERACCOON_API_KEY'],
          'tcp_param': 'initialize.params.apiKey',
          'note':
              'Keys are issued per agent in FireRaccoon Settings and inherit '
              'their person\'s role. Firefly III credentials are never accepted '
              'here; the server holds the PAT.',
        },
      },
    ),
    McpTool(
      name: 'check_connection',
      description:
          'Report whether Firefly III is connected, which server, which '
          'version, and how many users it holds.',
      inputSchema: const {'type': 'object', 'properties': {}},
      run: (_) async {
        final status = await backendStatus();
        final connected = status['connected'] == true;
        final authorized = status['authorized'] != false;
        return {
          'ok': connected && authorized,
          if (!target.isConfigured)
            'code': 'not_connected'
          else if (!connected)
            'code': 'backend_unreachable'
          else if (!authorized)
            'code': 'backend_unauthorized',
          ...status,
          if (status['reason'] != null) 'error': status['reason'],
        };
      },
    ),
    McpTool(
      name: 'get_current_user',
      description: 'Fetch the authenticated Firefly III user profile.',
      inputSchema: const {'type': 'object', 'properties': {}},
      run: (args) async {
        final api = service();
        final user = await api.getCurrentUser();
        return {
          'ok': true,
          'user': {
            'id': user.id,
            'email': user.email,
            'display_name': user.displayName,
          },
        };
      },
    ),
    McpTool(
      name: 'get_primary_currency',
      description: 'Fetch the primary currency configured in Firefly III.',
      inputSchema: const {'type': 'object', 'properties': {}},
      run: (args) async {
        final api = service();
        final currency = await api.getPrimaryCurrency();
        return {
          'ok': true,
          'currency': {
            'id': currency.id,
            'code': currency.code,
            'name': currency.name,
            'symbol': currency.symbol,
          },
        };
      },
    ),
    McpTool(
      name: 'set_primary_currency',
      writes: true,
      description: 'Set the primary currency in Firefly III.',
      inputSchema: {
        'type': 'object',
        'required': ['code'],
        'properties': {
          'code': {
            'type': 'string',
            'description': 'ISO currency code (e.g. EUR, USD).',
          },
        },
      },
      run: (args) async {
        final code = args['code'] as String?;
        if (code == null || code.isEmpty) {
          return _badInput('code is required');
        }
        final api = service();
        await api.setPrimaryCurrency(code);
        final currency = await api.getPrimaryCurrency();
        return {
          'ok': true,
          'currency': {
            'id': currency.id,
            'code': currency.code,
            'name': currency.name,
            'symbol': currency.symbol,
          },
        };
      },
    ),
    McpTool(
      name: 'get_accounts',
      description:
          'List Firefly III accounts with balances. Defaults to the accounts you '
          'own (asset and liability). Pass types to reach payees: an expense '
          'account is who you paid, a revenue account is who paid you. '
          'reconciliation reaches the accounts Firefly puts the other side of '
          'a correction against, which it names and makes itself.',
      inputSchema: const {
        'type': 'object',
        'properties': {
          'types': {
            'type': 'array',
            'items': {
              'type': 'string',
              'enum': [
                'asset',
                'liability',
                'expense',
                'revenue',
                'reconciliation',
              ],
            },
            'default': ['asset', 'liability'],
            'description':
                'Account types to include. Use expense and revenue to list '
                'existing payees before creating a new one, reconciliation to '
                'see what Firefly made for a correction.',
          },
        },
      },
      run: (args) async {
        final api = service();
        final types = _strList(args['types']);
        const allowed = {
          'asset',
          'liability',
          'expense',
          'revenue',
          // Firefly makes one of these per account it has reconciled and
          // names it itself. Nothing here could see them, so a correction
          // that went against one could not be checked afterwards.
          'reconciliation',
        };
        final unknown = types.where((t) => !allowed.contains(t)).toList();
        if (unknown.isNotEmpty) {
          return _badInput(
            'unknown account types: ${unknown.join(', ')}. '
            'Expected any of: ${allowed.join(', ')}.',
          );
        }
        final accounts = types.isEmpty
            ? await api.getAccounts()
            : await api.getAccounts(types: types);
        return {
          'ok': true,
          'count': accounts.length,
          'types': types.isEmpty ? const ['asset', 'liability'] : types,
          'accounts': accounts.map(_accountJson).toList(),
        };
      },
    ),
    McpTool(
      name: 'get_transactions',
      description:
          'Fetch transactions, optionally by account and date range. With no '
          'arguments: everything from the last 365 days. With page, limit or '
          'reconciled and no dates: pages over the whole ledger, newest first.',
      inputSchema: {
        'type': 'object',
        'properties': {
          'account_id': {
            'type': 'string',
            'description':
                'When set, fetch transactions for this account only.',
          },
          'page': {'type': 'integer', 'minimum': 1, 'default': 1},
          'limit': {
            'type': 'integer',
            'minimum': 1,
            'maximum': 500,
            'default': 50,
          },
          'start_date': {
            'type': 'string',
            'description':
                'Only transactions on or after this date (YYYY-MM-DD). Pair with '
                'end_date to match a bank statement period.',
          },
          'end_date': {
            'type': 'string',
            'description':
                'Only transactions on or before this date (YYYY-MM-DD).',
          },
          'reconciled': {
            'description': 'Filter by reconciliation status: all, true/reconciled, or false/unreconciled.',
            'oneOf': [
              {'type': 'boolean'},
              {
                'type': 'string',
                'enum': ['all', 'true', 'false', 'reconciled', 'unreconciled'],
              },
            ],
            'default': 'all',
          },
        },
      },
      run: (args) async {
        final api = service();
        final accountId = args['account_id'] as String?;
        final page = (args['page'] as num?)?.toInt() ?? 1;
        final limit = (args['limit'] as num?)?.toInt() ?? 50;
        if (page < 1 || limit < 1 || limit > 500) {
          return _badInput('page starts at 1 and limit is 1 to 500');
        }
        final DateTime? startDate;
        final DateTime? inclusiveEnd;
        try {
          startDate = _optionalDate(args['start_date'], 'start_date');
          inclusiveEnd = _optionalDate(args['end_date'], 'end_date');
        } on ArgumentError catch (e) {
          return _badInput('${e.message}');
        }
        if (startDate != null &&
            inclusiveEnd != null &&
            inclusiveEnd.isBefore(startDate)) {
          return _badInput('end_date must not precede start_date');
        }
        // end_date is inclusive to the caller, which is what anyone naming a
        // statement period means. The engine's range query subtracts a day from
        // whatever it is given, so it wants an exclusive end: passing the
        // caller's date straight through inverts a single-day window and the
        // filter is silently dropped.
        final endDate = _dayAfter(inclusiveEnd);
        final ReconciledFilter reconciledFilter;
        try {
          reconciledFilter = _reconciledFilterFromArgs(args);
        } on ArgumentError catch (e) {
          return _badInput('$e');
        }

        // Firefly cannot filter by reconciled status, so everything asked for
        // is read and paged here, and totals match the filtered set. Without
        // a start that is the whole ledger: left out, the engine fills in the
        // last year, and older rows were missing from a total that looked whole.
        if (reconciledFilter != ReconciledFilter.all) {
          final all = accountId != null && accountId.isNotEmpty
              ? await api.getAccountTransactions(
                  accountId,
                  start: startDate,
                  end: endDate,
                )
              : await api.getTransactions(
                  start: startDate ?? kFireflyLedgerStart,
                  end: endDate ?? kFireflyLedgerEnd,
                );
          final filtered = _filterByReconciled(all, reconciledFilter);
          final total = filtered.length;
          final totalPages = total == 0 ? 0 : ((total + limit - 1) ~/ limit);
          final start = (page - 1) * limit;
          final slice = start >= total
              ? const <Transaction>[]
              : filtered.sublist(start, min(start + limit, total));
          return {
            'ok': true,
            'pagination': {
              'current_page': page,
              'total_pages': totalPages,
              'total': total,
              'filtered_client_side': true,
            },
            'transactions': slice.map(_transactionJson).toList(),
          };
        }

        if (accountId != null && accountId.isNotEmpty) {
          // The account window has to be applied to the whole set, not a page:
          // Firefly's paged account endpoint takes no date range, so paging
          // first would leave a statement period split across pages.
          if (startDate != null || endDate != null) {
            final all = await api.getAccountTransactions(
              accountId,
              start: startDate,
              end: endDate,
            );
            return _paginateClientSide(all, page: page, limit: limit);
          }
          final pageResult = await api.getAccountTransactionsPage(
            accountId,
            page: page,
            limit: limit,
          );
          return {
            'ok': true,
            'pagination': {
              'current_page': pageResult.currentPage,
              'total_pages': pageResult.totalPages,
              'total': pageResult.total,
            },
            'transactions': pageResult.transactions
                .map(_transactionJson)
                .toList(),
          };
        }

        // Firefly answers a one-day range with nothing, so the engine asks for
        // two and drops the second. That takes the whole answer, not a page.
        if (startDate != null && startDate == inclusiveEnd) {
          final all = await api.getTransactions(start: startDate, end: endDate);
          return _paginateClientSide(all, page: page, limit: limit);
        }

        if (page > 1 ||
            args['limit'] != null ||
            startDate != null ||
            endDate != null) {
          final pageResult = await api.getTransactionsPage(
            page: page,
            limit: limit,
            start: startDate,
            end: endDate,
          );
          return {
            'ok': true,
            'pagination': {
              'current_page': pageResult.currentPage,
              'total_pages': pageResult.totalPages,
              'total': pageResult.total,
            },
            'transactions': pageResult.transactions
                .map(_transactionJson)
                .toList(),
          };
        }

        final transactions = await api.getTransactions(
          start: startDate,
          end: endDate,
        );
        return {
          'ok': true,
          'count': transactions.length,
          'transactions': transactions.map(_transactionJson).toList(),
        };
      },
    ),
    McpTool(
      name: 'get_transaction',
      description:
          'Fetch a single Firefly III transaction by its transaction group ID '
          '(the id returned by get_transactions, not a journal ID). A split '
          'group comes back with every leg under splits, each carrying the '
          'journal_id update_transaction names a leg by. A listing reports '
          'split_count and no legs, so this is where they are read.',
      inputSchema: {
        'type': 'object',
        'required': ['transaction_id'],
        'properties': {
          'transaction_id': {
            'type': 'string',
            'description':
                'Transaction group ID, as returned by get_transactions.',
          },
        },
      },
      run: (args) async {
        final transactionId = args['transaction_id'] as String?;
        if (transactionId == null || transactionId.isEmpty) {
          return _badInput('transaction_id is required');
        }
        final api = service();
        final transaction = await api.getTransaction(transactionId);
        return {
          'ok': true,
          'transaction': _transactionJson(transaction, withSplits: true),
        };
      },
    ),
    McpTool(
      name: 'get_card_settlements',
      description:
          'What the paybacks on a credit card (an account with role ccAsset) '
          'settle, read from the link note each payback leg carries, and what '
          'they leave unsettled: purchases and refunds dated before the last '
          'payback that no payback links. A payback carrying no links, such as '
          'one written by hand, is listed with linked:false. Both spellings of '
          'the link note are read. Pass a date window to bound the read; '
          'without one the whole account is read. A linked row from before '
          'the window is named under settles_outside_window rather than '
          'fetched.',
      inputSchema: {
        'type': 'object',
        'required': ['account_id'],
        'properties': {
          'account_id': {
            'type': 'string',
            'description': 'The card: an account with role ccAsset.',
          },
          'start_date': {
            'type': 'string',
            'description': 'YYYY-MM-DD, inclusive.',
          },
          'end_date': {
            'type': 'string',
            'description': 'YYYY-MM-DD, inclusive.',
          },
          'max_rows': {
            'type': 'integer',
            'default': 200,
            'description':
                'Ceiling on the unsettled rows listed, 1..2000. Counts stay '
                'whole.',
          },
        },
      },
      run: (args) async {
        final accountId = (args['account_id'] as String?)?.trim() ?? '';
        if (accountId.isEmpty) return _badInput('account_id is required');
        final DateTime? start;
        final DateTime? inclusiveEnd;
        try {
          start = _optionalDate(args['start_date'], 'start_date');
          inclusiveEnd = _optionalDate(args['end_date'], 'end_date');
        } on ArgumentError catch (e) {
          return _badInput('${e.message}');
        }
        if (start != null &&
            inclusiveEnd != null &&
            inclusiveEnd.isBefore(start)) {
          return _badInput('end_date must not precede start_date');
        }
        final max = ((args['max_rows'] as num?)?.toInt() ?? 200).clamp(1, 2000);
        final api = service();
        final card = await api.getAccount(accountId);
        if (!isCreditCardAccount(card)) {
          return _badInput(
            'account $accountId (${card.name}) has role ${card.role}; a '
            'payback settles a credit card, which is an account with role '
            'ccAsset',
          );
        }
        final transactions = await api.getAccountTransactions(
          accountId,
          start: start,
          end: _dayAfter(inclusiveEnd),
        );
        final result = analyseCardSettlements(
          card: card,
          transactions: transactions,
        );
        Map<String, Object?> row(Transaction transaction) => {
          'transaction_id': transaction.id,
          'date': _dateOnly(transaction.date),
          'amount': transaction.totalAmount,
          'description': transaction.isSplitGroup
              ? (transaction.groupTitle ?? transaction.description)
              : transaction.description,
        };
        return {
          'ok': true,
          'account': {
            'id': card.id,
            'name': card.name,
            'currency_code': card.currencyCode,
          },
          'window': {
            'start': start == null ? null : _dateOnly(start),
            'end': inclusiveEnd == null ? null : _dateOnly(inclusiveEnd),
          },
          'last_payback': result.lastPayback == null
              ? null
              : row(result.lastPayback!),
          'paybacks': [
            for (final settlement in result.paybacks)
              {
                ...row(settlement.payback),
                'linked': settlement.linked,
                'settles': [for (final t in settlement.settles) row(t)],
                'settles_outside_window': settlement.notFetched,
              },
          ],
          'unsettled': [
            for (final transaction in result.unsettled.take(max))
              {...row(transaction), 'type': transaction.type},
          ],
          if (result.unsettled.length > max)
            'unsettled_truncated': result.unsettled.length - max,
          'counts': {
            'paybacks': result.paybacks.length,
            'unlinked_paybacks': result.unlinkedPaybacks.length,
            'unsettled': result.unsettled.length,
          },
        };
      },
    ),
    McpTool(
      name: 'set_transaction_reconciled',
      writes: true,
      description: 'Mark a transaction as reconciled or unreconciled after verifying it against a bank statement.',
      inputSchema: {
        'type': 'object',
        'required': ['transaction_id', 'reconciled'],
        'properties': {
          'transaction_id': {'type': 'string'},
          'reconciled': {'type': 'boolean'},
        },
      },
      run: (args) async {
        final transactionId = args['transaction_id'] as String?;
        final reconciled = args['reconciled'];
        if (transactionId == null || transactionId.isEmpty) {
          return _badInput('transaction_id is required');
        }
        if (reconciled is! bool) {
          return _badInput('reconciled must be a boolean');
        }
        final api = service();
        final current = await api.getTransaction(transactionId);
        final updated = await api.updateTransaction(
          current.withReconciled(reconciled),
        );
        return {
          'ok': true,
          'transaction': _transactionJson(updated, withSplits: true),
        };
      },
    ),
    McpTool(
      name: 'store_reconciliation',
      writes: true,
      description:
          'Reconcile an account against a statement: mark transaction_ids '
          'reconciled and, when end_balance is not start_balance plus the '
          'selected rows, write a correction for the difference dated '
          'end_date. Every row in transaction_ids counts toward that sum '
          'whatever its date: a card closing on the 15th posts a purchase '
          'dated the 15th onto the next invoice, so the rows an invoice '
          'settles straddle any window drawn around them, and the dates bound '
          'nothing the caller has not already decided by choosing the rows. '
          'gap comes back rounded to the currency, so gap == 0 means the '
          'statement is explained and needs no tolerance of its own. The other side goes against the reconciliation account '
          'Firefly keeps for this one, which has to exist already: its API '
          'will not make one, so an account never reconciled in Firefly '
          'itself gets correction_error_code '
          'reconciliation_account_missing and has to be reconciled there '
          'once before a correction can be written for it. A credit card '
          '(ccAsset) gets the same gap and correction. '
          'Pass payment_account_id and payback_date together to also create '
          'its payback transfer, one leg per purchase or a single netted leg '
          'when the selection holds refunds, dated after the close and no '
          'part of the gap. Omit both to reconcile and correct a card whose '
          'purchases were already paid back, which is how an offset carried '
          'since before the imported history gets one correction at the '
          'first statement that proves it. Not atomic: a mid-loop failure '
          'leaves already-updated journals reconciled, and the error message '
          'reports how many journals were updated. A correction that is not '
          'written leaves the selection reconciled and comes back under '
          'warning with ok still true, because the marking did happen: '
          'branch on correction_error_code, which is '
          'reconciliation_account_missing when Firefly has no reconciliation '
          'account for this one, reconciliation_accounts_unreadable when '
          'they could not be read and it is worth retrying, or '
          'correction_refused when Firefly turned the correction down, which '
          'is what it does for anything that is not an asset account.',
      inputSchema: {
        'type': 'object',
        'required': [
          'account_id',
          'start_date',
          'end_date',
          'start_balance',
          'end_balance',
          'transaction_ids',
        ],
        'properties': {
          'account_id': {'type': 'string'},
          'start_date': {
            'type': 'string',
            'description':
                'Statement period start (YYYY-MM-DD). Records the period; it '
                'does not decide the net. Every row in transaction_ids '
                'counts, whatever its date.',
          },
          'end_date': {
            'type': 'string',
            'description':
                'Statement period end (YYYY-MM-DD). Dates the correction. '
                'Like start_date it does not bound which rows count.',
          },
          'start_balance': {'type': 'number'},
          'end_balance': {'type': 'number'},
          'transaction_ids': {
            'type': 'array',
            'items': {'type': 'string'},
          },
          'create_correction': {'type': 'boolean', 'default': true},
          'payment_account_id': {
            'type': 'string',
            'description':
                'Asset account funding a credit-card payback transfer. Goes '
                'with payback_date; omit both to reconcile a card without '
                'one.',
          },
          'payback_date': {
            'type': 'string',
            'description':
                'Payback transfer date YYYY-MM-DD. Goes with '
                'payment_account_id.',
          },
        },
      },
      run: (args) async {
        final accountId = args['account_id'] as String?;
        final startBalance = (args['start_balance'] as num?)?.toDouble();
        final endBalance = (args['end_balance'] as num?)?.toDouble();
        // Named twice, a row would count twice in the gap.
        final transactionIds = _strList(args['transaction_ids'])
            .toSet()
            .toList();
        final createCorrection = args['create_correction'] as bool? ?? true;
        final paymentAccountId = args['payment_account_id'] as String?;
        final paybackDateRaw = args['payback_date'] as String?;

        if (accountId == null || accountId.isEmpty) {
          return _badInput('account_id is required');
        }
        final DateTime? startDate;
        final DateTime? endDate;
        try {
          startDate = _optionalDate(args['start_date'], 'start_date');
          endDate = _optionalDate(args['end_date'], 'end_date');
        } on ArgumentError catch (e) {
          return _badInput('${e.message}');
        }
        if (startDate == null || endDate == null) {
          return _badInput('start_date and end_date must be YYYY-MM-DD');
        }
        if (startBalance == null || endBalance == null) {
          return _badInput('start_balance and end_balance are required');
        }
        if (transactionIds.isEmpty) {
          return _badInput('transaction_ids must contain at least one id');
        }

        final api = service();
        final accounts = await api.getAccounts();
        final account = accounts
            .where((item) => item.id == accountId)
            .firstOrNull;
        if (account == null) {
          return _badInput('account_id not found');
        }

        // The payback is an addition to the reconciliation, not a stand-in
        // for it, and one a card does not always want: a statement whose
        // purchases were paid back long ago still has rows to reconcile and
        // a gap to correct. Both fields or neither.
        ({Account account, DateTime date})? payback;
        final hasPaymentAccount =
            paymentAccountId != null && paymentAccountId.isNotEmpty;
        if (hasPaymentAccount || paybackDateRaw != null) {
          if (!isCreditCardAccount(account)) {
            return _badInput(
              'payment_account_id and payback_date apply to credit-card '
              '(ccAsset) accounts only',
            );
          }
          if (!hasPaymentAccount || paybackDateRaw == null) {
            return _badInput(
              'payment_account_id and payback_date go together: pass both '
              'for a payback transfer, or neither to reconcile the card '
              'without one',
            );
          }
          final DateTime? paybackDate;
          try {
            paybackDate = _optionalDate(paybackDateRaw, 'payback_date');
          } on ArgumentError catch (e) {
            return _badInput('${e.message}');
          }
          if (paybackDate == null) {
            return _badInput('payback_date must be YYYY-MM-DD');
          }
          final paymentAccount = accounts
              .where((item) => item.id == paymentAccountId)
              .firstOrNull;
          if (paymentAccount == null) {
            return _badInput('payment_account_id not found');
          }
          payback = (account: paymentAccount, date: paybackDate);
        }

        final journals = <Transaction>[];
        for (final id in transactionIds) {
          journals.add(await api.getTransaction(id));
        }
        final elsewhere = [
          for (final journal in journals)
            if (!journal.resolvedSplits().any(
              (leg) =>
                  leg.sourceId == account.id || leg.destinationId == account.id,
            ))
              journal.id,
        ];
        if (elsewhere.isNotEmpty) {
          return _badInput(
            'not on account ${account.name}: transaction_ids '
            '${elsewhere.join(', ')}',
          );
        }

        final gap = computeReconciliationGap(
          startBalance: startBalance,
          endBalance: endBalance,
          selectedTransactions: journals,
          accountId: account.id,
          decimals: account.currencyDecimalPlaces,
        );
        final reconciliation = ReconciliationService(api);
        final result = payback == null
            ? await reconciliation.store(
                journalsToReconcile: journals,
                accountId: account.id,
                accountName: account.name,
                currencyCode: account.currencyCode,
                currencySymbol: account.currencySymbol,
                endDate: endDate,
                gap: gap,
                createCorrection: createCorrection,
              )
            : await reconciliation.storeCreditCardPayback(
                journalsToReconcile: journals,
                creditCard: account,
                paymentAccount: payback.account,
                paybackDate: payback.date,
                correction: createCorrection
                    ? (gap: gap, endDate: endDate)
                    : null,
              );

        return {
          'ok': true,
          'gap': gap,
          'reconciled_count': result.reconciled.length,
          'correction': result.correction == null
              ? null
              : _transactionJson(result.correction!),
          if (isCreditCardAccount(account))
            'payback': result.payback == null
                ? null
                : _transactionJson(result.payback!),
          // The journals are marked before the correction, so a refusal here
          // leaves a reconciliation that did happen. Answering with the
          // failure alone would hide it and invite the whole call again, so
          // ok stays true and the code carries the refusal for a caller that
          // needs to branch on it.
          if (result.correctionErrorCode != null)
            'correction_error_code': result.correctionErrorCode,
          if (result.correctionError != null)
            'warning':
                'The selection is reconciled. The correction for the gap of '
                '${gap.toStringAsFixed(2)} was not written: '
                '${result.correctionError}',
        };
      },
    ),
    McpTool(
      name: 'create_transaction',
      writes: true,
      description:
          'Create a Firefly III transaction. Use source_id/destination_id when '
          'the account ids are known, or source_name/destination_name to let '
          'Firefly match or create the other side. Pass splits to write one '
          'journal with several legs, such as a loan payment divided into '
          'amortisation, interest and fee.',
      inputSchema: {
        'type': 'object',
        'required': ['type', 'date', 'amount', 'description'],
        'properties': {..._transactionFieldSchema(), ..._splitsFieldSchema()},
      },
      run: (args) async {
        final Transaction draft;
        try {
          draft = _transactionFromArgs(args);
        } on ArgumentError catch (e) {
          return _badInput('${e.message}');
        }
        final created = await service().createTransaction(draft);
        return {
          'ok': true,
          'transaction_id': created.id,
          'transaction': _transactionJson(created, withSplits: true),
        };
      },
    ),
    McpTool(
      name: 'update_transaction',
      writes: true,
      description:
          'Update fields on an existing transaction. Anything omitted keeps its '
          'current value. Stated at the top level, the bookkeeping fields reach '
          'every leg of a split group, each leg keeps its own amount, '
          'description and accounts, and a description renames the group. Pass '
          'splits instead to change one leg on its own, naming it by its '
          'journal_id; a leg the list leaves out is left exactly as it is. '
          'An account or a category is named twice, by id and by name: state '
          'either half and the stored other half is dropped rather than sent '
          'along, so state both to set both. A liability is never one end of '
          'a transfer; paying one is a withdrawal whose destination it is. '
          'A reconciled transaction will not take an amount or an account '
          'change: pass reconciled:false with it to release the row, or '
          'keep_reconciled:true to release it, store the change and mark it '
          'reconciled again in this one call.',
      inputSchema: {
        'type': 'object',
        'required': ['transaction_id'],
        'properties': {
          'transaction_id': {
            'type': 'string',
            'description':
                'Transaction group ID, as returned by get_transactions.',
          },
          ..._transactionFieldSchema(),
          'group_title': {
            'type': 'string',
            'description': 'Title for a multi-leg group.',
          },
          ..._updateSplitsFieldSchema(),
          'keep_reconciled': {
            'type': 'boolean',
            'description':
                'Release a reconciled transaction for this change and put '
                'each leg\'s flag back once it is stored, in two writes from '
                'one call. Cannot be passed beside reconciled. The answer '
                'lists the steps taken, and a second write that failed comes '
                'back as left_unreconciled.',
          },
        },
      },
      run: (args) async {
        final id = args['transaction_id'] as String?;
        if (id == null || id.isEmpty) {
          return _badInput('transaction_id is required');
        }
        final keep = args['keep_reconciled'];
        if (keep != null && keep is! bool) {
          return _badInput('keep_reconciled must be a boolean');
        }
        if (keep == true && _statesReconciled(args)) {
          return _badInput(
            'keep_reconciled puts back the flag each leg has, so reconciled '
            'cannot be passed beside it, at the top level or on a leg',
          );
        }
        final api = service();
        // Merged over what is stored, so a one-field edit cannot blank the rest.
        final existing = await api.getTransaction(id);
        // Firefly will not move the money on a reconciled journal, so the row
        // is released in the same write as the change and the flag goes back
        // on in a second one. Doing it here rather than in two calls halves
        // the round trips of a batch and leaves no gap a run can die in
        // without saying so.
        final releasing =
            keep == true &&
            existing.resolvedSplits().any((leg) => leg.reconciled);
        final Transaction updated;
        try {
          updated = _transactionFromArgs(
            releasing ? _releasedArgs(args) : args,
            base: existing,
            id: id,
            isUpdate: true,
          );
        } on ArgumentError catch (e) {
          return _badInput('${e.message}');
        }
        var saved = await api.updateTransaction(updated);
        final steps = <String>[];
        final ignored = <String>[];
        if (releasing) {
          steps.addAll(['released', 'changed']);
          final restored = saved.withReconciledFrom(existing);
          try {
            saved = await api.updateTransaction(restored);
          } on Object catch (error) {
            return {
              'ok': false,
              'code': 'left_unreconciled',
              'error':
                  'The change was stored, but marking the transaction '
                  'reconciled again failed: $error. Call '
                  'set_transaction_reconciled with reconciled:true to finish.',
              'transaction_id': saved.id,
              'transaction': _transactionJson(saved, withSplits: true),
              'steps': steps,
            };
          }
          steps.add('reconciled');
          if (_reconciledFlagsDiffer(saved, restored)) {
            ignored.add('reconciled');
          }
        }
        ignored.addAll(_unappliedTransactionFields(args, saved));
        return {
          'ok': ignored.isEmpty,
          if (ignored.isNotEmpty) 'code': 'not_applied',
          if (ignored.isNotEmpty)
            'error':
                'Firefly III accepted the update and did not store '
                '${ignored.join(', ')}. This is what a reconciled journal or a '
                'split group does with fields it will not take. The '
                'transaction as it now stands is in `transaction`.',
          'transaction_id': saved.id,
          'transaction': _transactionJson(saved, withSplits: true),
          if (releasing) 'steps': steps,
        };
      },
    ),
    McpTool(
      name: 'duplicate_transaction',
      writes: true,
      description:
          'Copy an existing transaction into a new one. Any field passed '
          'overrides the copy, so the date or amount can change in the same '
          'call. The original is left untouched. Every leg of a split group '
          'is carried over; amount cannot override a group, since one figure '
          'does not say how to divide it, so pass splits to restate the legs. '
          'A copy is never reconciled.',
      inputSchema: {
        'type': 'object',
        'required': ['transaction_id'],
        'properties': {
          'transaction_id': {
            'type': 'string',
            'description': 'Transaction group ID to copy.',
          },
          ..._transactionFieldSchema(),
          ..._splitsFieldSchema(),
        },
      },
      run: (args) async {
        final id = args['transaction_id'] as String?;
        if (id == null || id.isEmpty) {
          return _badInput('transaction_id is required');
        }
        final api = service();
        final source = await api.getTransaction(id);
        final Transaction draft;
        try {
          // Left at id '0' so Firefly assigns a new one instead of overwriting.
          draft = _transactionFromArgs(args, base: source.withoutOtherFields());
        } on ArgumentError catch (e) {
          return _badInput('${e.message}');
        }
        final created = await api.createTransaction(draft);
        return {
          'ok': true,
          'copied_from': id,
          'transaction_id': created.id,
          'transaction': _transactionJson(created, withSplits: true),
        };
      },
    ),
    McpTool(
      name: 'delete_transaction',
      writes: true,
      description:
          'Delete a transaction by its group ID. Removes every split in the '
          'group.',
      inputSchema: {
        'type': 'object',
        'required': ['transaction_id'],
        'properties': {
          'transaction_id': {'type': 'string'},
        },
      },
      run: (args) async {
        final id = args['transaction_id'] as String?;
        if (id == null || id.isEmpty) {
          return _badInput('transaction_id is required');
        }
        await service().deleteTransaction(id);
        return {'ok': true, 'transaction_id': id, 'deleted': true};
      },
    ),
    McpTool(
      name: 'export_firefly_data',
      description:
          'Read a snapshot of everything the Firefly API will hand over: '
          'accounts, transactions with every split leg, budgets, categories, '
          'tags, bills, piggy banks, recurring rules and currencies. Take one '
          'before a bulk change so there is something to compare against. It '
          'is not a backup: Firefly has no backup endpoint and an API client '
          'cannot reach the database or the instance key, and this names '
          'attached files without their contents, so '
          'restoring a working instance still needs the volume archive. Pass '
          'counts_only to check what is there without moving the whole thing.',
      inputSchema: {
        'type': 'object',
        'properties': {
          'start_date': {
            'type': 'string',
            'description':
                'YYYY-MM-DD. Limits the transactions only; every other entity '
                'is read whole. Defaults to the service lookback.',
          },
          'end_date': {
            'type': 'string',
            'description': 'YYYY-MM-DD, inclusive. Transactions only.',
          },
          'counts_only': {
            'type': 'boolean',
            'default': false,
            'description':
                'Return the receipt without the rows, for confirming a '
                'snapshot is worth taking before taking it.',
          },
        },
      },
      run: (args) async {
        final DateTime? start;
        final DateTime? inclusiveEnd;
        try {
          start = _optionalDate(args['start_date'], 'start_date');
          inclusiveEnd = _optionalDate(args['end_date'], 'end_date');
        } on ArgumentError catch (e) {
          return _badInput('${e.message}');
        }
        if (start != null &&
            inclusiveEnd != null &&
            inclusiveEnd.isBefore(start)) {
          return _badInput('end_date must not precede start_date');
        }

        final snapshot = await DataExportService(ledgerWalkService())
            .export(from: start, to: _dayAfter(inclusiveEnd));
        final countsOnly = args['counts_only'] as bool? ?? false;
        final json = snapshot.toJson();
        if (countsOnly) {
          // Everything but the rows, so the receipt reads the same either way.
          json.removeWhere(
            (key, value) =>
                value is List && key != 'covers' && key != 'excludes',
          );
        }
        // Spread, not nested under `export`: every collection here is the
        // same list its own tool answers with, and a caller that reads
        // `accounts` off get_accounts should not have to reach through a
        // wrapper for the same rows.
        return {'ok': true, 'counts_only': countsOnly, ...json};
      },
    ),
    McpTool(
      name: 'create_backup',
      writes: true,
      description:
          'Take a backup before changing anything, so there is something to put '
          'back. Writes two halves: the snapshot FireRaccoon restores from, and '
          "Firefly's own CSV export, which is the only copy of rules and budget "
          'limits. Named by the moment it was taken, offset included. It reads '
          'the whole ledger, so it is slower than a single call; take one per '
          'session of changes rather than one per change. It cannot reach the '
          'database or the instance key: what it protects '
          'against is a change someone made, not a destroyed instance. Pass a '
          'password to seal it; everything carrying ledger data is then '
          'encrypted at rest and reading it back needs the same password.',
      inputSchema: {
        'type': 'object',
        'properties': {
          'password': {
            'type': 'string',
            'description':
                'Seals the backup. It travels in this call and is never stored, '
                'so a backup nobody can produce the password for is a backup '
                'nobody can restore.',
          },
        },
      },
      run: (args) async {
        final service = backupService();
        if (service == null) return _backupsUnavailable();
        final manifest = await service.create(
          password: args['password'] as String?,
        );
        return {
          'ok': true,
          // The manifest itself, not a `backup` object holding it, which is
          // where every other tool's own fields are. Named `backup_id` rather
          // than the manifest's `id`, because that is what the rest of the
          // backup tools take, and one value under two names in one answer is
          // worse than either.
          'backup_id': manifest.id,
          ..._manifestFields(manifest),
          if (!manifest.complete)
            'warning':
                'The snapshot could not be written; see entries[].error. '
                'Nothing can be restored from this backup.'
          else if (manifest.failedExports.isNotEmpty)
            'warning':
                'Firefly could not export ${manifest.failedExports.join(', ')}; '
                'see entries[].error. The snapshot a restore reads is '
                'complete.',
        };
      },
    ),
    McpTool(
      name: 'list_backups',
      description:
          'Backups this FireRaccoon holds, newest first, with what each one '
          'covers, whether the snapshot a restore reads was written '
          '(complete), and which CSV exports Firefly could not produce '
          '(failed_exports).',
      inputSchema: {'type': 'object', 'properties': <String, Object?>{}},
      run: (args) async {
        final service = backupService();
        if (service == null) return _backupsUnavailable();
        final manifests = await service.list();
        return {
          'ok': true,
          'count': manifests.length,
          'backups': [for (final manifest in manifests) manifest.toJson()],
        };
      },
    ),
    McpTool(
      name: 'get_backup',
      description:
          'One backup: its manifest, or a file inside it when file is named. A '
          'whole ledger of CSV does not belong in a conversation, so a file is '
          'truncated at max_bytes and says so.',
      inputSchema: {
        'type': 'object',
        'required': ['backup_id'],
        'properties': {
          'backup_id': {'type': 'string'},
          'file': {
            'type': 'string',
            'description':
                'Path inside the backup, as the manifest names it: '
                '`snapshot.json` or `csv/rules.csv`.',
          },
          'password': {
            'type': 'string',
            'description':
                'Required to read a file out of a sealed backup. The manifest '
                'comes back either way and says whether one is needed.',
          },
          'max_bytes': {
            'type': 'integer',
            'default': 200000,
            'description': 'Ceiling on a file read, 1..2000000.',
          },
        },
      },
      run: (args) async {
        final id = (args['backup_id'] as String?)?.trim() ?? '';
        if (id.isEmpty) return _badInput('backup_id is required');
        final service = backupService();
        if (service == null) return _backupsUnavailable();
        final manifest = await service.read(id);
        if (manifest == null) return _notFound('No backup $id');
        final file = (args['file'] as String?)?.trim();
        if (file == null || file.isEmpty) {
          return {'ok': true, 'backup_id': id, ..._manifestFields(manifest)};
        }
        final String? contents;
        try {
          contents = await service.file(
            id,
            file,
            password: args['password'] as String?,
          );
        } on BackupPasswordException catch (error) {
          return _sealed(error);
        }
        if (contents == null) return _notFound('No $file in backup $id');
        final maxBytes = ((args['max_bytes'] as num?)?.toInt() ?? 200000).clamp(
          1,
          2000000,
        );
        final truncated = contents.length > maxBytes;
        return {
          'ok': true,
          'backup_id': id,
          'file': file,
          'bytes': contents.length,
          'truncated': truncated,
          'contents': truncated ? contents.substring(0, maxBytes) : contents,
        };
      },
    ),
    McpTool(
      name: 'delete_backup',
      writes: true,
      description:
          'Remove one backup and everything in it. There is no undoing this and '
          'no copy elsewhere.',
      inputSchema: {
        'type': 'object',
        'required': ['backup_id'],
        'properties': {
          'backup_id': {'type': 'string'},
        },
      },
      run: (args) async {
        final id = (args['backup_id'] as String?)?.trim() ?? '';
        if (id.isEmpty) return _badInput('backup_id is required');
        final service = backupService();
        if (service == null) return _backupsUnavailable();
        if (await service.read(id) == null) return _notFound('No backup $id');
        await service.delete(id);
        return {'ok': true, 'backup_id': id, 'deleted': true};
      },
    ),
    McpTool(
      name: 'delete_backups',
      writes: true,
      description:
          'Remove several backups at once: the ones named in backup_ids, or '
          'every one taken more than older_than_days ago. A dry run by '
          'default, answering what would go and how much space it frees; pass '
          'dry_run:false to delete. An age-based prune never takes the newest '
          'keep_latest complete backups, so it cannot leave nothing to restore '
          'from. Each id is answered on its own, deleted, not_found or failed. '
          'There is no undoing this and no copy elsewhere.',
      inputSchema: {
        'type': 'object',
        'properties': {
          'backup_ids': {
            'type': 'array',
            'items': {'type': 'string'},
            'minItems': 1,
          },
          'older_than_days': {
            'type': 'integer',
            'minimum': 0,
            'description': 'Age from when each backup was taken.',
          },
          'keep_latest': {
            'type': 'integer',
            'minimum': 0,
            'default': 1,
            'description':
                'Newest complete backups an age-based prune leaves alone.',
          },
          'dry_run': {'type': 'boolean', 'default': true},
        },
      },
      run: (args) async {
        final service = backupService();
        if (service == null) return _backupsUnavailable();
        final named = args['backup_ids'];
        final days = args['older_than_days'];
        if ((named == null) == (days == null)) {
          return _badInput('pass exactly one of backup_ids or older_than_days');
        }
        if (named != null && (named is! List || named.isEmpty)) {
          return _badInput('backup_ids must be a non-empty array');
        }
        if (days != null && (days is! int || days < 0)) {
          return _badInput('older_than_days must be a whole number of days');
        }
        final keepLatest = args['keep_latest'] ?? 1;
        if (keepLatest is! int || keepLatest < 0) {
          return _badInput('keep_latest must be a whole number');
        }
        final dryRun = args['dry_run'] ?? true;
        if (dryRun is! bool) return _badInput('dry_run must be a boolean');

        final manifests = await service.list();
        final List<String> ids;
        if (named != null) {
          ids = [for (final id in named as List) '$id'.trim()];
        } else {
          ids = [
            for (final manifest in backupsTakenBefore(
              manifests,
              DateTime.now().subtract(Duration(days: days as int)),
              keepLatest: keepLatest,
            ))
              manifest.id,
          ];
        }
        final byId = {for (final manifest in manifests) manifest.id: manifest};
        final results = dryRun
            ? {
                for (final id in ids)
                  id: byId.containsKey(id) ? null : BackupDeletion.notFound,
              }
            : await service.deleteAll(ids);
        final statuses = {
          for (final id in ids)
            id: switch (results[id]) {
              null => 'would_delete',
              BackupDeletion.deleted => 'deleted',
              BackupDeletion.notFound => 'not_found',
              BackupDeletion.failed => 'failed',
            },
        };
        final failed = statuses.values.where((s) => s == 'failed').length;
        final gone = [
          for (final id in ids)
            if (statuses[id] case 'deleted' || 'would_delete') byId[id]!,
        ];
        return {
          'ok': failed == 0,
          if (failed > 0) 'code': 'partial_failure',
          'dry_run': dryRun,
          'count': gone.length,
          'total_bytes': gone.fold<int>(0, (sum, m) => sum + m.totalBytes),
          'backups': [
            for (final id in ids)
              {
                'backup_id': id,
                'status': statuses[id],
                if (byId[id] != null) 'taken_at': byId[id]!.takenAtStamp,
                if (byId[id] != null) 'bytes': byId[id]!.totalBytes,
              },
          ],
        };
      },
    ),
    McpTool(
      name: 'verify_backup',
      description:
          'Check a backup two ways and write nothing. First whether it is still '
          'the backup its manifest describes: every part written present, the '
          'sizes unchanged, and a sealed one opening with the password given; '
          'an export Firefly could not produce at the time is listed under '
          'never_written rather than counted against it. Then '
          'how far the ledger has moved since it was taken, counted by row. A '
          'backup that is intact and finds no differences is one you can trust '
          'to put things back.',
      inputSchema: {
        'type': 'object',
        'required': ['backup_id'],
        'properties': {
          'backup_id': {'type': 'string'},
          'password': {
            'type': 'string',
            'description': 'Required when the backup is sealed.',
          },
          'compare_ledger': {
            'type': 'boolean',
            'default': true,
            'description':
                'Read the ledger and report the differences. Turn it off to '
                'check only the files, which costs one read instead of a walk '
                'over everything.',
          },
          'max_differences_reported': {
            'type': 'integer',
            'default': 50,
            'description': 'Ceiling on the rows listed. Counts stay whole.',
          },
        },
      },
      run: (args) async {
        final id = (args['backup_id'] as String?)?.trim() ?? '';
        if (id.isEmpty) return _badInput('backup_id is required');
        final backupsService = backupService();
        if (backupsService == null) return _backupsUnavailable();
        final password = args['password'] as String?;

        final integrity = await backupsService.check(id, password: password);
        if (integrity.manifest == null) return _notFound('No backup $id');
        final manifest = integrity.manifest!;

        final result = <String, Object?>{
          'ok': true,
          'backup_id': id,
          'taken_at': manifest.takenAtStamp,
          'encrypted': manifest.encrypted,
          'integrity': integrity.toJson(),
        };
        if (args['compare_ledger'] == false) return result;
        if (!integrity.intact && integrity.readableFiles == 0) {
          // Nothing opened, so there is nothing to compare the ledger against.
          return result
            ..['skipped_comparison'] =
                'The backup could not be read, so the ledger was left alone.';
        }

        final Map<String, Object?>? snapshot;
        try {
          snapshot = await backupsService.snapshot(id, password: password);
        } on BackupPasswordException catch (error) {
          return _sealed(error);
        }
        if (snapshot == null) {
          return result
            ..['skipped_comparison'] =
                'This backup has no snapshot, so there is nothing to compare.';
        }

        final api = service();
        final owner = await api.getCurrentUser();
        final current = await DataExportService(api)
            .export(from: kFireflyLedgerStart, to: kFireflyLedgerEnd);
        final plan = planRestore(backup: snapshot, current: current.toJson());
        final max = ((args['max_differences_reported'] as num?)?.toInt() ?? 50)
            .clamp(1, 2000);
        return result
          ..['same_ledger'] =
              manifest.ownerId == null || manifest.ownerId == owner.id
          ..['matches'] = plan.isEmpty
          ..['differences'] = {
            'counts_by_action': plan.countsByAction,
            'counts_by_type': plan.countsByType,
            'rows': [for (final step in plan.steps.take(max)) step.toJson()],
            if (plan.steps.length > max)
              'rows_truncated': plan.steps.length - max,
          }
          ..['unrestorable'] = plan.unrestorable;
      },
    ),
    McpTool(
      name: 'restore_backup',
      writes: true,
      description:
          'Put a backup back. Reports what it would do and changes nothing '
          'unless dry_run is false and confirm is true, and takes a fresh '
          'backup before it writes so a restore is itself undoable. Rows the '
          'backup has and the ledger lost are recreated, which gives them new '
          'ids; rows that differ are written back; rows added since the backup '
          'are left alone unless delete_created_since says otherwise. Refuses a '
          'backup taken from a different Firefly user. Files attached to '
          'rows come back too. Rules, budget limits and currencies are not '
          'restorable through the API and are reported as such rather than '
          'silently skipped.',
      inputSchema: {
        'type': 'object',
        'required': ['backup_id'],
        'properties': {
          'backup_id': {'type': 'string'},
          'dry_run': {
            'type': 'boolean',
            'default': true,
            'description': 'Plan only. Nothing is written while this is true.',
          },
          'confirm': {
            'type': 'boolean',
            'default': false,
            'description':
                'Required alongside dry_run false. Two flags rather than one, '
                'so a restore cannot be a typo.',
          },
          'types': {
            'type': 'array',
            'items': {'type': 'string'},
            'description':
                'Entity types to walk. Defaults to all of them: accounts, '
                'categories, tags, budgets, bills, piggy_banks, recurrences, '
                'transactions, attachments.',
          },
          'delete_created_since': {
            'type': 'boolean',
            'default': false,
            'description':
                'Delete rows the ledger has and the backup does not. This is '
                'the one part of a restore that running it again cannot undo.',
          },
          'max_steps_reported': {
            'type': 'integer',
            'default': 200,
            'description': 'Ceiling on the steps listed back. The counts are always whole.',
          },
        },
      },
      run: (args) async {
        final id = (args['backup_id'] as String?)?.trim() ?? '';
        if (id.isEmpty) return _badInput('backup_id is required');
        final backupsService = backupService();
        if (backupsService == null) return _backupsUnavailable();

        final manifest = await backupsService.read(id);
        if (manifest == null) return _notFound('No backup $id');
        final Map<String, Object?>? snapshot;
        try {
          snapshot = await backupsService.snapshot(
            id,
            password: args['password'] as String?,
          );
        } on BackupPasswordException catch (error) {
          return _sealed(error);
        }
        if (snapshot == null) {
          return _notFound('Backup $id has no snapshot to restore from');
        }

        final api = service();
        final owner = await api.getCurrentUser();
        if (manifest.ownerId != null && manifest.ownerId != owner.id) {
          return {
            'ok': false,
            'code': 'wrong_ledger',
            'error':
                'Backup $id was taken as Firefly user ${manifest.ownerId} '
                '(${manifest.ownerEmail}) and this connection is user '
                '${owner.id} (${owner.email}). Restoring across ledgers would '
                'write someone else\'s rows into this one.',
          };
        }

        final types = _strList(args['types']).toSet();
        // The whole ledger, read immediately before destructive writes, so it
        // is the last read that should die on the ordinary ceiling. `api`
        // keeps that ceiling for the writes below.
        final current = await DataExportService(ledgerWalkService())
            .export(from: kFireflyLedgerStart, to: kFireflyLedgerEnd);
        final plan = planRestore(
          backup: snapshot,
          current: current.toJson(),
          types: types.isEmpty ? null : types,
          includeDeletes: args['delete_created_since'] as bool? ?? false,
        );

        final maxSteps = ((args['max_steps_reported'] as num?)?.toInt() ?? 200)
            .clamp(1, 2000);
        Map<String, Object?> planJson() {
          final json = plan.toJson();
          final steps = json['steps']! as List<Object?>;
          if (steps.length > maxSteps) {
            json['steps'] = steps.take(maxSteps).toList();
            json['steps_truncated'] = steps.length - maxSteps;
          }
          return json;
        }

        final dryRun = args['dry_run'] as bool? ?? true;
        if (dryRun) {
          return {
            'ok': true,
            'dry_run': true,
            'backup_id': id,
            'plan': planJson(),
            'next': plan.isEmpty
                ? 'Nothing to put back: the ledger already matches the backup.'
                : 'Call again with dry_run false and confirm true to apply it.',
          };
        }
        if (args['confirm'] != true) {
          return _badInput(
            'confirm must be true to write a restore. Run with dry_run to see '
            'the plan first.',
          );
        }

        // The restore is itself a change worth being able to undo, sealed the
        // same way the backup being restored was.
        final safety = await backupsService.create(
          password: args['password'] as String?,
        );
        final runner = RestoreRunner(
          api,
          readFile: backupsService.reader(
            id,
            password: args['password'] as String?,
          ),
        );
        final outcomes = await runner.apply(plan);
        final failed = [
          for (final outcome in outcomes)
            if (!outcome.applied) outcome.toJson(),
        ];
        return {
          'ok': failed.isEmpty,
          if (failed.isNotEmpty) 'code': 'partial_failure',
          'dry_run': false,
          'backup_id': id,
          'backup_taken_first': safety.id,
          'applied': outcomes.length - failed.length,
          'failed': failed.length,
          'failures': failed.take(maxSteps).toList(),
          'remapped_ids': runner.remappedIds,
          'counts_by_action': plan.countsByAction,
          'unrestorable': plan.unrestorable,
        };
      },
    ),
    McpTool(
      name: 'find_incomplete_transactions',
      description:
          'Find transactions missing bookkeeping, for filling the blanks: '
          'description, category, budget, tags, payee, notes or piggy_bank. '
          'Judged leg by leg, so half a split group left uncategorised is '
          'found. A field that cannot apply is never reported: a deposit is not '
          'missing a budget and a transfer is not missing a payee. Checks '
          'withdrawals and deposits unless types says otherwise, and reports the '
          'period it covered.',
      inputSchema: {
        'type': 'object',
        'required': ['fields'],
        'properties': {
          'fields': {
            'type': 'array',
            'minItems': 1,
            'description':
                'Which gaps to look for. Asked one at a time because '
                'incomplete is not a single standard: a ledger that never uses '
                'piggy banks is not missing one on every row.',
            'items': {
              'type': 'string',
              'enum': [for (final f in TransactionField.values) f.name],
            },
          },
          'types': {
            'type': 'array',
            'minItems': 1,
            'description':
                'Transaction types to check. Defaults to withdrawal and deposit, '
                'the rows the dashboard banner counts; transfers are left out '
                'unless asked for.',
            'items': {'type': 'string', 'enum': kIncompleteTypes},
            'default': ['withdrawal', 'deposit'],
          },
          'account_id': {
            'type': 'string',
            'description': 'Limit to one account. Defaults to every account.',
          },
          'start_date': {'type': 'string', 'description': 'YYYY-MM-DD.'},
          'end_date': {
            'type': 'string',
            'description': 'YYYY-MM-DD, inclusive.',
          },
          'page': {'type': 'integer', 'minimum': 1, 'default': 1},
          'limit': {
            'type': 'integer',
            'minimum': 1,
            'maximum': 500,
            'default': 50,
          },
        },
      },
      run: (args) async {
        final requested = _strList(args['fields']);
        if (requested.isEmpty) {
          return _badInput('fields must name at least one gap to look for');
        }
        final byName = {
          for (final field in TransactionField.values) field.name: field,
        };
        final fields = <TransactionField>{};
        for (final name in requested) {
          final field = byName[name];
          if (field == null) {
            return _badInput(
              'unknown field "$name". Expected one of: '
              '${byName.keys.join(', ')}',
            );
          }
          fields.add(field);
        }

        final types = args['types'] == null
            ? const ['withdrawal', 'deposit']
            : _strList(args['types']);
        if (types.isEmpty) {
          return _badInput('types must name at least one transaction type');
        }
        for (final type in types) {
          if (!kIncompleteTypes.contains(type)) {
            return _badInput(
              'unknown type "$type". Expected one of: '
              '${kIncompleteTypes.join(', ')}',
            );
          }
        }

        final DateTime? start;
        final DateTime? inclusiveEnd;
        try {
          start = _optionalDate(args['start_date'], 'start_date');
          inclusiveEnd = _optionalDate(args['end_date'], 'end_date');
        } on ArgumentError catch (e) {
          return _badInput('${e.message}');
        }
        final end = _dayAfter(inclusiveEnd);

        final api = service();
        final accountId = (args['account_id'] as String?)?.trim();
        final scopedToAccount = accountId != null && accountId.isNotEmpty;
        final transactions = scopedToAccount
            ? await api.getAccountTransactions(
                accountId,
                start: start,
                end: end,
              )
            : await api.getTransactions(start: start, end: end);

        // With no start given, a read of one account or up to a date goes back
        // to the ledger's first row, and any other to the default lookback.
        final coveredFrom =
            start ??
            (scopedToAccount || end != null
                ? null
                : DateTime.now().subtract(
                    FireflyApiService.defaultTransactionLookback,
                  ));

        final incomplete = transactionsMissingFields(
          transactions.where((t) => types.contains(t.type)),
          fields: fields,
        );
        final page = (args['page'] as num?)?.toInt() ?? 1;
        final limit = (args['limit'] as num?)?.toInt() ?? 50;
        final slice = _pageOf(incomplete, page: page, limit: limit);

        return {
          'ok': true,
          'fields': [for (final field in fields) field.name],
          'types': types,
          // Inclusive on both ends. A null start is the first row of the
          // ledger, a null end is today.
          'period': {
            'start': coveredFrom == null ? null : _dateOnly(coveredFrom),
            'end': inclusiveEnd == null ? null : _dateOnly(inclusiveEnd),
          },
          'scanned': transactions.length,
          // Where the work is, over the whole match rather than this page. One
          // transaction counts towards every field it lacks.
          'missing_counts': {
            for (final entry in countMissingByField(
              incomplete,
              fields: fields,
            ).entries)
              entry.key.name: entry.value,
          },
          'pagination': slice.pagination,
          'transactions': [
            for (final transaction in slice.items)
              {
                ..._transactionJson(transaction),
                'missing': [
                  for (final field in missingTransactionFields(
                    transaction,
                    fields: fields,
                  ))
                    field.name,
                ],
              },
          ],
        };
      },
    ),
    McpTool(
      name: 'search_transactions',
      description:
          'Full-text search across transactions, for matching a bank statement '
          'line against what is already recorded.',
      inputSchema: {
        'type': 'object',
        'required': ['query'],
        'properties': {
          'query': {'type': 'string'},
          'page': {'type': 'integer', 'minimum': 1, 'default': 1},
          'limit': {
            'type': 'integer',
            'minimum': 1,
            'maximum': 500,
            'default': 50,
          },
        },
      },
      run: (args) async {
        final query = (args['query'] as String?)?.trim();
        if (query == null || query.isEmpty) {
          return _badInput('query is required');
        }
        final result = await service().searchTransactionsPage(
          query,
          page: (args['page'] as num?)?.toInt() ?? 1,
          limit: (args['limit'] as num?)?.toInt() ?? 50,
        );
        return {
          'ok': true,
          'pagination': {
            'current_page': result.currentPage,
            'total_pages': result.totalPages,
            'total': result.total,
          },
          'transactions': result.transactions.map(_transactionJson).toList(),
        };
      },
    ),
    McpTool(
      name: 'get_budgets',
      description:
          'List Firefly III budgets with what has been spent against them. '
          'Firefly computes spend only over a window it was given, so one is '
          'always sent: start_date and end_date when passed, the whole ledger '
          'otherwise. The window used comes back in `window`, because a spend '
          'figure means nothing without it.',
      inputSchema: {
        'type': 'object',
        'properties': {
          'start_date': {'type': 'string', 'description': 'YYYY-MM-DD.'},
          'end_date': {'type': 'string', 'description': 'YYYY-MM-DD.'},
        },
      },
      run: (args) async {
        final DateTime? start;
        final DateTime? end;
        try {
          start = _optionalDate(args['start_date'], 'start_date');
          end = _optionalDate(args['end_date'], 'end_date');
        } on ArgumentError catch (e) {
          return _badInput('${e.message}');
        }
        final api = service();
        // Firefly answers `spent: []` to a budgets read carrying no window at
        // all, and that read as "nothing is attached to this budget" while 798
        // transactions were. A one-sided window is widened to the ledger edges
        // on the way out, so both bounds absent is the one shape that computes
        // nothing, and it was the only shape this tool could ask for.
        final from = start ?? kFireflyLedgerStart;
        final to = end ?? kFireflyLedgerEnd;
        final budgets = await api.getBudgets(start: from, end: to);
        final primary = await api.getPrimaryCurrency();
        return {
          'ok': true,
          'count': budgets.length,
          'window': {'start': _dateOnly(from), 'end': _dateOnly(to)},
          'budgets': [
            for (final budget in budgets) _budgetJson(budget, primary: primary),
          ],
        };
      },
    ),
    McpTool(
      name: 'get_budget_transactions',
      description: 'Fetch all transactions linked to a budget.',
      inputSchema: {
        'type': 'object',
        'required': ['budget_id'],
        'properties': {
          'budget_id': {'type': 'string'},
        },
      },
      run: (args) async {
        final budgetId = args['budget_id'] as String?;
        if (budgetId == null || budgetId.isEmpty) {
          return _badInput('budget_id is required');
        }
        final api = service();
        final transactions = await api.getBudgetTransactions(budgetId);
        return {
          'ok': true,
          'count': transactions.length,
          'transactions': transactions.map(_transactionJson).toList(),
        };
      },
    ),
    McpTool(
      name: 'update_account',
      writes: true,
      description:
          'Update an account: name, type, identifiers, notes, role, currency, '
          'liability terms, or balances. Anything omitted keeps its current '
          'value. Setting account_number or iban on a payee is what lets '
          'find_account resolve a statement line to it next time instead of '
          'guessing from the name.',
      inputSchema: {
        'type': 'object',
        'required': ['account_id'],
        'properties': {
          'account_id': {'type': 'string'},
          'name': {'type': 'string'},
          'type': {
            'type': 'string',
            'enum': ['asset', 'expense', 'revenue', 'liability'],
          },
          'iban': {'type': 'string'},
          'bic': {'type': 'string'},
          'account_number': {'type': 'string'},
          'notes': {'type': 'string'},
          'active': {'type': 'boolean'},
          'account_role': {
            'type': 'string',
            'enum': [
              'defaultAsset',
              'sharedAsset',
              'savingAsset',
              'ccAsset',
              'cashWalletAsset',
            ],
          },
          'currency_code': {'type': 'string'},
          'liability_type': {
            'type': 'string',
            'enum': ['debt', 'loan', 'mortgage'],
          },
          'liability_direction': {
            'type': 'string',
            'enum': ['credit', 'debit'],
          },
          'include_net_worth': {'type': 'boolean'},
          'opening_balance': {'type': 'number'},
          'opening_balance_date': {
            'type': 'string',
            'description': 'YYYY-MM-DD.',
          },
          'virtual_balance': {'type': 'number'},
          'interest': {'type': 'number'},
          'interest_period': {
            'type': 'string',
            'enum': [
              'daily',
              'weekly',
              'monthly',
              'quarterly',
              'half-year',
              'yearly',
            ],
          },
        },
      },
      run: (args) async {
        final accountId = (args['account_id'] as String?)?.trim();
        if (accountId == null || accountId.isEmpty) {
          return _badInput('account_id is required');
        }
        // Firefly answers 200 to a PUT that changes nothing, so without this a
        // caller who misspelled a field name would be told the edit landed.
        final updated = _accountUpdateFields
            .where((field) => args[field] != null)
            .toList();
        if (updated.isEmpty) {
          return _badInput(
            'pass at least one field to change: '
            '${_accountUpdateFields.join(', ')}',
          );
        }
        final name = (args['name'] as String?)?.trim();
        if (name != null && name.isEmpty) {
          return _badInput('name must not be empty');
        }
        const accountTypes = ['asset', 'expense', 'revenue', 'liability'];
        final type = args['type'] as String?;
        if (type != null && !accountTypes.contains(type)) {
          return _badInput('type must be one of ${accountTypes.join(', ')}');
        }
        const accountRoles = [
          'defaultAsset',
          'sharedAsset',
          'savingAsset',
          'ccAsset',
          'cashWalletAsset',
        ];
        final role = args['account_role'] as String?;
        if (role != null && !accountRoles.contains(role)) {
          return _badInput(
            'account_role must be one of ${accountRoles.join(', ')}',
          );
        }
        final liabilityType = _enumByApiValue(
          LiabilityType.values,
          args['liability_type'] as String?,
          (v) => v.apiValue,
        );
        if (args['liability_type'] != null && liabilityType == null) {
          return _badInput('liability_type must be debt, loan, or mortgage');
        }
        final liabilityDirection = _enumByApiValue(
          LiabilityDirection.values,
          args['liability_direction'] as String?,
          (v) => v.apiValue,
        );
        if (args['liability_direction'] != null && liabilityDirection == null) {
          return _badInput('liability_direction must be credit or debit');
        }
        final interestPeriod = _enumByApiValue(
          InterestPeriod.values,
          args['interest_period'] as String?,
          (v) => v.apiValue,
        );
        if (args['interest_period'] != null && interestPeriod == null) {
          return _badInput(
            'interest_period must be one of '
            '${InterestPeriod.values.map((v) => v.apiValue).join(', ')}',
          );
        }
        final DateTime? openingBalanceDate;
        try {
          openingBalanceDate = _optionalDate(
            args['opening_balance_date'],
            'opening_balance_date',
          );
        } on ArgumentError catch (e) {
          return _badInput('${e.message}');
        }
        await service().updateAccount(
          accountId,
          name: name,
          type: type,
          iban: args['iban'] as String?,
          bic: args['bic'] as String?,
          accountNumber: args['account_number'] as String?,
          notes: args['notes'] as String?,
          active: args['active'] as bool?,
          role: role,
          currencyCode: args['currency_code'] as String?,
          liabilityType: liabilityType?.apiValue,
          liabilityDirection: liabilityDirection?.apiValue,
          includeNetWorth: args['include_net_worth'] as bool?,
          openingBalance: (args['opening_balance'] as num?)?.toDouble(),
          openingBalanceDate: openingBalanceDate,
          virtualBalance: (args['virtual_balance'] as num?)?.toDouble(),
          interest: (args['interest'] as num?)?.toDouble(),
          interestPeriod: interestPeriod?.apiValue,
        );
        return {
          'ok': true,
          'account_id': accountId,
          'name': ?name,
          'updated_fields': updated,
        };
      },
    ),
    McpTool(
      name: 'update_budget',
      writes: true,
      description:
          'Update a budget name, active flag, notes, and auto-budget settings.',
      inputSchema: {
        'type': 'object',
        'required': ['budget_id', 'name'],
        'properties': {
          'budget_id': {'type': 'string'},
          'name': {'type': 'string'},
          'active': {'type': 'boolean'},
          'notes': {'type': 'string'},
          'amount': {'type': 'number'},
          'auto_budget_type': {
            'type': 'string',
            'enum': ['none', 'reset', 'rollover', 'adjusted'],
          },
          'auto_budget_period': {
            'type': 'string',
            'enum': [
              'daily',
              'weekly',
              'monthly',
              'quarterly',
              'half_year',
              'yearly',
            ],
          },
          'currency_code': {'type': 'string'},
        },
      },
      run: (args) async {
        final budgetId = args['budget_id'] as String?;
        final name = args['name'] as String?;
        if (budgetId == null || budgetId.isEmpty) {
          return _badInput('budget_id is required');
        }
        if (name == null || name.isEmpty) return _badInput('name is required');
        final api = service();
        // Merged over what the budget already is, so a name-only call cannot
        // blank notes or drop an auto-budget the caller never mentioned.
        final existing = (await api.getBudgets())
            .where((budget) => budget.id == budgetId)
            .firstOrNull;
        if (existing == null) {
          return _badInput('No budget with id $budgetId');
        }

        final amount =
            (args['amount'] as num?)?.toDouble() ?? existing.autoBudgetAmount;
        final autoBudgetType = args.containsKey('auto_budget_type')
            ? AutoBudgetType.parse(args['auto_budget_type'] as String?)
            : existing.autoBudgetType;
        // Firefly has no way to take an auto-budget off a budget that has
        // one: `none` is refused with an amount and refused without one, so
        // the keys are omitted and the old schedule survives untouched. Saying
        // that beats reporting the success of a write that changed nothing.
        if ((amount <= 0 || args.containsKey('auto_budget_type')) &&
            autoBudgetType == AutoBudgetType.none &&
            (existing.autoBudgetType != AutoBudgetType.none ||
                existing.autoBudgetAmount > 0)) {
          return {
            'ok': false,
            'code': 'not_supported',
            'error':
                'Firefly III cannot clear an auto-budget through its API, so '
                'the existing ${existing.autoBudgetType.apiValue} '
                '${existing.autoBudgetAmount.toStringAsFixed(2)} '
                '${existing.currencyCode} would have stayed in place. Remove '
                'it in the Firefly III interface instead.',
          };
        }

        // Firefly reads the currency id and ignores the code, so a code has to
        // be resolved before it can move a budget off its current currency.
        final requestedCode = (args['currency_code'] as String?)?.toUpperCase();
        String? currencyId;
        if (requestedCode != null) {
          currencyId = (await _currencyByCode(api, requestedCode))?.id;
          if (currencyId == null) {
            return _badInput('No enabled currency with code $requestedCode');
          }
        }
        // What the figures are in when the budget itself names nothing.
        final primary = await api.getPrimaryCurrency();

        final period =
            AutoBudgetPeriod.parse(args['auto_budget_period'] as String?) ??
            existing.autoBudgetPeriod;
        final input = BudgetInput(
          name: name,
          active: args['active'] as bool? ?? existing.active,
          notes: args['notes'] as String? ?? existing.notes,
          autoBudgetType: amount > 0
              ? (autoBudgetType == AutoBudgetType.none
                    ? AutoBudgetType.reset
                    : autoBudgetType)
              : AutoBudgetType.none,
          autoBudgetAmount: amount,
          autoBudgetPeriod: period,
          // The budget's own currency, never a hardcoded EUR: an instance whose
          // primary is not EUR would have had its budget redenominated.
          currencyCode: requestedCode ?? existing.currencyCode ?? primary.code,
          currencyId: currencyId,
        );
        final stored = await api.updateBudget(budgetId, input);

        // The stored budget against what was asked for. Firefly answers 200 to
        // fields it never wrote, and an echo of the request cannot tell that
        // apart from a change, which is how a redenomination that did nothing
        // read as a success.
        final ignored = <String>[
          if (requestedCode != null &&
              (stored.currencyCode ?? primary.code) != requestedCode)
            'currency_code',
          if (args.containsKey('amount') && stored.autoBudgetAmount != amount)
            'amount',
          if (args.containsKey('auto_budget_period') &&
              stored.autoBudgetPeriod != period)
            'auto_budget_period',
          if (stored.name != name) 'name',
        ];

        // Changing the rule does not move the limit already in force for a
        // period, and that is deliberate on Firefly's side: rollover and
        // adjusted compute a limit from what the previous period left or
        // overspent, and a person can set one by hand. Overwriting it from an
        // amount change would destroy a figure nobody asked to change, on a
        // call whose contract is that omitted fields keep their value. So it
        // is reported instead: a budget reading 220,000 whose live limit still
        // reads 100,000 is the kind of thing you find out months later.
        //
        // Not a failure, and not `not_applied`: the amount did land, and that
        // code means Firefly dropped a field it was given.
        final unchangedLimits = <Map<String, Object?>>[];
        if (args.containsKey('amount') && stored.autoBudgetAmount == amount) {
          try {
            final today = DateTime.now();
            final inForce = await api.getBudgetLimits(
              budgetId,
              start: today,
              end: today,
            );
            for (final limit in inForce) {
              if ((limit.amount - amount).abs() > 0.005) {
                unchangedLimits.add({
                  'limit_id': limit.id,
                  'start_date': _dateOnly(limit.start),
                  'end_date': _dateOnly(limit.end),
                  'amount': limit.amount,
                  'currency_code': limit.currencyCode,
                });
              }
            }
          } on Object {
            // A throw here would report a write that landed as a failure.
          }
        }

        return {
          'ok': ignored.isEmpty,
          if (ignored.isNotEmpty) 'code': 'not_applied',
          if (ignored.isNotEmpty)
            'error':
                'Firefly III accepted the update and did not store '
                '${ignored.join(', ')}. The budget as it now stands is in '
                '`budget`.',
          'budget_id': budgetId,
          'budget': _budgetJson(stored, primary: primary),
          if (unchangedLimits.isNotEmpty) ...{
            'period_limits_unchanged': unchangedLimits,
            'note':
                'The auto-budget amount changed. The budget limit in force for '
                'this period keeps its own amount, which Firefly III does not '
                'rewrite from the rule, so tracking for the current period '
                'still uses the figure above. Change it with '
                'update_budget_limit, or remove it with delete_budget_limit.',
          },
        };
      },
    ),
    McpTool(
      name: 'delete_budget',
      writes: true,
      description: 'Delete a Firefly III budget by ID.',
      inputSchema: {
        'type': 'object',
        'required': ['budget_id'],
        'properties': {
          'budget_id': {'type': 'string'},
        },
      },
      run: (args) async {
        final budgetId = args['budget_id'] as String?;
        if (budgetId == null || budgetId.isEmpty) {
          return _badInput('budget_id is required');
        }
        final api = service();
        await api.deleteBudget(budgetId);
        return {'ok': true, 'budget_id': budgetId, 'deleted': true};
      },
    ),
    McpTool(
      name: 'get_account',
      description: 'Fetch one account, optionally as it stood on a given date.',
      inputSchema: {
        'type': 'object',
        'required': ['account_id'],
        'properties': {
          'account_id': {'type': 'string'},
          'date': {
            'type': 'string',
            'description': 'YYYY-MM-DD; returns the balance as of that date.',
          },
        },
      },
      run: (args) async {
        final id = (args['account_id'] as String?)?.trim();
        if (id == null || id.isEmpty) {
          return _badInput('account_id is required');
        }
        final DateTime? date;
        try {
          date = _optionalDate(args['date'], 'date');
        } on ArgumentError catch (e) {
          return _badInput('${e.message}');
        }
        final account = await service().getAccount(id, date: date);
        return {'ok': true, 'account': _accountJson(account)};
      },
    ),
    McpTool(
      name: 'get_account_balance_at_date',
      description:
          'Balance of an account on a date, for checking a statement closing '
          'balance against what is recorded.',
      inputSchema: {
        'type': 'object',
        'required': ['account_id', 'date'],
        'properties': {
          'account_id': {'type': 'string'},
          'date': {'type': 'string', 'description': 'YYYY-MM-DD.'},
        },
      },
      run: (args) async {
        final id = (args['account_id'] as String?)?.trim();
        if (id == null || id.isEmpty) {
          return _badInput('account_id is required');
        }
        final DateTime? date;
        try {
          date = _optionalDate(args['date'], 'date');
        } on ArgumentError catch (e) {
          return _badInput('${e.message}');
        }
        if (date == null) return _badInput('date is required');
        final balance = await service().getAccountBalanceAtDate(id, date);
        return {
          'ok': true,
          'account_id': id,
          'date': _dateOnly(date),
          'balance': balance,
        };
      },
    ),
    McpTool(
      name: 'create_account',
      writes: true,
      description:
          'Create an account. Use asset, expense, revenue, or liability for '
          'type.',
      inputSchema: {
        'type': 'object',
        'required': ['name', 'type', 'currency_code'],
        'properties': {
          'name': {'type': 'string'},
          'type': {
            'type': 'string',
            'enum': ['asset', 'expense', 'revenue', 'liability'],
          },
          'currency_code': {'type': 'string'},
          'account_role': {
            'type': 'string',
            'description':
                'Required by Firefly for asset accounts; defaults to '
                'defaultAsset when omitted.',
            'enum': [
              'defaultAsset',
              'sharedAsset',
              'savingAsset',
              'ccAsset',
              'cashWalletAsset',
            ],
          },
        },
      },
      run: (args) async {
        final name = (args['name'] as String?)?.trim();
        final type = (args['type'] as String?)?.trim();
        final currency = (args['currency_code'] as String?)?.trim();
        if (name == null || name.isEmpty) return _badInput('name is required');
        if (type == null || type.isEmpty) return _badInput('type is required');
        if (currency == null || currency.isEmpty) {
          return _badInput('currency_code is required');
        }
        // Firefly's API takes asset, expense, revenue, cash and liabilities
        // and nothing else. Asking for a reconciliation account is a real
        // thing to want and the plain list does not explain why it is absent,
        // so that one answers for itself.
        const accountTypes = ['asset', 'expense', 'revenue', 'liability'];
        if (type == 'reconciliation') {
          return _badInput(
            'Firefly keeps one reconciliation account per asset account and '
            'makes it only from its own interface. Its API refuses the type, '
            'so this cannot create one and neither can store_reconciliation. '
            'Reconcile the account once in Firefly to make it.',
          );
        }
        if (!accountTypes.contains(type)) {
          return _badInput('type must be one of ${accountTypes.join(', ')}');
        }
        final created = await service().createAccount(
          name: name,
          type: type,
          currencyCode: currency,
          role: args['account_role'] as String?,
        );
        return {'ok': true, 'account': _accountJson(created)};
      },
    ),
    McpTool(
      name: 'delete_account',
      writes: true,
      description:
          'Delete an account. Firefly also removes the transactions that belong '
          'to it, so this is not recoverable. Without confirm it changes '
          'nothing and answers what would be lost; show that to the person and '
          'call again with confirm true once they agree.',
      inputSchema: {
        'type': 'object',
        'required': ['account_id'],
        'properties': {
          'account_id': {'type': 'string'},
          'confirm': {
            'type': 'boolean',
            'default': false,
            'description': 'Must be true to delete.',
          },
        },
      },
      run: (args) async {
        final id = (args['account_id'] as String?)?.trim();
        if (id == null || id.isEmpty) {
          return _badInput('account_id is required');
        }
        final api = service();
        if (args['confirm'] != true) {
          final account = await api.getAccount(id);
          final lost = await api.getAccountTransactions(id);
          return {
            'ok': true,
            'deleted': false,
            'account': _accountJson(account),
            'transactions_lost': lost.length,
            'next': 'Call again with confirm true to delete all of it.',
          };
        }
        await api.deleteAccount(id);
        return {'ok': true, 'account_id': id, 'deleted': true};
      },
    ),
    McpTool(
      name: 'create_budget',
      writes: true,
      description:
          'Create a budget. Supply amount to give it an auto-budget, which '
          'defaults to a monthly reset.',
      inputSchema: {
        'type': 'object',
        'required': ['name'],
        'properties': {
          'name': {'type': 'string'},
          'active': {'type': 'boolean', 'default': true},
          'notes': {'type': 'string'},
          'amount': {'type': 'number'},
          'auto_budget_type': {
            'type': 'string',
            'enum': ['none', 'reset', 'rollover', 'adjusted'],
          },
          'auto_budget_period': {
            'type': 'string',
            'enum': [
              'daily',
              'weekly',
              'monthly',
              'quarterly',
              'half_year',
              'yearly',
            ],
          },
          'currency_code': {'type': 'string'},
        },
      },
      run: (args) async {
        final name = (args['name'] as String?)?.trim();
        if (name == null || name.isEmpty) return _badInput('name is required');
        final api = service();
        final amount = (args['amount'] as num?)?.toDouble();
        final requested = AutoBudgetType.parse(
          args['auto_budget_type'] as String?,
        );
        // What the amount is in when the caller names no currency.
        final primary = await api.getPrimaryCurrency();
        final requestedCode = args['currency_code'] as String?;
        final currency = requestedCode == null
            ? null
            : await _currencyByCode(api, requestedCode);
        if (requestedCode != null && currency == null) {
          return _badInput('No enabled currency with code $requestedCode');
        }
        final created = await api.createBudget(
          BudgetInput(
            name: name,
            active: args['active'] as bool? ?? true,
            notes: args['notes'] as String?,
            autoBudgetType: amount != null && amount > 0
                ? (requested == AutoBudgetType.none
                      ? AutoBudgetType.reset
                      : requested)
                : AutoBudgetType.none,
            autoBudgetAmount: amount,
            autoBudgetPeriod: AutoBudgetPeriod.parse(
              args['auto_budget_period'] as String?,
            ),
            currencyCode: currency?.code ?? primary.code,
            // Without the id Firefly keeps the instance default, which is how
            // every budget on this ledger stayed euro.
            currencyId: currency?.id,
          ),
        );
        return {'ok': true, 'budget': _budgetJson(created, primary: primary)};
      },
    ),
    McpTool(
      name: 'get_budget_limits',
      description:
          'List the per-period amounts set on a budget. These are the actual '
          'monthly figures, separate from an auto-budget rule.',
      inputSchema: {
        'type': 'object',
        'required': ['budget_id'],
        'properties': {
          'budget_id': {'type': 'string'},
          'start_date': {'type': 'string', 'description': 'YYYY-MM-DD.'},
          'end_date': {
            'type': 'string',
            'description': 'YYYY-MM-DD, inclusive.',
          },
        },
      },
      run: (args) async {
        final id = (args['budget_id'] as String?)?.trim();
        if (id == null || id.isEmpty) return _badInput('budget_id is required');
        final DateTime? start;
        final DateTime? inclusiveEnd;
        try {
          start = _optionalDate(args['start_date'], 'start_date');
          inclusiveEnd = _optionalDate(args['end_date'], 'end_date');
        } on ArgumentError catch (e) {
          return _badInput('${e.message}');
        }
        final limits = await service().getBudgetLimits(
          id,
          start: start,
          end: inclusiveEnd,
        );
        return {
          'ok': true,
          'count': limits.length,
          'limits': [for (final limit in limits) _budgetLimitJson(limit)],
        };
      },
    ),
    McpTool(
      name: 'create_budget_limit',
      writes: true,
      description:
          'Set an amount on a budget for one period, such as a single month.',
      inputSchema: {
        'type': 'object',
        'required': ['budget_id', 'start_date', 'end_date', 'amount'],
        'properties': {
          'budget_id': {'type': 'string'},
          'start_date': {'type': 'string', 'description': 'YYYY-MM-DD.'},
          'end_date': {
            'type': 'string',
            'description': 'YYYY-MM-DD, inclusive.',
          },
          'amount': {'type': 'number', 'exclusiveMinimum': 0},
          'currency_code': {'type': 'string'},
          'notes': {'type': 'string'},
        },
      },
      run: (args) async {
        final id = (args['budget_id'] as String?)?.trim();
        if (id == null || id.isEmpty) return _badInput('budget_id is required');
        final api = service();
        final BudgetLimitInput input;
        try {
          input = await _budgetLimitInput(args, api);
        } on ArgumentError catch (e) {
          return _badInput('${e.message}');
        }
        final created = await api.createBudgetLimit(id, input);
        return {'ok': true, 'limit': _budgetLimitJson(created)};
      },
    ),
    McpTool(
      name: 'update_budget_limit',
      writes: true,
      description: 'Change an existing budget limit.',
      inputSchema: {
        'type': 'object',
        'required': [
          'budget_id',
          'limit_id',
          'start_date',
          'end_date',
          'amount',
        ],
        'properties': {
          'budget_id': {'type': 'string'},
          'limit_id': {'type': 'string'},
          'start_date': {'type': 'string', 'description': 'YYYY-MM-DD.'},
          'end_date': {
            'type': 'string',
            'description': 'YYYY-MM-DD, inclusive.',
          },
          'amount': {'type': 'number', 'exclusiveMinimum': 0},
          'currency_code': {'type': 'string'},
          'notes': {'type': 'string'},
        },
      },
      run: (args) async {
        final id = (args['budget_id'] as String?)?.trim();
        final limitId = (args['limit_id'] as String?)?.trim();
        if (id == null || id.isEmpty) return _badInput('budget_id is required');
        if (limitId == null || limitId.isEmpty) {
          return _badInput('limit_id is required');
        }
        final api = service();
        final BudgetLimitInput input;
        try {
          input = await _budgetLimitInput(
            args,
            api,
            stored: () async =>
                (await api.getBudgetLimits(id))
                    .where((limit) => limit.id == limitId)
                    .firstOrNull,
          );
        } on ArgumentError catch (e) {
          return _badInput('${e.message}');
        }
        await api.updateBudgetLimit(id, limitId, input);
        return {'ok': true, 'budget_id': id, 'limit_id': limitId};
      },
    ),
    McpTool(
      name: 'delete_budget_limit',
      writes: true,
      description:
          'Delete one budget limit. Permanent, and the spending it tracked is '
          'left where it is: the transactions are untouched, they simply stop '
          'counting against a limit for that period. Needed to move a budget '
          'between cadences, since the limits it already has stay behind and '
          'a new one alongside them double-counts the period.',
      inputSchema: {
        'type': 'object',
        'required': ['budget_id', 'limit_id'],
        'properties': {
          'budget_id': {'type': 'string'},
          'limit_id': {
            'type': 'string',
            'description': 'As returned by get_budget_limits.',
          },
        },
      },
      run: (args) async {
        final id = (args['budget_id'] as String?)?.trim();
        final limitId = (args['limit_id'] as String?)?.trim();
        if (id == null || id.isEmpty) return _badInput('budget_id is required');
        if (limitId == null || limitId.isEmpty) {
          return _badInput('limit_id is required');
        }
        await service().deleteBudgetLimit(id, limitId);
        return {
          'ok': true,
          'budget_id': id,
          'limit_id': limitId,
          'deleted': true,
        };
      },
    ),
    McpTool(
      name: 'get_categories',
      description: 'List Firefly III categories.',
      inputSchema: const {'type': 'object', 'properties': {}},
      run: (_) async {
        final categories = await service().getCategories();
        return {
          'ok': true,
          'count': categories.length,
          'categories': [
            for (final category in categories)
              {'id': category.id, 'name': category.name},
          ],
        };
      },
    ),
    McpTool(
      name: 'create_category',
      writes: true,
      description: 'Create a category.',
      inputSchema: {
        'type': 'object',
        'required': ['name'],
        'properties': {
          'name': {'type': 'string'},
          'notes': {'type': 'string'},
        },
      },
      run: (args) async {
        final name = (args['name'] as String?)?.trim();
        if (name == null || name.isEmpty) return _badInput('name is required');
        final created = await service().createCategory(
          name,
          notes: args['notes'] as String?,
        );
        return {
          'ok': true,
          'category': {'id': created.id, 'name': created.name},
        };
      },
    ),
    McpTool(
      name: 'update_category',
      writes: true,
      description: 'Rename a category, and optionally replace its notes.',
      inputSchema: {
        'type': 'object',
        'required': ['category_id', 'name'],
        'properties': {
          'category_id': {'type': 'string'},
          'name': {'type': 'string'},
          'notes': {'type': 'string'},
        },
      },
      run: (args) async {
        final id = (args['category_id'] as String?)?.trim();
        final name = (args['name'] as String?)?.trim();
        if (id == null || id.isEmpty) {
          return _badInput('category_id is required');
        }
        if (name == null || name.isEmpty) return _badInput('name is required');
        final updated = await service().updateCategory(
          id,
          name,
          notes: args['notes'] as String?,
        );
        return {
          'ok': true,
          'category': {'id': updated.id, 'name': updated.name},
        };
      },
    ),
    McpTool(
      name: 'delete_category',
      writes: true,
      description:
          'Delete a category. Transactions keep their data but lose this '
          'category.',
      inputSchema: {
        'type': 'object',
        'required': ['category_id'],
        'properties': {
          'category_id': {'type': 'string'},
        },
      },
      run: (args) async {
        final id = (args['category_id'] as String?)?.trim();
        if (id == null || id.isEmpty) {
          return _badInput('category_id is required');
        }
        await service().deleteCategory(id);
        return {'ok': true, 'category_id': id, 'deleted': true};
      },
    ),
    McpTool(
      name: 'get_tags',
      description: 'List Firefly III tags.',
      inputSchema: const {'type': 'object', 'properties': {}},
      run: (_) async {
        final tags = await service().getTags();
        return {
          'ok': true,
          'count': tags.length,
          'tags': [
            for (final tag in tags) {'id': tag.id, 'name': tag.name},
          ],
        };
      },
    ),
    McpTool(
      name: 'create_tag',
      writes: true,
      description: 'Create a tag.',
      inputSchema: {
        'type': 'object',
        'required': ['tag'],
        'properties': {
          'tag': {'type': 'string'},
          'description': {'type': 'string'},
        },
      },
      run: (args) async {
        final tag = (args['tag'] as String?)?.trim();
        if (tag == null || tag.isEmpty) return _badInput('tag is required');
        final created = await service().createTag(
          tag,
          description: args['description'] as String?,
        );
        return {
          'ok': true,
          'tag': {'id': created.id, 'name': created.name},
        };
      },
    ),
    McpTool(
      name: 'update_tag',
      writes: true,
      description:
          'Rename a tag, and optionally replace its description. A name '
          'another tag already carries is refused before the write, since '
          'Firefly will not hold two: merge_tags folds the two together '
          'instead.',
      inputSchema: {
        'type': 'object',
        'required': ['tag_id', 'tag'],
        'properties': {
          'tag_id': {'type': 'string'},
          'tag': {'type': 'string'},
          'description': {'type': 'string'},
        },
      },
      run: (args) async {
        final id = (args['tag_id'] as String?)?.trim();
        final tag = (args['tag'] as String?)?.trim();
        if (id == null || id.isEmpty) return _badInput('tag_id is required');
        if (tag == null || tag.isEmpty) return _badInput('tag is required');
        final api = service();
        // Firefly answers this rename with a 422 saying the name is in use,
        // which is true and says nothing about what to do instead. Matched
        // exactly: whether a name differing only in case collides is the
        // database's business, and refusing one here that Firefly would have
        // taken would be worse than letting it answer.
        final taken = (await api.getTags())
            .where((existing) => existing.name == tag)
            .firstOrNull;
        if (taken != null && taken.id != id) {
          return {
            'ok': false,
            'code': 'name_taken',
            'error':
                'Tag ${taken.id} already carries the name "${taken.name}", '
                'and Firefly will not hold two of them.',
            'remedy':
                'merge_tags moves every transaction from one of them onto the '
                'other and removes the one it empties.',
          };
        }
        final updated = await api.updateTag(
          id,
          tag,
          description: args['description'] as String?,
        );
        return {
          'ok': true,
          'tag': {'id': updated.id, 'name': updated.name},
        };
      },
    ),
    McpTool(
      name: 'delete_tag',
      writes: true,
      description: 'Delete a tag. Transactions keep their data but lose it.',
      inputSchema: {
        'type': 'object',
        'required': ['tag_id'],
        'properties': {
          'tag_id': {'type': 'string'},
        },
      },
      run: (args) async {
        final id = (args['tag_id'] as String?)?.trim();
        if (id == null || id.isEmpty) return _badInput('tag_id is required');
        await service().deleteTag(id);
        return {'ok': true, 'tag_id': id, 'deleted': true};
      },
    ),
    McpTool(
      name: 'merge_tags',
      writes: true,
      description:
          'Move every transaction from one tag onto another and remove the tag '
          'left empty, which is how two tags meaning the same thing become '
          'one. Firefly has no merge endpoint and refuses a rename onto a name '
          'already in use, so the rows have to be moved before the tag can go. '
          'A tag sits on a leg rather than on the group around it, so only the '
          'legs carrying it are rewritten and the rest of a split is left '
          'alone. Both tags are named by name or by id. Nothing is written '
          'while dry_run is true, which is the default. One write per '
          'transaction group: a tag on hundreds of rows takes minutes.',
      inputSchema: {
        'type': 'object',
        'required': ['from_tag', 'into_tag'],
        'properties': {
          'from_tag': {
            'type': 'string',
            'description':
                'The tag to empty and then remove, by name or id. Its '
                'description goes with it.',
          },
          'into_tag': {
            'type': 'string',
            'description': 'The tag to keep, by name or id. It must exist.',
          },
          'dry_run': {
            'type': 'boolean',
            'default': true,
            'description': 'Report the rows and write nothing.',
          },
        },
      },
      run: (args) async {
        final from = (args['from_tag'] as String?)?.trim() ?? '';
        final into = (args['into_tag'] as String?)?.trim() ?? '';
        if (from.isEmpty) return _badInput('from_tag is required');
        if (into.isEmpty) return _badInput('into_tag is required');

        final api = service();
        final tags = await api.getTags();
        final source = _tagNamed(tags, from);
        final target = _tagNamed(tags, into);
        if (source == null) {
          return _notFound('No tag "$from". get_tags lists what there is.');
        }
        if (target == null) {
          // Merging into a name nothing carries is a rename, and a rename is
          // one write rather than one per row.
          return _notFound(
            'No tag "$into" to merge into. Nothing carries that name yet, so '
            'this is a rename: update_tag does it in a single write.',
          );
        }

        final dryRun = args['dry_run'] as bool? ?? true;
        final TagMergeResult merged;
        try {
          merged = await TagMergeService(api)
              .merge(from: source, into: target, dryRun: dryRun);
        } on ArgumentError catch (e) {
          return _badInput('${e.message}');
        }

        // A tag on thousands of rows would otherwise answer with thousands of
        // ids. The counts stay whole.
        const reported = 100;
        final ids = merged.transactionIds;
        return {
          'ok': true,
          'dry_run': merged.dryRun,
          'from': {'id': merged.from.id, 'name': merged.from.name},
          'into': {'id': merged.into.id, 'name': merged.into.name},
          'transaction_count': ids.length,
          'leg_count': merged.legs,
          'transaction_ids': ids.take(reported).toList(),
          if (ids.length > reported)
            'transaction_ids_truncated': ids.length - reported,
          'tag_removed': merged.tagRemoved,
          if (merged.dryRun)
            'next': ids.isEmpty
                ? 'No transaction carries ${merged.from.name}, so delete_tag '
                      'is all this needs.'
                : 'Call again with dry_run false to move them and remove '
                      '${merged.from.name}.',
        };
      },
    ),
    McpTool(
      name: 'get_bills',
      description: 'List bills (recurring payables) with their amount ranges.',
      inputSchema: const {'type': 'object', 'properties': {}},
      run: (_) async {
        final bills = await service().getBills();
        return {
          'ok': true,
          'count': bills.length,
          'bills': [for (final bill in bills) _billJson(bill)],
        };
      },
    ),
    McpTool(
      name: 'create_bill',
      writes: true,
      description:
          'Create a bill. amount_min and amount_max bound what a matching '
          'payment may be; pass the same value for both when it is fixed.',
      inputSchema: {
        'type': 'object',
        'required': ['name', 'amount_min', 'amount_max', 'date'],
        'properties': _billFieldSchema(),
      },
      run: (args) async {
        final api = service();
        final BillInput input;
        try {
          input = await _billInput(args, api);
        } on ArgumentError catch (e) {
          return _badInput('${e.message}');
        }
        final created = await api.createBill(input);
        return {'ok': true, 'bill': _billJson(created)};
      },
    ),
    McpTool(
      name: 'update_bill',
      writes: true,
      description: 'Update a bill. Omitted fields keep their current value.',
      inputSchema: {
        'type': 'object',
        'required': ['bill_id'],
        'properties': {
          'bill_id': {'type': 'string'},
          ..._billFieldSchema(),
        },
      },
      run: (args) async {
        final id = (args['bill_id'] as String?)?.trim();
        if (id == null || id.isEmpty) return _badInput('bill_id is required');
        final api = service();
        final existing = (await api.getBills())
            .where((b) => b.id == id)
            .firstOrNull;
        if (existing == null) return _badInput('No bill with id $id');
        final BillInput input;
        try {
          input = await _billInput(args, api, base: existing);
        } on ArgumentError catch (e) {
          return _badInput('${e.message}');
        }
        final updated = await api.updateBill(id, input);
        return {'ok': true, 'bill': _billJson(updated)};
      },
    ),
    McpTool(
      name: 'delete_bill',
      writes: true,
      description:
          'Delete a bill. Transactions linked to it survive but lose the link.',
      inputSchema: {
        'type': 'object',
        'required': ['bill_id'],
        'properties': {
          'bill_id': {'type': 'string'},
        },
      },
      run: (args) async {
        final id = (args['bill_id'] as String?)?.trim();
        if (id == null || id.isEmpty) return _badInput('bill_id is required');
        await service().deleteBill(id);
        return {'ok': true, 'bill_id': id, 'deleted': true};
      },
    ),
    McpTool(
      name: 'get_piggy_banks',
      description: 'List piggy banks with their progress toward target.',
      inputSchema: const {'type': 'object', 'properties': {}},
      run: (_) async {
        final piggies = await service().getPiggyBanks();
        return {
          'ok': true,
          'count': piggies.length,
          'piggy_banks': [for (final piggy in piggies) _piggyJson(piggy)],
        };
      },
    ),
    McpTool(
      name: 'create_piggy_bank',
      writes: true,
      description: 'Create a piggy bank linked to one or more asset accounts.',
      inputSchema: {
        'type': 'object',
        'required': ['name', 'target_amount', 'account_ids', 'start_date'],
        'properties': _piggyFieldSchema(),
      },
      run: (args) async {
        final api = service();
        final PiggyBankInput input;
        try {
          input = await _piggyInput(args, api);
        } on ArgumentError catch (e) {
          return _badInput('${e.message}');
        }
        final created = await api.createPiggyBank(input);
        return {'ok': true, 'piggy_bank': _piggyJson(created)};
      },
    ),
    McpTool(
      name: 'update_piggy_bank',
      writes: true,
      description: 'Update a piggy bank. Omitted fields keep their value.',
      inputSchema: {
        'type': 'object',
        'required': ['piggy_bank_id'],
        'properties': {
          'piggy_bank_id': {'type': 'string'},
          ..._piggyFieldSchema(),
        },
      },
      run: (args) async {
        final id = (args['piggy_bank_id'] as String?)?.trim();
        if (id == null || id.isEmpty) {
          return _badInput('piggy_bank_id is required');
        }
        final api = service();
        final existing = (await api.getPiggyBanks())
            .where((p) => p.id == id)
            .firstOrNull;
        if (existing == null) return _badInput('No piggy bank with id $id');
        final code = (args['currency_code'] as String?)?.toUpperCase();
        if (code != null && code != existing.currencyCode.toUpperCase()) {
          return _badInput(
            'A piggy bank keeps the currency it was created with, '
            '${existing.currencyCode}. Create a new one to change it.',
          );
        }
        final PiggyBankInput input;
        try {
          input = await _piggyInput(args, api, base: existing);
        } on ArgumentError catch (e) {
          return _badInput('${e.message}');
        }
        final updated = await api.updatePiggyBank(id, input);
        return {'ok': true, 'piggy_bank': _piggyJson(updated)};
      },
    ),
    McpTool(
      name: 'delete_piggy_bank',
      writes: true,
      description: 'Delete a piggy bank. The linked accounts are untouched.',
      inputSchema: {
        'type': 'object',
        'required': ['piggy_bank_id'],
        'properties': {
          'piggy_bank_id': {'type': 'string'},
        },
      },
      run: (args) async {
        final id = (args['piggy_bank_id'] as String?)?.trim();
        if (id == null || id.isEmpty) {
          return _badInput('piggy_bank_id is required');
        }
        await service().deletePiggyBank(id);
        return {'ok': true, 'piggy_bank_id': id, 'deleted': true};
      },
    ),
    McpTool(
      name: 'get_recurrences',
      description:
          'List recurring transaction rules, each with the lines it creates: '
          'amount, source and destination accounts, category, budget, bill and '
          'tags. Those name the payee behind a standing payment and are what '
          'tells two rules with the same title apart.',
      inputSchema: const {'type': 'object', 'properties': {}},
      run: (_) async {
        final recurrences = await service().getRecurrences();
        return {
          'ok': true,
          'count': recurrences.length,
          'recurrences': [for (final r in recurrences) _recurrenceJson(r)],
        };
      },
    ),
    McpTool(
      name: 'create_recurrence',
      writes: true,
      description:
          'Create a recurring transaction rule. repetition_type monthly with '
          'moment "1" means the 1st of each month; weekly takes 1-7, ndom a '
          '"week,weekday" pair, yearly a MM-DD. weekend says what an occurrence '
          'landing on a Saturday or Sunday does, and schedule_rule says a '
          'monthly schedule Firefly cannot state, such as the last banking day '
          'of the month. One line takes amount, description, source_id and '
          'destination_id at the top level; a rule of several, such as a loan '
          'payment split into principal and interest, takes them per leg in '
          'splits and writes one group a period.',
      inputSchema: {
        'type': 'object',
        'required': ['title', 'first_date', 'type'],
        'properties': _recurrenceFieldSchema(),
      },
      run: (args) async {
        final api = service();
        final RecurrenceInput input;
        try {
          input = await _recurrenceInput(args, api);
        } on ArgumentError catch (e) {
          return _badInput('${e.message}');
        }
        final created = await api.createRecurrence(input);
        return {'ok': true, 'recurrence': _recurrenceJson(created)};
      },
    ),
    McpTool(
      name: 'update_recurrence',
      writes: true,
      description:
          'Change a recurring rule. Pass only the fields you are changing: '
          'everything left out keeps what is stored, including the weekend '
          'handling and the schedule. The answer names the transactions '
          'FireRaccoon has already written ahead from this rule, each with '
          'the date it would move to if the schedule changed. They keep the '
          'old values and dates unless update_future_transactions says '
          'otherwise. splits restates every leg of the rule; without it a '
          'top-level field reaches every stored leg, and amount is refused on '
          'a rule of several legs.',
      inputSchema: {
        'type': 'object',
        'required': ['recurrence_id'],
        'properties': {
          'recurrence_id': {'type': 'string'},
          'update_future_transactions': {
            'type': 'boolean',
            'default': false,
            'description':
                'Rewrite the rows already written ahead for this rule to match '
                'it, moving them to the new dates when the schedule changed.',
          },
          ..._recurrenceFieldSchema(),
        },
      },
      run: (args) async {
        final id = (args['recurrence_id'] as String?)?.trim();
        if (id == null || id.isEmpty) {
          return _badInput('recurrence_id is required');
        }
        final api = service();
        final current = await api.getRecurrence(id);
        final RecurrenceInput input;
        try {
          input = await _recurrenceInput(args, api, current: current);
        } on ArgumentError catch (e) {
          return _badInput('${e.message}');
        }
        final updated = await api.updateRecurrence(id, input, current: current);
        final rows = await _futureRowsFor(api, updated);
        final moves = writeAheadRowMoves(
          rows: rows,
          before: current,
          after: updated,
          days: _futureRowHorizonDays,
        );
        var changed = 0;
        final failed = <String>[];
        if (args['update_future_transactions'] as bool? ?? false) {
          for (final row in rows) {
            try {
              await api.updateTransaction(
                _rowFromRecurrence(row, updated, date: moves[row.id]),
              );
              changed++;
            } on FireflyApiException {
              // The rule itself is already changed, so a row that will not
              // take the new values is named rather than thrown: the caller
              // needs to know which half landed.
              failed.add(row.id);
            }
          }
        }
        return {
          'ok': true,
          'recurrence': _recurrenceJson(updated),
          'future_transactions': _futureRowsJson(
            rows,
            action: 'update',
            changed: changed,
            failed: failed,
            moves: moves,
          ),
        };
      },
    ),
    McpTool(
      name: 'get_recurrence_transactions',
      description: 'Transactions a recurring rule has created.',
      inputSchema: {
        'type': 'object',
        'required': ['recurrence_id'],
        'properties': {
          'recurrence_id': {'type': 'string'},
          'page': {'type': 'integer', 'minimum': 1, 'default': 1},
          'limit': {
            'type': 'integer',
            'minimum': 1,
            'maximum': 500,
            'default': 50,
          },
        },
      },
      run: (args) async {
        final id = (args['recurrence_id'] as String?)?.trim();
        if (id == null || id.isEmpty) {
          return _badInput('recurrence_id is required');
        }
        final result = await service().getRecurrenceTransactionsPage(
          id,
          page: (args['page'] as num?)?.toInt() ?? 1,
          limit: (args['limit'] as num?)?.toInt() ?? 50,
        );
        return _pageJson(result);
      },
    ),
    McpTool(
      name: 'get_bill_transactions',
      description: 'Transactions matched to a bill.',
      inputSchema: {
        'type': 'object',
        'required': ['bill_id'],
        'properties': {
          'bill_id': {'type': 'string'},
          'page': {'type': 'integer', 'minimum': 1, 'default': 1},
          'limit': {
            'type': 'integer',
            'minimum': 1,
            'maximum': 500,
            'default': 50,
          },
        },
      },
      run: (args) async {
        final id = (args['bill_id'] as String?)?.trim();
        if (id == null || id.isEmpty) return _badInput('bill_id is required');
        final result = await service().getBillTransactionsPage(
          id,
          page: (args['page'] as num?)?.toInt() ?? 1,
          limit: (args['limit'] as num?)?.toInt() ?? 50,
        );
        return _pageJson(result);
      },
    ),
    McpTool(
      name: 'get_account_balance_history',
      description:
          'Balance series for one or more accounts across a window, for '
          'charting or comparing month ends. Answers per account, keyed by '
          'account id, each point carrying the date the bucket closes, the '
          'balance at that close, and the earned and spent that got there. '
          'One balance read plus one pass over the transactions per account, '
          'so sweeping a card against its whole invoice history does not cost '
          'a call per date.',
      inputSchema: {
        'type': 'object',
        'required': ['account_ids', 'start_date', 'end_date'],
        'properties': {
          'account_ids': {
            'type': 'array',
            'items': {'type': 'string'},
          },
          'start_date': {'type': 'string', 'description': 'YYYY-MM-DD.'},
          'end_date': {
            'type': 'string',
            'description': 'YYYY-MM-DD, inclusive.',
          },
          'period': {
            'type': 'string',
            'default': '1M',
            'description':
                'Bucket size. A calendar period closes on month ends; 1D and '
                '1W advance from start_date. The last bucket is cut at '
                'end_date.',
            'enum': balanceSeriesPeriods,
          },
        },
      },
      run: (args) async {
        final ids = _strList(args['account_ids']);
        if (ids.isEmpty) {
          return _badInput('account_ids must name at least one account');
        }
        final DateTime? start;
        final DateTime? inclusiveEnd;
        try {
          start = _optionalDate(args['start_date'], 'start_date');
          inclusiveEnd = _optionalDate(args['end_date'], 'end_date');
        } on ArgumentError catch (e) {
          return _badInput('${e.message}');
        }
        if (start == null) return _badInput('start_date is required');
        if (inclusiveEnd == null) return _badInput('end_date is required');
        if (inclusiveEnd.isBefore(start)) {
          return _badInput('end_date must not precede start_date');
        }
        final api = service();
        final all = await api.getAccounts(
          types: const ['asset', 'liability', 'expense', 'revenue'],
        );
        final wanted = all.where((a) => ids.contains(a.id)).toList();
        if (wanted.isEmpty) {
          return _badInput('none of account_ids matched an account');
        }
        final period = (args['period'] as String?) ?? '1M';
        if (!balanceSeriesPeriods.contains(period.toUpperCase())) {
          return _badInput(
            'period must be one of ${balanceSeriesPeriods.join(', ')}',
          );
        }
        final bucketEnds = balanceSeriesBucketEnds(
          start: start,
          end: inclusiveEnd,
          period: period,
        );
        // The balance the day before the window is what the walk starts from,
        // so one read answers every bucket rather than one read per date.
        final opening = addCalendarDays(start, -1);
        final histories = <String, Object?>{};
        for (final account in wanted) {
          final transactions = await api.getAccountTransactions(
            account.id,
            start: start,
            end: _dayAfter(inclusiveEnd),
            // Left out, corrections and opening balances are missing.
            type: 'all',
          );
          histories[account.id] = [
            for (final point in buildAccountBalanceSeries(
              openingBalance: await api.getAccountBalanceAtDate(
                account.id,
                opening,
              ),
              transactions: transactions,
              accountId: account.id,
              bucketEnds: bucketEnds,
              decimals: account.currencyDecimalPlaces,
            ))
              point.toJson(),
          ];
        }
        return {
          'ok': true,
          'period': period,
          'accounts': [
            for (final account in wanted)
              {
                'id': account.id,
                'name': account.name,
                'currency_code': account.currencyCode,
              },
          ],
          'histories': histories,
        };
      },
    ),
    McpTool(
      name: 'create_liability',
      writes: true,
      description:
          'Create a liability account such as a loan, debt, or mortgage.',
      inputSchema: {
        'type': 'object',
        'required': ['name', 'liability_type', 'liability_direction'],
        'properties': {
          'name': {'type': 'string'},
          'currency_code': {'type': 'string'},
          'liability_type': {
            'type': 'string',
            'enum': ['debt', 'loan', 'mortgage'],
          },
          'liability_direction': {
            'type': 'string',
            'enum': ['credit', 'debit'],
          },
          'amount_owed': {'type': 'number'},
          'start_date': {'type': 'string', 'description': 'YYYY-MM-DD.'},
          'interest': {'type': 'number'},
          'interest_period': {
            'type': 'string',
            'enum': [
              'daily',
              'weekly',
              'monthly',
              'quarterly',
              'half-year',
              'yearly',
            ],
          },
          'include_net_worth': {'type': 'boolean', 'default': true},
          'notes': {'type': 'string'},
        },
      },
      run: (args) async {
        final name = (args['name'] as String?)?.trim();
        if (name == null || name.isEmpty) return _badInput('name is required');
        final type = _enumByApiValue(
          LiabilityType.values,
          args['liability_type'] as String?,
          (v) => v.apiValue,
        );
        if (type == null) {
          return _badInput('liability_type must be debt, loan, or mortgage');
        }
        final direction = _enumByApiValue(
          LiabilityDirection.values,
          args['liability_direction'] as String?,
          (v) => v.apiValue,
        );
        if (direction == null) {
          return _badInput('liability_direction must be credit or debit');
        }
        final DateTime? startDate;
        try {
          startDate = _optionalDate(args['start_date'], 'start_date');
        } on ArgumentError catch (e) {
          return _badInput('${e.message}');
        }
        final api = service();
        final created = await api.createLiability(
          LiabilityInput(
            name: name,
            currencyCode:
                args['currency_code'] as String? ??
                (await api.getPrimaryCurrency()).code,
            liabilityType: type,
            liabilityDirection: direction,
            amountOwed: (args['amount_owed'] as num?)?.toDouble(),
            startDate: startDate,
            interest: (args['interest'] as num?)?.toDouble(),
            interestPeriod: _enumByApiValue(
              InterestPeriod.values,
              args['interest_period'] as String?,
              (v) => v.apiValue,
            ),
            includeNetWorth: args['include_net_worth'] as bool? ?? true,
            notes: args['notes'] as String?,
          ),
        );
        return {'ok': true, 'account': _accountJson(created)};
      },
    ),
    McpTool(
      name: 'delete_recurrence',
      writes: true,
      description:
          'Delete a recurring transaction rule. Transactions it already created '
          'are kept, and the answer names the ones FireRaccoon wrote ahead from '
          'it, which outlive the rule unless delete_future_transactions says '
          'otherwise.',
      inputSchema: {
        'type': 'object',
        'required': ['recurrence_id'],
        'properties': {
          'recurrence_id': {'type': 'string'},
          'delete_future_transactions': {
            'type': 'boolean',
            'default': false,
            'description':
                'Also delete the rows already written ahead for this rule. '
                'Rows Firefly itself created are never touched.',
          },
        },
      },
      run: (args) async {
        final id = (args['recurrence_id'] as String?)?.trim();
        if (id == null || id.isEmpty) {
          return _badInput('recurrence_id is required');
        }
        final api = service();
        final rows = await _futureRowsFor(api, await api.getRecurrence(id));
        var changed = 0;
        final failed = <String>[];
        if (args['delete_future_transactions'] as bool? ?? false) {
          for (final row in rows) {
            try {
              await api.deleteTransaction(row.id);
              changed++;
            } on FireflyApiException {
              failed.add(row.id);
            }
          }
        }
        await api.deleteRecurrence(id);
        return {
          'ok': true,
          'recurrence_id': id,
          'deleted': true,
          'future_transactions': _futureRowsJson(
            rows,
            action: 'delete',
            changed: changed,
            failed: failed,
          ),
        };
      },
    ),
    McpTool(
      name: 'get_currencies',
      description:
          'List currencies known to Firefly III, with which are enabled.',
      inputSchema: const {'type': 'object', 'properties': {}},
      run: (_) async {
        final currencies = await service().getCurrencies();
        return {
          'ok': true,
          'count': currencies.length,
          'currencies': [
            for (final currency in currencies)
              {
                'id': currency.id,
                'code': currency.code,
                'name': currency.name,
                'symbol': currency.symbol,
                'enabled': currency.enabled,
              },
          ],
        };
      },
    ),
    McpTool(
      name: 'run_projection',
      description: 'Run an on-device financial projection (savings, compound, portfolio, or cashflow).',
      inputSchema: {
        'type': 'object',
        'properties': {
          'projection_type': {
            'type': 'string',
            'enum': ['savings', 'compound', 'portfolio', 'cashflow'],
            'default': 'savings',
          },
          'months': {
            'type': 'integer',
            'minimum': 1,
            'maximum': 120,
            'default': 6,
          },
          'what_if_percent': {
            'type': 'integer',
            'minimum': 0,
            'maximum': 100,
            'default': 0,
          },
          'annual_return_percent': {'type': 'number', 'default': 7.0},
          'volatility_percent': {'type': 'number', 'default': 12.0},
        },
      },
      run: (args) async {
        final api = service();
        final accounts = await api.getAccounts();
        final transactions = await api.getTransactions();
        final rates = await loadPrimaryRates(
          api,
          primary: await api.getPrimaryCurrency(),
          accounts: accounts,
          transactions: transactions,
          day: DateTime.now(),
        );
        final held = rates.accounts(accounts);
        final currentBalance = computeNetWorth(held);
        final ProjectionType projectionType;
        try {
          projectionType = _projectionType(args['projection_type'] as String?);
        } on ArgumentError catch (e) {
          return _badInput('$e');
        }
        final params = ProjectionParams(
          type: projectionType,
          months: (args['months'] as num?)?.toInt() ?? 6,
          whatIfPercent: (args['what_if_percent'] as num?)?.toInt() ?? 0,
          annualReturnPercent:
              (args['annual_return_percent'] as num?)?.toDouble() ?? 7.0,
          volatilityPercent:
              (args['volatility_percent'] as num?)?.toDouble() ?? 12.0,
        );
        final result = ProjectionService.project(
          currentBalance: currentBalance,
          transactions: rates.transactions(transactions),
          params: params,
          accounts: held,
        );
        return {
          'ok': true,
          ..._totalsJson(rates, accounts, transactions),
          'current_balance': currentBalance,
          'params': {
            'type': params.type.name,
            'months': params.months,
            'what_if_percent': params.whatIfPercent,
          },
          'end_expected': result.endExpected,
          'end_worst': result.endWorst,
          'end_best': result.endBest,
          'growth_percent': result.growthPercent(result.startBalance),
          'alert': result.alert == null
              ? null
              : {
                  'kind': result.alert!.kind.name,
                  'liability_name': result.alert!.liabilityName,
                  'liability_balance': result.alert!.liabilityBalance,
                },
        };
      },
    ),
    McpTool(
      name: 'get_dashboard_kpis',
      description: 'Compute dashboard KPIs (net worth, income, spending, savings) for a period.',
      inputSchema: {
        'type': 'object',
        'properties': {
          'period': {
            'type': 'string',
            // Listed, not derived through _strList: that takes a JSON value off
            // an argument map and answers const [] to anything that is not a
            // List, so an Iterable of enum names came out empty and the enum
            // matched nothing a caller could pass.
            'enum': [for (final period in DashboardPeriod.values) period.name],
            'default': 'thisMonth',
          },
          'period_label': {
            'type': 'string',
            'description':
                'Human label for the period (default: period enum name).',
          },
        },
      },
      run: (args) async {
        final api = service();
        final DashboardPeriod period;
        try {
          period = _dashboardPeriod(args['period'] as String?);
        } on ArgumentError catch (e) {
          return _badInput('$e');
        }
        final accounts = await api.getAccounts();
        final currency = await api.getPrimaryCurrency();
        final range = resolveDashboardDateRange(period: period);
        final comparison = previousDashboardPeriodRange(period: period);
        // Read back as far as the period and the one it is compared with. The
        // default is a year, which left last year at a fraction of itself.
        final transactions = await api.getTransactions(
          start: comparison?.start ?? range.start ?? kFireflyLedgerStart,
        );
        final rates = await loadPrimaryRates(
          api,
          primary: currency,
          accounts: accounts,
          transactions: transactions,
          day: DateTime.now(),
        );
        final flows = rates.transactions(transactions);
        final label = (args['period_label'] as String?) ?? period.name;
        final kpis = computeDashboardKpis(
          accounts: rates.accounts(accounts),
          transactions: flows,
          periodRange: range,
          comparisonRange: comparison,
          primaryCurrencySymbol: currency.symbol,
          periodLabel: label,
        );
        Map<String, Object?> deltaJson(DeltaResult delta) => {
          'kind': delta.kind.name,
          'percent': delta.percent,
          'is_positive': delta.isPositive,
        };
        // Everyday money is what the app counts with nothing picked: asset
        // accounts not kept as savings, investments or cards, by the kinds the
        // user set in the app or else read off each account, in the primary
        // currency. The household's view, as no person is shown here.
        final now = DateTime.now();
        final forecast = AccountPrognosisService.compute(
          accounts: accounts,
          transactions: transactions,
          bills: await api.getBills(),
          recurrences: await api.getRecurrences(),
          options: PrognosisOptions(
            reference: now,
            horizon: PrognosisHorizon.customDate,
            customHorizonDate: DateTime(now.year, now.month, now.day + 31),
          ),
        );
        final kinds = accountCategoriesFrom(
          await api.getPreference(kAccountClassificationPreferenceKey),
        );
        final everyday = [
          for (final account in assetAccounts(accounts))
            if (!getCategoryForAccount(account, kinds).keptOutOfSpending)
              account,
        ];
        final weigh = accountWeight(accounts, rates: rates);
        final balance = spendableBalance(
          everyday: everyday,
          jars: await api.getPiggyBanks(),
          weigh: weigh,
        );
        final safe = computeSafeToSpend(
          balance: balance,
          movements: weighedMovements(
            upcomingMovements(
              forecast,
              reference: now,
              days: 31,
              limit: 1 << 20,
            ),
            weigh,
          ),
          reference: now,
          pace: spendingPaceFrom(flows, reference: now),
        );
        return {
          'ok': true,
          'period': period.name,
          ..._totalsJson(rates, accounts, transactions),
          'kpis': {
            'total_balance': kpis.totalBalance,
            'period_income': kpis.periodIncome,
            'period_spending': kpis.periodSpending,
            'period_saved': kpis.periodSaved,
            'currency': kpis.currency,
            'period_label': kpis.periodLabel,
            'income_delta': deltaJson(kpis.incomeDelta),
            'spending_delta': deltaJson(kpis.spendingDelta),
            'saved_delta': deltaJson(kpis.savedDelta),
            'safe_to_spend': {
              'everyday_balance': balance,
              'per_day': safe.perDay,
              'days': safe.days,
              'until': safe.until == null ? null : _dateOnly(safe.until!),
              'committed': safe.committed,
              'limit': safe.limit.name,
              'monthly_shortfall': safe.monthlyShortfall,
              'currency': kpis.currency,
            },
          },
        };
      },
    ),
    McpTool(
      name: 'get_cash_forecast',
      description:
          'Each asset account that is not a card, day by day ahead: its '
          'balance, the dated movements the forecast expects (written future '
          'rows, recurrences and bills at what they last drew, card paybacks), '
          'its lowest point, and the top-up it needs to stay at or above '
          '`floor`. Answers "do I need to move money into this account?".',
      inputSchema: {
        'type': 'object',
        'properties': {
          'account_id': {
            'type': 'string',
            'description': 'Only this account. Default: every one.',
          },
          'days': {
            'type': 'integer',
            'minimum': 1,
            'maximum': 366,
            'default': kCashForecastDays,
          },
          'floor': {
            'type': 'number',
            'default': 0,
            'description': 'The balance not to go under.',
          },
        },
      },
      run: (args) async {
        final days = (args['days'] as num?)?.toInt() ?? kCashForecastDays;
        if (days < 1 || days > 366) {
          return _badInput('days must be between 1 and 366');
        }
        final floor = (args['floor'] as num?)?.toDouble() ?? 0;
        final accountId = args['account_id'] as String?;
        final forecasts = [
          for (final forecast in await cashForecastsAhead(
            service(),
            days: days,
          ))
            if (accountId == null || forecast.accountId == accountId) forecast,
        ];
        if (accountId != null && forecasts.isEmpty) {
          return _badInput(
            'account_id $accountId is not an active asset account the '
            'forecast covers; cards are left out',
          );
        }
        return {
          'ok': true,
          'days': days,
          'floor': floor,
          'accounts': [
            for (final forecast in forecasts)
              {
                'account_id': forecast.accountId,
                'name': forecast.accountName,
                'currency': forecast.currencySymbol,
                'current_balance': forecast.currentBalance,
                'low_balance': forecast.lowBalance,
                'low_date': _dateOnly(forecast.lowDate),
                'top_up': switch (forecast.topUp(floor: floor)) {
                  final need? => _topUpJson(need),
                  null => null,
                },
                'movements': [
                  for (final movement in forecast.movements)
                    _movementJson(movement),
                ],
              },
          ],
        };
      },
    ),
    McpTool(
      name: 'get_attention_items',
      description:
          'What the dashboard asks you to deal with: the transactions still '
          'without a category across the whole ledger, with their ids, and the '
          'raccoon notes, computed over the same jars and budgets the dashboard '
          'loads. With start_date or end_date it also counts the ones in that '
          'period, as the banner does for the selected period.',
      inputSchema: {
        'type': 'object',
        'properties': {
          'start_date': {'type': 'string', 'description': 'YYYY-MM-DD.'},
          'end_date': {
            'type': 'string',
            'description': 'YYYY-MM-DD, inclusive.',
          },
        },
      },
      run: (args) async {
        final DateTime? start;
        final DateTime? inclusiveEnd;
        try {
          start = _optionalDate(args['start_date'], 'start_date');
          inclusiveEnd = _optionalDate(args['end_date'], 'end_date');
        } on ArgumentError catch (e) {
          return _badInput('${e.message}');
        }
        if (start != null &&
            inclusiveEnd != null &&
            inclusiveEnd.isBefore(start)) {
          return _badInput('end_date must not precede start_date');
        }
        final period = start == null && inclusiveEnd == null
            ? null
            : DateRangeBounds(
                start: start == null
                    ? null
                    : DateTime(start.year, start.month, start.day),
                end: inclusiveEnd == null
                    ? null
                    : DateTime(
                        inclusiveEnd.year,
                        inclusiveEnd.month,
                        inclusiveEnd.day + 1,
                      ),
              );

        final api = service();
        final ledger = await api.getTransactions(start: kFireflyLedgerStart);
        final now = DateTime.now();
        // Without a window Firefly says nothing about what was spent.
        final budgets = await api.getBudgets(
          start: DateTime(now.year, now.month),
          end: DateTime(now.year, now.month + 1),
        );
        final attention = dashboardAttention(
          transactions: ledger,
          piggyBanks: await api.getPiggyBanks(),
          budgets: budgets,
          rates: await loadPrimaryRates(
            api,
            primary: await api.getPrimaryCurrency(),
            accounts: const [],
            codes: [for (final budget in budgets) ?budget.currencyCode],
            day: now,
          ),
          reference: now,
          topUps: [
            for (final forecast in await cashForecastsAhead(
              api,
              ledger: ledger,
            ))
              ?forecast.topUp(),
          ],
        );
        return {
          'ok': true,
          'uncategorised': {
            'count': attention.uncategorised.length,
            'transaction_ids': [for (final t in attention.uncategorised) t.id],
            if (period != null)
              'in_period': uncategorisedWithin(attention.uncategorised, period),
          },
          'notes': [
            for (final note in attention.notes)
              switch (note) {
                UncategorisedNote(:final count) => <String, Object?>{
                  'kind': 'uncategorised',
                  'count': count,
                },
                JarNearTargetNote(:final jar, :final percent) =>
                  <String, Object?>{
                    'kind': 'jar_near_target',
                    'piggy_bank_id': jar.id,
                    'name': jar.name,
                    'percent': percent,
                  },
                BudgetAheadNote(:final pace) => <String, Object?>{
                  'kind': 'budget_pace',
                  'pace': pace,
                },
                TopUpNote(:final need) => {
                  'kind': 'top_up',
                  ..._topUpJson(need),
                },
              },
          ],
        };
      },
    ),
    McpTool(
      name: 'get_liabilities',
      description:
          'Each loan and card as the app shows it: owed, borrowed, paid back and '
          'progress over the full history, and its payoff at the steady payment. '
          'Also the debt-free plan across every open one, on a monthly budget.',
      inputSchema: {
        'type': 'object',
        'properties': {
          'budget': {
            'type': 'integer',
            'minimum': 0,
            'description':
                'Monthly amount for the debt-free plan. Defaults to the smallest '
                'whole amount that covers every minimum payment.',
          },
        },
      },
      run: (args) async {
        final rawBudget = args['budget'];
        if (rawBudget != null && (rawBudget is! num || rawBudget < 0)) {
          return _badInput('budget must be a whole amount of 0 or more');
        }
        final budget = (rawBudget as num?)?.toInt();

        final api = service();
        final today = DateTime.now();
        final tomorrow = DateTime(today.year, today.month, today.day + 1);
        final accounts = await api.getAccounts(types: const ['liability']);

        // One budget over debts in several currencies is in the primary one.
        final owing = debtPlanAccounts(accounts);
        final rates =
            {for (final account in owing) account.currencyCode}.length > 1
            ? await loadPrimaryRates(
                api,
                primary: await api.getPrimaryCurrency(),
                accounts: owing,
                day: today,
              )
            : null;

        final rows = <Map<String, Object?>>[];
        final debtPlanDebts = <DebtPlanDebt>[];
        for (final account in accounts) {
          // The whole history, because borrowed and paid back are sums over
          // every row. The monthly payment reads the same rows, and filters
          // them to its own months itself.
          final transactions = await api.getAccountTransactions(
            account.id,
            start: kFireflyLedgerStart,
            end: tomorrow,
          );
          final stats = liabilityStats(
            account: account,
            transactions: transactions,
            today: today,
          );
          final usual = usualMonthlyPayment(
            transactions: transactions,
            accountId: account.id,
            today: today,
          );
          final debt = debtPlanDebt(account, usualPayment: usual);
          final interest = account.interest ?? 0;
          final hasRate = interest > 0;
          final payoffPlan = hasRate
              ? steadyPayoff(stats.owed, debt.monthlyRate)
              : null;
          if (debtPlanAccounts([account]).isNotEmpty) {
            if (rates == null) {
              debtPlanDebts.add(debt);
            } else if (rates.accounts([account]) case [final valued]) {
              debtPlanDebts.add(
                debtPlanDebt(
                  valued,
                  usualPayment: usual * rates.rateOf(account.currencyCode)!,
                ),
              );
            }
          }
          rows.add({
            'id': account.id,
            'name': account.name,
            'active': account.active,
            'currency_symbol': account.currencySymbol,
            'owed': stats.owed,
            'borrowed': stats.borrowed,
            'paid_back': stats.paidBack,
            'progress': stats.progress,
            'interest': hasRate
                ? {
                    'percent': interest,
                    'period': account.interestPeriod,
                    'monthly_rate': debt.monthlyRate,
                  }
                : null,
            'usual_monthly_payment': usual,
            'minimum_payment': debt.minimumPayment,
            'steady_payment': hasRate
                ? baselinePayment(stats.owed, debt.monthlyRate)
                : null,
            'steady_payoff': payoffPlan == null
                ? null
                : {
                    'months': payoffPlan.months,
                    'interest': payoffPlan.interest,
                    'balances': payoffPlan.balances,
                  },
          });
        }

        final plan = debtPlanDebts.isEmpty
            ? null
            : debtFreeOverview(debts: debtPlanDebts, budget: budget);
        Map<String, Object?> planJson(DebtFreePlan p) => {
          'months': p.months,
          'total_interest': p.totalInterest,
          'payoff_months': p.payoffMonths,
        };
        return {
          'ok': true,
          'liabilities': rows,
          'debt_free': plan == null
              ? null
              : {
                  'currency': rates?.primary.code ?? owing.first.currencyCode,
                  if (rates != null)
                    'currencies_left_out': rates.uncounted(owing).toList()
                      ..sort(),
                  'budget': plan.budget,
                  'suggested_budget': plan.suggestedBudget,
                  'recommended': plan.recommended?.name,
                  'compares': plan.compares,
                  'unrated_ids': plan.unratedIds,
                  'avalanche': planJson(plan.avalanche),
                  'snowball': planJson(plan.snowball),
                },
        };
      },
    ),
    McpTool(
      name: 'get_month_review',
      description:
          'The month review checklist for one month, as the app computes it: '
          'bank balances against the statement balances typed in, uncategorised '
          'and unusual spending, budgets, and net worth change. Statement '
          'balances are typed in the app, so pass them as statement_balances; '
          'without them every bank check reads pending. The closed-month mark '
          'is kept on the device and is not reported.',
      inputSchema: {
        'type': 'object',
        'required': ['month'],
        'properties': {
          'month': {'type': 'string', 'description': 'YYYY-MM.'},
          'statement_balances': {
            'type': 'object',
            'description':
                'Statement balance text by account id, as typed on the review.',
          },
        },
      },
      run: (args) async {
        final monthMatch = RegExp(r'^(\d{4})-(0[1-9]|1[0-2])$')
            .firstMatch('${args['month'] ?? ''}');
        if (monthMatch == null) {
          return _badInput('month must be YYYY-MM, got "${args['month']}"');
        }
        final month = DateTime(
          int.parse(monthMatch[1]!),
          int.parse(monthMatch[2]!),
        );
        final rawBalances = args['statement_balances'];
        final statementBalances = <String, String>{
          if (rawBalances is Map)
            for (final entry in rawBalances.entries)
              if (entry.value != null) '${entry.key}': '${entry.value}',
        };

        final api = service();
        final now = DateTime.now();
        final accounts = await api.getAccounts();
        final transactions = await api.getTransactions(
          start: monthReviewWindowStart(month),
        );
        final monthRange = PeriodSelection.custom(
          from: DateTime(month.year, month.month),
          to: DateTime(month.year, month.month + 1, 0),
        ).range(reference: now);
        final budgetReads = await api.getBudgets(
          start: monthRange.start,
          end: monthRange.end,
        );
        final rates = await loadPrimaryRates(
          api,
          primary: await api.getPrimaryCurrency(),
          accounts: accounts,
          transactions: transactions,
          day: now,
        );
        final review = monthReviewSummary(
          month: month,
          accounts: accounts,
          transactions: transactions,
          statementBalances: statementBalances,
          budgets: budgetOutcome(budgetMonthMetrics(budgetReads)),
          rates: rates,
        );
        final budgets = review.budgets;
        return {
          'ok': true,
          'month': monthReviewKey(month),
          ..._totalsJson(rates, accounts, transactions),
          'bank': {
            'state': review.bankState.name,
            'accounts': [
              for (final check in review.bank)
                {
                  'id': check.account.id,
                  'name': check.account.name,
                  'expected': check.expected,
                  'result': switch (check.result) {
                    BalanceCheckMatch() => 'match',
                    BalanceCheckMismatch() => 'mismatch',
                    BalanceCheckNoInput() => 'no_input',
                    BalanceCheckInvalidInput() => 'invalid_input',
                  },
                },
            ],
          },
          'uncategorised': {
            'state': review.uncategorisedState.name,
            'count': review.uncategorised.length,
            'transaction_ids': [for (final t in review.uncategorised) t.id],
          },
          'unusual': {
            'state': review.unusualState.name,
            'count': review.unusual.length,
            'items': [
              for (final spend in review.unusual)
                {
                  'transaction_id': spend.transaction.id,
                  'payee': spend.transaction.destinationName,
                  'amount': spend.transaction.amount,
                  'usual': spend.usual,
                },
            ],
          },
          'budgets': {
            'state': review.budgetsState.name,
            'on_track': budgets?.onTrack,
            'over': budgets?.over,
            'counted': budgets?.counted,
          },
          'net_worth': {
            'state': review.netWorthState.name,
            'change': review.netWorthChange,
          },
        };
      },
    ),
  ];
  toolNames.addAll(tools.map((tool) => tool.name));
  return [for (final tool in tools) _guarded(tool, target)];
}

/// What the totals of an answer are in, and the currencies they leave out
/// because Firefly holds no rate for them.
Map<String, Object?> _totalsJson(
  PrimaryRates rates,
  List<Account> accounts,
  List<Transaction> transactions,
) => {
  'totals_currency': rates.primary.code,
  'currencies_left_out': currenciesWithoutValue(
    rates,
    accounts: accounts,
    transactions: transactions,
  ).toList()..sort(),
};

/// Wraps a tool so a missing or unreachable Firefly comes back as a described
/// state instead of an exception.
///
/// Done once here rather than in every tool body: there are more than sixty of
/// them, and the one that forgot would be the one an agent hit while the server
/// was down.
McpTool _guarded(McpTool tool, FireflyTarget target) => McpTool(
  name: tool.name,
  description: tool.description,
  inputSchema: tool.inputSchema,
  writes: tool.writes,
  run: (args) async {
    final declared = _asDeclared(args, tool.inputSchema);
    if (declared.error case final error?) return _badInput(error);
    try {
      return await tool.run(declared.args);
    } on FireflyNotConnectedException catch (error) {
      return _notConnected(error);
    } on FireflyApiException catch (error) {
      final url = target.normalizedBaseUrl;
      // Only the transport knows the difference between a server that never
      // answered and one that answered by refusing, so both flags are read
      // rather than inferred from a missing status.
      if (error.unreachable) {
        return _unreachable(error, url, wrote: tool.writes);
      }
      if (error.statusCode == 401 || error.statusCode == 403) {
        return _unauthorized(error, url);
      }
      rethrow;
    }
  },
);
