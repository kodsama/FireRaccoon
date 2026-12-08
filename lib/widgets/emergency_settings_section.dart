import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../providers/data_providers.dart';
import '../providers/emergency_fund_provider.dart';

const int kMinEmergencyTargetMonths = 1;
const int kMaxEmergencyTargetMonths = 24;

/// Marks the categories that count as essential spending and sets how many
/// months of it the emergency fund should cover.
class EmergencySettingsSection extends ConsumerWidget {
  const EmergencySettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final settings = ref.watch(emergencySettingsProvider);
    final canEdit = ref.watch(canEditEmergencySettingsProvider);
    final actions = ref.read(emergencySettingsActionsProvider);
    final target = settings.targetMonths;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          leading: const Icon(LucideIcons.lifeBuoy, size: 20),
          title: Text(
            l10n.emergencyFundTitle,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontSize: 16),
          ),
          subtitle: Text(l10n.emergencySettingsSubtitle),
          children: [
            Row(
              children: [
                Expanded(child: Text(l10n.emergencyTargetMonths(target))),
                IconButton(
                  icon: const Icon(LucideIcons.minus),
                  onPressed: canEdit && target > kMinEmergencyTargetMonths
                      ? () => unawaited(actions.setTargetMonths(target - 1))
                      : null,
                ),
                IconButton(
                  icon: const Icon(LucideIcons.plus),
                  onPressed: canEdit && target < kMaxEmergencyTargetMonths
                      ? () => unawaited(actions.setTargetMonths(target + 1))
                      : null,
                ),
              ],
            ),
            if (categories.isEmpty)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.emergencyNoCategories),
              ),
            for (final category in categories)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(category.name),
                value: settings.essentialCategories.contains(category.name),
                onChanged: canEdit
                    ? (on) => unawaited(
                        actions.setEssential(category.name, on ?? false),
                      )
                    : null,
              ),
          ],
        ),
      ),
    );
  }
}

/// The same choice for one category, shown on its detail page.
class EssentialCategorySwitch extends ConsumerWidget {
  const EssentialCategorySwitch({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final essential = ref
        .watch(emergencySettingsProvider)
        .essentialCategories
        .contains(name);
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(l10n.emergencyEssentialCategory),
      subtitle: Text(l10n.emergencyEssentialCategoryHint),
      value: essential,
      onChanged: ref.watch(canEditEmergencySettingsProvider)
          ? (on) => unawaited(
              ref.read(emergencySettingsActionsProvider).setEssential(name, on),
            )
          : null,
    );
  }
}
