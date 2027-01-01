import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

import '../logging/app_logger.dart';
import '../models/account.dart';
import '../models/attachment.dart';
import '../models/bill.dart';
import '../models/budget.dart';
import '../models/category.dart';
import '../models/currency.dart';
import '../models/firefly_csv_dataset.dart';
import '../models/firefly_date.dart';
import '../models/firefly_user.dart';
import '../models/liability.dart';
import '../models/piggy_bank.dart';
import '../models/recurrence.dart';
import '../models/rule_input.dart';
import '../models/tag.dart';
import '../models/transaction.dart';
import '../models/transaction_page.dart';
import '../utils/chart_balance_parser.dart';
import '../utils/date_range.dart';
import '../utils/money.dart';
import '../utils/transaction_grouping.dart';
import 'firefly_api_exception.dart';
import 'firefly_service.dart';

/// Per-request ceiling for a call somebody is waiting on.
const Duration kFireflyRequestTimeout = Duration(seconds: 45);

/// Whether [response] is a web page rather than an answer from the API.
bool isWebPage(http.Response response) {
  final contentType = response.headers['content-type'] ?? '';
  final body = response.body.trimLeft();
  return contentType.contains('text/html') ||
      body.startsWith('<!DOCTYPE') ||
      body.startsWith('<!doctype') ||
      body.startsWith('<html');
}

/// Why a web page from [origin] is not Firefly, named once so the status probe
/// and a failed data call say the same thing.
String webPageReason(String origin) =>
    '$origin answered with a web page, not the Firefly III API. Check the '
    'server URL: a user interface address, or one behind a sign-in page, '
    'answers every path with HTML.';

/// Per-request ceiling for a read that walks the whole ledger.
///
/// A backup or a full export fetches page after page, and a page off a loaded
/// Firefly has been measured at 6 to 30 seconds. Against the ordinary ceiling
/// every attempt died, and a backup that cannot be taken when the server is
/// struggling is missing at exactly the moment it is wanted.
const Duration kFireflyLedgerWalkTimeout = Duration(minutes: 3);

/// Attempts for a whole-ledger read, fewer than the ordinary three.
///
/// The ceiling applies per attempt, so three of them against a server that
/// never answers is nine minutes of nothing. At three minutes a timeout is no
/// longer a blip worth retrying twice.
const int kFireflyLedgerWalkAttempts = 2;

class FireflyApiService implements FireflyService {
  final String serverUrl;
  final String apiToken;
  final http.Client _client;
  final _log = AppLogger.scoped('api.firefly');
  final int _readMaxAttempts;
  final int _readRetryBaseDelayMs;
  final int _readRetryJitterMs;
  final Duration _requestTimeout;
  final Random _random;
  int _requestCounter = 0;

  FireflyApiService({
    required this.serverUrl,
    required this.apiToken,
    http.Client? client,
    int readMaxAttempts = 3,
    int readRetryBaseDelayMs = 200,
    int readRetryJitterMs = 0,
    Duration requestTimeout = kFireflyRequestTimeout,
    Random? random,
  }) : _client = client ?? http.Client(),
       _requestTimeout = requestTimeout <= Duration.zero
           ? kFireflyRequestTimeout
           : requestTimeout,
       _readMaxAttempts = readMaxAttempts < 1 ? 1 : readMaxAttempts,
       _readRetryBaseDelayMs = readRetryBaseDelayMs < 0
           ? 0
           : readRetryBaseDelayMs,
       _readRetryJitterMs = readRetryJitterMs < 0 ? 0 : readRetryJitterMs,
       _random = random ?? Random() {
    _log.info(
      'FireflyApiService retry policy: '
      'readMaxAttempts=$_readMaxAttempts, '
      'readRetryBaseDelayMs=$_readRetryBaseDelayMs, '
      'readRetryJitterMs=$_readRetryJitterMs, '
      'requestTimeout=${_requestTimeout.inSeconds}s',
    );
  }

  int _computeRetryDelayMs(int attempt) {
    final baseDelay = _readRetryBaseDelayMs * attempt;
    if (_readRetryJitterMs == 0) {
      return baseDelay;
    }
    final jitter = _random.nextInt(_readRetryJitterMs + 1);
    return baseDelay + jitter;
  }

  Map<String, String> get _headers => {
    'Authorization': 'Bearer $apiToken',
    'Accept': 'application/vnd.api+json',
    // Browsers may otherwise reuse a cached Firefly GET after an external edit.
    'Cache-Control': 'no-cache',
    'Pragma': 'no-cache',
  };

  String get _baseUrl => serverUrl.endsWith('/')
      ? serverUrl.substring(0, serverUrl.length - 1)
      : serverUrl;

  static const _pageSize = 500;
  static const _maxPreviewChars = 800;
  static const defaultTransactionLookback = Duration(days: 365);
  // Browsers allow 6 connections per origin; capping the background sync at
  // 3 leaves headroom for interactive fetches (visible page, accounts).
  static const _maxConcurrentPageFetches = 3;

