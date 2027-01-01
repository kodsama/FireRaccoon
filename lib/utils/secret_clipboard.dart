import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// How long a copied secret stays on the clipboard.
const kSecretClipboardLifetime = Duration(minutes: 2);

const _channel = MethodChannel('fireraccoon/clipboard');

/// Whether [copySecret] takes the secret off the clipboard again. A browser
/// lets a page touch the clipboard only right after a click.
bool get copiedSecretsExpire => !kIsWeb;

/// Copies [secret], and takes it off the clipboard after
/// [kSecretClipboardLifetime] unless something else was copied since.
Future<void> copySecret(String secret) async {
  if (kIsWeb) return Clipboard.setData(ClipboardData(text: secret));
  switch (defaultTargetPlatform) {
    // These tell a person, or ask them, when an app reads the clipboard, so
    // finding out whether the secret is still there is left to the system.
    case TargetPlatform.iOS || TargetPlatform.macOS || TargetPlatform.android:
      await _channel.invokeMethod<void>('copySecret', {
        'text': secret,
        'seconds': kSecretClipboardLifetime.inSeconds,
      });
    case TargetPlatform.windows ||
        TargetPlatform.linux ||
        TargetPlatform.fuchsia:
      await Clipboard.setData(ClipboardData(text: secret));
      Timer(kSecretClipboardLifetime, () => unawaited(_clearIfStill(secret)));
  }
}

Future<void> _clearIfStill(String secret) async {
  final held = await Clipboard.getData(Clipboard.kTextPlain);
  if (held?.text == secret) {
    await Clipboard.setData(const ClipboardData(text: ''));
  }
}
