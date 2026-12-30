import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const fireflyBaseUrl = 'https://firefly.test';
const fireflyToken = 'test-token';

http.Response jsonHttpResponse(
  Object body, {
  int status = 200,
  Map<String, String>? headers,
}) {
  return http.Response.bytes(
    utf8.encode(body is String ? body : jsonEncode(body)),
    status,
    headers: {'content-type': 'application/json; charset=utf-8', ...?headers},
  );
}

Map<String, Object?> primaryCurrencyBody() => {
  'data': {
    'id': '1',
    'type': 'currencies',
    'attributes': {'code': 'EUR', 'name': 'Euro', 'symbol': '€'},
  },
};

Map<String, Object?> userBody() => {
  'data': {
    'id': '1',
    'type': 'users',
    'attributes': {'email': 'admin@local.test'},
  },
};

/// Owner-only in Firefly, so the count is read from the pagination total
/// rather than from the page that came back.
Map<String, Object?> usersBody() => {
  'data': [
    {
      'id': '1',
      'type': 'users',
      'attributes': {'email': 'admin@local.test'},
    },
  ],
  'meta': {
    'pagination': {'total': 2},
  },
};

Map<String, Object?> assetAccountsBody({String balance = '2500.00'}) => {
  'data': [
    {
      'id': '5',
      'type': 'accounts',
      'attributes': {
        'name': 'Checking',
        'type': 'asset',
        'account_role': 'defaultAsset',
        'iban': 'SE4100000000001234567890',
        'account_number': '123456789',
        'current_balance': balance,
        'currency_symbol': '€',
        'currency_code': 'EUR',
      },
    },
  ],
  'meta': {
    'pagination': {'total_pages': 1},
  },
};

Map<String, Object?> liabilityAccountsBody({
  String balance = '-120.50',
  String? interest,
  String interestPeriod = 'yearly',
}) => {
  'data': [
    {
      'id': '6',
      'type': 'accounts',
      'attributes': {
        'name': 'Credit Card',
        'type': 'liabilities',
        'account_role': 'ccAsset',
        'current_balance': balance,
        'currency_symbol': '€',
        'currency_code': 'EUR',
        'liability_type': 'debt',
        'liability_direction': 'credit',
        'opening_balance': '-2182000.000000000000',
        'opening_balance_date': '2019-09-28T00:00:00+02:00',
        'interest': ?interest,
        if (interest != null) 'interest_period': interestPeriod,
      },
    },
  ],
  'meta': {
    'pagination': {'total_pages': 1},
  },
};

/// Payees: in Firefly an expense account is who you paid.
/// The accounts Firefly keeps for corrections, one per asset account it has
/// reconciled, named the way 6.6.6 names them.
Map<String, Object?> reconciliationAccountsBody(List<String> names) => {
  'data': [
    for (final (index, name) in names.indexed)
      {
        'id': '${70 + index}',
        'type': 'accounts',
        'attributes': {
          'name': name,
          'type': 'reconciliation',
          'current_balance': '0.00',
          'currency_symbol': '\u20ac',
          'currency_code': 'EUR',
        },
      },
  ],
  'meta': {
    'pagination': {'total_pages': 1},
  },
};

Map<String, Object?> expenseAccountsBody() => {
  'data': [
    {
      'id': '20',
      'type': 'accounts',
      'attributes': {
        'name': 'BOLANEBANKEN',
        'type': 'expense',
        'current_balance': '0.00',
        'currency_symbol': '\u20ac',
        'currency_code': 'EUR',
      },
    },
  ],
  'meta': {
    'pagination': {'total_pages': 1},
  },
};

/// Payers: a revenue account is who paid you.
Map<String, Object?> revenueAccountsBody() => {
  'data': [
    {
      'id': '30',
      'type': 'accounts',
      'attributes': {
        'name': 'Employer',
        'type': 'revenue',
        'current_balance': '0.00',
        'currency_symbol': '\u20ac',
        'currency_code': 'EUR',
      },
    },
  ],
  'meta': {
    'pagination': {'total_pages': 1},
  },
};

