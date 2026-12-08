import 'dart:io';

import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon/widgets/period_selector.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/localized_test_app.dart';

/// A Wednesday in November: this month is November, last month October.
final _clock = Clock.fixed(DateTime(2026, 11, 18));

Future<SharedPreferences> _pump(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
  double width = 390,
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final stored = await SharedPreferences.getInstance();
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(stored)],
      child: buildLocalizedTestApp(
        child: const Center(child: PeriodSelector()),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return stored;
}

IconButton _arrow(WidgetTester tester, String tooltip) => tester.widget(
  find.ancestor(of: find.byTooltip(tooltip), matching: find.byType(IconButton)),
);

Future<void> _loadAppFont() async {
  // Without the app font the picker measures with the test fallback, which is
  // far wider than the real one and would fail a phone-width check for no reason.
  final loader = FontLoader('Atkinson Hyperlegible Next');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    loader.addFont(
      Future.value(
        ByteData.sublistView(
          File('assets/fonts/AtkinsonHyperlegibleNext-$weight.ttf')
              .readAsBytesSync(),
        ),
      ),
    );
  }
  await loader.load();
}

void main() {
  setUpAll(_loadAppFont);

  group('label', () {
    testWidgets('the current month reads as its month and year', (
      tester,
    ) async {
      await withClock(_clock, () async {
        await _pump(tester);
        expect(find.text('November 2026'), findsOneWidget);
      });
    });

    testWidgets('the current week reads as its ISO week number', (
      tester,
    ) async {
      await withClock(_clock, () async {
        await _pump(tester, prefs: {'defaultDashboardPeriod': 'thisWeek'});
        expect(find.text('Week 47, 2026'), findsOneWidget);
      });
    });

    testWidgets('a week that runs into January is named by its own year', (
      tester,
    ) async {
      // Friday 1 January 2027 is in the week of Monday 28 December 2026, which is
      // week 53 of 2026.
      await withClock(Clock.fixed(DateTime(2027, 1, 1)), () async {
        await _pump(tester, prefs: {'defaultDashboardPeriod': 'thisWeek'});
        expect(find.text('Week 53, 2026'), findsOneWidget);
      });
    });

    testWidgets('the current quarter reads as its quarter and year', (
      tester,
    ) async {
      await withClock(_clock, () async {
        await _pump(tester, prefs: {'defaultDashboardPeriod': 'thisQuarter'});
        expect(find.text('Q4 2026'), findsOneWidget);
      });
    });

    testWidgets('the current year reads as the year alone', (tester) async {
      await withClock(_clock, () async {
        await _pump(tester, prefs: {'defaultDashboardPeriod': 'thisYear'});
        expect(find.text('2026'), findsOneWidget);
      });
    });

    testWidgets('a stored last month reads as the month before this one', (
      tester,
    ) async {
      await withClock(_clock, () async {
        await _pump(tester, prefs: {'defaultDashboardPeriod': 'lastMonth'});
        expect(find.text('October 2026'), findsOneWidget);
      });
    });

    testWidgets('a whole week reads as its week number', (tester) async {
      await withClock(_clock, () async {
        await _pump(
          tester,
          prefs: {'periodFrom': '2026-11-09', 'periodTo': '2026-11-15'},
        );
        expect(find.text('Week 46, 2026'), findsOneWidget);
      });
    });

    testWidgets('a whole month reads as its month and year', (tester) async {
      await withClock(_clock, () async {
        await _pump(
          tester,
          prefs: {'periodFrom': '2026-10-01', 'periodTo': '2026-10-31'},
        );
        expect(find.text('October 2026'), findsOneWidget);
      });
    });

    testWidgets('a whole quarter reads as its quarter and year', (
      tester,
    ) async {
      await withClock(_clock, () async {
        await _pump(
          tester,
          prefs: {'periodFrom': '2026-07-01', 'periodTo': '2026-09-30'},
        );
        expect(find.text('Q3 2026'), findsOneWidget);
      });
    });

    testWidgets('a whole year reads as the year alone', (tester) async {
      await withClock(_clock, () async {
        await _pump(
          tester,
          prefs: {'periodFrom': '2025-01-01', 'periodTo': '2025-12-31'},
        );
        expect(find.text('2025'), findsOneWidget);
      });
    });

    testWidgets('any other run of days reads as its dates', (tester) async {
      await withClock(_clock, () async {
        await _pump(
          tester,
          prefs: {'periodFrom': '2026-10-03', 'periodTo': '2026-10-09'},
        );
        expect(find.text('2026-10-03 – 2026-10-09'), findsOneWidget);
      });
    });
  });

  group('pay cycle', () {
    testWidgets('reads as its first and last day', (tester) async {
      await withClock(_clock, () async {
        await _pump(tester, prefs: {'defaultDashboardPeriod': 'payCycle'});
        // 25 October 2026 is a Sunday, so the cycle began on Friday 23rd.
        expect(find.text('Oct 23 – Nov 24'), findsOneWidget);
      });
    });

    testWidgets('the menu offers it, marks it and lands on it', (tester) async {
      await withClock(_clock, () async {
        final prefs = await _pump(tester);
        await tester.tap(find.text('November 2026'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Pay cycle'));
        await tester.pumpAndSettle();

        expect(find.text('Oct 23 – Nov 24'), findsOneWidget);
        expect(prefs.getString('defaultDashboardPeriod'), 'payCycle');

        await tester.tap(find.text('Oct 23 – Nov 24'));
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.widgetWithText(PopupMenuItem<Object>, 'Pay cycle'),
            matching: find.byIcon(LucideIcons.check),
          ),
          findsOneWidget,
        );
      });
    });

    testWidgets('the arrows step one cycle at a time', (tester) async {
      await withClock(_clock, () async {
        await _pump(
          tester,
          prefs: {'defaultDashboardPeriod': 'payCycle', 'paydayDay': 15},
        );
        expect(find.text('Nov 13 – Dec 14'), findsOneWidget);

        await tester.tap(find.byTooltip('Previous period'));
        await tester.pumpAndSettle();
        expect(find.text('Oct 15 – Nov 12'), findsOneWidget);

        await tester.tap(find.byTooltip('Next period'));
        await tester.tap(find.byTooltip('Next period'));
        await tester.pumpAndSettle();
        expect(find.text('Dec 15 – Jan 14'), findsOneWidget);
      });
    });
  });

  group('arrows', () {
    testWidgets('the left arrow steps back a month, and the label follows', (
      tester,
    ) async {
      await withClock(_clock, () async {
        final prefs = await _pump(tester);
        await tester.tap(find.byTooltip('Previous period'));
        await tester.pumpAndSettle();

        expect(find.text('October 2026'), findsOneWidget);
        expect(prefs.getString('periodFrom'), '2026-10-01');
      });
    });

    testWidgets('the right arrow steps forward, back to this month', (
      tester,
    ) async {
      await withClock(_clock, () async {
        await _pump(
          tester,
          prefs: {'periodFrom': '2026-10-01', 'periodTo': '2026-10-31'},
        );
        await tester.tap(find.byTooltip('Next period'));
        await tester.pumpAndSettle();

        expect(find.text('November 2026'), findsOneWidget);
      });
    });

    testWidgets('the week arrows step by a week', (tester) async {
      await withClock(_clock, () async {
        final prefs = await _pump(
          tester,
          prefs: {'defaultDashboardPeriod': 'thisWeek'},
        );
        await tester.tap(find.byTooltip('Previous period'));
        await tester.pumpAndSettle();

        expect(find.text('Week 46, 2026'), findsOneWidget);
        expect(prefs.getString('periodFrom'), '2026-11-09');
        expect(prefs.getString('periodTo'), '2026-11-15');
      });
    });

    testWidgets('the year arrows step by a year', (tester) async {
      await withClock(_clock, () async {
        await _pump(tester, prefs: {'defaultDashboardPeriod': 'thisYear'});
        await tester.tap(find.byTooltip('Previous period'));
        await tester.pumpAndSettle();

        expect(find.text('2025'), findsOneWidget);
      });
    });

    testWidgets('all time has both arrows disabled and does not move', (
      tester,
    ) async {
      await withClock(_clock, () async {
        await _pump(tester, prefs: {'defaultDashboardPeriod': 'all'});

        expect(_arrow(tester, 'Previous period').onPressed, isNull);
        expect(_arrow(tester, 'Next period').onPressed, isNull);
        await tester.tap(find.byTooltip('Previous period'));
        await tester.pumpAndSettle();
        expect(find.text('All Time'), findsOneWidget);
      });
    });
  });

  group('menu', () {
    testWidgets('lists the lengths and marks the one shown', (tester) async {
      await withClock(_clock, () async {
        await _pump(tester);
        await tester.tap(find.text('November 2026'));
        await tester.pumpAndSettle();

        expect(find.text('Week'), findsOneWidget);
        expect(find.text('Quarter'), findsOneWidget);
        expect(find.text('Last 10 years'), findsOneWidget);
        expect(find.text('Pick Dates'), findsOneWidget);
        expect(find.text('Last month'), findsNothing);
        expect(find.text('Last quarter'), findsNothing);
        expect(
          find.descendant(
            of: find.widgetWithText(PopupMenuItem<Object>, 'Month'),
            matching: find.byIcon(LucideIcons.check),
          ),
          findsOneWidget,
        );
      });
    });

    testWidgets('choosing a length lands on the current one', (tester) async {
      await withClock(_clock, () async {
        final prefs = await _pump(
          tester,
          prefs: {'periodFrom': '2026-10-01', 'periodTo': '2026-10-31'},
        );
        await tester.tap(find.text('October 2026'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Quarter'));
        await tester.pumpAndSettle();

        expect(find.text('Q4 2026'), findsOneWidget);
        expect(prefs.getString('defaultDashboardPeriod'), 'thisQuarter');
        expect(prefs.containsKey('periodFrom'), isFalse);
      });
    });

    testWidgets('a whole month stepped back is still marked as a month', (
      tester,
    ) async {
      await withClock(_clock, () async {
        await _pump(
          tester,
          prefs: {'periodFrom': '2026-10-01', 'periodTo': '2026-10-31'},
        );
        await tester.tap(find.text('October 2026'));
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.widgetWithText(PopupMenuItem<Object>, 'Month'),
            matching: find.byIcon(LucideIcons.check),
          ),
          findsOneWidget,
        );
      });
    });

    testWidgets('a run of days picked by hand is marked as Pick Dates', (
      tester,
    ) async {
      await withClock(_clock, () async {
        await _pump(
          tester,
          prefs: {'periodFrom': '2026-10-03', 'periodTo': '2026-10-09'},
        );
        await tester.tap(find.text('2026-10-03 – 2026-10-09'));
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.widgetWithText(PopupMenuItem<Object>, 'Pick Dates'),
            matching: find.byIcon(LucideIcons.check),
          ),
          findsOneWidget,
        );
      });
    });

    testWidgets('cancelling the date picker keeps the period shown', (
      tester,
    ) async {
      await withClock(_clock, () async {
        await _pump(tester, width: 800);
        await tester.tap(find.text('November 2026'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Pick Dates'));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(CloseButton));
        await tester.pumpAndSettle();

        expect(find.text('November 2026'), findsOneWidget);
      });
    });

    testWidgets('picking dates selects that range', (tester) async {
      await withClock(_clock, () async {
        final prefs = await _pump(tester, width: 800);
        await tester.tap(find.text('November 2026'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Pick Dates'));
        await tester.pumpAndSettle();
        // The picker lists three months; the first of each number is November.
        await tester.tap(find.text('2').first);
        await tester.tap(find.text('10').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();

        expect(find.text('2026-11-02 – 2026-11-10'), findsOneWidget);
        expect(prefs.getString('periodFrom'), '2026-11-02');
        expect(prefs.getString('periodTo'), '2026-11-10');
      });
    });

    testWidgets('the date picker fits a phone and picks a range', (
      tester,
    ) async {
      await withClock(_clock, () async {
        final prefs = await _pump(tester);
        await tester.tap(find.text('November 2026'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Pick Dates'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('2').first);
        await tester.tap(find.text('10').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();

        expect(prefs.getString('periodTo'), '2026-11-10');
      });
    });

    testWidgets('picking dates from all time opens the picker anyway', (
      tester,
    ) async {
      await withClock(_clock, () async {
        await _pump(
          tester,
          prefs: {'defaultDashboardPeriod': 'all'},
          width: 800,
        );
        await tester.tap(find.text('All Time'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Pick Dates'));
        await tester.pumpAndSettle();

        expect(find.byType(CloseButton), findsOneWidget);
      });
    });
  });
}