  static String _formatApiDate(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  /// Query fragment for an inclusive-start, exclusive-end date window,
  /// matching the app-wide [DateRangeBounds] convention.
  ///
  /// Firefly refuses a window whose start is not strictly before its end, and a
  /// single day converts to exactly that, so a one-day window is asked for a
  /// day wider rather than refused. [_trimToWindow] puts the extra day back, so
  /// a statement covering one date reconciles like any other.
  String _rangeQuery({DateTime? start, DateTime? end}) {
    if (start == null && end == null) return '';
    // An account's transactions endpoint answers a range carrying only one
    // bound with nothing at all, so "everything before this date" came back
    // empty rather than answering the question. The collection endpoint is
    // happy either way, so both ends are named for both: it costs nothing
    // there and is the difference between an answer and silence here.
    final startDay = start == null
        ? kFireflyLedgerStart
        : DateTime(start.year, start.month, start.day);
    var inclusiveEnd = end == null
        ? kFireflyLedgerEnd
        : addCalendarDays(end, -1);
    if (!inclusiveEnd.isAfter(startDay)) {
      inclusiveEnd = addCalendarDays(startDay, 1);
    }
    return 'start=${_formatApiDate(startDay)}'
        '&end=${_formatApiDate(inclusiveEnd)}';
  }

  /// Drops what the widening in [_rangeQuery] pulled in, so a caller reading a
  /// one-day window sees that day and not its neighbour.
  ///
  /// Only a widened request is trimmed. Every other window is returned as
  /// Firefly answered it, which is what the callers that pad deliberately rely
  /// on.
  List<Transaction> _trimToWindow(
    List<Transaction> transactions, {
    DateTime? start,
    DateTime? end,
  }) {
    if (start == null || end == null) return transactions;
    final from = DateTime(start.year, start.month, start.day);
    if (addCalendarDays(end, -1).isAfter(from)) {
      return transactions;
    }
    return transactions
        .where((t) => !t.date.isBefore(from) && t.date.isBefore(end))
        .toList();
  }

  String _transactionsPath({DateTime? start, DateTime? end, String? type}) {
    var query = _rangeQuery(start: start, end: end);
    if (type != null && type.isNotEmpty) {
      query = query.isEmpty
          ? 'type=${Uri.encodeQueryComponent(type)}'
          : '$query&type=${Uri.encodeQueryComponent(type)}';
    }
    return query.isEmpty
        ? '/api/v1/transactions'
        : '/api/v1/transactions?$query';
  }

  Future<T> _runLogged<T>(
    String operation,
    Future<T> Function() action, {
    Object? context,
  }) async {
    final startedAt = DateTime.now();
    String contextPart() =>
        context == null ? '' : ' context=${_preview(context)}';
    _log.fine(() => 'Operation start: $operation${contextPart()}');
    try {
      final result = await action();
      final elapsedMs = DateTime.now().difference(startedAt).inMilliseconds;
      _log.fine('Operation success: $operation (${elapsedMs}ms)');
      return result;
    } on FireflyApiException catch (error, stackTrace) {
      // A refusal already carries what Firefly said, but it used to pass
      // through here unlogged, so the one failure worth a record was the one
      // the log never mentioned.
      final elapsedMs = DateTime.now().difference(startedAt).inMilliseconds;
      _log.severe(
        () => 'Operation refused: $operation (${elapsedMs}ms)${contextPart()}',
        error,
        stackTrace,
      );
      rethrow;
    } on Object catch (error, stackTrace) {
      final elapsedMs = DateTime.now().difference(startedAt).inMilliseconds;
      _log.severe(
        () => 'Operation failed: $operation (${elapsedMs}ms)${contextPart()}',
        error,
        stackTrace,
      );
      throw FireflyApiException('$error', operation: operation, cause: error);
    }
  }

  /// Status code plus whatever Firefly said about it.
  ///
  /// A bare `422` tells the caller a write was refused but not which field, so
  /// nobody driving this API can correct themselves without guessing. The body
  /// carries the message and the per-field errors, redacted and truncated like
  /// any other preview.
  String _status(http.Response response) {
    final detail = _validationDetail(response.body);
    return detail == null
        ? '${response.statusCode}'
        : '${response.statusCode} ${_preview(detail)}';
  }

  /// Refuses a response that is a web page rather than an answer from the API.
  ///
  /// A server URL aimed at a UI host, or at a single sign-on front door, answers
  /// every path with a page: often a redirect to a login screen, and a 200 at
  /// the end of it. Decoding that as JSON fails on the very first character, so
  /// what reached the person was a complaint about malformed data when the real
  /// problem was the address they typed.
  void _refuseWebPage(http.Response response, Uri uri) {
    // A file somebody attached may well be a web page.
    if (response.headers.containsKey('content-disposition')) return;
    if (!isWebPage(response)) return;
    throw FireflyApiException(
      webPageReason(uri.origin),
      statusCode: response.statusCode,
    );
  }

  /// Firefly's per-field validation messages, keyed as Firefly names them.
  Map<String, String> _validationFields(String body) {
    if (body.isEmpty) return const <String, String>{};
    final Object? decoded;
    try {
      decoded = jsonDecode(body);
    } on FormatException {
      return const <String, String>{};
    }
    if (decoded is! Map) return const <String, String>{};
    final errors = decoded['errors'];
    if (errors is! Map) return const <String, String>{};
    return <String, String>{
      for (final entry in errors.entries)
        '${entry.key}': entry.value is List && (entry.value as List).isNotEmpty
            ? '${(entry.value as List).first}'
            : '${entry.value}',
    };
  }

  String? _validationDetail(String body) {
    if (body.isEmpty) return null;
    final Object? decoded;
    try {
      decoded = jsonDecode(body);
    } on FormatException {
      return null;
    }
    if (decoded is! Map) return null;
    final message = decoded['message'] as String?;
    // Firefly answers with the same sentence once per candidate field: an
    // unresolved source account comes back four times over source_id,
    // source_name, source_iban and source_number. Repeating it four times
    // buries the one thing it says, so each distinct sentence is reported
    // once, against the first field that carried it.
    final seen = <String, String>{};
    final errors = decoded['errors'];
    if (errors is Map) {
      for (final entry in errors.entries) {
        final value = entry.value;
        final text = value is List && value.isNotEmpty
            ? '${value.first}'
            : '$value';
        seen.putIfAbsent(text, () => '${entry.key}');
      }
    }
    final fields = <String>[
      for (final entry in seen.entries) '${entry.value}: ${entry.key}',
    ];
    if (fields.isEmpty) return message;
    return message == null
        ? fields.join('; ')
        : '$message (${fields.join('; ')})';
  }

  String _preview(Object? value) {
    if (value == null) return 'null';
    final text = value is String ? value : AppLogger.compactJson(value);
    final redacted = AppLogger.redact(text);
    if (redacted.length <= _maxPreviewChars) {
      return redacted;
    }
    return '${redacted.substring(0, _maxPreviewChars)}...(truncated)';
  }

  Future<http.Response> _send(
    String method,
    String path, {
    Object? body,
    Map<String, String>? headers,
    int maxAttempts = 1,
    bool carriesFile = false,
  }) async {
    final uri = Uri.parse('$_baseUrl$path');
    // Ids reach these paths as a caller gave them, an agent included. Resolving
    // must not have moved the request somewhere else.
    if (uri.hasFragment || !uri.path.endsWith(path.split('?').first)) {
      throw ArgumentError('Not a Firefly III id');
    }
    final requestId = ++_requestCounter;
    final query = uri.query.isEmpty ? '' : '?${uri.query}';
    final contentType = (headers ?? _headers)['Content-Type'] ?? 'none';
    final attempts = maxAttempts < 1 ? 1 : maxAttempts;
    Object? lastError;
    StackTrace? lastStackTrace;

    final requestHeaders = headers ?? _headers;
    for (var attempt = 1; attempt <= attempts; attempt++) {
      final startedAt = DateTime.now();
      _log.finer(
        () =>
            '[#$requestId] -> $method ${uri.path}$query '
            '(attempt=$attempt/$attempts, contentType=$contentType, body=${_preview(body)})',
      );
      try {
        // _send is private and only ever called with these four methods.
        // A stalled connection must fail fast enough to trigger the retry
        // path (or surface an error) instead of hanging callers forever.
        final Future<http.Response> pending = switch (method) {
          'GET' => _client.get(uri, headers: requestHeaders),
          'POST' => _client.post(uri, headers: requestHeaders, body: body),
          'PUT' => _client.put(uri, headers: requestHeaders, body: body),
          _ => _client.delete(uri, headers: requestHeaders),
        };
        final response = await pending.timeout(
          // How long a file takes follows its size and the line, not whether
          // Firefly is alive. Against the ordinary ceiling a scan on a slow
          // uplink never made it into a backup.
          carriesFile && _requestTimeout < kFireflyLedgerWalkTimeout
              ? kFireflyLedgerWalkTimeout
              : _requestTimeout,
        );
        final elapsedMs = DateTime.now().difference(startedAt).inMilliseconds;
        final message =
            '[#$requestId] <- $method ${uri.path}$query '
            '${response.statusCode} (${elapsedMs}ms, attempt=$attempt/$attempts)';
        if (response.statusCode >= 500 || response.statusCode == 429) {
          if (response.statusCode >= 500) {
            _log.severe(() => '$message body=${_preview(response.body)}');
          } else {
            _log.warning(() => '$message body=${_preview(response.body)}');
          }
          if (attempt < attempts) {
            var delayMs = _computeRetryDelayMs(attempt);
            if (response.statusCode == 429) {
              final retryAfter = int.tryParse(
                response.headers['retry-after'] ?? '',
              );
              if (retryAfter != null && retryAfter >= 0) {
                // Cap so a hostile/buggy Retry-After cannot hang callers.
                delayMs = min(retryAfter * 1000, 30000);
              }
            }
            _log.warning(
              '[#$requestId] retrying $method ${uri.path}$query after HTTP ${response.statusCode} '
              '(nextAttempt=${attempt + 1}/$attempts, backoff=${delayMs}ms)',
            );
            await Future<void>.delayed(Duration(milliseconds: delayMs));
            continue;
          }
        } else if (response.statusCode >= 400) {
          _log.warning(() => '$message body=${_preview(response.body)}');
        } else {
          _log.fine(message);
          _log.finer(
            () => '[#$requestId] response body=${_preview(response.body)}',
          );
        }
        _refuseWebPage(response, uri);
        return response;
      } on Object catch (error, stackTrace) {
        lastError = error;
        lastStackTrace = stackTrace;
        _log.severe(
          '[#$requestId] !! $method ${uri.path}$query failed (attempt=$attempt/$attempts)',
          error,
          stackTrace,
        );
        // A URL that serves a page answers the same way however often we ask.
        if (error is FireflyApiException) {
          Error.throwWithStackTrace(error, stackTrace);
        }
        if (attempt < attempts) {
          final delayMs = _computeRetryDelayMs(attempt);
          _log.warning(
            '[#$requestId] retrying $method ${uri.path}$query after exception '
            '(nextAttempt=${attempt + 1}/$attempts, backoff=${delayMs}ms)',
          );
          await Future<void>.delayed(Duration(milliseconds: delayMs));
          continue;
        }
      }
    }

    // The loop only falls through when the final attempt threw, and a refusal
    // Firefly actually sent was rethrown above, so whatever is left here never
    // reached a server.
    Error.throwWithStackTrace(
      FireflyApiException('$lastError', cause: lastError, unreachable: true),
      lastStackTrace!,
    );
  }

  Future<TransactionPageResult> _fetchTransactionPage(
    String path, {
    required int page,
    required int limit,
  }) async {
    final separator = path.contains('?') ? '&' : '?';
    final response = await _send(
      'GET',
      '$path${separator}limit=$limit&page=$page',
      maxAttempts: _readMaxAttempts,
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to load transactions: ${_status(response)}');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final list = data['data'] as List<dynamic>;
    // Map rows in chunks with event-loop yields so a 500-row page does not
    // block the UI thread as one atomic task (isolates are unavailable on
    // web, where this client primarily runs).
    const chunkSize = 100;
    final transactions = <Transaction>[];
    for (var i = 0; i < list.length; i += chunkSize) {
      final chunkEnd = i + chunkSize < list.length
          ? i + chunkSize
          : list.length;
      for (var j = i; j < chunkEnd; j++) {
        transactions.add(Transaction.fromJson(list[j] as Map<String, dynamic>));
      }
      if (chunkEnd < list.length) {
        await Future<void>.delayed(Duration.zero);
      }
    }
    final pagination = data['meta']?['pagination'] as Map<String, dynamic>?;
    return TransactionPageResult(
      transactions: transactions,
      currentPage: pagination?['current_page'] as int? ?? page,
      totalPages: pagination?['total_pages'] as int? ?? 1,
      total: pagination?['total'] as int? ?? transactions.length,
    );
  }

  Future<List<Transaction>> _fetchAllTransactionPages(
    String path, {
    void Function(List<Transaction> firstPage)? onFirstPage,
    void Function(int loadedPages, int totalPages)? onPageProgress,
  }) async {
    final first = await _fetchTransactionPage(path, page: 1, limit: _pageSize);
    onPageProgress?.call(1, first.totalPages);
    if (first.totalPages <= 1) {
      return mergeTransactionGroups(first.transactions);
    }
    onFirstPage?.call(first.transactions);

    // Fetch remaining pages concurrently (bounded), preserving page order.
    final pages = List<List<Transaction>>.filled(first.totalPages, const []);
    pages[0] = first.transactions;
    var nextPage = 2;
    var loaded = 1;
    Future<void> worker() async {
      while (true) {
        final page = nextPage;
        if (page > first.totalPages) return;
        nextPage++;
        final result = await _fetchTransactionPage(
          path,
          page: page,
          limit: _pageSize,
        );
        pages[page - 1] = result.transactions;
        onPageProgress?.call(++loaded, first.totalPages);
        // Concurrent workers can deliver several 500-row parses back to
        // back; yield so the UI thread can paint between them.
        await Future<void>.delayed(Duration.zero);
      }
    }

    final workerCount = _maxConcurrentPageFetches < first.totalPages - 1
        ? _maxConcurrentPageFetches
        : first.totalPages - 1;
    await Future.wait([for (var i = 0; i < workerCount; i++) worker()]);
    // Merged across the whole walk, not per page: the split that made a group
    // arrive in fragments is usually the page boundary itself.
    return mergeTransactionGroups([for (final page in pages) ...page]);
  }

  @override
  Future<FireflyCurrency> getPrimaryCurrency() async {
    return _runLogged('getPrimaryCurrency', () async {
      final response = await _send(
        'GET',
        '/api/v1/currencies/primary',
        maxAttempts: _readMaxAttempts,
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return FireflyCurrency.fromJson(data['data'] as Map<String, dynamic>);
      }
      throw Exception(
        'Failed to load primary currency: ${response.statusCode}',
      );
    });
  }

  @override
  Future<double?> getExchangeRate(String from, String to, DateTime date) async {
    return _runLogged('getExchangeRate', () async {
      final direct = await _storedRate(from, to, date);
      if (direct != null || from == 'EUR' || to == 'EUR') return direct;
      // Firefly downloads its rates against the euro, and goes through it for
      // any other pair.
      final toEuro = await _storedRate(from, 'EUR', date);
      final fromEuro = await _storedRate('EUR', to, date);
      return toEuro == null || fromEuro == null ? null : toEuro * fromEuro;
    }, context: {'from': from, 'to': to, 'date': date});
  }

  /// The latest rate Firefly holds on or before [date], stored either way
  /// round. Asking for the day itself finds one only on the day it was
  /// downloaded, which is about once a week.
  Future<double?> _storedRate(String from, String to, DateTime date) async {
    final day = DateTime(date.year, date.month, date.day);
    var page = 1;
    var totalPages = 1;
    do {
      final response = await _send(
        'GET',
        '/api/v1/exchange-rates/$from/$to?limit=$_pageSize&page=$page',
        maxAttempts: _readMaxAttempts,
      );
      // 404 covers both an older server and a currency it does not know.
      if (response.statusCode != 200) return null;
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      // Newest first.
      for (final item in body['data'] as List? ?? const []) {
        final attributes = (item as Map)['attributes'] as Map;
        final storedOn = parseFireflyDate(attributes['date']);
        final rate = double.tryParse(attributes['rate']?.toString() ?? '');
        if (storedOn == null || storedOn.isAfter(day)) continue;
        if (rate == null || rate <= 0) continue;
        return attributes['from_currency_code'] == from ? rate : 1 / rate;
      }
      final pagination = (body['meta'] as Map?)?['pagination'] as Map?;
      totalPages = pagination?['total_pages'] as int? ?? 1;
      page++;
    } while (page <= totalPages);
    return null;
  }

  @override
  Future<void> setPrimaryCurrency(String code) async {
    return _runLogged('setPrimaryCurrency', () async {
      // Firefly answers 415 without a content type, even though this POST
      // carries no body.
      final response = await _send(
        'POST',
        '/api/v1/currencies/$code/primary',
        headers: {..._headers, 'Content-Type': 'application/json'},
      );
      if (response.statusCode != 204 && response.statusCode != 200) {
        throw Exception(
          'Failed to set primary currency: ${response.statusCode}',
        );
      }
    });
  }

  @override
  Future<FireflyUser> getCurrentUser() async {
    return _runLogged('getCurrentUser', () async {
      final response = await _send(
        'GET',
        '/api/v1/about/user',
        maxAttempts: _readMaxAttempts,
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return FireflyUser.fromJson(data['data'] as Map<String, dynamic>);
      }
      throw Exception('Failed to load user: ${_status(response)}');
    });
  }

  Future<List<Account>> _fetchAccountsOfType(String type) async {
    final accounts = <Account>[];
    var page = 1;
    while (true) {
      final response = await _send(
        'GET',
        '/api/v1/accounts?type=$type&limit=$_pageSize&page=$page',
        maxAttempts: _readMaxAttempts,
      );
      if (response.statusCode != 200) {
        throw Exception(
          'Failed to load $type accounts: ${response.statusCode}',
        );
      }

      final data = jsonDecode(response.body);
      final list = data['data'] as List<dynamic>;
      accounts.addAll(
        list.map((e) => Account.fromJson(e as Map<String, dynamic>)),
      );
      final pagination = data['meta']?['pagination'] as Map<String, dynamic>?;
      final totalPages = pagination?['total_pages'] as int? ?? 1;
      if (page >= totalPages) break;
      page++;
    }
    return accounts;
  }

  @override
  Future<List<Account>> getAccounts({
    List<String> types = const ['asset', 'liability'],
  }) async {
    return _runLogged('getAccounts', () async {
      final results = await Future.wait([
        for (final type in types) _fetchAccountsOfType(type),
      ]);
      return [for (final list in results) ...list];
    }, context: {'types': types});
  }

  @override
  Future<TransactionPageResult> getTransactionsPage({
    required int page,
    required int limit,
    DateTime? start,
    DateTime? end,
  }) async {
    return _runLogged('getTransactionsPage', () async {
      return await _fetchTransactionPage(
        _transactionsPath(start: start, end: end),
        page: page,
        limit: limit,
      );
    }, context: {'page': page, 'limit': limit, 'start': start, 'end': end});
  }

  @override
  Future<Account> getAccount(String accountId, {DateTime? date}) async {
    return _runLogged('getAccount', () async {
      final query = date == null
          ? ''
          : '?date=${_formatApiDate(DateTime(date.year, date.month, date.day))}';
      final response = await _send(
        'GET',
        '/api/v1/accounts/$accountId$query',
        maxAttempts: _readMaxAttempts,
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to fetch account: ${_status(response)}');
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return Account.fromJson(data['data'] as Map<String, dynamic>);
    }, context: {'accountId': accountId, 'date': date});
  }

  @override
  Future<double> getAccountBalanceAtDate(
    String accountId,
    DateTime date,
  ) async {
    final account = await getAccount(accountId, date: date);
    return account.currentBalance;
  }

  @override
  Future<Map<String, List<double>>> getAccountBalanceHistories({
    required List<Account> accounts,
    required DateTime start,
    required DateTime end,
    String period = '1M',
  }) async {
    return _runLogged(
      'getAccountBalanceHistories',
      () async {
        final body = await _fetchBalanceChart(accounts, start, end, period);
        if (body == null) return const {};
        return parseChartBalanceHistories(body);
      },
      context: {
        'accountCount': accounts.length,
        'start': start,
        'end': end,
        'period': period,
      },
    );
  }

  @override
  Future<Map<String, Map<String, double>>> getAccountBalanceSeries({
    required List<Account> accounts,
    required DateTime start,
    required DateTime end,
    String period = '1M',
  }) async {
    return _runLogged(
      'getAccountBalanceSeries',
      () async {
        final body = await _fetchBalanceChart(accounts, start, end, period);
        if (body == null) return const {};
        return parseChartBalanceSeries(body);
      },
      context: {
        'accountCount': accounts.length,
        'start': start,
        'end': end,
        'period': period,
      },
    );
  }

  /// Null when none of [accounts] is an asset or liability, which the chart
  /// endpoint would answer with nothing useful.
  Future<Object?> _fetchBalanceChart(
    List<Account> accounts,
    DateTime start,
    DateTime end,
    String period,
  ) async {
    final relevant = accounts
        .where(
          (account) => account.type == 'asset' || account.type == 'liability',
        )
        .toList();
    if (relevant.isEmpty) return null;

    final query = StringBuffer(
      'start=${_formatApiDate(start)}&end=${_formatApiDate(end)}&period=$period',
    );
    for (final account in relevant) {
      query.write('&accounts[]=${account.id}');
    }

    final response = await _send(
      'GET',
      '/api/v1/chart/account/overview?$query',
      maxAttempts: _readMaxAttempts,
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to fetch balance chart: ${response.statusCode}');
    }
    return jsonDecode(response.body);
  }

  @override
  Future<List<Transaction>> getTransactions({
    DateTime? start,
    DateTime? end,
    String? type,
    void Function(List<Transaction> firstPage)? onFirstPage,
    void Function(int loadedPages, int totalPages)? onPageProgress,
  }) async {
    // The lookback is counted from today, and an end may lie before it.
    final effectiveStart =
        start ??
        (end == null
            ? addCalendarDays(
                DateTime.now(),
                -defaultTransactionLookback.inDays,
              )
            : kFireflyLedgerStart);
    return _runLogged(
      'getTransactions',
      () async => _trimToWindow(
        await _fetchAllTransactionPages(
          _transactionsPath(start: effectiveStart, end: end, type: type),
          onFirstPage: onFirstPage,
          onPageProgress: onPageProgress,
        ),
        start: effectiveStart,
        end: end,
      ),
      context: {'start': effectiveStart, 'end': end, 'type': type},
    );
  }

  @override
  Future<TransactionPageResult> searchTransactionsPage(
    String query, {
    required int page,
    required int limit,
  }) async {
    return _runLogged(
      'searchTransactionsPage',
      () => _fetchTransactionPage(
        '/api/v1/search/transactions?query=${Uri.encodeQueryComponent(query)}',
        page: page,
        limit: limit,
      ),
      context: {'query': query, 'page': page, 'limit': limit},
    );
  }

  @override
  Future<TransactionPageResult> getBillTransactionsPage(
    String billId, {
    required int page,
    required int limit,
  }) async {
    return _runLogged(
      'getBillTransactionsPage',
      () => _fetchTransactionPage(
        '/api/v1/bills/$billId/transactions',
        page: page,
        limit: limit,
      ),
      context: {'billId': billId, 'page': page, 'limit': limit},
    );
  }

  @override
  Future<TransactionPageResult> getRecurrenceTransactionsPage(
    String recurrenceId, {
    required int page,
    required int limit,
  }) async {
    return _runLogged(
      'getRecurrenceTransactionsPage',
      () => _fetchTransactionPage(
        '/api/v1/recurrences/$recurrenceId/transactions',
        page: page,
        limit: limit,
      ),
      context: {'recurrenceId': recurrenceId, 'page': page, 'limit': limit},
    );
  }

  @override
  Future<TransactionPageResult> getAccountTransactionsPage(
    String accountId, {
    required int page,
    required int limit,
    DateTime? start,
    DateTime? end,
  }) async {
    final range = _rangeQuery(start: start, end: end);
    final path = range.isEmpty
        ? '/api/v1/accounts/$accountId/transactions'
        : '/api/v1/accounts/$accountId/transactions?$range';
    return _runLogged(
      'getAccountTransactionsPage',
      () => _fetchTransactionPage(path, page: page, limit: limit),
      context: {
        'accountId': accountId,
        'page': page,
        'limit': limit,
        'start': start,
        'end': end,
      },
    );
  }

  @override
  Future<List<Transaction>> getAccountTransactions(
    String accountId, {
    DateTime? start,
    DateTime? end,
    String? type,
  }) async {
    final query = [
      _rangeQuery(start: start, end: end),
      if (type != null) 'type=$type',
    ].where((part) => part.isNotEmpty).join('&');
    final path = query.isEmpty
        ? '/api/v1/accounts/$accountId/transactions'
        : '/api/v1/accounts/$accountId/transactions?$query';
    return _runLogged(
      'getAccountTransactions',
      () async => _trimToWindow(
        await _fetchAllTransactionPages(path),
        start: start,
        end: end,
      ),
      context: {'accountId': accountId, 'start': start, 'end': end},
    );
  }

  @override
  Future<List<Budget>> getBudgets({DateTime? start, DateTime? end}) async {
    final range = _rangeQuery(start: start, end: end);
    final path = range.isEmpty ? '/api/v1/budgets' : '/api/v1/budgets?$range';
    try {
      return await _fetchList(path, Budget.fromJson);
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<Transaction> getTransaction(String transactionId) async {
    return _runLogged('getTransaction', () async {
      final response = await _send(
        'GET',
        '/api/v1/transactions/$transactionId',
        maxAttempts: _readMaxAttempts,
      );
      if (response.statusCode != 200) {
        // Whether it is gone decides how a restore writes it.
        throw FireflyApiException(
          'Failed to fetch transaction: ${_status(response)}',
          operation: 'getTransaction',
          statusCode: response.statusCode,
        );
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return Transaction.fromJson(data['data'] as Map<String, dynamic>);
    }, context: {'transactionId': transactionId});
  }

  @override
  Future<List<Transaction>> getBudgetTransactions(
    String budgetId, {
    DateTime? start,
    DateTime? end,
  }) async {
    final range = _rangeQuery(start: start, end: end);
    final path = range.isEmpty
        ? '/api/v1/budgets/$budgetId/transactions'
        : '/api/v1/budgets/$budgetId/transactions?$range';
    try {
      return await _fetchAllTransactionPages(path);
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<void> deleteBudget(String budgetId) async {
    try {
      final response = await _send('DELETE', '/api/v1/budgets/$budgetId');
      if (response.statusCode != 204 && response.statusCode != 200) {
        throw Exception('Failed to delete budget: ${_status(response)}');
      }
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<void> updateAccount(
    String accountId, {
    String? name,
    String? type,
    String? iban,
    String? bic,
    String? accountNumber,
    String? notes,
    bool? active,
    String? role,
    String? currencyCode,
    String? liabilityType,
    String? liabilityDirection,
    bool? includeNetWorth,
    double? openingBalance,
    DateTime? openingBalanceDate,
    double? virtualBalance,
    double? interest,
    String? interestPeriod,
    DateTime? monthlyPaymentDate,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (name != null) body['name'] = name;
      if (type != null) body['type'] = type;
      if (iban != null) body['iban'] = iban;
      if (bic != null) body['bic'] = bic;
      if (accountNumber != null) body['account_number'] = accountNumber;
      if (notes != null) body['notes'] = notes;
      if (active != null) body['active'] = active;
      if (role != null) body['account_role'] = role;
      if (role == _cardRole) {
        final now = DateTime.now();
        body.addAll(
          _cardFields(
            monthlyPaymentDate ??
                (await getAccount(accountId)).monthlyPaymentDate ??
                DateTime(now.year, now.month),
          ),
        );
      }
      if (currencyCode != null) body['currency_code'] = currencyCode;
      if (liabilityType != null) body['liability_type'] = liabilityType;
      if (liabilityDirection != null) {
        body['liability_direction'] = liabilityDirection;
      }
      if (includeNetWorth != null) body['include_net_worth'] = includeNetWorth;
      if (openingBalance != null) {
        body['opening_balance'] = amountText(openingBalance);
      }
      if (openingBalanceDate != null) {
        body['opening_balance_date'] =
            '${openingBalanceDate.year.toString().padLeft(4, '0')}-'
            '${openingBalanceDate.month.toString().padLeft(2, '0')}-'
            '${openingBalanceDate.day.toString().padLeft(2, '0')}';
      }
      if (virtualBalance != null) {
        body['virtual_balance'] = amountText(virtualBalance);
      }
      if (interest != null) body['interest'] = interest.toString();
      if (interestPeriod != null) body['interest_period'] = interestPeriod;

      // Firefly decides the sign of a liability's opening balance from
      // liability_direction and reads it off the payload without checking it
      // is there, so setting an opening balance on a liability without
      // restating the direction is a 500 on an undefined array key. It only
      // reaches that line when both halves of the balance are present, which
      // is what narrows this to the one call that needs it. The stored
      // direction is the only safe value: defaulting one would flip the sign
      // of the balance being written.
      if (openingBalance != null &&
          openingBalanceDate != null &&
          liabilityDirection == null) {
        final stored = await getAccount(accountId);
        if (stored.isLiability && stored.liabilityDirection != null) {
          body['liability_direction'] = stored.liabilityDirection;
        }
      }

      final response = await _send(
        'PUT',
        '/api/v1/accounts/$accountId',
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to update account: ${_status(response)}');
      }
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<void> deleteAccount(String accountId) async {
    try {
      final response = await _send('DELETE', '/api/v1/accounts/$accountId');
      if (response.statusCode != 204 && response.statusCode != 200) {
        throw Exception('Failed to delete account: ${_status(response)}');
      }
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  static const _cardRole = 'ccAsset';

  /// What Firefly refuses a credit card without. It knows one type of card, and
  /// takes the first of the month where nobody has said when it is paid.
  static Map<String, String> _cardFields(DateTime paidOn) => {
    'credit_card_type': 'monthlyFull',
    'monthly_payment_date': _formatApiDate(paidOn),
  };

  @override
  Future<Account> createAccount({
    required String name,
    required String type,
    required String currencyCode,
    String? role,
    String? notes,
    DateTime? monthlyPaymentDate,
  }) async {
    try {
      final body = <String, dynamic>{
        'name': name,
        'type': type,
        'currency_code': currencyCode,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      };
      // Firefly refuses an asset account without a role: "The account role
      // field is required when type is asset." Default it rather than fail.
      final resolvedRole = role ?? (type == 'asset' ? 'defaultAsset' : null);
      if (resolvedRole != null) body['account_role'] = resolvedRole;
      if (resolvedRole == _cardRole) {
        final now = DateTime.now();
        body.addAll(
          _cardFields(monthlyPaymentDate ?? DateTime(now.year, now.month)),
        );
      }
      final response = await _send(
        'POST',
        '/api/v1/accounts',
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Failed to create account: ${_status(response)}');
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return Account.fromJson(data['data'] as Map<String, dynamic>);
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<Account> createLiability(LiabilityInput input) async {
    try {
      final format = await _formatFor([(input.amountOwed, input.currencyCode)]);
      final response = await _send(
        'POST',
        '/api/v1/accounts',
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode(input.toCreateJson(format: format)),
      );
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Failed to create liability: ${_status(response)}');
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return Account.fromJson(data['data'] as Map<String, dynamic>);
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<Budget> createBudget(BudgetInput input) async {
    try {
      final format = await _formatFor([
        (input.autoBudgetAmount, input.currencyCode),
      ]);
      final response = await _send(
        'POST',
        '/api/v1/budgets',
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode(input.toJson(format: format)),
      );
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Failed to create budget: ${_status(response)}');
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return Budget.fromJson(data['data'] as Map<String, dynamic>);
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<Budget> updateBudget(String budgetId, BudgetInput input) async {
    try {
      final format = await _formatFor([
        (input.autoBudgetAmount, input.currencyCode),
      ]);
      final response = await _send(
        'PUT',
        '/api/v1/budgets/$budgetId',
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode(input.toJson(isUpdate: true, format: format)),
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to update budget: ${_status(response)}');
      }
      // Firefly answers with the stored budget. Handing it back is what lets a
      // caller tell a change from a field the server accepted and dropped.
      final data = jsonDecode(response.body);
      return Budget.fromJson(data['data'] as Map<String, dynamic>);
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<List<BudgetLimit>> getBudgetLimits(
    String budgetId, {
    DateTime? start,
    DateTime? end,
  }) async {
    try {
      final query = _dateRangeQuery(start: start, end: end);
      final path = query.isEmpty
          ? '/api/v1/budgets/$budgetId/limits'
          : '/api/v1/budgets/$budgetId/limits?$query';
      return await _fetchList(path, BudgetLimit.fromJson);
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<BudgetLimit> createBudgetLimit(
    String budgetId,
    BudgetLimitInput input,
  ) async {
    try {
      final format = await _formatFor([(input.amount, input.currencyCode)]);
      final response = await _send(
        'POST',
        '/api/v1/budgets/$budgetId/limits',
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode(input.toJson(format: format)),
      );
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(
          'Failed to create budget limit: ${response.statusCode}',
        );
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return BudgetLimit.fromJson(data['data'] as Map<String, dynamic>);
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<void> updateBudgetLimit(
    String budgetId,
    String limitId,
    BudgetLimitInput input,
  ) async {
    try {
      final format = await _formatFor([(input.amount, input.currencyCode)]);
      final response = await _send(
        'PUT',
        '/api/v1/budgets/$budgetId/limits/$limitId',
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode(input.toJson(format: format)),
      );
      if (response.statusCode != 200) {
        throw Exception(
          'Failed to update budget limit: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<void> deleteBudgetLimit(String budgetId, String limitId) async {
    try {
      final response = await _send(
        'DELETE',
        '/api/v1/budgets/$budgetId/limits/$limitId',
      );
      if (response.statusCode != 204 && response.statusCode != 200) {
        throw Exception('Failed to delete budget limit: ${_status(response)}');
      }
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  String _dateRangeQuery({DateTime? start, DateTime? end}) {
    final params = <String>[];
    if (start != null) {
      params.add('start=${BudgetLimitInput.formatDate(start)}');
    }
    if (end != null) {
      params.add('end=${BudgetLimitInput.formatDate(end)}');
    }
    return params.join('&');
  }

  Future<List<T>> _fetchList<T>(
    String path,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    final items = <T>[];
    var page = 1;
    final separator = path.contains('?') ? '&' : '?';
    while (true) {
      final response = await _send(
        'GET',
        '$path${separator}limit=$_pageSize&page=$page',
        maxAttempts: _readMaxAttempts,
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to load $path: ${_status(response)}');
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final list = data['data'] as List<dynamic>? ?? [];
      items.addAll(list.map((e) => fromJson(e as Map<String, dynamic>)));
      final pagination = data['meta']?['pagination'] as Map<String, dynamic>?;
      final totalPages = pagination?['total_pages'] as int? ?? 1;
      if (page >= totalPages) break;
      page++;
    }
    return items;
  }

  /// Adds to [payload] every leg Firefly holds that [transaction] neither
  /// carries nor removes. Firefly deletes the legs an update leaves out, and
  /// takes one sent as its id alone to mean no change.
  Future<void> _keepUnmentionedLegs(
    Transaction transaction,
    Map<String, dynamic> payload,
  ) async {
    final whole = await getTransaction(transaction.id);
    final live = {for (final leg in whole.resolvedSplits()) ?leg.journalId};
    final legs = payload['transactions'] as List<Map<String, dynamic>>;
    for (final leg in legs) {
      // Undoing the removal of a leg names one that is gone. Without the id it
      // is written as a new leg; with it Firefly refuses the whole update.
      if (!live.contains(leg['transaction_journal_id'])) {
        leg.remove('transaction_journal_id');
      }
    }
    // One line for one line: Firefly writes it over the one it holds, id or
    // not, so there is nothing to lose.
    if (live.length <= 1 && legs.length == 1) return;
    final unmentioned = live
        .difference({for (final leg in legs) leg['transaction_journal_id']})
        .difference(transaction.removedJournalIds);
    if (unmentioned.isEmpty) return;
    if (legs.every((leg) => leg['transaction_journal_id'] == null)) {
      throw FireflyApiException(
        'Not saved: Firefly holds ${live.length} lines for this split '
        'transaction and this change names none of them, so saving it would '
        'delete them.',
        operation: 'update transaction',
      );
    }
    legs.addAll([
      for (final id in unmentioned) {'transaction_journal_id': id},
    ]);
    payload['group_title'] ??= whole.groupTitle ?? whole.description;
  }

  /// Decimal places by currency code, once an amount has needed them.
  Map<String, int> _decimalPlaces = const {};

  /// The format that writes [amounts] without cutting any of them short.
  ///
  /// Firefly keeps the figure it is sent, so an amount goes with the places its
  /// currency has. Whole cents need no asking, which leaves the ordinary write
  /// at the one request it was.
  Future<AmountFormat> _formatFor(Iterable<(double?, String?)> amounts) async {
    final finer = {
      for (final (amount, code) in amounts)
        if (amount != null && !isWholeCents(amount)) code,
    };
    if (finer.isEmpty) return centsFormat;
    if (finer.any((code) => !_decimalPlaces.containsKey(code))) {
      _decimalPlaces = {
        for (final currency in await getCurrencies())
          currency.code: currency.decimalPlaces,
      };
    }
    final places = _decimalPlaces;
    return (double amount, String? code) => amount.toStringAsFixed(
      max(defaultCurrencyDecimals, places[code] ?? defaultCurrencyDecimals),
    );
  }

  Future<AmountFormat> _formatForLines(RecurrenceInput input) => _formatFor([
    for (final line in input.transactions) ...[
      (line.amount, line.currencyCode),
      (line.foreignAmount, line.foreignCurrencyCode),
    ],
  ]);

  Future<Transaction> _mutateTransaction(
    String method,
    String path,
    Transaction transaction,
  ) async {
    final isUpdate = method == 'PUT';
    final format = await _formatFor([
      for (final leg in transaction.resolvedSplits()) ...[
        (leg.amount, leg.currencyCode),
        (leg.foreignAmount, leg.foreignCurrencyCode),
      ],
    ]);
    final payload = transaction.toApiPayload(
      isUpdate: isUpdate,
      format: format,
    );
    if (isUpdate && transaction.mayMissLegs) {
      await _keepUnmentionedLegs(transaction, payload);
    }
    final body = jsonEncode(payload);
    final response = await _send(
      method,
      path,
      headers: {..._headers, 'Content-Type': 'application/json'},
      body: body,
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw _refusedWrite(
        response,
        isUpdate ? 'update transaction' : 'create transaction',
      );
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return Transaction.fromJson(data['data'] as Map<String, dynamic>);
  }

  @override
  Future<List<Category>> getCategories() async {
    try {
      return await _fetchList('/api/v1/categories', Category.fromJson);
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<Category> createCategory(String name, {String? notes}) async {
    try {
      final body = <String, dynamic>{'name': name};
      if (notes != null && notes.isNotEmpty) body['notes'] = notes;
      final response = await _send(
        'POST',
        '/api/v1/categories',
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Failed to create category: ${_status(response)}');
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return Category.fromJson(data['data'] as Map<String, dynamic>);
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<String> ensureRuleGroup(String title) async {
    try {
      final groups = await _fetchList<Map<String, dynamic>>(
        '/api/v1/rule-groups',
        (json) => json,
      );
      for (final group in groups) {
        final attrs = group['attributes'] as Map<String, dynamic>? ?? {};
        if ((attrs['title'] as String?)?.trim().toLowerCase() ==
            title.trim().toLowerCase()) {
          return group['id'] as String;
        }
      }
      final response = await _send(
        'POST',
        '/api/v1/rule-groups',
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode({'title': title, 'active': true}),
      );
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw _refusedWrite(response, 'create rule group');
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return (data['data'] as Map<String, dynamic>)['id'] as String;
    } on FireflyApiException {
      rethrow;
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<String> createRule(
    RuleInput input, {
    required String ruleGroupId,
  }) async {
    try {
      final response = await _send(
        'POST',
        '/api/v1/rules',
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode(input.toJson(ruleGroupId)),
      );
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw _refusedWrite(response, 'create rule');
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return (data['data'] as Map<String, dynamic>)['id'] as String;
    } on FireflyApiException {
      rethrow;
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<Category> updateCategory(
    String categoryId,
    String name, {
    String? notes,
  }) async {
    try {
      final body = <String, dynamic>{'name': name};
      if (notes != null) body['notes'] = notes;
      final response = await _send(
        'PUT',
        '/api/v1/categories/$categoryId',
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to update category: ${_status(response)}');
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return Category.fromJson(data['data'] as Map<String, dynamic>);
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<void> deleteCategory(String categoryId) async {
    try {
      final response = await _send('DELETE', '/api/v1/categories/$categoryId');
      if (response.statusCode != 204 && response.statusCode != 200) {
        throw Exception('Failed to delete category: ${_status(response)}');
      }
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<List<Tag>> getTags() async {
    try {
      return await _fetchList('/api/v1/tags', Tag.fromJson);
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  /// Firefly's route takes a tag or its id in the same segment, which is why
  /// the id the rest of the tag calls use works here.
  /// https://github.com/firefly-iii/firefly-iii/blob/main/routes/api.php
  @override
  Future<List<Transaction>> getTagTransactions(String tagId) async {
    try {
      return await _fetchAllTransactionPages(
        '/api/v1/tags/$tagId/transactions',
      );
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<Tag> createTag(String tag, {String? description}) async {
    try {
      final body = <String, dynamic>{'tag': tag};
      if (description != null && description.isNotEmpty) {
        body['description'] = description;
      }
      final response = await _send(
        'POST',
        '/api/v1/tags',
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Failed to create tag: ${_status(response)}');
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return Tag.fromJson(data['data'] as Map<String, dynamic>);
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<Tag> updateTag(String tagId, String tag, {String? description}) async {
    try {
      final body = <String, dynamic>{'tag': tag};
      if (description != null) body['description'] = description;
      final response = await _send(
        'PUT',
        '/api/v1/tags/$tagId',
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to update tag: ${_status(response)}');
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return Tag.fromJson(data['data'] as Map<String, dynamic>);
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<void> deleteTag(String tagId) async {
    try {
      final response = await _send('DELETE', '/api/v1/tags/$tagId');
      if (response.statusCode != 204 && response.statusCode != 200) {
        throw Exception('Failed to delete tag: ${_status(response)}');
      }
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<List<Bill>> getBills() async {
    try {
      return await _fetchList('/api/v1/bills', Bill.fromJson);
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<List<FireflyCurrency>> getCurrencies() async {
    try {
      return await _fetchList('/api/v1/currencies', FireflyCurrency.fromJson);
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<Bill> createBill(BillInput input) async {
    try {
      final format = await _formatFor([
        (input.amountMin, input.currencyCode),
        (input.amountMax, input.currencyCode),
      ]);
      final response = await _send(
        'POST',
        '/api/v1/bills',
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode(input.toJson(format: format)),
      );
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Failed to create bill: ${_status(response)}');
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return Bill.fromJson(data['data'] as Map<String, dynamic>);
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<Bill> updateBill(String billId, BillInput input) async {
    try {
      final format = await _formatFor([
        (input.amountMin, input.currencyCode),
        (input.amountMax, input.currencyCode),
      ]);
      final response = await _send(
        'PUT',
        '/api/v1/bills/$billId',
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode(input.toJson(isUpdate: true, format: format)),
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to update bill: ${_status(response)}');
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return Bill.fromJson(data['data'] as Map<String, dynamic>);
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<void> deleteBill(String billId) async {
    try {
      final response = await _send('DELETE', '/api/v1/bills/$billId');
      if (response.statusCode != 204 && response.statusCode != 200) {
        throw Exception('Failed to delete bill: ${_status(response)}');
      }
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<List<Recurrence>> getRecurrences() async {
    try {
      return await _fetchList('/api/v1/recurrences', Recurrence.fromJson);
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<Recurrence> getRecurrence(String recurrenceId) async {
    try {
      final response = await _send(
        'GET',
        '/api/v1/recurrences/$recurrenceId',
        maxAttempts: _readMaxAttempts,
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to fetch recurrence: ${_status(response)}');
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return Recurrence.fromJson(data['data'] as Map<String, dynamic>);
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<Recurrence> createRecurrence(RecurrenceInput input) async {
    try {
      final format = await _formatForLines(input);
      final response = await _send(
        'POST',
        '/api/v1/recurrences',
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode(input.toJson(isUpdate: false, format: format)),
      );
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Failed to create recurrence: ${_status(response)}');
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return Recurrence.fromJson(data['data'] as Map<String, dynamic>);
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  /// Updates a recurrence, leaving its schedule alone unless [current] shows it
  /// changed.
  ///
  /// Firefly only touches repetitions when the key is on the request, so a
  /// schedule nobody edited is left off the body entirely. That keeps it away
  /// from a validation rule that would otherwise refuse the whole write: on
  /// update, and only on update, `repetitions.*.moment` is checked as
  /// `numeric|max:10`, so a monthly rule falling after the 10th is refused, and
  /// a yearly moment (a date) or an ndom moment (`week,weekday`) is refused for
  /// not being a number at all. Firefly's own type-aware check right after it
  /// allows 1 to 31 for a monthly rule, which is why the same values can be
  /// created and then never edited.
  @override
  Future<Recurrence> updateRecurrence(
    String recurrenceId,
    RecurrenceInput input, {
    Recurrence? current,
  }) async {
    final scheduleEdited = current == null || !_sameSchedule(input, current);
    try {
      final format = await _formatForLines(input);
      final response = await _send(
        'PUT',
        '/api/v1/recurrences/$recurrenceId',
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode(
          input.toJson(
            isUpdate: true,
            includeRepetitions: scheduleEdited,
            format: format,
          ),
        ),
      );
      if (response.statusCode != 200) {
        throw _refusedWrite(response, 'update recurrence');
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return Recurrence.fromJson(data['data'] as Map<String, dynamic>);
    } on FireflyApiException {
      rethrow;
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  bool _sameSchedule(RecurrenceInput input, Recurrence current) {
    if (input.repetitions.length != current.repetitions.length) return false;
    for (var i = 0; i < input.repetitions.length; i++) {
      if (!input.repetitions[i].matches(current.repetitions[i])) return false;
    }
    return true;
  }

  static final RegExp _momentField = RegExp(r'^repetitions\.\d+\.moment$');

  /// Turns a refused write into something the person reading it can act on.
  FireflyApiException _refusedWrite(http.Response response, String operation) {
    final fields = _validationFields(response.body);
    String? momentRefusal;
    for (final entry in fields.entries) {
      if (_momentField.hasMatch(entry.key)) {
        momentRefusal = entry.value;
        break;
      }
    }
    final message = momentRefusal == null
        ? 'Failed to $operation: ${_status(response)}'
        : 'Firefly III refused the repetition day. It checks that field as a '
              'number no greater than 10 when updating, while its own monthly '
              'check allows 1 to 31, so a schedule falling after the 10th of '
              'the month cannot be changed through the API. Nothing was saved. '
              'Change the day in the Firefly III web interface, or run a build '
              'carrying the fix. Firefly said: $momentRefusal';
    return FireflyApiException(
      message,
      operation: operation,
      statusCode: response.statusCode,
      fieldErrors: fields,
    );
  }

  @override
  Future<void> deleteRecurrence(String recurrenceId) async {
    try {
      final response = await _send(
        'DELETE',
        '/api/v1/recurrences/$recurrenceId',
      );
      if (response.statusCode != 204 && response.statusCode != 200) {
        throw Exception('Failed to delete recurrence: ${_status(response)}');
      }
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<List<PiggyBank>> getPiggyBanks() async {
    try {
      return await _fetchList('/api/v1/piggy-banks', PiggyBank.fromJson);
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<List<PiggyBankEvent>> getPiggyBankEvents(String piggyBankId) async {
    try {
      return await _fetchList(
        '/api/v1/piggy-banks/$piggyBankId/events',
        PiggyBankEvent.fromJson,
      );
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<PiggyBank> createPiggyBank(PiggyBankInput input) async {
    try {
      final format = await _formatFor([
        (input.targetAmount, input.currencyCode),
        for (final held in (input.currentAmounts ?? const {}).values)
          (held, input.currencyCode),
      ]);
      final response = await _send(
        'POST',
        '/api/v1/piggy-banks',
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode(input.toCreateJson(format: format)),
      );
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Failed to create piggy bank: ${_status(response)}');
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return PiggyBank.fromJson(data['data'] as Map<String, dynamic>);
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<PiggyBank> updatePiggyBank(
    String piggyBankId,
    PiggyBankInput input,
  ) async {
    try {
      final format = await _formatFor([
        (input.targetAmount, input.currencyCode),
        for (final held in (input.currentAmounts ?? const {}).values)
          (held, input.currencyCode),
      ]);
      final response = await _send(
        'PUT',
        '/api/v1/piggy-banks/$piggyBankId',
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode(input.toUpdateJson(format: format)),
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to update piggy bank: ${_status(response)}');
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return PiggyBank.fromJson(data['data'] as Map<String, dynamic>);
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<void> deletePiggyBank(String piggyBankId) async {
    try {
      final response = await _send(
        'DELETE',
        '/api/v1/piggy-banks/$piggyBankId',
      );
      if (response.statusCode != 204 && response.statusCode != 200) {
        throw Exception('Failed to delete piggy bank: ${_status(response)}');
      }
    } catch (e) {
      throw FireflyApiException('$e', cause: e);
    }
  }

  @override
  Future<List<Attachment>> getAttachments() => _runLogged(
    'getAttachments',
    () => _fetchList('/api/v1/attachments', Attachment.fromJson),
  );

  @override
  Future<List<Attachment>> getTransactionAttachments(String transactionId) =>
      _runLogged(
        'getTransactionAttachments',
        () => _fetchList(
          '/api/v1/transactions/$transactionId/attachments',
          Attachment.fromJson,
        ),
        context: {'transactionId': transactionId},
      );

  @override
  Future<List<int>> downloadAttachment(String attachmentId) => _runLogged(
    'downloadAttachment',
    () async {
      final response = await _send(
        'GET',
        '/api/v1/attachments/$attachmentId/download',
        maxAttempts: _readMaxAttempts,
        carriesFile: true,
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to download attachment: ${_status(response)}');
      }
      return response.bodyBytes;
    },
    context: {'attachmentId': attachmentId},
  );

  @override
  Future<String> createAttachment(Attachment attachment, List<int> bytes) =>
      _runLogged('createAttachment', () async {
        final created = await _send(
          'POST',
          '/api/v1/attachments',
          headers: {..._headers, 'Content-Type': 'application/json'},
          body: jsonEncode({
            'filename': attachment.filename,
            'attachable_type': attachment.ownerType,
            'attachable_id': attachment.ownerId,
            if ((attachment.title ?? '').isNotEmpty) 'title': attachment.title,
            if ((attachment.notes ?? '').isNotEmpty) 'notes': attachment.notes,
          }),
        );
        if (created.statusCode != 200 && created.statusCode != 201) {
          throw Exception('Failed to create attachment: ${_status(created)}');
        }
        final id = '${(jsonDecode(created.body) as Map)['data']['id']}';
        http.Response? uploaded;
        try {
          uploaded = await _send(
            'POST',
            '/api/v1/attachments/$id/upload',
            headers: {..._headers, 'Content-Type': 'application/octet-stream'},
            body: bytes,
            carriesFile: true,
          );
        } finally {
          final status = uploaded?.statusCode ?? 0;
          if (status < 200 || status > 299) {
            // Named without its contents it would look like the file is there.
            try {
              await deleteAttachment(id);
            } on Object {
              // Why the upload failed is what the caller needs to hear.
            }
          }
        }
        if (uploaded.statusCode < 200 || uploaded.statusCode > 299) {
          throw Exception(
            'Firefly III refused the file ${attachment.filename}: '
            '${_status(uploaded)}',
          );
        }
        return id;
      }, context: {'attachable': attachment.ownerType});

  @override
  Future<void> deleteAttachment(String attachmentId) =>
      _runLogged('deleteAttachment', () async {
        final response = await _send(
          'DELETE',
          '/api/v1/attachments/$attachmentId',
        );
        if (response.statusCode != 204 && response.statusCode != 200) {
          throw Exception('Failed to delete attachment: ${_status(response)}');
        }
      }, context: {'attachmentId': attachmentId});

  @override
  Future<Transaction> createTransaction(Transaction transaction) async {
    return _runLogged(
      'createTransaction',
      () => _mutateTransaction('POST', '/api/v1/transactions', transaction),
      context: {
        'type': transaction.type,
        'amount': transaction.amount,
        'sourceId': transaction.sourceId,
        'destinationId': transaction.destinationId,
      },
    );
  }

  @override
  Future<Transaction> updateTransaction(Transaction transaction) async {
    return _runLogged(
      'updateTransaction',
      () => _mutateTransaction(
        'PUT',
        '/api/v1/transactions/${transaction.id}',
        transaction,
      ),
      context: {
        'id': transaction.id,
        'type': transaction.type,
        'amount': transaction.amount,
      },
    );
  }

  @override
  Future<void> deleteTransaction(String transactionId) async {
    return _runLogged('deleteTransaction', () async {
      final response = await _send(
        'DELETE',
        '/api/v1/transactions/$transactionId',
      );
      if (response.statusCode != 204 && response.statusCode != 200) {
        throw Exception('Failed to delete transaction: ${_status(response)}');
      }
    }, context: {'transactionId': transactionId});
  }

  /// Whether the token still reads the API at all.
  ///
  /// `/api/v1/about` needs the same credential as anything else and holds no
  /// user data, so it answers the one question worth asking after a refusal:
  /// was that about this request, or about the token.
  Future<bool> _credentialStillReads() async {
    try {
      final response = await _send('GET', '/api/v1/about');
      return response.statusCode == 200;
    } on Object catch (error) {
      _log.warning('Could not confirm the Firefly credential: $error');
      return false;
    }
  }

  @override
  Future<dynamic> getPreference(String name) async {
    return _runLogged('getPreference', () async {
      final response = await _send('GET', '/api/v1/preferences/$name');
      if (response.statusCode == 404) {
        return null;
      }
      // 6.6.6 answers a preference name it has never stored with 401
      // Unauthenticated rather than 404, so "never configured" arrives looking
      // exactly like an expired token. Confirming the credential separates
      // them: swallowing every 401 as unset would report a server nobody can
      // reach any more as a first run.
      if (response.statusCode == 401) {
        if (await _credentialStillReads()) return null;
        throw FireflyApiException(
          'Failed to fetch preference $name: ${_status(response)}',
          operation: 'getPreference',
          statusCode: response.statusCode,
        );
      }
      if (response.statusCode != 200) {
        throw Exception(
          'Failed to fetch preference $name: ${response.statusCode}',
        );
      }
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final data = json['data'];
      if (data is Map<String, dynamic>) {
        final attributes = data['attributes'];
        if (attributes is Map<String, dynamic>) {
          return attributes['data'];
        }
      }
      return null;
    }, context: {'name': name});
  }

  @override
  Future<void> setPreference(String name, dynamic data) async {
    return _runLogged('setPreference', () async {
      final body = jsonEncode({'name': name, 'data': data});
      final jsonHeaders = {..._headers, 'Content-Type': 'application/json'};
      final response = await _send(
        'POST',
        '/api/v1/preferences',
        body: body,
        headers: jsonHeaders,
      );
      if (response.statusCode != 200 &&
          response.statusCode != 201 &&
          response.statusCode != 204) {
        // Try PUT as fallback if POST returns error
        final putResponse = await _send(
          'PUT',
          '/api/v1/preferences/$name',
          body: body,
          headers: jsonHeaders,
        );
        if (putResponse.statusCode != 200 &&
            putResponse.statusCode != 201 &&
            putResponse.statusCode != 204) {
          throw Exception(
            'Failed to save preference $name: ${response.statusCode} / ${putResponse.statusCode}',
          );
        }
      }
    }, context: {'name': name});
  }

  @override
  Future<String> exportCsv(
    FireflyCsvDataset dataset, {
    DateTime? start,
    DateTime? end,
  }) {
    return _runLogged('exportCsv', () async {
      final query = <String>[
        if (start != null) 'start=${_formatApiDate(start)}',
        if (end != null) 'end=${_formatApiDate(end)}',
      ].join('&');
      final path =
          '/api/v1/data/export/${dataset.apiValue}'
          '${query.isEmpty ? '' : '?$query'}';
      // Asked for with the shared headers on purpose: the body is CSV but 6.6.6
      // refuses `Accept: text/csv` with a 406 and answers the API's own
      // `application/vnd.api+json` with the file.
      final response = await _send('GET', path, maxAttempts: _readMaxAttempts);
      if (response.statusCode != 200) {
        throw Exception(
          'Failed to export ${dataset.apiValue}: ${_status(response)}',
        );
      }
      return response.body;
    }, context: {'dataset': dataset.apiValue});
  }
}