Map<String, Object?> budgetsBody() => {
  'data': [
    {
      'id': '3',
      'type': 'budgets',
      'attributes': {
        'name': 'Food',
        'active': true,
        'spent': [
          {'sum': '-120.00', 'currency_code': 'EUR'},
        ],
        'auto_budget_amount': '400.00',
        'auto_budget_currency_symbol': '€',
        'auto_budget_currency_code': 'EUR',
      },
    },
  ],
};

/// `{'data': {'id': …, 'attributes': {key: name}}}`, the shape Firefly uses for
/// categories (`name`) and tags (`tag`).
Map<String, Object?> namedEnvelope(
  String id,
  String name, {
  String key = 'name',
}) => {
  'data': {
    'id': id,
    'attributes': {key: name},
  },
};

Map<String, Object?> budgetLimitEnvelope({
  String amount = '400.00',
  String currencyCode = 'EUR',
}) => {
  'data': {
    'id': '11',
    'attributes': {
      'budget_id': '3',
      'start': '2026-01-01',
      'end': '2026-01-31',
      'amount': amount,
      'currency_code': currencyCode,
      'currency_symbol': '€',
    },
  },
};

Map<String, Object?> billEnvelope({String name = 'Rent'}) => {
  'data': {
    'id': '9',
    'attributes': {
      'name': name,
      'amount_min': '1200.00',
      'amount_max': '1250.00',
      'amount_avg': '1225.00',
      'currency_code': 'EUR',
      'currency_symbol': '€',
      'date': '2026-03-01',
      'repeat_freq': 'monthly',
      'active': true,
    },
  },
};

Map<String, Object?> piggyEnvelope({
  String name = 'New Laptop',
  String currentAmount = '100.00',
}) => {
  'data': {
    'id': '4',
    'attributes': {
      'name': name,
      'target_amount': '2500.00',
      'current_amount': currentAmount,
      'currency_code': 'EUR',
      'currency_symbol': '€',
      'start_date': '2026-01-01T00:00:00+00:00',
      'target_date': '2026-12-24T00:00:00+00:00',
      'accounts': [
        {'account_id': '5', 'name': 'Checking', 'current_amount': '100.00'},
      ],
    },
  },
};

Map<String, Object?> recurrenceEnvelope({
  String title = 'Salary',
  int weekend = 1,
  String? foreignAmount,
  String? foreignCurrencyCode,

  /// A rule that carries no category, budget, bill or tags, as one set up in
  /// Firefly's own interface without them does.
  bool bareLine = false,
  String? notes,
  List<Map<String, Object?>> extraRepetitions = const [],

  /// Legs after the first, for a rule that pays out as a group.
  List<Map<String, Object?>> extraLines = const [],
}) => {
  'data': {
    'id': '12',
    'attributes': {
      'type': 'withdrawal',
      'title': title,
      'notes': ?notes,
      'first_date': '2026-09-01',
      // Far out on purpose: a nearer end date would quietly stop the
      // schedule tests from having occurrences to expand once it passed.
      'repeat_until': '2099-09-01',
      'active': true,
      'apply_rules': true,
      'repetitions': [
        {'type': 'monthly', 'moment': '1', 'skip': 0, 'weekend': weekend},
        ...extraRepetitions,
      ],
      'transactions': [
        {
          'id': '55',
          'description': 'Rent payment',
          'amount': '1200.00',
          'currency_code': 'EUR',
          'currency_symbol': '€',
          'foreign_amount': ?foreignAmount,
          'foreign_currency_code': ?foreignCurrencyCode,
          'source_id': '5',
          'source_name': 'Joint Current',
          'destination_id': '9',
          'destination_name': 'Landlord',
          if (!bareLine) ...{
            'category_id': '7',
            'category_name': 'Housing',
            'budget_id': '3',
            'budget_name': 'Fixed costs',
            'tags': ['standing'],
          },
        },
        ...extraLines,
      ],
    },
  },
};

