import 'package:clock/clock.dart';
import 'package:fireraccoon/models/account.dart';
import 'package:fireraccoon/utils/fixed_rate.dart';
import 'package:fireraccoon/utils/locale_formatting.dart';
import 'package:fireraccoon/widgets/liability_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/localized_test_app.dart';

Account _loan({double? interest = 1.5, double? opening = -160000}) => Account(
  id: '1',
  name: 'Student loan',
  type: 'liability',
  role: 'defaultAsset',
  liabilityType: 'loan',
  currentBalance: -98400,
  currencySymbol: 'kr',
  currencyCode: 'SEK',
  openingBalance: opening,
  interest: interest,
  interestPeriod: 'yearly',
);

void main() {
  var edits = 0, deletes = 0, opens = 0;

  Future<void> pump(
    WidgetTester tester,
    Account a, {
    int paidInFullMonths = 0,
    FixedRateTerms? fixedRate,
  }) async {
    tester.view.physicalSize = const Size(600, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    edits = deletes = opens = 0;
    await tester.pumpWidget(
      buildLocalizedTestApp(
        child: SingleChildScrollView(
          child: LiabilityCard(
            account: a,
            format: LocaleFormatting(const Locale('en')),
            onEdit: () => edits++,
            onDelete: () => deletes++,
            onOpenTransactions: () => opens++,
            paidInFullMonths: paidInFullMonths,
            fixedRate: fixedRate,
          ),
        ),
      ),
    );
  }

  Account card({double? limit}) => Account(
    id: '2',
    name: 'Visa',
    type: 'asset',
    role: 'ccAsset',
    currentBalance: -3120,
    currencySymbol: 'kr',
    currencyCode: 'SEK',
    virtualBalance: limit,
  );

  testWidgets('credit card shows its limit beside what is owed', (
    tester,
  ) async {
    await pump(tester, card(limit: 25000));
    expect(find.text('Limit'), findsOneWidget);
    expect(find.text('kr 25,000'), findsOneWidget);
  });

  testWidgets('a loan shows no limit even with a virtual balance', (
    tester,
  ) async {
    await pump(
      tester,
      Account(
        id: '1',
        name: 'Student loan',
        type: 'liability',
        role: 'defaultAsset',
        liabilityType: 'loan',
        currentBalance: -98400,
        currencySymbol: 'kr',
        currencyCode: 'SEK',
        virtualBalance: 25000,
      ),
    );
    expect(find.text('Limit'), findsNothing);
  });

  testWidgets('a card paid in full for months shows the streak', (
    tester,
  ) async {
    await pump(tester, card(limit: 25000), paidInFullMonths: 11);
    expect(find.text('Paid in full 11 months in a row'), findsOneWidget);
  });

  testWidgets('no streak note when the card was never paid in full', (
    tester,
  ) async {
    await pump(tester, card(limit: 25000));
    expect(find.textContaining('in a row'), findsNothing);
  });

  testWidgets('shows owed, paid back and progress', (tester) async {
    await pump(tester, _loan());
    expect(find.text('kr 98,400'), findsOneWidget);
    expect(find.text('kr 61,600'), findsOneWidget);
    expect(find.text('38% of kr 160,000 paid back'), findsOneWidget);
    expect(find.text('About 1.5% interest'), findsOneWidget);
  });

  testWidgets('dragging the slider adds an extra and saves time', (
    tester,
  ) async {
    await pump(tester, _loan());
    expect(find.text('+kr 0'), findsOneWidget);
    expect(find.text('0 months'), findsOneWidget);
    await tester.drag(find.byType(Slider), const Offset(300, 0));
    await tester.pump();
    expect(find.text('+kr 0'), findsNothing);
    expect(find.text('0 months'), findsNothing);
  });

  testWidgets('fixed rate inside six months shows chip and payment change', (
    tester,
  ) async {
    await withClock(Clock.fixed(DateTime(2026, 12, 5)), () async {
      await pump(
        tester,
        _loan(),
        fixedRate: FixedRateTerms(endsOn: DateTime(2027, 3, 1), assumedRate: 5),
      );
    });
    expect(find.textContaining('Fixed rate ends'), findsOneWidget);
    expect(find.textContaining('At 5.0% after that'), findsOneWidget);
    expect(find.textContaining('+kr'), findsWidgets);
  });

  testWidgets('fixed rate further out shows the payment but no chip', (
    tester,
  ) async {
    await withClock(Clock.fixed(DateTime(2026, 12, 5)), () async {
      await pump(
        tester,
        _loan(),
        fixedRate: FixedRateTerms(endsOn: DateTime(2028, 3, 1), assumedRate: 5),
      );
    });
    expect(find.textContaining('Fixed rate ends'), findsNothing);
    expect(find.textContaining('At 5.0% after that'), findsOneWidget);
  });

  testWidgets('a lower assumed rate reads as a drop', (tester) async {
    await withClock(Clock.fixed(DateTime(2026, 12, 5)), () async {
      await pump(
        tester,
        _loan(interest: 4),
        fixedRate: FixedRateTerms(endsOn: DateTime(2027, 3, 1), assumedRate: 1),
      );
    });
    expect(find.textContaining('(-kr'), findsOneWidget);
  });

  testWidgets('an ended fixed rate shows nothing', (tester) async {
    await withClock(Clock.fixed(DateTime(2026, 12, 5)), () async {
      await pump(
        tester,
        _loan(),
        fixedRate: FixedRateTerms(
          endsOn: DateTime(2026, 11, 1),
          assumedRate: 5,
        ),
      );
    });
    expect(find.textContaining('after that'), findsNothing);
  });

  testWidgets('no rate explains instead of planning', (tester) async {
    await pump(tester, _loan(interest: null));
    expect(find.byType(Slider), findsNothing);
    expect(
      find.text('Add an interest rate to see a payoff plan.'),
      findsOneWidget,
    );
  });

  testWidgets('credit card has no planner or progress', (tester) async {
    await pump(
      tester,
      Account(
        id: '2',
        name: 'Visa',
        type: 'asset',
        role: 'ccAsset',
        currentBalance: -3120,
        currencySymbol: 'kr',
        currencyCode: 'SEK',
      ),
    );
    expect(find.text('kr 3,120'), findsOneWidget);
    expect(find.byType(Slider), findsNothing);
    expect(find.text('Paid back'), findsNothing);
  });

  testWidgets('reconcile action shows only when a callback is given', (
    tester,
  ) async {
    await pump(tester, _loan());
    expect(find.byTooltip('Reconcile'), findsNothing);
    var reconciled = 0;
    await tester.pumpWidget(
      buildLocalizedTestApp(
        child: SingleChildScrollView(
          child: LiabilityCard(
            account: _loan(),
            format: LocaleFormatting(const Locale('en')),
            onEdit: () {},
            onDelete: () {},
            onOpenTransactions: () {},
            onReconcile: () => reconciled++,
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Reconcile'));
    expect(reconciled, 1);
  });

  testWidgets('edit, delete and transactions actions fire', (tester) async {
    await pump(tester, _loan());
    await tester.tap(find.byTooltip('Edit Account'));
    await tester.tap(find.byTooltip('Delete'));
    await tester.tap(find.text('Transactions'));
    expect([edits, deletes, opens], [1, 1, 1]);
  });
}
