import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../theme/app_theme.dart';
import '../widgets/long_term_scenarios_view.dart';
import 'prognosis_screen.dart';

enum _ProjectionView { balance, scenarios }

/// Projection screen: the balance forecast, and long-term scenarios side by
/// side.
class ProjectionScreen extends StatefulWidget {
  const ProjectionScreen({super.key});

  @override
  State<ProjectionScreen> createState() => _ProjectionScreenState();
}

class _ProjectionScreenState extends State<ProjectionScreen> {
  _ProjectionView _view = _ProjectionView.balance;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: context.colors.pageBg,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: SegmentedButton<_ProjectionView>(
              segments: [
                ButtonSegment(
                  value: _ProjectionView.balance,
                  label: Text(l10n.aheadTitle),
                ),
                ButtonSegment(
                  value: _ProjectionView.scenarios,
                  label: Text(l10n.scenarioTabScenarios),
                ),
              ],
              selected: {_view},
              onSelectionChanged: (selection) =>
                  setState(() => _view = selection.first),
            ),
          ),
          Expanded(
            child: switch (_view) {
              _ProjectionView.balance => const PrognosisView(),
              _ProjectionView.scenarios => const LongTermScenariosView(),
            },
          ),
        ],
      ),
    );
  }
}
