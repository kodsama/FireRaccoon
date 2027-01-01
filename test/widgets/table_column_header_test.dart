import 'package:fireraccoon/providers/column_config_provider.dart';
import 'package:fireraccoon/providers/tight_rows_columns_provider.dart';
import 'package:fireraccoon/widgets/account_list_panel.dart';
import 'package:fireraccoon/widgets/table_column_header.dart';
import 'package:fireraccoon/widgets/transaction_entity_card.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/screen_test_app.dart';

void main() {
  Future<ProviderContainer> pump(WidgetTester tester, Widget header) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(await buildScreenTestApp(child: header));
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byWidget(header)));
  }

  Finder header(Object column) => find.byWidgetPredicate(
    (widget) => widget is TableColumnHeader && widget.column == column,
  );

  Future<void> drag(WidgetTester tester, Object from, Object onto) async {
    final gesture = await tester.startGesture(
      tester.getCenter(
        find.descendant(of: header(from), matching: find.byType(Icon)).first,
      ),
    );
    await gesture.moveBy(const Offset(30, 0));
    await tester.pump();
    await gesture.moveTo(tester.getCenter(header(onto)));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
  }

  testWidgets('dragging moves the column dragged when others are hidden', (
    tester,
  ) async {
    final container = await pump(tester, const TightRowsHeaderRow());
    final shown = container.read(tightRowsColumnsProvider.notifier);
    for (final column in TightRowColumn.values) {
      final wanted = {
        TightRowColumn.payee,
        TightRowColumn.description,
        TightRowColumn.amount,
      }.contains(column);
      if (container.read(tightRowsColumnsProvider).contains(column) != wanted) {
        shown.toggleColumn(column);
      }
    }
    await tester.pumpAndSettle();

    List<TightRowColumn> visible() => [
      for (final column
          in container.read(transactionColumnConfigProvider).order)
        if (container.read(tightRowsColumnsProvider).contains(column)) column,
    ];
    expect(visible(), [
      TightRowColumn.payee,
      TightRowColumn.description,
      TightRowColumn.amount,
    ]);

    await drag(tester, TightRowColumn.payee, TightRowColumn.amount);
    expect(visible(), [
      TightRowColumn.description,
      TightRowColumn.amount,
      TightRowColumn.payee,
    ]);

    await drag(tester, TightRowColumn.payee, TightRowColumn.description);
    expect(visible().first, TightRowColumn.payee);
  });

  testWidgets('the keyboard moves and resizes an account column', (
    tester,
  ) async {
    final container = await pump(tester, const AccountTightRowsHeaderRow());
    AccountColumnConfig config() => container.read(accountColumnConfigProvider);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(config().order.take(2), [AccountColumn.role, AccountColumn.account]);

    // Focus goes with the column, so a second press moves the same one.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(config().order.indexOf(AccountColumn.account), 2);
    for (var i = 0; i < 3; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
    }
    expect(config().order.first, AccountColumn.account);

    final width = config().widths[AccountColumn.account]!;
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
    expect(
      config().widths[AccountColumn.account],
      width + TableColumnHeader.keyboardStep,
    );
  });

  testWidgets('a screen reader is offered only the moves there are', (
    tester,
  ) async {
    await pump(tester, const AccountTightRowsHeaderRow());

    List<String?> actions(AccountColumn column) => [
      for (final action
          in tester
              .widget<Semantics>(
                find
                    .descendant(
                      of: header(column),
                      matching: find.byWidgetPredicate(
                        (w) =>
                            w is Semantics &&
                            w.properties.customSemanticsActions != null,
                      ),
                    )
                    .first,
              )
              .properties
              .customSemanticsActions!
              .keys)
        action.label,
    ];

    expect(actions(AccountColumn.account), [
      'Move right',
      'Make wider',
      'Make narrower',
    ]);
    expect(actions(AccountColumn.endOfMonth).first, 'Move left');
    expect(actions(AccountColumn.endOfMonth), isNot(contains('Move right')));
  });
}
