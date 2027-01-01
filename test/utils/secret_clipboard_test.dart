import 'package:fireraccoon/utils/secret_clipboard.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late String? held;
  late List<MethodCall> native;

  setUp(() {
    held = null;
    native = [];
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
        switch (call.method) {
          case 'Clipboard.setData':
            held = (call.arguments as Map)['text'] as String;
          case 'Clipboard.getData':
            return {'text': held};
        }
        return null;
      })
      ..setMockMethodCallHandler(const MethodChannel('fireraccoon/clipboard'), (
        call,
      ) async {
        native.add(call);
        return null;
      });
  });

  for (final platform in [TargetPlatform.windows, TargetPlatform.linux]) {
    testWidgets('on ${platform.name} a secret leaves the clipboard', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = platform;
      await copySecret('frcn_secret');
      await tester.pump(kSecretClipboardLifetime - const Duration(seconds: 1));
      expect(held, 'frcn_secret');
      await tester.pump(const Duration(seconds: 1));
      expect(held, isEmpty);

      // What was copied since is somebody else's to keep.
      await copySecret('frcn_secret');
      held = 'a shopping list';
      await tester.pump(kSecretClipboardLifetime);
      expect(held, 'a shopping list');
      debugDefaultTargetPlatformOverride = null;
    });
  }

  for (final platform in [
    TargetPlatform.iOS,
    TargetPlatform.macOS,
    TargetPlatform.android,
  ]) {
    testWidgets('on ${platform.name} the system takes it off', (tester) async {
      debugDefaultTargetPlatformOverride = platform;
      await copySecret('frcn_secret');
      debugDefaultTargetPlatformOverride = null;

      expect(native.single.method, 'copySecret');
      expect(native.single.arguments, {'text': 'frcn_secret', 'seconds': 120});
      expect(held, isNull, reason: 'the plain copy would stay');
    });
  }
}
