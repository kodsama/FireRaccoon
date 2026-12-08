// coverage:ignore-file
// Platform channel and conditional import shim.
import 'dart:io';

import 'package:flutter/services.dart';

const _channel = MethodChannel('fireraccoon/region');

Future<String?> resolveSystemRegion() async {
  if (Platform.isMacOS || Platform.isIOS) {
    // Platform.localeName lists languages on Apple platforms and carries no
    // region, so a person on English with a Swedish region would read as US.
    try {
      return await _channel.invokeMethod<String>('region');
    } on Object {
      return null;
    }
  }
  final match = RegExp(r'^[a-zA-Z]{2,3}[_-]([A-Za-z]{2})\b')
      .firstMatch(Platform.localeName);
  return match?.group(1);
}
