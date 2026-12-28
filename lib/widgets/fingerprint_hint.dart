import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../l10n/l10n_extensions.dart';
import '../utils/app_feedback.dart';

/// Whether asking for biometrics shows nothing on screen by itself.
///
/// True on Linux, where fprintd waits for a finger without saying so. Every
/// other platform puts up a prompt of its own.
bool get biometricPromptIsSilent =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.linux;

/// Says to touch the reader, where nothing else is going to.
void showFingerprintHint(BuildContext context) {
  if (!biometricPromptIsSilent) return;
  showInfoToast(context, context.l10n.biometricTouchReader);
}
