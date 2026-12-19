// Renders the Google Play screenshots, icon and feature graphic from the real
// app against a made-up household. Not part of the test suite: run it on
// purpose, for every listing language, with
//
//   tool/store_listing/render.sh
//
// or one language with
//
//   flutter test tool/store_listing/store_screenshots_test.dart \
//     --dart-define=STORE_LOCALE=fr-FR
//
// and the PNGs land in fastlane/metadata/android/<locale>/images, where
// `fastlane supply` picks them up.
//
// It lives outside test/, so the analyzer does not know it is a test.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:fireraccoon/fun_modes/fun_mode.dart';
import 'package:fireraccoon/main.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/providers/firefly_connection_provider.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon/router/app_router.dart';
import 'package:fireraccoon/widgets/everyday_balance_hero.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/test/test_flutter_secure_storage_platform.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/helpers/mock_firefly_service.dart';
import 'sample_household.dart';
import 'store_translations.dart';

/// The Play listing language being rendered, and the app language it shows.
const _listing = String.fromEnvironment('STORE_LOCALE', defaultValue: 'en-US');
final _language = _listing.split('-').first;
final _images = 'fastlane/metadata/android/$_listing/images';

String _tr(String english) => storeTranslations[_language]?[english] ?? english;

/// The bundled fonts have no Japanese or Chinese, and the test engine, unlike
/// a phone, falls back to nothing, so those languages draw every text style
/// in a font that has both scripts.
const _cjkFont = '/Library/Fonts/Arial Unicode.ttf';
const _textFamilies = {
  'Comfortaa',
  'Atkinson Hyperlegible Next',
  'Roboto',
  'FlutterTest',
};
bool get _cjk => _language == 'ja' || _language == 'zh';

/// The brand's warm dark and its ember accent, from the mascot's tail.
const _backdrop = Color(0xFF1F1A17);
const _ember = Color(0xFFFFA23A);
const _ink = Color(0xFFFFF6EC);

/// The store shows the app as it looks most of the year: whatever the date
/// the shots are taken on, no seasonal decorations.
class _OutOfSeason extends ThemeSettings {
  _OutOfSeason(ThemeSettings settings)
    : super(
        themeMode: settings.themeMode,
        paletteType: settings.paletteType,
        accentType: settings.accentType,
        funMode: settings.funMode,
        textSize: settings.textSize,
      );

  @override
  FunMode get effectiveFunMode => FunMode.none;
}

class _PlainTheme extends ThemeNotifier {
  @override
  ThemeSettings build() => _OutOfSeason(super.build());
}

class _Connected extends FireflyConnectionNotifier {
  @override
  FireflyConnectionStatus build() => FireflyConnectionStatus.connected;
}

Future<void> _loadFonts() async {
  if (_cjk) {
    final bytes = ByteData.sublistView(File(_cjkFont).readAsBytesSync());
    for (final family in _textFamilies) {
      await (FontLoader(family)..addFont(Future.value(bytes))).load();
    }
  }
  final manifest =
      jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    if (_cjk && _textFamilies.contains(entry['family'])) continue;
    final loader = FontLoader(entry['family'] as String);
    for (final font in (entry['fonts'] as List).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
  // Text no theme style reaches, chart labels among it, asks for the platform
  // default. A device has Roboto; the test engine draws boxes without it.
  if (_cjk) return;
  // A style naming no family gets the engine's default, which in the test
  // engine is FlutterTest.
  for (final family in ['Roboto', 'FlutterTest']) {
    final loader = FontLoader(family);
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      loader.addFont(
        rootBundle.load('assets/fonts/AtkinsonHyperlegibleNext-$weight.ttf'),
      );
    }
    await loader.load();
  }
}

/// One device shape: the pixels Play gets and the density that decides which
/// layout the app picks.
typedef _Device = ({String folder, Size pixels, double ratio});

const _phone = (
  folder: 'phoneScreenshots',
  pixels: Size(1080, 1920),
  ratio: 2.625,
);
const _sevenInch = (
  folder: 'sevenInchScreenshots',
  pixels: Size(1200, 1920),
  ratio: 2.0,
);
const _tenInch = (
  folder: 'tenInchScreenshots',
  pixels: Size(2560, 1600),
  ratio: 2.0,
);

/// A shot's scroll that brings the everyday balance card to the top, which
/// lands in the same place whatever the language or the notes above it.
const _toBalanceCard = -1.0;

typedef _Shot = ({
  String name,
  String location,
  String caption,
  double scroll,
  bool dark,
});

