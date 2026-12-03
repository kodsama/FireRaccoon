import 'package:material_ui/material_ui.dart';
import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fireraccoon/fun_modes/painters/birthday_stickers.dart';
import 'package:fireraccoon/fun_modes/painters/christmas_stickers.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon/widgets/fun_decorated_surface.dart';

void main() {
  testWidgets('shows only child when no fun mode is active', (tester) async {
    SharedPreferences.setMockInitialValues({'funMode': 'none'});
    final prefs = await SharedPreferences.getInstance();

    // December turns "none" into Christmas, so the date has to be one
    // without a seasonal mode.
    await withClock(Clock.fixed(DateTime(2026, 6, 15)), () async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const MaterialApp(
            home: FunDecoratedSurface(
              decorationKey: 'test',
              child: Text('hello'),
            ),
          ),
        ),
      );
    });

    expect(find.text('hello'), findsOneWidget);
    expect(find.byType(Stack), findsNothing);
  });

  testWidgets('wraps child in stack when Raccoon Mode is on', (tester) async {
    SharedPreferences.setMockInitialValues({'funMode': 'raccoon'});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(
          home: FunDecoratedSurface(
            decorationKey: 'test',
            child: Text('hello'),
          ),
        ),
      ),
    );

    expect(find.text('hello'), findsOneWidget);
    expect(find.byType(Stack), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
  });

  testWidgets('legacy isRaccoonMode pref still enables stickers', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'isRaccoonMode': true});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(
          home: FunDecoratedSurface(
            decorationKey: 'test',
            child: Text('hello'),
          ),
        ),
      ),
    );

    expect(find.byType(Stack), findsOneWidget);
  });

  for (final (mode, painterType) in [
    ('christmas', SantaHatPainter),
    ('birthday', PartyHatPainter),
  ]) {
    testWidgets('the $mode hat sits on the head, not over the logo', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'funMode': mode});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const MaterialApp(
            home: Center(child: FunLogo(width: 200, height: 200)),
          ),
        ),
      );

      final logo = tester.getRect(find.byType(Image));
      final hat = tester.getRect(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter.runtimeType == painterType,
        ),
      );
      // The head is the right part of the artwork, the ears near its top.
      expect(hat.center.dx, greaterThan(logo.left + logo.width * 0.55));
      expect(hat.width, lessThan(logo.width * 0.5));
      expect(hat.bottom, lessThan(logo.top + logo.height * 0.35));
    });
  }
}