/// The recurrence Firefly answers a write with: what it had, with what the
/// request carried applied over it.
///
/// Firefly returns the stored resource, so a mock that answered with a fixed
/// body let a tool send anything at all and still read back something
/// plausible.
Map<String, Object?> recurrenceAfterWrite(
  Map<String, Object?> previous,
  String body,
) {
  final sent = jsonDecode(body) as Map<String, dynamic>;
  final data = {...previous['data']! as Map<String, Object?>};
  final attrs = {...data['attributes']! as Map<String, Object?>};

  for (final key in const [
    'title',
    'description',
    'first_date',
    'repeat_until',
    'nr_of_repetitions',
    'active',
    'apply_rules',
    'type',
    'notes',
  ]) {
    if (sent.containsKey(key)) attrs[key] = sent[key];
  }

  final repetitions = sent['repetitions'] as List?;
  if (repetitions != null) {
    attrs['repetitions'] = [
      for (final repetition in repetitions.cast<Map<String, dynamic>>())
        {
          'type': repetition['type'],
          'moment': repetition['moment'],
          'skip': repetition['skip'],
          'weekend': repetition['weekend'],
        },
    ];
  }

  final lines = sent['transactions'] as List?;
  if (lines != null && lines.isNotEmpty) {
    final line = {
      ...(attrs['transactions']! as List).first as Map<String, Object?>,
    };
    final sentLine = lines.first as Map<String, dynamic>;
    for (final key in const [
      'description',
      'amount',
      'currency_code',
      'foreign_amount',
      'foreign_currency_code',
      'source_id',
      'destination_id',
      'category_id',
      'budget_id',
      'bill_id',
      'tags',
    ]) {
      if (sentLine.containsKey(key)) line[key] = sentLine[key];
    }
    attrs['transactions'] = [line];
  }

  data['attributes'] = attrs;
  return {'data': data};
}

Map<String, Object?> transactionItem({
  String id = '1',
  String type = 'withdrawal',
  String date = '2026-01-15',
  String amount = '45.00',
  String description = 'Groceries',
  String sourceName = 'Checking',
  String destinationName = 'Store',
  String? sourceId,
  String? destinationId,
  String? budgetName,
  String? billName,
  String? notes,
  List<String> tags = const [],
  bool reconciled = false,
  String? foreignAmount,
  String? foreignCurrencyCode,
}) => {
  'id': id,
  'type': 'transactions',
  'attributes': {
    'transactions': [
      {
        'type': type,
        'date': date,
        'amount': amount,
        'description': description,
        'source_id': sourceId,
        'source_name': sourceName,
        'destination_id': destinationId,
        'destination_name': destinationName,
        'category_id': '7',
        'category_name': 'Food',
        'budget_id': budgetName == null ? null : '3',
        'budget_name': budgetName,
        'bill_id': billName == null ? null : '4',
        'bill_name': billName,
        'notes': notes,
        'tags': tags,
        'currency_symbol': '€',
        'currency_code': 'EUR',
        'foreign_amount': foreignAmount,
        'foreign_currency_code': foreignCurrencyCode,
        'reconciled': reconciled,
      },
    ],
  },
};

Map<String, Object?> transactionsPageBody({
  required List<Map<String, Object?>> items,
  int currentPage = 1,
  int totalPages = 1,
  int total = 1,
}) => {
  'data': items,
  'meta': {
    'pagination': {
      'total': total,
      'count': items.length,
      'per_page': 50,
      'current_page': currentPage,
      'total_pages': totalPages,
    },
  },
};

/// Routes Firefly III API calls for MCP tool tests.
Map<String, Object?> transactionEnvelope(Map<String, Object?> item) => {
  'data': item,
};

