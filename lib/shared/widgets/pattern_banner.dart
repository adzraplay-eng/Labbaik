import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import 'islamic_pattern.dart';

/// A large banner with a soft gradient, the Islamic star pattern, and a thin
/// gold outline. Used for page headers and the Home hero card.
///
/// [trailing] is an optional illustration shown on the right.
class PatternBanner extends StatelessWidget {
  const PatternBanner({
    super.key,
    required this.child,
    this.trailing,
    this.gradient = AppColors.lightHeroGradient,
    this.patternColor,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
  });

  final Widget child;
  final Widget? trailing;
  final Gradient gradient;
  final Color? patternColor;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.lg);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: AppColors.mutedGold.withValues(alpha: 0.55)),
        boxShadow: [
          BoxShadow(
            color: AppColors.mutedGold.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: DecoratedBox(
          decoration: BoxDecoration(gradient: gradient),
          child: Stack(
            children: [
              Positioned.fill(
                child: IslamicPattern(
                  color:
                      patternColor ??
                      AppColors.mutedGold.withValues(alpha: 0.22),
                ),
              ),
              Padding(
                padding: padding,
                child: Row(
                  children: [
                    Expanded(child: child),
                    if (trailing != null) ...[
                      const SizedBox(width: AppSpacing.md),
                      trailing!,
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
