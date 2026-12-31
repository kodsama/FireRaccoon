import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fireraccoon/providers/undo_history_provider.dart';
import 'package:go_router/go_router.dart';
import 'package:fireraccoon/screens/piggy_banks_screen.dart';
import 'package:fireraccoon/widgets/jar_card.dart';

import '../helpers/dialog_test_helpers.dart';
import '../helpers/mock_firefly_service.dart';
import '../helpers/screen_test_app.dart';
import '../helpers/test_data.dart';
import '../helpers/ui_test_data.dart';

class _MemoryStore implements UndoHistoryStore {
  @override
  Future<void> setAside() async {}

  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String contents) async => value = contents;
}

class _Recording extends FakeFireflyService {
  final updates = <PiggyBankInput>[];

  _Recording(List<PiggyBank> banks)
    : super(
        accounts: dialogAccounts,
        transactions: sampleTransactions,
        budgets: sampleBudgets,
        bills: sampleBills,
        piggyBanks: banks,
        categories: dialogCategories,
        tags: dialogTags,
        currencies: const [sampleCurrency],
        primaryCurrency: sampleCurrency,
        currentUser: sampleUser,
      );

  @override
  Future<PiggyBank> updatePiggyBank(String id, PiggyBankInput input) {
    updates.add(input);
    return super.updatePiggyBank(id, input);
  }
}

PiggyBank _bank({double current = 1200, String id = 'p'}) => PiggyBank(
  id: id,
  name: 'Jar $id',
  targetAmount: 5000,
  currentAmount: current,
  currencyCode: 'EUR',
  currencySymbol: '€',
  startDate: DateTime(2026, 1, 1),
  accounts: [
    PiggyBankAccountLink(accountId: '1', name: 'Checking', currentAmount: 800),
    PiggyBankAccountLink(accountId: '2', name: 'Savings', currentAmount: 400),
  ],
);

Future<void> _pump(
  WidgetTester tester,
  Size size, {
  FakeFireflyService? service,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  final fake =
      service ??
      buildDialogFireflyService(
        piggyBanks: [samplePiggyBank, samplePiggyBank, samplePiggyBank],
      );
  await tester.pumpWidget(
    await buildScreenTestApp(
      child: const PiggyBanksScreen(),
      initialLocation: '/piggy-banks',
      extraRoutes: [
        GoRoute(
          path: '/piggy-banks',
          builder: (context, state) => const PiggyBanksScreen(),
        ),
      ],
      fireflyService: fake,
      extraOverrides: [
        undoHistoryStoreProvider.overrideWithValue(_MemoryStore()),
      ],
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(allowDialogLayoutOverflow);

  testWidgets('jars sit in several columns on desktop', (tester) async {
    await _pump(tester, const Size(1440, 1000));

    final cards = find.byType(JarCard);
    expect(cards, findsNWidgets(3));
    final first = tester.getTopLeft(cards.at(0));
    final second = tester.getTopLeft(cards.at(1));
    expect(second.dy, first.dy);
    expect(second.dx, greaterThan(first.dx));
  });

  testWidgets('jars stack in one column on a phone', (tester) async {
    await _pump(tester, const Size(390, 1800));

    final cards = find.byType(JarCard);
    final first = tester.getTopLeft(cards.at(0));
    final second = tester.getTopLeft(cards.at(1));
    expect(second.dx, first.dx);
    expect(second.dy, greaterThan(first.dy));
  });

  testWidgets('jar shows percent, amounts and target date', (tester) async {
    await _pump(tester, const Size(1440, 1000));

    expect(find.text('24%'), findsWidgets);
    expect(find.textContaining('Target date'), findsWidgets);
  });

  testWidgets('summary row totals the jars', (tester) async {
    await _pump(tester, const Size(1440, 1000));

    expect(find.textContaining('in 3 jars'), findsOneWidget);
    expect(find.textContaining('3,600.00'), findsOneWidget);
  });

  testWidgets('a jar at its target shows the full chip', (tester) async {
    await _pump(
      tester,
      const Size(1440, 1000),
      service: _Recording([_bank(current: 5000)]),
    );

    expect(find.text('Full'), findsOneWidget);
    expect(find.textContaining('Target date'), findsNothing);
  });

  testWidgets('add money sends the new amount on the first account', (
    tester,
  ) async {
    final service = _Recording([_bank()]);
    await _pump(tester, const Size(1440, 1000), service: service);

    await tester.tap(find.text('Add money'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '50');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(service.updates, hasLength(1));
    expect(service.updates.single.currentAmounts, {'1': 850.0, '2': 400.0});
    expect(find.text('Jar updated.'), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(PiggyBanksScreen)),
    );
    final entry = container.read(undoHistoryProvider).entries.last;
    expect(entry.type, UndoActionType.piggyBankUpdate);
    expect(entry.undoPayload['currentAmounts'], {'1': 800.0, '2': 400.0});
    expect(entry.redoPayload['currentAmounts'], {'1': 850.0, '2': 400.0});

    await container.read(undoHistoryProvider.notifier).undo();
    expect(service.updates.last.currentAmounts, {'1': 800.0, '2': 400.0});
  });

  testWidgets('take some out refuses more than is saved', (tester) async {
    final service = _Recording([_bank()]);
    await _pump(tester, const Size(1440, 1000), service: service);

    await tester.tap(find.text('Take some out'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '9999');
    await tester.pump();
    await tester.tap(find.text('Save'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(service.updates, isEmpty);
  });

  test('amounts after a withdrawal drain accounts in order', () {
    expect(jarAmountsAfter(_bank(), -900), {'1': 0.0, '2': 300.0});
    expect(jarAmountsAfter(_bank(), 100), {'1': 900.0, '2': 400.0});
  });

  test('totals group by currency', () {
    final totals = jarTotals([_bank(), _bank(id: 'q')]);
    expect(totals['EUR']!.saved, 2400);
    expect(totals['EUR']!.target, 10000);
  });
}
