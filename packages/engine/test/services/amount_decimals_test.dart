import 'dart:convert';

import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

/// Firefly stores the amount it is sent. Cut to cents, one edit of a bitcoin
/// row's category turned 1.23456789 into 1.23.
void main() {
  late List<String> asked;
  late Map<String, Object?> sent;

  FireflyApiService service() => FireflyApiService(
    serverUrl: 'https://firefly.test',
    apiToken: 'token',
    client: MockClient((request) async {
      asked.add('${request.method} ${request.url.path}');
      if (request.method != 'GET') {
        sent = jsonDecode(request.body) as Map<String, Object?>;
        // What comes back is not what these tests are about.
        return http.Response('{}', 500);
      }
      return http.Response(
        jsonEncode({
          'data': [
            for (final (code, places) in [('EUR', 2), ('BTC', 8), ('KWD', 3)])
              {
                'id': code,
                'attributes': {
                  'code': code,
                  'name': code,
                  'symbol': code,
                  'decimal_places': places,
                },
              },
          ],
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    }),
  );

  setUp(() {
    asked = [];
    sent = {};
  });

  Transaction row(double amount, String code, {double? foreign}) => Transaction(
    id: '1',
    type: 'withdrawal',
    date: DateTime(2026, 7),
    amount: amount,
    description: 'Row',
    sourceName: 'Wallet',
    destinationName: 'Shop',
    categoryName: 'Food',
    currencySymbol: code,
    currencyCode: code,
    foreignAmount: foreign,
    foreignCurrencyCode: foreign == null ? null : 'BTC',
  );

  Future<Map<String, Object?>> write(Transaction transaction) async {
    await expectLater(
      service().updateTransaction(transaction),
      throwsA(anything),
    );
    return ((sent['transactions']! as List).single as Map).cast();
  }

  test('a row keeps every place its currency has', () async {
    expect((await write(row(1.23456789, 'BTC')))['amount'], '1.23456789');
    expect((await write(row(10.125, 'KWD')))['amount'], '10.125');
    final exchanged = await write(row(100, 'EUR', foreign: 0.00123456));
    expect(exchanged['amount'], '100.00');
    expect(exchanged['foreign_amount'], '0.00123456');
  });

  test('a figure finer than its currency is rounded to it', () async {
    expect((await write(row(100 / 3, 'EUR')))['amount'], '33.33');
  });

  test('cents are written without asking for the currencies', () async {
    expect((await write(row(0.1 + 0.2, 'EUR')))['amount'], '0.30');
    expect(asked, isNot(contains('GET /api/v1/currencies')));
  });

  test('the currencies are asked for once, and again for a new one', () async {
    final api = service();
    for (final code in ['BTC', 'KWD', 'XAU', 'XAU']) {
      await expectLater(
        api.updateTransaction(row(1.2345, code)),
        throwsA(anything),
      );
    }
    expect(
      asked.where((call) => call == 'GET /api/v1/currencies'),
      hasLength(3),
    );
  });

  test('every other amount keeps its places too', () async {
    final api = service();
    Future<Map<String, Object?>> after(Future<Object?> Function() call) async {
      await expectLater(call(), throwsA(anything));
      return sent;
    }

    final day = DateTime(2026);
    final bill = BillInput(
      name: 'Node',
      amountMin: 0.0012,
      amountMax: 0.0034,
      currencyCode: 'BTC',
      date: day,
      repeatFrequency: BillRepeatFrequency.monthly,
    );
    for (final call in [
      () => api.createBill(bill),
      () => api.updateBill('1', bill),
    ]) {
      final body = await after(call);
      expect(
        [body['amount_min'], body['amount_max']],
        ['0.00120000', '0.00340000'],
      );
    }

    final jar = PiggyBankInput(
      name: 'Coins',
      targetAmount: 0.125,
      currencyCode: 'BTC',
      accountIds: const ['1'],
      startDate: day,
      currentAmounts: const {'1': 0.0625},
    );
    for (final call in [
      () => api.createPiggyBank(jar),
      () => api.updatePiggyBank('1', jar),
    ]) {
      final body = await after(call);
      expect(body['target_amount'], '0.12500000');
      expect(
        ((body['accounts']! as List).single as Map)['current_amount'],
        '0.06250000',
      );
    }

    const budget = BudgetInput(
      name: 'Coins',
      autoBudgetType: AutoBudgetType.reset,
      autoBudgetAmount: 1.125,
      currencyCode: 'KWD',
    );
    for (final call in [
      () => api.createBudget(budget),
      () => api.updateBudget('1', budget),
    ]) {
      expect((await after(call))['auto_budget_amount'], '1.125');
    }
    final limit = BudgetLimitInput(
      start: day,
      end: day,
      amount: 2.375,
      currencyCode: 'KWD',
    );
    for (final call in [
      () => api.createBudgetLimit('1', limit),
      () => api.updateBudgetLimit('1', '2', limit),
    ]) {
      expect((await after(call))['amount'], '2.375');
    }

    final debt = await after(
      () => api.createLiability(
        const LiabilityInput(
          name: 'Loan',
          currencyCode: 'KWD',
          liabilityType: LiabilityType.debt,
          liabilityDirection: LiabilityDirection.credit,
          amountOwed: 5.125,
        ),
      ),
    );
    expect(debt['opening_balance'], '5.125');

    final repeating = await after(
      () => api.createRecurrence(
        RecurrenceInput(
          type: RecurrenceTransactionType.withdrawal,
          title: 'Node',
          firstDate: day,
          repetitions: const [],
          transactions: const [
            RecurrenceTransactionInput(
              description: 'Node',
              amount: 7.125,
              currencyCode: 'KWD',
              foreignAmount: 0.0005,
              foreignCurrencyCode: 'BTC',
              sourceId: '1',
              destinationId: '2',
            ),
          ],
        ),
      ),
    );
    final line = (repeating['transactions']! as List).single as Map;
    expect([line['amount'], line['foreign_amount']], ['7.125', '0.00050000']);
  });

  test('a balance is written as it was given, its currency unsaid', () async {
    await expectLater(
      service().updateAccount('1', openingBalance: 1.125, virtualBalance: 0.5),
      throwsA(anything),
    );
    expect(sent['opening_balance'], '1.125');
    expect(sent['virtual_balance'], '0.50');
  });

  test('only a real difference moves money', () {
    final before = row(0.00123456, 'BTC');
    expect(row(0.00123457, 'BTC').movesMoneyFrom(before), isTrue);
    expect(row(0.1 + 0.2, 'EUR').movesMoneyFrom(row(0.3, 'EUR')), isFalse);
  });

  test('amountText shows cents, and more only where there is more', () {
    expect(amountText(12), '12.00');
    expect(amountText(12.5), '12.50');
    expect(amountText(0.1 + 0.2), '0.30');
    expect(amountText(1.125), '1.125');
    expect(amountText(0.00123456), '0.00123456');
    expect(amountText(-0.0005), '-0.0005');
  });
}
