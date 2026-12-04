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
    testWidgets('a preset reads as its name', (tester) async {
      await withClock(_clock, () async {
        await _pump(tester);
        expect(find.text('This month'), findsOneWidget);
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

        expect(find.text('This month'), findsOneWidget);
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
    testWidgets('lists the periods and marks the one shown', (tester) async {
      await withClock(_clock, () async {
        await _pump(tester);
        await tester.tap(find.text('This month'));
        await tester.pumpAndSettle();

        expect(find.text('Last quarter'), findsOneWidget);
        expect(find.text('Last 10 years'), findsOneWidget);
        expect(find.text('Pick Dates'), findsOneWidget);
        expect(find.byIcon(LucideIcons.check), findsOneWidget);
      });
    });

    testWidgets('choosing a period selects it and keeps it for next time', (
      tester,
    ) async {
      await withClock(_clock, () async {
        final prefs = await _pump(tester);
        await tester.tap(find.text('This month'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Last quarter'));
        await tester.pumpAndSettle();

        expect(find.text('Last quarter'), findsOneWidget);
        expect(prefs.getString('defaultDashboardPeriod'), 'lastQuarter');
      });
    });

    testWidgets('a whole month in the menu is not marked as a preset', (
      tester,
    ) async {
      await withClock(_clock, () async {
        await _pump(
          tester,
          prefs: {'periodFrom': '2026-10-01', 'periodTo': '2026-10-31'},
        );
        await tester.tap(find.text('October 2026'));
        await tester.pumpAndSettle();

        // Only Pick Dates is marked: a custom range is not one of the presets.
        expect(find.byIcon(LucideIcons.check), findsOneWidget);
      });
    });

    testWidgets('cancelling the date picker keeps the period shown', (
      tester,
    ) async {
      await withClock(_clock, () async {
        await _pump(tester, width: 800);
        await tester.tap(find.text('This month'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Pick Dates'));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(CloseButton));
        await tester.pumpAndSettle();

        expect(find.text('This month'), findsOneWidget);
      });
    });

    testWidgets('picking dates selects that range', (tester) async {
      await withClock(_clock, () async {
        final prefs = await _pump(tester, width: 800);
        await tester.tap(find.text('This month'));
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
        await tester.tap(find.text('This month'));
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
