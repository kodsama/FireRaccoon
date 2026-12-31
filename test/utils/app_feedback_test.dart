import 'package:fireraccoon/utils/app_feedback.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pumps a scaffold with a button that raises feedback, optionally from inside a
/// dialog so the layering can be asserted.
Future<void> _pumpHost(
  WidgetTester tester, {
  required void Function(BuildContext context) onPressed,
  bool insideDialog = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () {
              if (!insideDialog) {
                onPressed(context);
                return;
              }
              showDialog<void>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('a modal'),
                  actions: [
                    TextButton(
                      onPressed: () => onPressed(ctx),
                      child: const Text('raise'),
                    ),
                  ],
                ),
              );
            },
            child: const Text('go'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  tearDown(dismissToast);

  testWidgets('an error stays put and closes only when dismissed', (
    tester,
  ) async {
    await _pumpHost(tester, onPressed: (c) => showErrorToast(c, 'it broke'));

    await tester.tap(find.text('go'));
    await tester.pump();
    expect(find.text('it broke'), findsOneWidget);

    // Well past any SnackBar's default lifetime.
    await tester.pump(const Duration(seconds: 30));
    expect(
      find.text('it broke'),
      findsOneWidget,
      reason: 'an error the reader has not seen must not disappear',
    );

    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    expect(find.text('it broke'), findsNothing);
  });

  testWidgets('a confirmation clears itself and has no close icon', (
    tester,
  ) async {
    await _pumpHost(tester, onPressed: (c) => showInfoToast(c, 'copied'));

    await tester.tap(find.text('go'));
    await tester.pump();
    expect(find.text('copied'), findsOneWidget);
    expect(find.byIcon(Icons.close), findsNothing);

    await tester.pump(const Duration(seconds: 5));
    expect(find.text('copied'), findsNothing);
  });

  testWidgets('feedback raised from a dialog renders above it', (tester) async {
    await _pumpHost(
      tester,
      insideDialog: true,
      onPressed: (c) => showErrorToast(c, 'above the scrim'),
    );

    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.tap(find.text('raise'));
    await tester.pump();

    // The dialog is still up, and the message is visible over it. A SnackBar
    // would have rendered inside the Scaffold, beneath the modal barrier.
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('above the scrim'), findsOneWidget);

    final toast = tester.getTopLeft(find.text('above the scrim'));
    final dialog = tester.getTopLeft(find.byType(AlertDialog));
    expect(
      toast.dy,
      greaterThan(dialog.dy),
      reason: 'the toast sits at the bottom, over the dialog',
    );
  });

  testWidgets('a message stays above a dialog opened after it', (tester) async {
    // An error waits until it is dismissed, so a dialog is very likely to open
    // while one is still up. The message has to stay reachable, not just
    // visible: a modal barrier drawn over it would swallow the close button.
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                ElevatedButton(
                  onPressed: () => showErrorToast(context, 'it broke'),
                  child: const Text('raise'),
                ),
                ElevatedButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => const AlertDialog(title: Text('a modal')),
                  ),
                  child: const Text('open'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('raise'));
    await tester.pump();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('it broke'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();

    expect(
      find.text('it broke'),
      findsNothing,
      reason: 'the close button took the tap, so nothing is drawn over it',
    );
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('a confirmation stops counting when its tree goes away', (
    tester,
  ) async {
    await _pumpHost(tester, onPressed: (c) => showInfoToast(c, 'saved'));
    await tester.tap(find.text('go'));
    await tester.pump();
    expect(find.text('saved'), findsOneWidget);

    // The countdown has to die with the tree. Held in library state it
    // outlived the widget that raised it, and every screen test that ended on
    // a confirmation failed on a timer still pending after teardown.
    await tester.pumpWidget(const SizedBox());
    expect(find.text('saved'), findsNothing);
  });

  testWidgets('a second message replaces the first', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                ElevatedButton(
                  onPressed: () => showErrorToast(context, 'first'),
                  child: const Text('one'),
                ),
                ElevatedButton(
                  onPressed: () => showErrorToast(context, 'second'),
                  child: const Text('two'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('one'));
    await tester.pump();
    await tester.tap(find.text('two'));
    await tester.pump();

    expect(find.text('first'), findsNothing);
    expect(find.text('second'), findsOneWidget);
  });

  testWidgets('an info message cannot outlive the error that replaced it', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                ElevatedButton(
                  onPressed: () => showInfoToast(context, 'transient'),
                  child: const Text('info'),
                ),
                ElevatedButton(
                  onPressed: () => showErrorToast(context, 'persistent'),
                  child: const Text('error'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('info'));
    await tester.pump();
    await tester.tap(find.text('error'));
    await tester.pump();

    // The info timer must not tear down the error that took its place.
    await tester.pump(const Duration(seconds: 10));
    expect(find.text('persistent'), findsOneWidget);
  });

  testWidgets('a card stays until its own close is called', (tester) async {
    await _pumpHost(
      tester,
      onPressed: (c) => showCardToast(
        c,
        (context, close) =>
            TextButton(onPressed: close, child: const Text('done')),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pump(const Duration(seconds: 10));
    expect(find.text('done'), findsOneWidget);

    await tester.tap(find.text('done'));
    await tester.pump();
    expect(find.text('done'), findsNothing);
  });

  testWidgets('a replaced card cannot close what took its place', (
    tester,
  ) async {
    late VoidCallback closeFirst;
    await _pumpHost(
      tester,
      onPressed: (c) => showCardToast(c, (context, close) {
        closeFirst = close;
        return const Text('card');
      }),
    );
    await tester.tap(find.text('go'));
    await tester.pump();
    showErrorToast(tester.element(find.text('go')), 'newer');
    await tester.pump();

    closeFirst();
    await tester.pump();
    expect(find.text('newer'), findsOneWidget);
  });

  testWidgets('a card without an overlay shows nothing', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Builder(
          builder: (context) {
            showCardToast(context, (context, close) => const Text('card'));
            return const SizedBox();
          },
        ),
      ),
    );
    expect(find.text('card'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dismissing twice is harmless', (tester) async {
    await _pumpHost(tester, onPressed: (c) => showErrorToast(c, 'boom'));
    await tester.tap(find.text('go'));
    await tester.pump();

    dismissToast();
    dismissToast();
    await tester.pump();

    expect(find.text('boom'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a message is selectable so it can be copied out', (
    tester,
  ) async {
    await _pumpHost(
      tester,
      onPressed: (c) => showErrorToast(c, 'PlatformException(-34018)'),
    );
    await tester.tap(find.text('go'));
    await tester.pump();

    expect(find.byType(SelectableText), findsOneWidget);
  });

  group('reporting a failure', () {
    setUp(AppLogger.configure);
    tearDown(AppLogger.resetForTest);

    test('a refusal is read for what Firefly said, not the wrapper', () {
      final refused = FireflyApiException(
        'Could not find a valid source account.',
        operation: 'update transaction',
        statusCode: 422,
      );

      expect(readableError(refused), 'Could not find a valid source account.');
      expect(readableError(refused), isNot(contains('update transaction')));
      expect(readableError(StateError('plain')), 'plain');
      expect(readableError(const FormatException('plain')), 'plain');
      expect(readableError(Exception('plain')), 'plain');
    });

    testWidgets('shows the failure and keeps a copy of it', (tester) async {
      await _pumpHost(
        tester,
        onPressed: (c) => reportError(
          c,
          'Failed to save transaction: nope',
          error: StateError('nope'),
        ),
      );

      await tester.tap(find.text('go'));
      await tester.pump();

      expect(find.text('Failed to save transaction: nope'), findsOneWidget);

      final kept = AppLogger.recentProblems();
      expect(kept, hasLength(1));
      expect(kept.single.message, 'Failed to save transaction: nope');
      expect(kept.single.error, 'StateError');
      expect(kept.single.isFailure, isTrue);
    });
  });
}
