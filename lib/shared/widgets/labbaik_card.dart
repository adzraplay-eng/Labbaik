import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import 'islamic_pattern.dart';

/// The standard rounded card.
///
/// - No [tone]: a plain white card.
/// - With a [tone]: a soft pastel card (mint, sand, rose, sky, lilac).
/// - [showPattern]: adds the faint Islamic star pattern behind the content.
class LabbaikCard extends StatelessWidget {
  const LabbaikCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.tone,
    this.showPattern = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final AppTone? tone;
  final bool showPattern;

  @override
  Widget build(BuildContext context) {
    final tone = this.tone;
    Widget content = Padding(padding: padding, child: child);
    if (showPattern) {
      content = Stack(
        children: [
          Positioned.fill(
            child: IslamicPattern(
              color:
                  tone?.pattern ?? AppColors.mutedGold.withValues(alpha: 0.12),
            ),
          ),
          content,
        ],
      );
    }

    return Card(
      color: tone?.background,
      shape: tone == null
          ? null
          : RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              side: BorderSide(color: tone.border),
            ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: content),
    );
  }
}
