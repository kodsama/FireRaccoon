import 'package:fireraccoon/utils/locale_formatting.dart';
import 'package:fireraccoon/widgets/subscription_summary.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/screen_test_app.dart';

Bill bill(
  String name,
  double amount,
  DateTime date, {
  BillRepeatFrequency freq = BillRepeatFrequency.monthly,
  int skip = 0,
  bool active = true,
  DateTime? endDate,
  String code = 'EUR',
}) => Bill(
  id: name,
  name: name,
  amountMin: amount,
  amountMax: amount,
  amountAvg: amount,
  currencyCode: code,
  currencySymbol: '€',
  date: date,
  endDate: endDate,
  repeatFrequency: freq,
  skip: skip,
  active: active,
);

void main() {
  group('schedule maths', () {
    test('monthly equivalent spreads each cycle', () {
      final d = DateTime(2026, 1, 1);
      expect(monthlyEquivalent(bill('a', 120, d)), 120);
      expect(
        monthlyEquivalent(bill('a', 120, d, freq: BillRepeatFrequency.yearly)),
        10,
      );
      expect(
        monthlyEquivalent(
          bill('a', 60, d, freq: BillRepeatFrequency.quarterly),
        ),
        20,
      );
      expect(monthlyEquivalent(bill('a', 120, d, skip: 1)), 60);
      expect(
        monthlyEquivalent(bill('a', 12, d, freq: BillRepeatFrequency.weekly)),
        closeTo(52, 1e-9),
      );
    });

    test('monthly bill clamps to the end of a short month', () {
      final b = bill('a', 5, DateTime(2026, 1, 31));
      expect(paymentDaysIn(b, 2026, 2), [28]);
    });

    test('quarterly bill is due only every third month', () {
      final b = bill(
        'a',
        5,
        DateTime(2026, 1, 10),
        freq: BillRepeatFrequency.quarterly,
      );
      expect(paymentDaysIn(b, 2026, 4), [10]);
      expect(paymentDaysIn(b, 2026, 5), isEmpty);
      expect(paymentDaysIn(b, 2025, 10), isEmpty);
    });

    test('weekly bill lists every week of the month', () {
      final b = bill(
        'a',
        5,
        DateTime(2026, 11, 2),
        freq: BillRepeatFrequency.weekly,
      );
      expect(paymentDaysIn(b, 2026, 12), [7, 14, 21, 28]);
    });

    test('end date stops payments', () {
      final b = bill(
        'a',
        5,
        DateTime(2026, 1, 15),
        endDate: DateTime(2026, 3, 1),
      );
      expect(paymentDaysIn(b, 2026, 3), isEmpty);
      expect(paymentDaysIn(b, 2026, 2), [15]);
    });

    test(
      'next payment picks the earliest across bills and rolls the month',
      () {
        final a = bill('Late', 5, DateTime(2026, 1, 20));
        final b = bill('Early', 5, DateTime(2026, 1, 5));
        final next = nextPayment([a, b], DateTime(2026, 12, 10));
        expect(next!.bill.name, 'Late');
        expect(next.date, DateTime(2026, 12, 20));
        final rolled = nextPayment([b], DateTime(2026, 12, 10));
        expect(rolled!.date, DateTime(2027, 1, 5));
      },
    );

    test('next payment is null when every bill has ended', () {
      final b = bill(
        'a',
        5,
        DateTime(2020, 1, 1),
        endDate: DateTime(2021, 1, 1),
      );
      expect(nextPayment([b], DateTime(2026, 12, 10)), isNull);
    });
  });

  group('SubscriptionSummary', () {
    Future<void> pump(
      WidgetTester tester,
      Size size,
      List<Bill> bills, {
      PrimaryRates? rates,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        await buildScreenTestApp(
          child: Scaffold(
            body: SingleChildScrollView(
              child: SubscriptionSummary(
                bills: bills,
                rates: rates,
                format: LocaleFormatting(const Locale('en')),
                now: DateTime(2026, 12, 4),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    final bills = [
      bill('Rent', 1200, DateTime(2026, 1, 1)),
      bill(
        'Cloud',
        120,
        DateTime(2026, 1, 15),
        freq: BillRepeatFrequency.yearly,
      ),
      bill('Old', 99, DateTime(2026, 1, 9), active: false),
    ];

    testWidgets('shows totals, next payment and due days on desktop', (
      tester,
    ) async {
      await pump(tester, const Size(1440, 1000), bills);
      expect(find.text('Every month'), findsOneWidget);
      expect(find.text('Every year'), findsOneWidget);
      expect(find.text('2 subscriptions'), findsOneWidget);
      expect(find.textContaining('1,210'), findsOneWidget);
      expect(find.textContaining('14,520'), findsOneWidget);
      expect(find.text('Rent'), findsOneWidget);
      expect(find.text('December, day by day'), findsOneWidget);
      // Rent on the 1st; the yearly bill is due in January, so one dot only.
      expect(find.byKey(const ValueKey('subs-dot-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('subs-dot-15')), findsNothing);
    });

    testWidgets('adds up two currencies in the primary one', (tester) async {
      await pump(
        tester,
        const Size(1440, 1000),
        [
          bill('Rent', 1200, DateTime(2026, 1, 1)),
          bill('Gym', 300, DateTime(2026, 1, 5), code: 'SEK'),
          bill('Visa', 90000, DateTime(2026, 1, 5), code: 'VND'),
        ],
        rates: PrimaryRates(
          const FireflyCurrency(
            id: '1',
            code: 'EUR',
            name: 'Euro',
            symbol: '€',
          ),
          lookedUp: const {'SEK': 0.1},
        ),
      );
      expect(find.textContaining('1,230'), findsOneWidget);
    });

    testWidgets('lays out without overflow on a phone', (tester) async {
      await pump(tester, const Size(390, 844), bills);
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('subs-dot-1')), findsOneWidget);
    });

    testWidgets('renders nothing without active subscriptions', (tester) async {
      await pump(tester, const Size(1440, 1000), [
        bill('Old', 9, DateTime(2026, 1, 9), active: false),
      ]);
      expect(find.text('Every month'), findsNothing);
    });
  });
}
