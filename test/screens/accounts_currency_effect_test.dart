import 'package:fireraccoon/providers/currency_effect_provider.dart';
import 'package:fireraccoon/screens/accounts_screen.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/mock_firefly_service.dart';
import '../helpers/screen_test_app.dart';

final _revolut = Account(
  id: 'r',
  name: 'Revolut',
  type: 'asset',
  role: 'defaultAsset',
  currentBalance: 850,
  currencySymbol: '€',
  currencyCode: 'EUR',
);

const _sek = FireflyCurrency(
  id: '1',
  code: 'SEK',
  name: 'Swedish krona',
  symbol: 'kr',
);
const _eur = FireflyCurrency(id: '2', code: 'EUR', name: 'Euro', symbol: '€');

Future<void> _open(WidgetTester tester, CurrencyEffectResult? result) async {
  configureLargeScreen(tester);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    await buildScreenTestApp(
      child: const AccountsScreen(),
      initialLocation: '/accounts?account=Revolut',
      fireflyService: FakeFireflyService(
        primaryCurrency: _sek,
        currencies: const [_sek, _eur],
        accounts: [_revolut],
      ),
      extraOverrides: [
        currencyEffectProvider.overrideWith((ref, key) async => result),
      ],
    ),
  );
  await tester.pumpAndSettle();
}

CurrencyEffectResult _result(CurrencyEffect? effect) => CurrencyEffectResult(
  effect: effect,
  accountCurrencyCode: 'EUR',
  primaryCurrencyCode: 'SEK',
);

void main() {
  testWidgets('shows the split bar and the sentence for a falling euro', (
    tester,
  ) async {
    await _open(
      tester,
      _result(
        const CurrencyEffect(
          totalChange: -500,
          moved: -200,
          rateEffect: -300,
          startRate: 11,
          endRate: 10.77,
        ),
      ),
    );

    expect(find.text('Currency effect'), findsOneWidget);
    expect(
      find.text('Spent kr 200.00 · Exchange rate -kr 300.00'),
      findsOneWidget,
    );
    expect(
      find.text('The Euro fell 2.1% against the Swedish krona this period.'),
      findsOneWidget,
    );
  });

  testWidgets('money coming in reads as received, a flat rate as steady', (
    tester,
  ) async {
    await _open(
      tester,
      _result(
        const CurrencyEffect(
          totalChange: 800,
          moved: 100,
          rateEffect: 700,
          startRate: 10,
          endRate: 10.0001,
        ),
      ),
    );

    expect(
      find.text('Received kr 100.00 · Exchange rate +kr 700.00'),
      findsOneWidget,
    );
    expect(
      find.text('The Euro held steady against the Swedish krona this period.'),
      findsOneWidget,
    );
  });

  testWidgets('a rising rate reads as rose', (tester) async {
    await _open(
      tester,
      _result(
        const CurrencyEffect(
          totalChange: 0,
          moved: 0,
          rateEffect: 0,
          startRate: 10,
          endRate: 10.5,
        ),
      ),
    );

    expect(
      find.text('The Euro rose 5.0% against the Swedish krona this period.'),
      findsOneWidget,
    );
  });

  testWidgets('without rates it says why the split is hidden', (tester) async {
    await _open(tester, _result(null));

    expect(find.byKey(const ValueKey('currency-effect')), findsNothing);
    expect(
      find.text(
        'No exchange rates for this period, so the currency effect is hidden.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('an account in the primary currency shows nothing', (
    tester,
  ) async {
    await _open(tester, null);

    expect(find.byKey(const ValueKey('currency-effect')), findsNothing);
    expect(
      find.byKey(const ValueKey('currency-effect-unavailable')),
      findsNothing,
    );
  });
}