const List<_Shot> _phoneShots = [
  (
    name: '1_overview',
    location: '/',
    caption: 'Your money at a glance',
    scroll: _toBalanceCard,
    dark: false,
  ),
  (
    name: '2_ahead',
    location: '/projection',
    caption: 'See your balance weeks ahead',
    scroll: 900,
    dark: false,
  ),
  (
    name: '3_budgets',
    location: '/budgets',
    caption: 'Budgets that keep pace',
    scroll: 0,
    dark: false,
  ),
  (
    name: '4_activity',
    location: '/transactions',
    caption: 'Every transaction, sorted',
    scroll: 720,
    dark: false,
  ),
  (
    name: '5_jars',
    location: '/piggy-banks',
    caption: 'Save up in jars',
    scroll: 0,
    dark: false,
  ),
  (
    name: '6_dark',
    location: '/',
    caption: 'Light or dark, your way',
    scroll: _toBalanceCard,
    dark: true,
  ),
];

const List<_Shot> _tabletShots = [
  (name: '1_overview', location: '/', caption: '', scroll: 0, dark: false),
  (
    name: '2_ahead',
    location: '/projection',
    caption: '',
    scroll: 0,
    dark: false,
  ),
  (
    name: '3_budgets',
    location: '/budgets',
    caption: '',
    scroll: 0,
    dark: false,
  ),
  (
    name: '4_jars',
    location: '/piggy-banks',
    caption: '',
    scroll: 0,
    dark: true,
  ),
];

/// Renders [shot] in the real app on [device] and returns the frame.
Future<ui.Image> _render(
  WidgetTester tester,
  _Device device,
  _Shot shot,
) async {
  tester.view.physicalSize = device.pixels;
  tester.view.devicePixelRatio = device.ratio;
  addTearDown(tester.view.reset);

  final household = SampleHousehold(DateTime.now(), tr: _tr);
  SharedPreferences.setMockInitialValues({
    'themeMode': shot.dark ? 'dark' : 'light',
    'locale': _language,
  });
  final prefs = await SharedPreferences.getInstance();
  final api = FakeFireflyService(
    accounts: household.accounts,
    transactions: household.transactions,
    budgets: household.budgets,
    bills: household.bills,
    recurrences: household.recurrences,
    piggyBanks: household.piggyBanks,
    categories: household.categories,
  );

  final key = GlobalKey();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      apiServiceProvider.overrideWithValue(api),
      fireflyConnectionProvider.overrideWith(_Connected.new),
      themeProvider.overrideWith(_PlainTheme.new),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: RepaintBoundary(key: key, child: const FireRaccoonApp()),
    ),
  );
  container.read(routerProvider).go(shot.location);
  Future<void> settle() async {
    for (var i = 0; i < 30; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  await settle();
  if (shot.scroll == _toBalanceCard) {
    await tester.runAsync(
      () => Scrollable.ensureVisible(
        tester.element(find.byType(EverydayBalanceHero)),
      ),
    );
    await settle();
  } else if (shot.scroll > 0) {
    final scrollable = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );
    await tester.drag(scrollable.first, Offset(0, -shot.scroll));
    await settle();
  }

  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  return (await tester.runAsync(
    () => boundary.toImage(pixelRatio: device.ratio),
  ))!;
}

ui.Paragraph _text(
  String text, {
  required double size,
  required double width,
  Color color = _ink,
  FontWeight weight = FontWeight.w700,
  String family = 'Comfortaa',
  TextAlign align = TextAlign.center,
}) {
  final builder =
      ui.ParagraphBuilder(
          ui.ParagraphStyle(
            textAlign: align,
            fontFamily: family,
            fontSize: size,
            fontWeight: weight,
            height: 1.15,
          ),
        )
        ..pushStyle(ui.TextStyle(color: color))
        ..addText(text);
  return builder.build()..layout(ui.ParagraphConstraints(width: width));
}

/// The app's frame under a caption, on the brand backdrop, at the size Play
/// shows the shot.
ui.Image _framed(ui.Image screen, String caption) {
  const width = 1080.0;
  const height = 1920.0;
  const top = 330.0;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..drawRect(
      const Rect.fromLTWH(0, 0, width, height),
      Paint()
        ..shader = ui.Gradient.linear(Offset.zero, const Offset(0, height), [
          _backdrop,
          const Color(0xFF3A2416),
        ]),
    );
  final title = _text(caption, size: 76, width: width - 140);
  canvas.drawParagraph(title, Offset(70, (top - title.height) / 2 + 10));

  final scale = (height - top - 70) / screen.height;
  final w = screen.width * scale;
  final h = screen.height * scale;
  final rect = Rect.fromLTWH((width - w) / 2, top, w, h);
  final frame = RRect.fromRectAndRadius(rect, const Radius.circular(48));
  canvas
    ..drawRRect(
      frame.inflate(14),
      Paint()..color = _ember.withValues(alpha: 0.9),
    )
    ..save()
    ..clipRRect(frame)
    ..drawImageRect(
      screen,
      Rect.fromLTWH(0, 0, screen.width.toDouble(), screen.height.toDouble()),
      rect,
      Paint()..filterQuality = FilterQuality.high,
    )
    ..restore();
  return recorder.endRecording().toImageSync(width.toInt(), height.toInt());
}

