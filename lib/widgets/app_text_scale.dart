import 'package:material_ui/material_ui.dart';

import '../providers/theme_provider.dart';

/// Multiplies the system text scale by the size chosen in Settings, so a
/// reader who already enlarged text on the device keeps that and more.
class AppTextScale extends StatelessWidget {
  const AppTextScale({super.key, required this.size, required this.child});

  final AppTextSize size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (size == AppTextSize.standard) return child;
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(
        textScaler: TextScaler.linear(media.textScaler.scale(1) * size.factor),
      ),
      child: child,
    );
  }
}
