// coverage:ignore-file
// Platform channel and conditional import shim.
import 'dart:ui' show PlatformDispatcher;

Future<String?> resolveSystemRegion() async =>
    PlatformDispatcher.instance.locale.countryCode;