/// The transaction a server would answer a write with: what it was sent, over
/// what was already there.
///
/// A mock that answers with defaults cannot tell a stored change from a field
/// the server accepted and dropped, which is the whole point of reading a
/// write back.
Map<String, Object?> storedAfterWrite({
  required String id,
  required Map<String, Object?> sent,
  Map<String, Object?>? previous,
}) {
  final base = previous ?? transactionItem(id: id);
  final attrs = base['attributes']! as Map<String, Object?>;
  final legs = attrs['transactions']! as List;
  final leg = {...legs.first as Map<String, Object?>};

  for (final key in const [
    'type',
    'date',
    'amount',
    'description',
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
    'currency_code',
    'foreign_amount',
    'foreign_currency_code',
  ]) {
    if (sent.containsKey(key)) leg[key] = sent[key];
  }
  // Firefly resolves a name it was given and reports the id it landed on, so a
  // name sent without an id cannot come back beside the id it replaced.
  for (final side in const ['category', 'source', 'destination']) {
    if (sent.containsKey('${side}_name') && !sent.containsKey('${side}_id')) {
      leg['${side}_id'] = '99';
    }
  }

  return {
    ...base,
    'id': id,
    'attributes': {
      ...attrs,
      'transactions': [leg],
    },
  };
}

/// A two-leg group, for a page whose journal total exceeds its row count.
Map<String, Object?> _splitGroupMockItem() => {
  'id': '77',
  'type': 'transactions',
  'attributes': {
    'group_title': 'Rent and fees',
    'transactions': [
      {
        'transaction_journal_id': '811',
        'type': 'withdrawal',
        'date': '2026-02-01',
        'amount': '1200.00',
        'description': 'Rent',
        'source_name': 'Checking',
        'destination_name': 'Landlord',
        'currency_code': 'EUR',
        'currency_symbol': '\u20ac',
      },
      {
        'transaction_journal_id': '812',
        'type': 'withdrawal',
        'date': '2026-02-01',
        'amount': '25.00',
        'description': 'Service fee',
        'source_name': 'Checking',
        'destination_name': 'Landlord',
        'currency_code': 'EUR',
        'currency_symbol': '\u20ac',
      },
    ],
  },
};

