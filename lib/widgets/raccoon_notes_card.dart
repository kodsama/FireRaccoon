import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../l10n/l10n_extensions.dart';
import '../theme/app_theme.dart';
import '../utils/locale_formatting.dart';
import '../utils/raccoon_notes.dart';

/// The raccoon's speech bubble on the dashboard. Shows one note at a time and
/// steps through the rest on request.
class RaccoonNotesCard extends StatefulWidget {
  const RaccoonNotesCard({
    super.key,
    required this.notes,
    required this.currency,
    required this.format,
    required this.onAction,
  });

  final List<RaccoonNote> notes;
  final String currency;
  final LocaleFormatting format;
  final ValueChanged<RaccoonNote> onAction;

  @override
  State<RaccoonNotesCard> createState() => _RaccoonNotesCardState();
}

class _RaccoonNotesCardState extends State<RaccoonNotesCard> {
  int _index = 0;

  void _next() => setState(() => _index++);

  @override
  Widget build(BuildContext context) {
    final notes = widget.notes;
    if (notes.isEmpty) return const SizedBox.shrink();

    final l10n = context.l10n;
    final colors = context.colors;
    final current = _index % notes.length;
    final note = notes[current];
    final copy = _copyFor(note, l10n);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Image.asset(
          'assets/fireraccoon_logo.png',
          width: 88,
          height: 88,
          fit: BoxFit.contain,
          semanticLabel: l10n.raccoonNoteAvatarLabel,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(26),
                topRight: Radius.circular(26),
                bottomRight: Radius.circular(26),
                bottomLeft: Radius.circular(8),
              ),
              border: Border.all(color: colors.border, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        copy.tag.toUpperCase(),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: colors.accent.deep,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        copy.title,
                        style: AppTypography.heading.copyWith(
                          fontSize: 20,
                          color: colors.text,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        copy.body,
                        style: TextStyle(color: colors.text2, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton(
                      onPressed: () => widget.onAction(note),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 44),
                      ),
                      child: Text(copy.cta),
                    ),
                    if (notes.length > 1)
                      OutlinedButton(
                        onPressed: _next,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 44),
                        ),
                        child: Text(
                          l10n.raccoonNoteCounter(current + 1, notes.length),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  ({String tag, String title, String body, String cta}) _copyFor(
    RaccoonNote note,
    AppLocalizations l10n,
  ) {
    final currency = widget.currency;
    final format = widget.format;
    return switch (note) {
      UncategorisedNote(:final count) => (
        tag: l10n.raccoonNoteTagTidy,
        title: l10n.categoriesNeedCategory(count),
        body: l10n.raccoonNoteTidyBody,
        cta: l10n.raccoonNoteSortNow,
      ),
      JarNearTargetNote(:final jar, :final percent) => (
        tag: l10n.raccoonNoteTagJar,
        title: l10n.raccoonNoteJarTitle(percent, jar.name),
        body: l10n.raccoonNoteJarBody(
          format.formatMoney(
            jar.targetAmount - jar.currentAmount,
            currency,
            decimalDigits: 0,
          ),
        ),
        cta: l10n.raccoonNoteJarCta,
      ),
      BudgetPaceNote(:final pace) => (
        tag: l10n.raccoonNoteTagPace,
        title: l10n.raccoonNotePaceTitle,
        body: l10n.raccoonNotePaceBody(
          format.formatMoney(pace, currency, decimalDigits: 0),
        ),
        cta: l10n.raccoonNotePaceCta,
      ),
    };
  }
}
