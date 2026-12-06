import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:fireraccoon/widgets/transaction_phone_list.dart';

import '../helpers/screen_test_app.dart';

Transaction _txn(
  String id,
  String type,
  double amount, {
  String? piggyBankId,
}) => Transaction(
  id: id,
  type: type,
  date: DateTime(2026, 12, 2),
  amount: amount,
  description: id,
  sourceName: 'Checking',
  destinationName: 'Shop',
  categoryName: 'Food',
  currencySymbol: 'kr',
  currencyCode: 'SEK',
  piggyBankId: piggyBankId,
);

void main() {
  test('tallyMoneyInOut leaves a transfer out of both totals', () {
    final tally = tallyMoneyInOut([
      _txn('pay', 'deposit', 100),
      _txn('shop', 'withdrawal', 40),
      _txn('move', 'transfer', 500),
    ]);

    expect(tally.moneyIn, 100);
    expect(tally.moneyOut, 40);
  });

  test('tallyMoneyInOut sums each side of several transactions', () {
    final tally = tallyMoneyInOut([
      _txn('a', 'deposit', 30),
      _txn('b', 'deposit', 70),
      _txn('c', 'withdrawal', 15),
      _txn('d', 'withdrawal', 5),
    ]);

    expect(tally.moneyIn, 100);
    expect(tally.moneyOut, 20);
  });
  testWidgets('PhoneSearchField reports the query only after a pause', (
    tester,
  ) async {
    final values = <String>[];
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: Material(
          child: PhoneSearchField(
            initialQuery: '',
            hint: 'Search...',
            onChanged: values.add,
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.enterText(find.byType(TextField), 'coff');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(find.byType(TextField), 'coffee');
    await tester.pump(const Duration(milliseconds: 200));
    expect(values, isEmpty);

    await tester.pump(const Duration(milliseconds: 300));
    expect(values, ['coffee']);
  });

  testWidgets('PhoneRoundButton shows its label and reports taps', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: Material(
          child: PhoneRoundButton(
            icon: Icons.search,
            tooltip: 'Search...',
            selected: true,
            onTap: () => taps++,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byTooltip('Search...'), findsOneWidget);
    await tester.tap(find.byType(PhoneRoundButton));
    await tester.pump();
    expect(taps, 1);
  });

  test(
    'tallyMoneyInOut counts a piggy bank transaction only as moved to jars',
    () {
      final tally = tallyMoneyInOut([
        _txn('pay', 'deposit', 100),
        _txn('shop', 'withdrawal', 40),
        _txn('jar', 'withdrawal', 250, piggyBankId: '7'),
        _txn('jarMove', 'transfer', 50, piggyBankId: '7'),
      ]);

      expect(tally.moneyIn, 100);
      expect(tally.moneyOut, 40);
      expect(tally.movedToJars, 300);
      expect(tally.inCount, 1);
      expect(tally.outCount, 1);
      expect(tally.jarCount, 2);
    },
  );

  testWidgets('TransactionTallyRow shows the three totals and their notes', (
    tester,
  ) async {
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const Material(
          child: TransactionTallyRow(
            inLabel: 'Income',
            inValue: '3 200 kr',
            inNote: '1 payment',
            outLabel: 'Expense',
            outValue: '1 150 kr',
            outNote: '4 payments',
            jarsLabel: 'Into the jars',
            jarsValue: '500 kr',
            jarsNote: '2 moves',
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Income'), findsOneWidget);
    expect(find.text('3 200 kr'), findsOneWidget);
    expect(find.text('1 payment'), findsOneWidget);
    expect(find.text('Expense'), findsOneWidget);
    expect(find.text('1 150 kr'), findsOneWidget);
    expect(find.text('4 payments'), findsOneWidget);
    expect(find.text('Into the jars'), findsOneWidget);
    expect(find.text('500 kr'), findsOneWidget);
    expect(find.text('2 moves'), findsOneWidget);
  });

  testWidgets('TransactionTallyRow stacks its cards on a phone width', (
    tester,
  ) async {
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const Material(
          child: SizedBox(
            width: 390,
            child: TransactionTallyRow(
              inLabel: 'Income',
              inValue: '3 200 kr',
              inNote: '1 payment',
              outLabel: 'Expense',
              outValue: '1 150 kr',
              outNote: '4 payments',
              jarsLabel: 'Into the jars',
              jarsValue: '500 kr',
              jarsNote: '2 moves',
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final incomeTop = tester.getTopLeft(find.text('Income')).dy;
    final expenseTop = tester.getTopLeft(find.text('Expense')).dy;
    final jarsTop = tester.getTopLeft(find.text('Into the jars')).dy;
    expect(expenseTop, greaterThan(incomeTop));
    expect(jarsTop, greaterThan(expenseTop));
    expect(tester.takeException(), isNull);
  });

  testWidgets('TransactionFilterChips scrolls and reports the chip tapped', (
    tester,
  ) async {
    final picked = <String>[];
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: Material(
          child: SizedBox(
            width: 200,
            child: TransactionFilterChips(
              options: [
                for (final label in [
                  'All',
                  'Unreconciled',
                  'Needs a category',
                  'Income',
                ])
                  TransactionFilterOption(
                    label: label,
                    selected: label == 'All',
                    onTap: () => picked.add(label),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(
      find.descendant(
        of: find.byType(TransactionFilterChips),
        matching: find.byType(SingleChildScrollView),
      ),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Income'));
    await tester.tap(find.text('Income'));
    await tester.pump();
    expect(picked, ['Income']);
  });

  testWidgets('ComingUpLink names the count and the next payment', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: Material(
          child: ComingUpLink(
            label: 'Coming up: 5',
            nextLabel: 'Salary · 23 Dec',
            expanded: false,
            onTap: () => taps++,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Coming up: 5'), findsOneWidget);
    expect(find.text('Salary · 23 Dec'), findsOneWidget);
    await tester.tap(find.text('Coming up: 5'));
    await tester.pump();
    expect(taps, 1);
  });
}
