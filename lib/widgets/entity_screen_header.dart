import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_theme.dart';

/// Page title row with an optional trailing create button (upper right).
class EntityScreenHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? createLabel;
  final VoidCallback? onCreate;
  final List<Widget> trailing;
  final Widget? leading;

  const EntityScreenHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.createLabel,
    this.onCreate,
    this.trailing = const [],
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final narrow = MediaQuery.sizeOf(context).width < 600;
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: context.textTheme.titleLarge?.copyWith(
            fontSize: narrow ? 26 : 30,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.6,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(subtitle!, style: TextStyle(color: colors.text2, fontSize: 15)),
        ],
      ],
    );
    final titleBlock = leading == null
        ? heading
        : Row(
            children: [
              leading!,
              const SizedBox(width: 14),
              Flexible(child: heading),
            ],
          );
    final createButton = onCreate != null && createLabel != null
        ? Tooltip(
            message: createLabel!,
            child: ElevatedButton.icon(
              onPressed: onCreate,
              icon: const Icon(LucideIcons.plus, size: 18),
              label: Text(createLabel!),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(horizontal: 18),
                shape: const StadiumBorder(),
                // styleFrom's textStyle replaces the theme label style, so the
                // body family must be named or the label falls back to the
                // platform font.
                textStyle: const TextStyle(
                  fontFamily: AppTypography.bodyFont,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
                backgroundColor: colors.accent.strong,
                foregroundColor: Colors.white,
              ),
            ),
          )
        : null;

    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (narrow) ...[
            titleBlock,
            if (createButton != null) ...[
              const SizedBox(height: 12),
              createButton,
            ],
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: titleBlock),
                if (createButton != null) ...[
                  const SizedBox(width: 12),
                  createButton,
                ],
              ],
            ),
          if (trailing.isNotEmpty) ...[
            const SizedBox(height: 12),
            // Wraps instead of scrolling so no chip label is cut at 834.
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: trailing,
            ),
          ],
        ],
      ),
    );
  }
}
