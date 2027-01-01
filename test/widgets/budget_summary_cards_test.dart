import 'package:fireraccoon/utils/budget_summary.dart';
import 'package:fireraccoon/utils/locale_formatting.dart';
import 'package:fireraccoon/widgets/budget_summary_cards.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/localized_test_app.dart';

const _tickKey = ValueKey('budget-pace-tick');

BudgetSummary _summary({
  required DateRangeBounds range,
  required DateTime now,
}) => summarizeBudgets(
  metrics: [(BudgetPeriodMetrics(spent: 100, periodLimit: 300), 1)],
  range: range,
  now: now,
);

void main() {
  Future<void> pump(WidgetTester tester, BudgetSummary summary) async {
    await tester.pumpWidget(
      buildLocalizedTestApp(
        child: Center(
          child: SizedBox(
            width: 800,
            child: BudgetSummaryCards(
              summary: summary,
              periodLabel: 'December 2026',
              currencySymbol: 'kr',
              format: LocaleFormatting(const Locale('en')),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('the pace tick shows while the period is running', (
    tester,
  ) async {
    await pump(
      tester,
      _summary(
        range: DateRangeBounds(
          start: DateTime(2026, 12, 1),
          end: DateTime(2027, 1, 1),
        ),
        now: DateTime(2026, 12, 16, 12),
      ),
    );

    expect(find.byKey(_tickKey), findsOneWidget);
  });

  testWidgets('the pace tick hides once the period is over', (tester) async {
    await pump(
      tester,
      _summary(
        range: DateRangeBounds(
          start: DateTime(2026, 11, 1),
          end: DateTime(2026, 12, 1),
        ),
        now: DateTime(2026, 12, 16, 12),
      ),
    );

    expect(find.byKey(_tickKey), findsNothing);
    expect(find.textContaining('Used so far'), findsOneWidget);
  });
}
