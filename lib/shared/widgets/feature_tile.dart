import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../models/feature_link.dart';
import 'labbaik_card.dart';

/// A tappable row card: round icon, title, short description and a chevron.
/// Pass no [tone] for a plain white card. With no [onTap] the chevron is
/// hidden, which is how not-yet-available items are shown.
class FeatureTile extends StatelessWidget {
  const FeatureTile({
    super.key,
    required this.title,
    required this.icon,
    this.subtitle,
    this.tone,
    this.onTap,
    this.comingSoon = false,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final AppTone? tone;
  final VoidCallback? onTap;

  /// Shows a small "Segera" badge.
  final bool comingSoon;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final foreground = tone?.foreground ?? AppColors.emerald;
    final subtitle = this.subtitle;

    return LabbaikCard(
      tone: tone,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + AppSpacing.xs,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.goldLight, width: 2),
            ),
            child: Icon(icon, color: foreground),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleSmall?.copyWith(color: foreground),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle, style: textTheme.bodySmall),
                ],
              ],
            ),
          ),
          if (comingSoon) ...[
            const SizedBox(width: AppSpacing.sm),
            const _SoonBadge(),
          ],
          if (onTap != null) ...[
            const SizedBox(width: AppSpacing.xs),
            Icon(Icons.chevron_right, color: foreground),
          ],
        ],
      ),
    );
  }
}

class _SoonBadge extends StatelessWidget {
  const _SoonBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.goldLight.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        AppStrings.comingSoonBadge,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: AppColors.goldDeep),
      ),
    );
  }
}

/// A vertical list of [FeatureTile]s that open the given [links].
class FeatureLinkList extends StatelessWidget {
  const FeatureLinkList({super.key, required this.links});

  final List<FeatureLink> links;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final link in links)
          Padding(
            padding: const EdgeInsets.only(
              bottom: AppSpacing.sm + AppSpacing.xs,
            ),
            child: FeatureTile(
              title: link.title,
              subtitle: link.subtitle,
              icon: link.icon,
              tone: link.tone,
              comingSoon: !link.available,
              onTap: () => context.go(link.route),
            ),
          ),
      ],
    );
  }
}