Future<void> _write(WidgetTester tester, ui.Image image, String path) async {
  await tester.runAsync(() async {
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File(path);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes!.buffer.asUint8List());
  });
}

Future<ui.Image> _asset(WidgetTester tester, String path) async {
  return (await tester.runAsync(() async {
    final codec = await ui.instantiateImageCodec(File(path).readAsBytesSync());
    return (await codec.getNextFrame()).image;
  }))!;
}

void main() {
  setUpAll(_loadFonts);
  setUp(
    () => FlutterSecureStoragePlatform.instance =
        TestFlutterSecureStoragePlatform({}),
  );

  for (final shot in _phoneShots) {
    testWidgets('phone ${shot.name}', (tester) async {
      final screen = await _render(tester, _phone, shot);
      await _write(
        tester,
        _framed(screen, _tr(shot.caption)),
        '$_images/${_phone.folder}/${shot.name}.png',
      );
    });
  }

  for (final device in [_sevenInch, _tenInch]) {
    for (final shot in _tabletShots) {
      testWidgets('${device.folder} ${shot.name}', (tester) async {
        final screen = await _render(tester, device, shot);
        await _write(
          tester,
          screen,
          '$_images/${device.folder}/${shot.name}.png',
        );
      });
    }
  }

  testWidgets('icon', skip: _listing != 'en-US', (tester) async {
    final mascot = await _asset(tester, 'assets/fireraccoon_logo_cute.png');
    const size = 512.0;
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..drawRect(
        const Rect.fromLTWH(0, 0, size, size),
        Paint()
          ..shader = ui.Gradient.radial(
            const Offset(size / 2, size * 0.45),
            size * 0.75,
            [const Color(0xFF4A2C17), _backdrop],
          ),
      )
      ..drawImageRect(
        mascot,
        Rect.fromLTWH(0, 0, mascot.width.toDouble(), mascot.height.toDouble()),
        const Rect.fromLTWH(36, 40, size - 72, size - 72),
        Paint()..filterQuality = FilterQuality.high,
      );
    await _write(
      tester,
      recorder.endRecording().toImageSync(512, 512),
      '$_images/icon.png',
    );
  });

  testWidgets('feature graphic', (tester) async {
    final mascot = await _asset(tester, 'assets/fireraccoon_logo_super.png');
    const width = 1024.0;
    const height = 500.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..drawRect(
        const Rect.fromLTWH(0, 0, width, height),
        Paint()
          ..shader = ui.Gradient.linear(
            Offset.zero,
            const Offset(width, height),
            [_backdrop, const Color(0xFF4A2C17)],
          ),
      );
    // The mascot sits right; its own canvas is 3:2.
    const mascotHeight = 400.0;
    final mascotWidth = mascot.width * mascotHeight / mascot.height;
    canvas.drawImageRect(
      mascot,
      Rect.fromLTWH(0, 0, mascot.width.toDouble(), mascot.height.toDouble()),
      Rect.fromLTWH(width - mascotWidth + 50, 60, mascotWidth, mascotHeight),
      Paint()..filterQuality = FilterQuality.high,
    );
    const textWidth = 490.0;
    final name = _text(
      'FireRaccoon',
      size: 64,
      width: textWidth,
      align: TextAlign.left,
    );
    final tagline = _text(
      _tr('The brightest bandit for your budget'),
      size: 30,
      width: textWidth,
      align: TextAlign.left,
      color: _ember,
      weight: FontWeight.w600,
    );
    final note = _text(
      _tr('A friendly app for Firefly III'),
      size: 24,
      width: textWidth,
      align: TextAlign.left,
      color: _ink.withValues(alpha: 0.8),
      weight: FontWeight.w400,
      family: 'Atkinson Hyperlegible Next',
    );
    final total = name.height + 18 + tagline.height + 22 + note.height;
    var y = (height - total) / 2;
    canvas.drawParagraph(name, Offset(48, y));
    y += name.height + 18;
    canvas.drawParagraph(tagline, Offset(48, y));
    y += tagline.height + 22;
    canvas.drawParagraph(note, Offset(48, y));
    await _write(
      tester,
      recorder.endRecording().toImageSync(width.toInt(), height.toInt()),
      '$_images/featureGraphic.png',
    );
  });
}
