import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/people_models.dart';
import '../providers/people_providers.dart';
import '../theme/app_theme.dart';
import '../l10n/l10n_extensions.dart';

/// Stands in for "everyone" in the menu.
///
/// [PopupMenuButton] reads a null result as a dismissal: it calls `onCanceled`
/// and never `onSelected`, so the entry that clears the filter could be chosen
/// all day without anything happening. A person id is never this.
const String _everyone = '\u0000everyone';

class PersonSelectorWidget extends ConsumerWidget {
  const PersonSelectorWidget({super.key, this.compact = false});

  /// Shows only the colour dot, for a header with no room for the name.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final config = ref.watch(peopleSettingsProvider);
    final activePersonId = ref.watch(activePersonFilterProvider);

    final people = config.people;
    // Without a household there is nobody to pick, and "All People" would
    // filter nothing.
    if (people.isEmpty) return const SizedBox.shrink();

    // Find active person
    final Person? activePerson = people.isEmpty
        ? null
        : people.cast<Person?>().firstWhere(
            (p) => p?.id == activePersonId,
            orElse: () => null,
          );

    final activeLabel = activePerson != null
        ? activePerson.name
        : l10n.allPeople;
    final activeColor = activePerson?.color ?? colors.accent.acc;

    return PopupMenuButton<String>(
      tooltip: l10n.filterByPersonTooltip,
      initialValue: activePersonId ?? _everyone,
      onSelected: (selectedId) {
        ref
            .read(activePersonFilterProvider.notifier)
            .setPersonFilter(selectedId == _everyone ? null : selectedId);
      },
      offset: const Offset(0, 42),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: colors.surface,
      child: Container(
        padding: compact
            ? const EdgeInsets.all(12)
            : const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: activePersonId == null
              ? colors.sunken
              : activeColor.withValues(alpha: 0.15),
          border: Border.all(
            color: activePersonId == null
                ? colors.border
                : activeColor.withValues(alpha: 0.5),
            width: 1.2,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: activeColor,
                shape: BoxShape.circle,
              ),
            ),
            if (!compact) ...[
              const SizedBox(width: 8),
              Text(
                activeLabel,
                style: TextStyle(
                  fontFamily: AppTypography.headingFont,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: colors.text,
                ),
              ),
              const SizedBox(width: 4),
              Icon(LucideIcons.chevronDown, size: 14, color: colors.text3),
            ],
          ],
        ),
      ),
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          value: _everyone,
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: colors.accent.acc,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.allPeople,
                  style: TextStyle(
                    fontFamily: AppTypography.headingFont,
                    fontWeight: activePersonId == null
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: colors.text,
                  ),
                ),
              ),
              if (activePersonId == null)
                Icon(LucideIcons.check, size: 16, color: colors.accent.acc),
            ],
          ),
        ),
        if (people.isNotEmpty) const PopupMenuDivider(),
        ...people.map(
          (person) => PopupMenuItem<String>(
            value: person.id,
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: person.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    person.name,
                    style: TextStyle(
                      fontFamily: AppTypography.headingFont,
                      fontWeight: activePersonId == person.id
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: colors.text,
                    ),
                  ),
                ),
                if (activePersonId == person.id)
                  Icon(LucideIcons.check, size: 16, color: person.color),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
