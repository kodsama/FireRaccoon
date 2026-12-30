import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/providers/view_mode_provider.dart';
import 'package:fireraccoon/screens/payees_screen.dart';
import 'package:fireraccoon/widgets/payee_monthly_bars.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/mock_firefly_service.dart';
import '../helpers/screen_test_app.dart';
import '../helpers/test_data.dart';
import '../helpers/ui_test_data.dart';

class _RemovingService extends FakeFireflyService {
  _RemovingService(List<Account> accounts)
    : super(
        accounts: accounts,
        transactions: sampleTransactions,
        budgets: sampleBudgets,
        bills: sampleBills,
        categories: dialogCategories,
        tags: dialogTags,
        currencies: const [sampleCurrency],
        primaryCurrency: sampleCurrency,
        currentUser: sampleUser,
      );

  @override
  Future<void> deleteAccount(String accountId) async {
    accounts.removeWhere((a) => a.id == accountId);
  }
}

Future<Widget> _app(FakeFireflyService service, {ViewMode? mode}) {
  return buildScreenTestApp(
    child: const PayeesScreen(),
    initialLocation: '/payees',
    extraRoutes: [
      GoRoute(
        path: '/payees',
        builder: (context, state) => const PayeesScreen(),
      ),
    ],
    fireflyService: service,
    viewMode: mode ?? ViewMode.standard,
  );
}

void main() {
  for (final mode in [ViewMode.compact, ViewMode.tight]) {
    testWidgets('PayeesScreen in ${mode.name} mode lists rows with actions', (
      tester,
    ) async {
      configureLargeScreen(tester);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        await _app(buildDialogFireflyService(), mode: mode),
      );
      await tester.pumpAndSettle();

      expect(find.text('Store'), findsOneWidget);
      expect(find.text('Usually filed under'), findsNothing);
      expect(find.byTooltip('Link / Auto-Assign...'), findsOneWidget);
      expect(
        find.byType(ListView),
        mode == ViewMode.compact ? findsOneWidget : findsNothing,
      );
    });
  }

  testWidgets('PayeesScreen sheet closes after the payee is deleted', (
    tester,
  ) async {
    // The shared confirmation dialog overflows at 390 under the test font.
    tester.view.physicalSize = const Size(520, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    final service = _RemovingService([checkingAccount, storePayee]);
    await tester.pumpWidget(await _app(service));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Store'));
    await tester.pumpAndSettle();
    expect(find.text('See transactions'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    expect(find.textContaining('also deletes every transaction'), findsOne);
    String? word;
    for (final r in tester.widgetList<RichText>(find.byType(RichText))) {
      r.text.visitChildren((span) {
        if (span is TextSpan && span.style?.fontWeight == FontWeight.w800) {
          word = span.text;
        }
        return true;
      });
    }
    await tester.enterText(find.byType(TextField).last, word!);
    await tester.pumpAndSettle();
    final read = service.getTransactionsCalls;
    await tester.tap(find.text('Delete Payee').last);
    await tester.pumpAndSettle();
    // Its transactions went with it, so the lists are read again.
    expect(service.getTransactionsCalls, greaterThan(read));

    expect(find.text('See transactions'), findsNothing);
    expect(find.text('Store'), findsNothing);
  });

  testWidgets('PayeesScreen sheet shows a payee edited behind it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    final accounts = [checkingAccount, storePayee];
    await tester.pumpWidget(await _app(_RemovingService(accounts)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Store'));
    await tester.pumpAndSettle();

    accounts[1] = storePayee.copyWith(name: 'Corner Shop');
    ProviderScope.containerOf(tester.element(find.byType(PayeesScreen)))
        .invalidate(payeesProvider);
    await tester.pumpAndSettle();

    expect(find.text('Corner Shop'), findsWidgets);
    expect(find.text('See transactions'), findsOneWidget);
  });

  testWidgets('PayeeMonthlyBars scales bars to the peak and labels months', (
    tester,
  ) async {
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: PayeeMonthlyBars(
          monthly: [for (var i = 0; i < 12; i++) i == 11 ? 100.0 : 50.0],
          now: DateTime(2026, 12, 4),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getSize(find.byKey(const ValueKey('payee-bar-11'))).height,
      110,
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('payee-bar-0'))).height,
      55,
    );
    expect(find.text('D'), findsOneWidget);
  });
}
