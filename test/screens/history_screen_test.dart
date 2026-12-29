// The save-dialog seam lives in file_selector's platform interface, which
// comes in transitively with file_selector itself.
// ignore: depend_on_referenced_packages
import 'package:file_selector_platform_interface/file_selector_platform_interface.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:fireraccoon/providers/undo_history_provider.dart';
import 'package:fireraccoon/router/history_route.dart';
import 'package:fireraccoon/screens/history_screen.dart';

import 'package:fireraccoon/providers/view_mode_provider.dart';

import 'package:fireraccoon/widgets/history_entry_details.dart';

import '../helpers/fake_save_dialog.dart';
import '../helpers/localized_test_app.dart';
import '../helpers/screen_test_app.dart';

void main() {
  testWidgets('tight rows reach the history too', (tester) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const HistoryScreen(),
        initialLocation: HistoryRoute.location(),
        viewMode: ViewMode.tight,
        extraRoutes: [
          GoRoute(
            path: HistoryRoute.path,
            builder: (context, state) => const HistoryScreen(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(HistoryScreen)),
    );
    container
        .read(undoHistoryProvider.notifier)
        .record(
          title: 'Subscription created',
          details: 'Created subscription "Rent"',
          type: UndoActionType.billCreate,
          undoPayload: const {'billId': '1'},
          redoPayload: const {'name': 'Rent'},
        );
    await tester.pumpAndSettle();

    // The mode is chosen once in the header, so a list that ignored it was
    // the odd one out rather than a list with nothing to say.
    final row = find.ancestor(
      of: find.text('Created subscription "Rent"'),
      matching: find.byType(Row),
    );
    expect(row, findsWidgets);
    expect(
      tester.getTopLeft(find.text('Created subscription "Rent"')).dy,
      closeTo(tester.getTopLeft(find.text('Subscription created')).dy, 1),
    );
  });

  testWidgets('an entry opens on what it changed, and can be taken back', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const HistoryScreen(),
        initialLocation: HistoryRoute.location(),
        extraRoutes: [
          GoRoute(
            path: HistoryRoute.path,
            builder: (context, state) => const HistoryScreen(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(HistoryScreen)),
    );
    final notifier = container.read(undoHistoryProvider.notifier);
    notifier.record(
      title: 'Theme changed',
      details: 'Switched to light',
      type: UndoActionType.themeMode,
      undoPayload: const {'mode': 'dark'},
      redoPayload: const {'mode': 'light'},
    );
    notifier.record(
      title: 'Theme changed',
      details: 'Switched the accent',
      type: UndoActionType.themeAccent,
      undoPayload: const {'accent': 'blue'},
      redoPayload: const {'accent': 'lime'},
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Switched to light'));
    await tester.pumpAndSettle();

    // Both sides of the change are stored, so the difference between them is
    // exact rather than reconstructed.
    expect(find.text('What changed'), findsOneWidget);
    expect(find.text('Mode'), findsOneWidget);
    expect(find.text('dark  →  light'), findsOneWidget);

    await tester.tap(find.text('Revert this change'));
    await tester.pumpAndSettle();

    // The one after it is left alone: reaching an old change through undo
    // would have taken that one with it.
    final history = container.read(undoHistoryProvider);
    expect(
      history.entries.map((entry) => entry.details),
      containsAllInOrder([
        'Switched to light',
        'Switched the accent',
        'Reverted: Switched to light',
      ]),
    );
    // Undoing the revert does it again, so the taking-back is itself a change.
    expect(history.entries.last.undoPayload, const {'mode': 'light'});
    expect(history.entries.last.redoPayload, const {'mode': 'dark'});
  });

  testWidgets('HistoryScreen shows undo entries and supports undo', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const HistoryScreen(),
        initialLocation: HistoryRoute.location(),
        extraRoutes: [
          GoRoute(
            path: HistoryRoute.path,
            builder: (context, state) => const HistoryScreen(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(HistoryScreen)),
    );
    container
        .read(undoHistoryProvider.notifier)
        .record(
          title: 'Subscription created',
          details: 'Created subscription "Rent"',
          type: UndoActionType.billCreate,
          undoPayload: const {'billId': '1'},
          redoPayload: const {'name': 'Rent'},
        );
    await tester.pumpAndSettle();

    expect(find.text('Subscription created'), findsWidgets);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
  });

  testWidgets('HistoryScreen filters entries by search query', (tester) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const HistoryScreen(),
        initialLocation: HistoryRoute.location(),
        extraRoutes: [
          GoRoute(
            path: HistoryRoute.path,
            builder: (context, state) => const HistoryScreen(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(HistoryScreen)),
    );
    container
        .read(undoHistoryProvider.notifier)
        .record(
          title: 'Piggy bank created',
          details: 'Created piggy bank "Holiday"',
          type: UndoActionType.piggyBankCreate,
          undoPayload: const {'piggyBankId': '1'},
          redoPayload: const {'name': 'Holiday'},
        );
    container
        .read(undoHistoryProvider.notifier)
        .record(
          title: 'Subscription created',
          details: 'Created subscription "Rent"',
          type: UndoActionType.billCreate,
          undoPayload: const {'billId': '2'},
          redoPayload: const {'name': 'Rent'},
        );
    await tester.pumpAndSettle();

    expect(find.text('Piggy bank created'), findsWidgets);
    expect(find.text('Subscription created'), findsWidgets);

    await tester.enterText(find.byType(TextField), 'piggy');
    await tester.pumpAndSettle();

    expect(find.text('Piggy bank created'), findsWidgets);
    expect(find.text('Subscription created'), findsNothing);
  });

  testWidgets(
    'an undone change is marked and the timeline shows where you are',
    (tester) async {
      configureLargeScreen(tester);
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        await buildScreenTestApp(
          child: const HistoryScreen(),
          initialLocation: HistoryRoute.location(),
          extraRoutes: [
            GoRoute(
              path: HistoryRoute.path,
              builder: (context, state) => const HistoryScreen(),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(HistoryScreen)),
      );
      final notifier = container.read(undoHistoryProvider.notifier);
      for (final name in ['Rent', 'Gym']) {
        notifier.record(
          title: 'Subscription created',
          details: 'Created subscription "$name"',
          type: UndoActionType.billCreate,
          undoPayload: const {'billId': '1'},
          redoPayload: const {'name': 'x'},
        );
      }
      await tester.pumpAndSettle();

      expect(find.text('Latest'), findsOneWidget);
      expect(find.text('You are here'), findsNothing);
      expect(find.text('Undone'), findsNothing);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();

      expect(find.text('Undone'), findsOneWidget);
      expect(find.text('Latest'), findsOneWidget);
      expect(find.text('You are here'), findsOneWidget);
    },
  );

  testWidgets('phone header keeps Undo and Redo out and the rest in a menu', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const HistoryScreen(),
        initialLocation: HistoryRoute.location(),
        extraRoutes: [
          GoRoute(
            path: HistoryRoute.path,
            builder: (context, state) => const HistoryScreen(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(HistoryScreen)),
    );
    container
        .read(undoHistoryProvider.notifier)
        .record(
          title: 'Subscription created',
          details: 'Created subscription "Rent"',
          type: UndoActionType.billCreate,
          undoPayload: const {'billId': '1'},
          redoPayload: const {'name': 'Rent'},
        );
    await tester.pumpAndSettle();

    expect(find.text('Undo'), findsOneWidget);
    expect(find.text('Redo'), findsOneWidget);
    expect(find.text('Clear'), findsNothing);
    expect(find.text('Export JSON'), findsNothing);

    await tester.tap(find.byType(PopupMenuButton<VoidCallback>));
    await tester.pumpAndSettle();
    expect(find.text('Clear'), findsOneWidget);
    expect(find.text('Export JSON'), findsOneWidget);
    expect(find.text('Jump to current'), findsOneWidget);

    await tester.tap(find.text('Jump to current'));
    await tester.pumpAndSettle();
    expect(container.read(undoHistoryProvider).entries, isNotEmpty);

    // Export asks where the file goes. It used to write to the documents
    // directory on its own, which a phone never shows and the web lacks.
    final original = FileSelectorPlatform.instance;
    addTearDown(() => FileSelectorPlatform.instance = original);
    final dialog = FakeSaveDialog(null);
    FileSelectorPlatform.instance = dialog;
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    await tester.tap(find.byType(PopupMenuButton<VoidCallback>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Export JSON'));
    await tester.pumpAndSettle();
    debugDefaultTargetPlatformOverride = null;
    expect(dialog.suggested.single, startsWith('fireraccoon_history_'));

    await tester.tap(find.byType(PopupMenuButton<VoidCallback>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(container.read(undoHistoryProvider).entries, isEmpty);
  });

  testWidgets('the keep-limit card names the limit and opens Settings', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const HistoryScreen(),
        initialLocation: HistoryRoute.location(),
        extraRoutes: [
          GoRoute(
            path: HistoryRoute.path,
            builder: (context, state) => const HistoryScreen(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const Text('settings page'),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Changed your mind? Undo walks back one step at a time, even after a restart. Redo walks forward again.',
      ),
      findsOneWidget,
    );
    expect(find.text('Keeping the last 10000 changes'), findsOneWidget);
    expect(
      find.text('0 stored right now. Change the limit in Settings.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Open Settings'));
    await tester.pumpAndSettle();

    expect(find.text('settings page'), findsOneWidget);
  });

  testWidgets('the keep-limit card follows the limit setting', (tester) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const HistoryScreen(),
        initialLocation: HistoryRoute.location(),
        prefsValues: const {'isRaccoonMode': false, 'undoHistoryLimit': 500},
        extraRoutes: [
          GoRoute(
            path: HistoryRoute.path,
            builder: (context, state) => const HistoryScreen(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Keeping the last 500 changes'), findsOneWidget);
  });

  testWidgets('phone width stacks the side cards under the list', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const HistoryScreen(),
        initialLocation: HistoryRoute.location(),
        extraRoutes: [
          GoRoute(
            path: HistoryRoute.path,
            builder: (context, state) => const HistoryScreen(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final card = find.text('Open Settings');
    expect(card, findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(tester.getTopLeft(card).dx, lessThan(390 - 16));
  });

  testWidgets('the search field keeps its caret and follows the route', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const HistoryScreen(),
        initialLocation: HistoryRoute.location(),
        extraRoutes: [
          GoRoute(
            path: HistoryRoute.path,
            builder: (context, state) => const HistoryScreen(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    TextEditingController controller() =>
        tester.widget<TextField>(find.byType(TextField)).controller!;
    final first = controller();

    await tester.showKeyboard(find.byType(TextField));
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: 'piggy',
        selection: TextSelection.collapsed(offset: 2),
      ),
    );
    await tester.pumpAndSettle();
    expect(controller(), same(first));
    expect(first.selection, const TextSelection.collapsed(offset: 2));

    GoRouter.of(tester.element(find.byType(HistoryScreen)))
        .go(HistoryRoute.location(search: 'rent'));
    await tester.pumpAndSettle();
    expect(controller(), same(first));
    expect(first.text, 'rent');

    GoRouter.of(tester.element(find.byType(HistoryScreen)))
        .go(HistoryRoute.location());
    await tester.pumpAndSettle();
    expect(first.text, isEmpty);
  });

  testWidgets('an undo that Firefly refuses says so', (tester) async {
    await tester.pumpWidget(
      buildLocalizedTestApp(
        child: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => takeHistoryStep(
              context,
              () async => throw StateError('Not undone: more lines'),
            ),
            child: const Text('Undo it'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Undo it'));
    await tester.pump();

    expect(find.textContaining('Not undone: more lines'), findsOneWidget);
  });
}