MockClient fireflyMockClient({
  bool aboutOk = true,
  bool usersReadable = true,
  bool collidingNames = false,
  bool heavySpending = false,
  String piggyCurrentAmount = '100.00',
  Map<String, Map<String, Object?>> transactionOverrides = const {},

  /// The liability accounts Firefly answers with. The default is one card with
  /// no interest rate.
  Map<String, Object?>? liabilityAccounts,

  /// The asset accounts Firefly answers with. The default is one checking
  /// account in euro.
  Map<String, Object?>? assetAccounts,
  List<Uri>? record,
  List<String>? recordBodies,
  Set<String> failingExports = const {},
  Set<String> failingWrites = const {},

  /// The weekend handling the stored recurrence carries. Left at Firefly's
  /// "create anyway" unless a test needs a reset to be visible.
  int recurrenceWeekend = 1,
  String? recurrenceForeignAmount,
  String? recurrenceForeignCurrencyCode,
  bool recurrenceBareLine = false,
  List<Map<String, Object?>> recurrenceExtraLines = const [],
  String? recurrenceNotes,
  List<Map<String, Object?>> recurrenceExtraRepetitions = const [],
  String budgetLimitCurrency = 'EUR',

  /// The accounts Firefly keeps for corrections. Both mock accounts have one,
  /// as an account reconciled in its interface would.
  List<String> reconciliationAccounts = const [
    'Checking reconciliation (EUR)',
    'Credit Card reconciliation (EUR)',
  ],
}) {
  final transactions = <String, Map<String, Object?>>{
    '1': transactionItem(
      id: '1',
      reconciled: false,
      sourceId: '5',
      destinationId: '9',
      budgetName: 'Housekeeping',
      billName: 'Weekly shop',
      notes: 'bank text: ICA SUPERMARKET',
      tags: ['groceries', 'shared'],
    ),
    '2': transactionItem(
      id: '2',
      type: 'deposit',
      amount: '2000.00',
      description: 'Salary',
      sourceName: 'Employer',
      destinationName: 'Checking',
      destinationId: '5',
      reconciled: true,
    ),
    '3': transactionItem(
      id: '3',
      amount: '40.00',
      sourceName: 'Credit Card',
      sourceId: '6',
      destinationName: 'Store',
      reconciled: false,
    ),
    if (heavySpending) ...{
      '4': transactionItem(
        id: '4',
        amount: '5000.00',
        date: '2025-01-01',
        description: 'Big spend',
      ),
      '5': transactionItem(
        id: '5',
        amount: '5000.00',
        date: '2025-02-01',
        description: 'Big spend',
      ),
    },
    ...transactionOverrides,
  };

  Map<String, Object?> stored() => recurrenceEnvelope(
    weekend: recurrenceWeekend,
    foreignAmount: recurrenceForeignAmount,
    foreignCurrencyCode: recurrenceForeignCurrencyCode,
    bareLine: recurrenceBareLine,
    extraLines: recurrenceExtraLines,
    extraRepetitions: recurrenceExtraRepetitions,
    notes: recurrenceNotes,
  );

  return MockClient((request) async {
    record?.add(request.url);
    if (request.body.isNotEmpty) recordBodies?.add(request.body);
    final path = request.url.path;
    final method = request.method;

    if (method != 'GET' && failingWrites.contains(path)) {
      return jsonHttpResponse({'message': 'refused'}, status: 500);
    }

    if (path == '/api/v1/about') {
      // The envelope Firefly III actually answers with. A proxy in front of it
      // sometimes flattens this, which is why the reader accepts both.
      return jsonHttpResponse({
        'data': {'version': '6.0.0', 'api_version': '2.1.0', 'os': 'Linux'},
      }, status: aboutOk ? 200 : 401);
    }
    if (path == '/api/v1/about/user') {
      return jsonHttpResponse(userBody());
    }
    if (path == '/api/v1/users') {
      // Owner-only in Firefly III, so a viewer's token gets a 403 here while
      // everything else it asks for still works.
      return usersReadable
          ? jsonHttpResponse(usersBody())
          : jsonHttpResponse({'message': 'forbidden'}, status: 403);
    }
    if (path.startsWith('/api/v1/data/export/')) {
      final dataset = request.url.pathSegments.last;
      if (failingExports.contains(dataset)) {
        return jsonHttpResponse({'message': 'export failed'}, status: 500);
      }
      return jsonHttpResponse('id,name\n1,$dataset\n');
    }
    if (path == '/api/v1/currencies/primary') {
      return jsonHttpResponse(primaryCurrencyBody());
    }
    if (path.startsWith('/api/v1/currencies/') && path.endsWith('/primary')) {
      return http.Response('', 204);
    }
    if (path == '/api/v1/accounts' &&
        collidingNames &&
        request.url.queryParameters['type'] == 'asset') {
      // Two accounts whose folded names share a prefix, so no single candidate
      // can honestly come back exact.
      return jsonHttpResponse({
        'data': [
          for (final row in [
            ('40', 'Sparkonto Alfa'),
            ('41', 'Sparkonto Beta'),
          ])
            {
              'id': row.$1,
              'type': 'accounts',
              'attributes': {
                'name': row.$2,
                'type': 'asset',
                'account_role': 'savingAsset',
                'current_balance': '1.00',
                'currency_symbol': '€',
                'currency_code': 'EUR',
              },
            },
        ],
        'meta': {
          'pagination': {'total_pages': 1},
        },
      });
    }
    if (path == '/api/v1/accounts' &&
        request.url.queryParameters['type'] == 'asset') {
      return jsonHttpResponse(
        assetAccounts ??
            assetAccountsBody(balance: heavySpending ? '1000.00' : '2500.00'),
      );
    }
    if (path == '/api/v1/accounts' &&
        request.url.queryParameters['type'] == 'liability') {
      return jsonHttpResponse(liabilityAccounts ?? liabilityAccountsBody());
    }
    if (path == '/api/v1/accounts' &&
        request.url.queryParameters['type'] == 'expense') {
      return jsonHttpResponse(expenseAccountsBody());
    }
    if (path == '/api/v1/accounts' &&
        request.url.queryParameters['type'] == 'revenue') {
      return jsonHttpResponse(revenueAccountsBody());
    }
    if (path == '/api/v1/accounts' &&
        request.url.queryParameters['type'] == 'reconciliation') {
      // What Firefly made from its own interface, named as it names them.
      // Empty stands for a ledger it has never reconciled, which is the case
      // a correction cannot be written for at all.
      return jsonHttpResponse(
        reconciliationAccountsBody(reconciliationAccounts),
      );
    }
    if (path == '/api/v1/accounts' && method == 'POST') {
      final sent = jsonDecode(request.body) as Map<String, dynamic>;
      return jsonHttpResponse({
        'data': {
          'id': '900',
          'type': 'accounts',
          'attributes': {
            'name': sent['name'],
            'type': sent['type'],
            'currency_code': sent['currency_code'],
            'currency_symbol': '\u20ac',
            'current_balance': '0.00',
          },
        },
      }, status: 201);
    }
    if (path == '/api/v1/bills/4/transactions') {
      // A split group of two legs: Firefly's total counts journals, so it says
      // two where one row comes back, which is the thing worth reporting.
      return jsonHttpResponse(
        transactionsPageBody(items: [_splitGroupMockItem()], total: 2),
      );
    }
    if (path == '/api/v1/budgets' && method != 'POST') {
      return jsonHttpResponse(budgetsBody());
    }
    if (path == '/api/v1/budgets/3/transactions') {
      return jsonHttpResponse(
        transactionsPageBody(items: [transactions['1']!]),
      );
    }
    if (path == '/api/v1/search/transactions') {
      return jsonHttpResponse(
        transactionsPageBody(items: [transactions['1']!]),
      );
    }
    if (path == '/api/v1/chart/account/overview') {
      return jsonHttpResponse([
        {
          'label': 'Checking',
          'entries': {'2026-01-01': '100', '2026-02-01': '250'},
        },
      ]);
    }
    if (path == '/api/v1/accounts' && method == 'POST') {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      return jsonHttpResponse({
        'data': {
          'id': 'new-account',
          'attributes': {
            'name': body['name'],
            'type': body['type'],
            'account_role': body['account_role'],
            'liability_type': body['liability_type'],
            'liability_direction': body['liability_direction'],
            'current_balance': '0.00',
            'currency_code': body['currency_code'] ?? 'EUR',
            'currency_symbol': '€',
            'active': true,
          },
        },
      }, status: 201);
    }
    if (path == '/api/v1/budgets' && method == 'POST') {
      final data = budgetsBody()['data']! as List<Object?>;
      return jsonHttpResponse(
        transactionEnvelope(data.first as Map<String, Object?>),
        status: 201,
      );
    }
    if (path == '/api/v1/budgets/3/limits') {
      if (method == 'POST') {
        return jsonHttpResponse(budgetLimitEnvelope(), status: 201);
      }
      return jsonHttpResponse({
        'data': [
          budgetLimitEnvelope(currencyCode: budgetLimitCurrency)['data'],
        ],
      });
    }
    if (path == '/api/v1/budgets/3/limits/11' && method == 'DELETE') {
      return http.Response('', 204);
    }
    if (path == '/api/v1/budgets/3/limits/11' && method == 'PUT') {
      return jsonHttpResponse(budgetLimitEnvelope(amount: '450.00'));
    }
    if (path == '/api/v1/categories') {
      if (method == 'POST') {
        return jsonHttpResponse(namedEnvelope('c1', 'Groceries'), status: 201);
      }
      return jsonHttpResponse({
        'data': [namedEnvelope('c1', 'Food')['data']],
      });
    }
    if (path.startsWith('/api/v1/categories/')) {
      if (method == 'DELETE') return http.Response('', 204);
      return jsonHttpResponse(namedEnvelope('c1', 'Renamed'));
    }
    if (path == '/api/v1/tags') {
      if (method == 'POST') {
        return jsonHttpResponse(
          namedEnvelope('t1', 'shared', key: 'tag'),
          status: 201,
        );
      }
      return jsonHttpResponse({
        'data': [namedEnvelope('t1', 'urgent', key: 'tag')['data']],
      });
    }
    if (path.startsWith('/api/v1/tags/')) {
      if (method == 'DELETE') return http.Response('', 204);
      return jsonHttpResponse(namedEnvelope('t1', 'renamed', key: 'tag'));
    }
    if (path == '/api/v1/bills') {
      if (method == 'POST') {
        return jsonHttpResponse(billEnvelope(), status: 201);
      }
      return jsonHttpResponse({
        'data': [billEnvelope()['data']],
      });
    }
    if (path == '/api/v1/bills/9/transactions') {
      return jsonHttpResponse(
        transactionsPageBody(items: [transactions['1']!]),
      );
    }
    if (path.startsWith('/api/v1/bills/')) {
      if (method == 'DELETE') return http.Response('', 204);
      return jsonHttpResponse(billEnvelope(name: 'Rent raised'));
    }
    if (path == '/api/v1/piggy-banks') {
      if (method == 'POST') {
        return jsonHttpResponse(piggyEnvelope(), status: 201);
      }
      return jsonHttpResponse({
        'data': [piggyEnvelope(currentAmount: piggyCurrentAmount)['data']],
      });
    }
    if (path.startsWith('/api/v1/piggy-banks/')) {
      if (method == 'DELETE') return http.Response('', 204);
      return jsonHttpResponse(piggyEnvelope(name: 'Laptop 2'));
    }
    if (path == '/api/v1/attachments') {
      return jsonHttpResponse({'data': <Object?>[]});
    }
    if (path == '/api/v1/recurrences') {
      if (method == 'POST') {
        return jsonHttpResponse(
          recurrenceAfterWrite(stored(), request.body),
          status: 201,
        );
      }
      return jsonHttpResponse({
        'data': [stored()['data']],
      });
    }
    if (path == '/api/v1/recurrences/12/transactions') {
      return jsonHttpResponse(
        transactionsPageBody(items: [transactions['1']!]),
      );
    }
    if (path.startsWith('/api/v1/recurrences/')) {
      if (method == 'DELETE') return http.Response('', 204);
      if (method == 'GET') return jsonHttpResponse(stored());
      return jsonHttpResponse(recurrenceAfterWrite(stored(), request.body));
    }
    if (path == '/api/v1/currencies') {
      return jsonHttpResponse({
        'data': [
          {
            'id': '1',
            'attributes': {
              'code': 'EUR',
              'name': 'Euro',
              'symbol': '€',
              'enabled': true,
              'primary': true,
            },
          },
        ],
      });
    }
    // Single account, used by get_account and get_account_balance_at_date.
    if (path.startsWith('/api/v1/accounts/') &&
        !path.endsWith('/transactions') &&
        method == 'GET') {
      final accountId = path.split('/')[4];
      final match = [
        for (final body in [assetAccountsBody(), liabilityAccountsBody()])
          ...(body['data'] as List).cast<Map<String, Object?>>(),
      ].where((item) => item['id'] == accountId).toList();
      if (match.isEmpty) {
        return jsonHttpResponse({'message': 'Not found'}, status: 404);
      }
      return jsonHttpResponse({'data': match.first});
    }
    if (path.startsWith('/api/v1/accounts/') &&
        path.endsWith('/transactions')) {
      final accountId = path.split('/')[4];
      final page = int.parse(request.url.queryParameters['page'] ?? '1');
      final items = transactions.values
          .where(
            (item) =>
                (item['attributes'] as Map)['transactions'][0]['source_name'] ==
                    (accountId == '5' ? 'Checking' : 'Credit Card') ||
                (item['attributes']
                        as Map)['transactions'][0]['destination_name'] ==
                    (accountId == '5' ? 'Checking' : 'Credit Card'),
          )
          .toList();
      if (items.isEmpty) {
        items.addAll(transactions.values.take(2));
      }
      return jsonHttpResponse(
        transactionsPageBody(
          items: items,
          currentPage: page,
          totalPages: 2,
          total: items.length * 2,
        ),
      );
    }
    if (path == '/api/v1/transactions') {
      if (method == 'POST') {
        final decoded = jsonDecode(request.body) as Map<String, dynamic>;
        final txType =
            (decoded['transactions'] as List?)?.first?['type'] as String? ??
            'reconciliation';
        final created = transactionItem(id: 'created-1', type: txType);
        return jsonHttpResponse(transactionEnvelope(created), status: 201);
      }
      final page = int.parse(request.url.queryParameters['page'] ?? '1');
      final all = transactions.values.toList();
      return jsonHttpResponse(
        transactionsPageBody(
          items: all,
          currentPage: page,
          totalPages: page > 1 ? 2 : 1,
          total: all.length,
        ),
      );
    }
    if (path.startsWith('/api/v1/transactions/')) {
      final id = path.split('/').last;
      if (method == 'GET') {
        final body = transactions[id];
        if (body == null) {
          return jsonHttpResponse({'message': 'not found'}, status: 404);
        }
        return jsonHttpResponse(transactionEnvelope(body));
      }
      if (method == 'PUT') {
        final decoded = jsonDecode(request.body) as Map<String, dynamic>;
        final txList = decoded['transactions'] as List?;
        final sent = txList == null || txList.isEmpty
            ? const <String, Object?>{}
            : (txList.first as Map<String, dynamic>);
        final updated = storedAfterWrite(
          id: id,
          sent: sent,
          previous: transactions[id],
        );
        transactions[id] = updated;
        return jsonHttpResponse(transactionEnvelope(updated));
      }
      if (method == 'DELETE') {
        return http.Response('', 204);
      }
    }
    if (path.startsWith('/api/v1/accounts/') && method == 'DELETE') {
      return http.Response('', 204);
    }
    if (path.startsWith('/api/v1/accounts/') && method == 'PUT') {
      final data = assetAccountsBody()['data']! as List<Object?>;
      return jsonHttpResponse(
        transactionEnvelope(data.first as Map<String, Object?>),
      );
    }
    if (path.startsWith('/api/v1/budgets/') && method == 'PUT') {
      final sent = jsonDecode(request.body) as Map<String, dynamic>;
      final previous =
          (budgetsBody()['data']! as List<Object?>).first
              as Map<String, Object?>;
      final attrs = {
        ...previous['attributes']! as Map<String, Object?>,
        if (sent['name'] != null) 'name': sent['name'],
        if (sent['active'] != null) 'active': sent['active'],
        if (sent['notes'] != null) 'notes': sent['notes'],
        if (sent['auto_budget_amount'] != null)
          'auto_budget_amount': sent['auto_budget_amount'],
        if (sent['auto_budget_type'] != null)
          'auto_budget_type': sent['auto_budget_type'],
        if (sent['auto_budget_period'] != null)
          'auto_budget_period': sent['auto_budget_period'],
        // Only ever moved by the id: the code alone is what Firefly drops.
        if (sent['auto_budget_currency_id'] != null)
          'auto_budget_currency_code': sent['auto_budget_currency_code'],
      };
      return jsonHttpResponse(
        transactionEnvelope({...previous, 'attributes': attrs}),
      );
    }
    if (path.startsWith('/api/v1/budgets/') && method == 'DELETE') {
      return http.Response('', 204);
    }

    return jsonHttpResponse({
      'message': 'unhandled ${request.method} $path',
    }, status: 404);
  });
}
