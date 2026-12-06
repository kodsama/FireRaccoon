import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../providers/data_providers.dart';
import '../providers/rule_suggestion_provider.dart';
import '../utils/app_feedback.dart';

/// Counts [changes] toward a rule suggestion and, when one is earned, shows it
/// as a card above the page.
///
/// Call it after the save has been confirmed, so the card replaces the "saved"
/// toast instead of being wiped by it. The services are read here, so the card
/// still works once the screen that raised it has closed.
void offerRuleSuggestion(
  BuildContext context,
  WidgetRef ref,
  Iterable<({Transaction previous, Transaction updated})> changes,
) {
  final suggestions = ref.read(ruleSuggestionsProvider);
  final offer = suggestions.recordCategoryChanges(changes);
  final service = ref.read(apiServiceProvider);
  if (offer == null || service == null || !context.mounted) return;
  showCardToast(
    context,
    (cardContext, close) => RuleSuggestionCard(
      suggestion: offer,
      onNotNow: () {
        suggestions.dismiss(offer);
        close();
      },
      onMake: (stem) async {
        try {
          await suggestions.makeRule(service, offer, stem);
          // Not closed first: the confirmation replaces the card, and the
          // card's context is the one still sitting under the overlay.
          if (cardContext.mounted) {
            showInfoToast(
              cardContext,
              cardContext.l10n.ruleSuggestionCreated(stem, offer.category),
            );
          }
        } catch (e, stackTrace) {
          if (cardContext.mounted) {
            reportError(
              cardContext,
              cardContext.l10n.ruleSuggestionFailed(readableError(e)),
              error: e,
              stackTrace: stackTrace,
            );
          }
        }
      },
    ),
  );
}

/// The question and its two answers, with the match text open to editing so
/// "ICA Maxi" can become "ICA" before it is saved.
class RuleSuggestionCard extends StatefulWidget {
  const RuleSuggestionCard({
    super.key,
    required this.suggestion,
    required this.onMake,
    required this.onNotNow,
  });

  final RuleSuggestion suggestion;
  final Future<void> Function(String stem) onMake;
  final VoidCallback onNotNow;

  @override
  State<RuleSuggestionCard> createState() => _RuleSuggestionCardState();
}

class _RuleSuggestionCardState extends State<RuleSuggestionCard> {
  late final TextEditingController _stem = TextEditingController(
    text: widget.suggestion.stem,
  );
  bool _saving = false;

  @override
  void dispose() {
    _stem.dispose();
    super.dispose();
  }

  Future<void> _make() async {
    setState(() => _saving = true);
    await widget.onMake(_stem.text.trim());
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.ruleSuggestionPrompt(
            widget.suggestion.stem,
            widget.suggestion.category,
          ),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _stem,
          enabled: !_saving,
          decoration: InputDecoration(
            labelText: l10n.ruleSuggestionStemLabel,
            isDense: true,
            border: const OutlineInputBorder(),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: _saving ? null : widget.onNotNow,
              child: Text(l10n.ruleSuggestionNotNow),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: _saving || _stem.text.trim().isEmpty ? null : _make,
              child: Text(l10n.ruleSuggestionMake),
            ),
          ],
        ),
      ],
    );
  }
}
