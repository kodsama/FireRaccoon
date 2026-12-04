import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:fireraccoon/widgets/transaction_phone_list.dart';

import '../helpers/screen_test_app.dart';

Transaction _txn(String id, String type, double amount) => Transaction(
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

  testWidgets('TransactionTallyRow shows both totals under their labels', (
    tester,
  ) async {
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const Material(
          child: TransactionTallyRow(
            inLabel: 'Income',
            inValue: '3 200 kr',
            outLabel: 'Expense',
            outValue: '1 150 kr',
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Income'), findsOneWidget);
    expect(find.text('3 200 kr'), findsOneWidget);
    expect(find.text('Expense'), findsOneWidget);
    expect(find.text('1 150 kr'), findsOneWidget);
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
