import 'dart:convert';

import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:http/testing.dart';
import 'package:test/test.dart';

import 'firefly_api_service_fetch_test.dart' show jsonHttpResponse;

/// One row as Firefly answers a write, with whatever id it decided on.
Map<String, Object?> _created(String id, String type, [String name = 'x']) => {
  'data': {
    'id': id,
    'type': type,
    'attributes': {
      'name': name,
      'type': 'asset',
      'account_role': 'defaultAsset',
      'current_balance': '0',
      'currency_code': 'EUR',
      'transactions': [
        {
          'type': 'withdrawal',
          'date': '2026-01-15',
          'amount': '45.00',
          'description': 'Groceries',
          'currency_code': 'EUR',
        },
      ],
    },
  },
};

({
  FireflyApiService api,
  List<({String method, String path, String body})> calls,
})
_recordingService({Map<String, String> ids = const {}}) {
  final calls = <({String method, String path, String body})>[];
  final client = MockClient((request) async {
    calls.add((
      method: request.method,
      path: request.url.path,
      body: request.body,
    ));
    if (request.method == 'DELETE') return jsonHttpResponse({}, status: 204);
    final segment = request.url.pathSegments.last;
    if (request.method == 'GET' && segment == 'currencies') {
      return jsonHttpResponse({
        'data': [
          {
            'id': '12',
            'attributes': {'code': 'USD', 'name': 'Dollar', 'symbol': r'$'},
          },
          {
            'id': '1',
            'attributes': {'code': 'EUR', 'name': 'Euro', 'symbol': '€'},
          },
        ],
      });
    }
    return jsonHttpResponse(
      _created(ids[segment] ?? 'new-$segment', segment),
      status: request.method == 'POST' ? 201 : 200,
    );
  });
  return (
    api: FireflyApiService(
      serverUrl: 'https://firefly.test',
      apiToken: 'test-token',
      client: client,
      readRetryBaseDelayMs: 0,
    ),
    calls: calls,
  );
}

RestoreStep _step({
  required String type,
  required RestoreAction action,
  String id = '1',
  Map<String, Object?> row = const {},
}) =>
    RestoreStep(type: type, action: action, id: id, label: 'row $id', row: row);

Map<String, Object?> _transactionRow({
  String id = '1',
  String? sourceId = '5',
  List<Map<String, Object?>>? splits,
}) => {
  'id': id,
  'group_title': null,
  'splits':
      splits ??
      [
        {
          'type': 'withdrawal',
          'date': '2026-01-15T00:00:00.000',
          'amount': 45.0,
          'description': 'Groceries',
          'source_id': sourceId,
          'source_name': 'Checking',
          'destination_name': 'Store',
          'currency_code': 'EUR',
          'tags': const <String>[],
        },
      ],
};

