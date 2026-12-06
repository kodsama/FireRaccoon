import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fireraccoon/models/account.dart';
import 'package:fireraccoon/theme/app_colors.dart';
import 'package:fireraccoon/theme/app_theme.dart';
import 'package:fireraccoon/widgets/everyday_balance_hero.dart';

Account _asset(String id, String role, {double balance = 0}) => Account(
  id: id,
  name: 'Account $id',
  type: 'asset',
  role: role,
  currentBalance: balance,
  currencySymbol: '€',
  currencyCode: 'EUR',
);

Future<void> _pump(
  WidgetTester tester, {
  required double width,
  required EverydayBalanceHero hero,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.buildTheme(
        false,
        AppAccent.fromType(AccentColorType.green),
      ),
      home: Scaffold(
        body: SizedBox(width: width, child: hero),
      ),
    ),
  );
}

EverydayBalanceHero _hero({required bool compact, VoidCallback? onTap}) =>
    EverydayBalanceHero(
      title: 'Everyday account',
      balance: '€2,500',
      compact: compact,
      savingsLine: '€800 saved in the jar',
      safeLine: '€41 a day is safe to spend until 23 Dec',
      onTap: onTap ?? () {},
      tooltip: 'Everyday account',
    );

void main() {
  group('everydayAccountOf', () {
    test('picks the first default asset account, skipping savings', () {
      final picked = everydayAccountOf([
        _asset('1', 'savingAsset'),
        _asset('2', 'defaultAsset', balance: 10),
        _asset('3', 'defaultAsset', balance: 20),
      ]);

      expect(picked?.id, '2');
    });

    test('is null when no account is a default asset', () {
      expect(everydayAccountOf([_asset('1', 'savingAsset')]), isNull);
      expect(everydayAccountOf(const []), isNull);
    });
  });

  testWidgets('desktop shows the savings line and not the safe line', (
    tester,
  ) async {
    await _pump(tester, width: 300, hero: _hero(compact: false));

    expect(find.text('€2,500'), findsOneWidget);
    expect(find.text('€800 saved in the jar'), findsOneWidget);
    expect(find.text('€41 a day is safe to spend until 23 Dec'), findsNothing);
  });

  testWidgets('phone shows the safe line and not the savings line', (
    tester,
  ) async {
    await _pump(tester, width: 300, hero: _hero(compact: true));

    expect(find.text('€2,500'), findsOneWidget);
    expect(
      find.text('€41 a day is safe to spend until 23 Dec'),
      findsOneWidget,
    );
    expect(find.text('€800 saved in the jar'), findsNothing);
  });

  testWidgets('tapping the card runs its action', (tester) async {
    var taps = 0;
    await _pump(
      tester,
      width: 300,
      hero: _hero(compact: false, onTap: () => taps++),
    );

    await tester.tap(find.byType(InkWell));

    expect(taps, 1);
  });
}
