import 'package:material_ui/material_ui.dart';

/// Heading over one settings group. Its padding keeps the card under it close
/// enough to read as the same group.
class SettingsSectionTitle extends StatelessWidget {
  const SettingsSectionTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