void main() {
  test('a deleted category comes back and reports its new id', () async {
    final service = _recordingService(ids: {'categories': '77'});
    final runner = RestoreRunner(service.api);

    final outcomes = await runner.apply(
      RestorePlan(
        steps: [
          _step(
            type: 'categories',
            action: RestoreAction.create,
            id: '7',
            row: const {'id': '7', 'name': 'Food'},
          ),
        ],
        unrestorable: const [],
      ),
    );

    expect(outcomes.single.applied, isTrue);
    expect(outcomes.single.newId, '77');
    expect(runner.remappedIds, {
      'categories': {'7': '77'},
    });
    expect(service.calls.single.method, 'POST');
    expect(jsonDecode(service.calls.single.body)['name'], 'Food');
  });

  test(
    'a transaction naming a recreated account points at the new one',
    () async {
      final service = _recordingService(ids: {'accounts': '55'});
      final runner = RestoreRunner(service.api);

      await runner.apply(
        RestorePlan(
          steps: [
            _step(
              type: 'accounts',
              action: RestoreAction.create,
              id: '5',
              row: const {
                'id': '5',
                'name': 'Checking',
                'type': 'asset',
                'currency_code': 'EUR',
              },
            ),
            _step(
              type: 'transactions',
              action: RestoreAction.create,
              row: _transactionRow(sourceId: '5'),
            ),
          ],
          unrestorable: const [],
        ),
      );

      final write = service.calls.last;
      expect(write.path, '/api/v1/transactions');
      final leg =
          (jsonDecode(write.body)['transactions'] as List).single
              as Map<String, Object?>;
      expect(leg['source_id'], '55');
    },
  );

  test('a split group goes back with every leg', () async {
    final service = _recordingService();
    final runner = RestoreRunner(service.api);

    await runner.apply(
      RestorePlan(
        steps: [
          _step(
            type: 'transactions',
            action: RestoreAction.create,
            row: _transactionRow(
              splits: [
                {
                  'type': 'withdrawal',
                  'date': '2026-01-15T00:00:00.000',
                  'amount': 20.0,
                  'description': 'Food',
                  'source_id': '5',
                  'destination_name': 'Store',
                  'currency_code': 'EUR',
                  'tags': const <String>[],
                },
                {
                  'type': 'withdrawal',
                  'date': '2026-01-15T00:00:00.000',
                  'amount': 25.0,
                  'description': 'Wine',
                  'source_id': '5',
                  'destination_name': 'Store',
                  'currency_code': 'EUR',
                  'tags': const <String>[],
                },
              ],
            ),
          ),
        ],
        unrestorable: const [],
      ),
    );

    final legs = jsonDecode(service.calls.single.body)['transactions'] as List;
    expect(legs, hasLength(2));
    expect((legs.last as Map)['description'], 'Wine');
  });

  test(
    'a restored leg does not claim the journal id it was backed up with',
    () async {
      // Every other id in a row goes through the live-id remap, because a
      // backup's ids belong to the instance it was taken from. A journal id has
      // no remap to go through: claimed on an instance that does not have it,
      // Firefly answers 422, and on one that does it would rewrite somebody
      // else's leg. Left off, Firefly writes new journals, which is what a
      // restore wants.
      final service = _recordingService();
      final runner = RestoreRunner(service.api);

      await runner.apply(
        RestorePlan(
          steps: [
            _step(
              type: 'transactions',
              action: RestoreAction.create,
              row: _transactionRow(
                splits: [
                  {
                    'journal_id': '9001',
                    'type': 'withdrawal',
                    'date': '2026-01-15T00:00:00.000',
                    'amount': 20.0,
                    'description': 'Food',
                    'source_id': '5',
                    'destination_name': 'Store',
                    'currency_code': 'EUR',
                    'tags': const <String>[],
                  },
                  {
                    'journal_id': '9002',
                    'type': 'withdrawal',
                    'date': '2026-01-15T00:00:00.000',
                    'amount': 25.0,
                    'description': 'Wine',
                    'source_id': '5',
                    'destination_name': 'Store',
                    'currency_code': 'EUR',
                    'tags': const <String>[],
                  },
                ],
              ),
            ),
          ],
          unrestorable: const [],
        ),
      );

      final legs =
          jsonDecode(service.calls.single.body)['transactions'] as List;
      expect(legs, hasLength(2));
      expect(
        legs.every(
          (leg) => !(leg as Map).containsKey('transaction_journal_id'),
        ),
        isTrue,
      );
    },
  );

  test('category notes and tag descriptions come back', () async {
    Future<Map<String, Object?>> restored(
      String type,
      RestoreAction action,
      Map<String, Object?> row,
    ) async {
      final service = _recordingService();
      await RestoreRunner(service.api).apply(
        RestorePlan(
          steps: [_step(type: type, action: action, id: '7', row: row)],
          unrestorable: const [],
        ),
      );
      return jsonDecode(service.calls.last.body) as Map<String, Object?>;
    }

    const category = {'id': '7', 'name': 'Food', 'notes': 'eating out too'};
    const tag = {'id': '7', 'name': 'trip', 'description': 'Lisbon'};
    for (final action in [RestoreAction.create, RestoreAction.update]) {
      expect(
        await restored('categories', action, category),
        containsPair('notes', 'eating out too'),
      );
      expect(
        await restored('tags', action, tag),
        containsPair('description', 'Lisbon'),
      );
    }
    // Written on since the backup, which had nothing there.
    expect(
      await restored('categories', RestoreAction.update, const {
        'id': '7',
        'name': 'Food',
        'notes': null,
      }),
      containsPair('notes', ''),
    );
    // Too old a backup to say.
    expect(
      await restored('categories', RestoreAction.update, const {
        'id': '7',
        'name': 'Food',
      }),
      isNot(contains('notes')),
    );
  });

  test('an update writes the backup values over the live row', () async {
    final service = _recordingService();
    final runner = RestoreRunner(service.api);

    await runner.apply(
      RestorePlan(
        steps: [
          _step(
            type: 'budgets',
            action: RestoreAction.update,
            id: '3',
            row: const {
              'id': '3',
              'name': 'Food',
              'active': true,
              'currency_code': 'EUR',
              'auto_budget_type': 'reset',
              'auto_budget_amount': 400.0,
              'auto_budget_period': 'monthly',
            },
          ),
        ],
        unrestorable: const [],
      ),
    );

    final write = service.calls.last;
    expect(write.method, 'PUT');
    expect(write.path, '/api/v1/budgets/3');
    expect(jsonDecode(write.body)['name'], 'Food');
  });

  test('a row added since the backup is deleted', () async {
    final service = _recordingService();
    final runner = RestoreRunner(service.api);

    final outcomes = await runner.apply(
      RestorePlan(
        steps: [
          _step(type: 'transactions', action: RestoreAction.delete, id: '9'),
        ],
        unrestorable: const [],
      ),
    );

    expect(outcomes.single.applied, isTrue);
    expect(service.calls.single.method, 'DELETE');
    expect(service.calls.single.path, '/api/v1/transactions/9');
  });

  test('ids are remapped within their own type only', () async {
    // Firefly numbers each table on its own, so account 3 and transaction 3
    // are unrelated rows.
    final service = _recordingService(ids: {'accounts': '50'});

    await RestoreRunner(service.api).apply(
      RestorePlan(
        steps: [
          _step(
            type: 'accounts',
            action: RestoreAction.create,
            id: '3',
            row: const {'id': '3', 'name': 'Old', 'type': 'asset'},
          ),
          _step(
            type: 'transactions',
            action: RestoreAction.create,
            id: '8',
            row: _transactionRow(
              splits: [
                {
                  'type': 'withdrawal',
                  'date': '2026-01-15',
                  'amount': 1.0,
                  'description': 'x',
                  'source_id': '3',
                  'category_id': '3',
                  'budget_id': '3',
                },
              ],
            ),
          ),
          _step(type: 'transactions', action: RestoreAction.delete, id: '3'),
        ],
        unrestorable: const [],
      ),
    );

    final write = service.calls.lastWhere(
      (c) => c.method == 'POST' && c.path == '/api/v1/transactions',
    );
    final leg = (jsonDecode(write.body)['transactions'] as List).single as Map;
    expect(leg['source_id'], '50');
    expect(leg['category_id'], '3');
    expect(leg['budget_id'], '3');
    expect(service.calls.last.path, '/api/v1/transactions/3');
  });

  test('a reconciled row gets its amount back and is closed again', () async {
    final service = _recordingService();

    final outcomes = await RestoreRunner(service.api).apply(
      RestorePlan(
        steps: [
          _step(
            type: 'transactions',
            action: RestoreAction.update,
            row: _transactionRow(
              splits: [
                {
                  'type': 'withdrawal',
                  'date': '2026-01-15',
                  'amount': 45.0,
                  'description': 'Groceries',
                  'source_id': '5',
                  'reconciled': true,
                },
              ],
            ),
          ),
        ],
        unrestorable: const [],
      ),
    );

    expect(outcomes.single.error, isNull);
    final legs = [
      for (final call in service.calls)
        if (call.method == 'PUT')
          (jsonDecode(call.body)['transactions'] as List).single as Map,
    ];
    expect(legs, hasLength(2));
    expect(legs.first['amount'], '45.00');
    expect(legs.first['reconciled'], isFalse);
    expect(legs.last['reconciled'], isTrue);
    expect(legs.last.containsKey('amount'), isFalse);
  });

  test('a line that cannot be closed again is reported', () async {
    // Firefly answers with 45.00, which is not the line that was reconciled.
    final service = _recordingService();

    final outcomes = await RestoreRunner(service.api).apply(
      RestorePlan(
        steps: [
          _step(
            type: 'transactions',
            action: RestoreAction.update,
            row: _transactionRow(
              splits: [
                {
                  'type': 'withdrawal',
                  'date': '2026-01-15',
                  'amount': 60.0,
                  'description': 'Groceries',
                  'reconciled': true,
                },
              ],
            ),
          ),
        ],
        unrestorable: const [],
      ),
    );

    expect(outcomes.single.applied, isFalse);
    expect(outcomes.single.error, contains('reconciled'));
  });

  test('a split comes back with only the reconciled line closed', () async {
    Map<String, Object?> leg(String id, String text, String amount) => {
      'transaction_journal_id': id,
      'type': 'withdrawal',
      'date': '2026-01-15',
      'amount': amount,
      'description': text,
      'currency_code': 'EUR',
    };
    final bodies = <Map<String, Object?>>[];
    final client = MockClient((request) async {
      if (request.method == 'PUT') {
        bodies.add(jsonDecode(request.body) as Map<String, Object?>);
      }
      // Answered in the other order than the backup holds them.
      return jsonHttpResponse({
        'data': {
          'id': '1',
          'type': 'transactions',
          'attributes': {
            'group_title': 'Shop',
            'transactions': [
              leg('91', 'Wine', '25.00'),
              leg('92', 'Food', '20.00'),
            ],
          },
        },
      });
    });

    final outcomes =
        await RestoreRunner(
          FireflyApiService(
            serverUrl: 'https://firefly.test',
            apiToken: 'test-token',
            client: client,
            readRetryBaseDelayMs: 0,
          ),
        ).apply(
          RestorePlan(
            steps: [
              _step(
                type: 'transactions',
                action: RestoreAction.update,
                row: {
                  'id': '1',
                  'group_title': 'Shop',
                  'splits': [
                    {
                      'type': 'withdrawal',
                      'date': '2026-01-15',
                      'amount': 20.0,
                      'description': 'Food',
                      'reconciled': true,
                    },
                    {
                      'type': 'withdrawal',
                      'date': '2026-01-15',
                      'amount': 25.0,
                      'description': 'Wine',
                      'reconciled': false,
                    },
                  ],
                },
              ),
            ],
            unrestorable: const [],
          ),
        );

    expect(outcomes.single.error, isNull);
    final legs = (bodies.last['transactions'] as List).cast<Map>();
    expect(
      {for (final l in legs) l['transaction_journal_id']: l['reconciled']},
      {'91': false, '92': true},
    );
  });

  test('of two lines that read alike the reconciled one is closed', () async {
    Map<String, Object?> leg(String id, String category) => {
      'transaction_journal_id': id,
      'type': 'withdrawal',
      'date': '2026-01-15',
      'amount': '20.00',
      'description': 'Food',
      'category_name': category,
      'currency_code': 'EUR',
    };
    final bodies = <Map<String, Object?>>[];
    final client = MockClient((request) async {
      if (request.method == 'PUT') {
        bodies.add(jsonDecode(request.body) as Map<String, Object?>);
      }
      // Answered in the other order than the backup holds them.
      return jsonHttpResponse({
        'data': {
          'id': '1',
          'type': 'transactions',
          'attributes': {
            'group_title': 'Shop',
            'transactions': [leg('91', 'Treats'), leg('92', 'Groceries')],
          },
        },
      });
    });

    final outcomes =
        await RestoreRunner(
          FireflyApiService(
            serverUrl: 'https://firefly.test',
            apiToken: 'test-token',
            client: client,
            readRetryBaseDelayMs: 0,
          ),
        ).apply(
          RestorePlan(
            steps: [
              _step(
                type: 'transactions',
                action: RestoreAction.update,
                row: {
                  'id': '1',
                  'group_title': 'Shop',
                  'splits': [
                    {
                      'type': 'withdrawal',
                      'date': '2026-01-15',
                      'amount': 20.0,
                      'description': 'Food',
                      'category_name': 'Groceries',
                      'reconciled': true,
                    },
                    {
                      'type': 'withdrawal',
                      'date': '2026-01-15',
                      'amount': 20.0,
                      'description': 'Food',
                      'category_name': 'Treats',
                      'reconciled': false,
                    },
                  ],
                },
              ),
            ],
            unrestorable: const [],
          ),
        );

    expect(outcomes.single.error, isNull);
    final legs = (bodies.last['transactions'] as List).cast<Map>();
    expect(
      {for (final l in legs) l['transaction_journal_id']: l['reconciled']},
      {'91': false, '92': true},
    );
  });

  test('a recreated piggy bank holds what it held', () async {
    final service = _recordingService(ids: {'accounts': '50'});

    await RestoreRunner(service.api).apply(
      RestorePlan(
        steps: [
          _step(
            type: 'accounts',
            action: RestoreAction.create,
            id: '5',
            row: const {'id': '5', 'name': 'Savings', 'type': 'asset'},
          ),
          _step(
            type: 'piggy_banks',
            action: RestoreAction.create,
            row: const {
              'id': '1',
              'name': 'Holiday',
              'target_amount': 1000.0,
              'start_date': '2026-01-01',
              'accounts': [
                {'account_id': '5', 'current_amount': 800.0},
              ],
            },
          ),
        ],
        unrestorable: const [],
      ),
    );

    expect(jsonDecode(service.calls.last.body)['accounts'], [
      {'account_id': '50', 'current_amount': '800.00'},
    ]);
  });

  test('an auto-budget names its currency by id', () async {
    final service = _recordingService();

    await RestoreRunner(service.api).apply(
      RestorePlan(
        steps: [
          _step(
            type: 'budgets',
            action: RestoreAction.create,
            row: const {
              'id': '1',
              'name': 'Travel',
              'currency_code': 'USD',
              'auto_budget_type': 'reset',
              'auto_budget_amount': 100.0,
            },
          ),
        ],
        unrestorable: const [],
      ),
    );

    final body = jsonDecode(service.calls.last.body) as Map;
    expect(body['auto_budget_currency_id'], '12');
  });

  test('an auto-budget in a currency Firefly lacks is reported', () async {
    final service = _recordingService();

    final outcomes = await RestoreRunner(service.api).apply(
      RestorePlan(
        steps: [
          _step(
            type: 'budgets',
            action: RestoreAction.create,
            row: const {
              'id': '1',
              'name': 'Travel',
              'currency_code': 'XAU',
              'auto_budget_type': 'reset',
              'auto_budget_amount': 100.0,
            },
          ),
        ],
        unrestorable: const [],
      ),
    );

    expect(outcomes.single.error, contains('XAU'));
    expect(service.calls.where((call) => call.method == 'POST'), isEmpty);
  });

  test('a rule whose schedule did not change does not resend it', () async {
    final bodies = <Map<String, Object?>>[];
    final client = MockClient((request) async {
      if (request.method == 'PUT') {
        bodies.add(jsonDecode(request.body) as Map<String, Object?>);
      }
      return jsonHttpResponse({
        'data': {
          'id': '8',
          'attributes': {
            'title': 'Renamed since',
            'first_date': '2026-01-25',
            'repetitions': [
              {'type': 'monthly', 'moment': '25', 'skip': 0, 'weekend': 1},
            ],
          },
        },
      });
    });

    await RestoreRunner(
      FireflyApiService(
        serverUrl: 'https://firefly.test',
        apiToken: 'test-token',
        client: client,
        readRetryBaseDelayMs: 0,
      ),
    ).apply(
      RestorePlan(
        steps: [
          _step(
            type: 'recurrences',
            action: RestoreAction.update,
            id: '8',
            row: const {
              'id': '8',
              'title': 'Salary',
              'first_date': '2026-01-25',
              'repetitions': [
                {'type': 'monthly', 'moment': '25', 'skip': 0, 'weekend': 1},
              ],
            },
          ),
        ],
        unrestorable: const [],
      ),
    );

    // Firefly refuses a day past the 10th on an update.
    expect(bodies.single['title'], 'Salary');
    expect(bodies.single.containsKey('repetitions'), isFalse);
  });

  test('one step failing does not stop the rest', () async {
    final calls = <String>[];
    final client = MockClient((request) async {
      calls.add(request.url.path);
      if (request.url.path.contains('tags')) {
        return jsonHttpResponse({'message': 'no'}, status: 500);
      }
      return jsonHttpResponse(_created('9', 'categories'), status: 201);
    });
    final runner = RestoreRunner(
      FireflyApiService(
        serverUrl: 'https://firefly.test',
        apiToken: 'test-token',
        client: client,
        readRetryBaseDelayMs: 0,
      ),
    );

    final outcomes = await runner.apply(
      RestorePlan(
        steps: [
          _step(
            type: 'tags',
            action: RestoreAction.create,
            id: 't1',
            row: const {'id': 't1', 'name': 'shared'},
          ),
          _step(
            type: 'categories',
            action: RestoreAction.create,
            id: 'c1',
            row: const {'id': 'c1', 'name': 'Food'},
          ),
        ],
        unrestorable: const [],
      ),
    );

    expect(outcomes.first.applied, isFalse);
    expect(outcomes.first.error, contains('500'));
    expect(outcomes.last.applied, isTrue);
    expect(outcomes.first.toJson()['error'], isNotNull);
  });

  test(
    'a type nothing can write back is refused rather than guessed at',
    () async {
      final service = _recordingService();
      final runner = RestoreRunner(service.api);

      final outcomes = await runner.apply(
        RestorePlan(
          steps: [
            _step(type: 'currencies', action: RestoreAction.create, id: '1'),
            _step(type: 'currencies', action: RestoreAction.update, id: '1'),
            _step(type: 'currencies', action: RestoreAction.delete, id: '1'),
          ],
          unrestorable: const ['currencies'],
        ),
      );

      expect(outcomes.every((o) => !o.applied), isTrue);
      expect(outcomes.first.error, contains('cannot create'));
      expect(service.calls, isEmpty);
    },
  );

  test(
    'a transaction with no legs is refused rather than written empty',
    () async {
      final service = _recordingService();
      final runner = RestoreRunner(service.api);

      final outcomes = await runner.apply(
        RestorePlan(
          steps: [
            _step(
              type: 'transactions',
              action: RestoreAction.create,
              row: const {'id': '1', 'splits': <Object?>[]},
            ),
          ],
          unrestorable: const [],
        ),
      );

      expect(outcomes.single.applied, isFalse);
      expect(outcomes.single.error, contains('no legs'));
      expect(service.calls, isEmpty);
    },
  );

  group('every type a plan can name', () {
    /// A row shaped enough for each type's input builder to read.
    const rows = <String, Map<String, Object?>>{
      'accounts': {
        'id': '5',
        'name': 'Checking',
        'type': 'asset',
        'currency_code': 'EUR',
        'role': 'defaultAsset',
        'active': true,
      },
      'categories': {'id': '7', 'name': 'Food'},
      'tags': {'id': 't1', 'name': 'shared'},
      'budgets': {
        'id': '3',
        'name': 'Food',
        'currency_code': 'EUR',
        'auto_budget_type': 'reset',
        'auto_budget_amount': 400.0,
        'auto_budget_period': 'monthly',
      },
      'bills': {
        'id': '4',
        'name': 'Rent',
        'amount_min': 900.0,
        'amount_max': 950.0,
        'currency_code': 'EUR',
        'date': '2026-01-01',
        'repeat_freq': 'monthly',
        'skip': 0,
        'active': true,
      },
      'piggy_banks': {
        'id': '6',
        'name': 'Holiday',
        'target_amount': 1000.0,
        'currency_code': 'EUR',
        'start_date': '2026-01-01',
        'accounts': [
          {'account_id': '5'},
        ],
      },
      'recurrences': {
        'id': '8',
        'title': 'Salary',
        'type': 'deposit',
        'first_date': '2026-01-01',
        'active': true,
        'apply_rules': true,
        'repetitions': [
          {'type': 'monthly', 'moment': '1', 'skip': 0, 'weekend': 1},
        ],
        'transactions': [
          {
            'description': 'Salary',
            'amount': 2000.0,
            'currency_code': 'EUR',
            'source_id': '9',
            'destination_id': '5',
            'category_id': '7',
            'budget_id': '3',
            'bill_id': '4',
            'tags': <String>['income'],
          },
        ],
      },
    };

    const paths = <String, String>{
      'accounts': '/api/v1/accounts',
      'categories': '/api/v1/categories',
      'tags': '/api/v1/tags',
      'budgets': '/api/v1/budgets',
      'bills': '/api/v1/bills',
      'piggy_banks': '/api/v1/piggy-banks',
      'recurrences': '/api/v1/recurrences',
    };

    for (final entry in rows.entries) {
      test('${entry.key} can be created, updated and deleted', () async {
        for (final action in RestoreAction.values) {
          final service = _recordingService();
          final outcomes = await RestoreRunner(service.api).apply(
            RestorePlan(
              steps: [
                _step(
                  type: entry.key,
                  action: action,
                  id: '${entry.value['id']}',
                  row: entry.value,
                ),
              ],
              unrestorable: const [],
            ),
          );

          expect(
            outcomes.single.applied,
            isTrue,
            reason: '${entry.key} ${action.name}: ${outcomes.single.error}',
          );
          final write = service.calls.firstWhere((c) => c.method != 'GET');
          expect(
            write.path,
            startsWith(paths[entry.key]!),
            reason: '${entry.key} ${action.name}',
          );
          expect(write.method, switch (action) {
            RestoreAction.create => 'POST',
            RestoreAction.update => 'PUT',
            RestoreAction.delete => 'DELETE',
          }, reason: '${entry.key} ${action.name}');
        }
      });
    }

    test('a liability goes back as one, not as a bare account', () async {
      final service = _recordingService();

      await RestoreRunner(service.api).apply(
        RestorePlan(
          steps: [
            _step(
              type: 'accounts',
              action: RestoreAction.create,
              id: '11',
              row: const {
                'id': '11',
                'name': 'Mortgage',
                'type': 'liabilities',
                'currency_code': 'EUR',
                'liability_type': 'mortgage',
                'liability_direction': 'debit',
                'opening_balance': -150000.0,
                'opening_balance_date': '2020-06-01',
                'interest': 1.5,
                'interest_period': 'yearly',
              },
            ),
          ],
          unrestorable: const [],
        ),
      );

      // One call, not the create-then-fill a plain account needs.
      expect(service.calls, hasLength(1));
      final body =
          jsonDecode(service.calls.single.body) as Map<String, Object?>;
      expect(body['liability_type'], 'mortgage');
      expect(body['liability_direction'], 'debit');
    });

    test('a row missing everything optional still goes back', () async {
      final service = _recordingService();

      final outcomes = await RestoreRunner(service.api).apply(
        RestorePlan(
          steps: [
            for (final type in [
              'budgets',
              'bills',
              'piggy_banks',
              'recurrences',
            ])
              _step(
                type: type,
                action: RestoreAction.create,
                id: 'x',
                row: const {'id': 'x'},
              ),
          ],
          unrestorable: const [],
        ),
      );

      expect(outcomes.every((o) => o.applied), isTrue);
    });
  });

  test(
    'a transaction that changed is written back over the live one',
    () async {
      final service = _recordingService();

      final outcomes = await RestoreRunner(service.api).apply(
        RestorePlan(
          steps: [
            _step(
              type: 'transactions',
              action: RestoreAction.update,
              id: '1',
              row: _transactionRow(),
            ),
          ],
          unrestorable: const [],
        ),
      );

      expect(outcomes.single.applied, isTrue);
      expect(service.calls.map((call) => '${call.method} ${call.path}'), [
        'GET /api/v1/transactions/1',
        'PUT /api/v1/transactions/1',
      ]);
    },
  );

  test(
    'a liability naming nothing Firefly knows falls back to a debt',
    () async {
      final service = _recordingService();

      await RestoreRunner(service.api).apply(
        RestorePlan(
          steps: [
            _step(
              type: 'accounts',
              action: RestoreAction.create,
              id: '11',
              row: const {
                'id': '11',
                'name': 'Something owed',
                'type': 'liabilities',
                'currency_code': 'EUR',
                'liability_type': 'not-a-type',
                'liability_direction': 'sideways',
              },
            ),
          ],
          unrestorable: const [],
        ),
      );

      final body =
          jsonDecode(service.calls.single.body) as Map<String, Object?>;
      expect(body['liability_type'], 'debt');
      expect(body['liability_direction'], 'credit');
    },
  );

  test('counts its steps as it goes', () async {
    final service = _recordingService();
    final steps = <String>[];

    await RestoreRunner(service.api).apply(
      RestorePlan(
        steps: [
          _step(
            type: 'categories',
            action: RestoreAction.create,
            id: '7',
            row: const {'id': '7', 'name': 'Food'},
          ),
          _step(type: 'tags', action: RestoreAction.delete, id: 't1'),
        ],
        unrestorable: const [],
      ),
      onStep: (done, total) => steps.add('$done/$total'),
    );

    expect(steps, ['1/2', '2/2']);
  });
}
