import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/l10n_extensions.dart';
import '../providers/main_accounts_provider.dart';
import '../providers/people_providers.dart';

/// Picks the accounts the overview, Ahead and Stats start from, for the person
/// the page is showing. Only accounts that person can see are offered.
class MainAccountsSettingsSection extends ConsumerWidget {
  const MainAccountsSettingsSection({super.key});

  void _toggle(WidgetRef ref, Set<String> picked, String accountId, bool on) {
    final ids = {...picked};
    if (on) {
      ids.add(accountId);
    } else {
      ids.remove(accountId);
    }
    unawaited(ref.read(mainAccountsActionsProvider).setPicked(ids.toList()));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final candidates = ref.watch(mainAccountCandidatesProvider);
    final picked = {...?ref.watch(mainAccountIdsProvider)};
    final owner = ref.watch(mainAccountOwnerProvider);
    final viewer = ref.watch(currentPersonProvider);
    final canManage = ref.watch(canManagePeopleProvider);
    // Someone else's picks are theirs to change: a signed-in person changes
    // only their own unless they manage people.
    final canEdit = owner == null || owner.id == viewer?.id || canManage;
    final pickedVisible = {
      for (final account in candidates)
        if (picked.contains(account.id)) account.id,
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: false,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          leading: const Icon(LucideIcons.star, size: 20),
          title: Text(
            l10n.mainAccounts,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontSize: 16),
          ),
          subtitle: Text(l10n.mainAccountsSubtitle),
          children: [
            if (candidates.isEmpty)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.mainAccountsNoneToPick),
              ),
            for (final account in candidates)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(account.name),
                value: pickedVisible.contains(account.id),
                onChanged: canEdit
                    ? (on) => _toggle(ref, picked, account.id, on ?? false)
                    : null,
              ),
            if (candidates.isNotEmpty && pickedVisible.isEmpty)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.mainAccountsDefaultHint),
              ),
            if (!canEdit)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.mainAccountsOtherPersonHint),
              ),
          ],
        ),
      ),
    );
  }
}
