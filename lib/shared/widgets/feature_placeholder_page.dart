import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import 'illustrations.dart';
import 'pattern_banner.dart';
import 'state_views.dart';

/// A temporary page for features whose real screens come in Phase 5 or later.
/// It lets us test navigation now without pretending a feature exists.
///
/// It already uses the final page layout: a patterned header banner in the
/// section's colour [tone], followed by the content.
class FeaturePlaceholderPage extends StatelessWidget {
  const FeaturePlaceholderPage({
    super.key,
    required this.title,
    required this.icon,
    required this.plannedPhase,
    required this.tone,
  });

  final String title;
  final IconData icon;
  final String plannedPhase;
  final AppTone tone;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md,
        ),
        children: [
          PatternBanner(
            gradient: tone.gradient,
            patternColor: tone.foreground.withValues(alpha: 0.13),
            trailing: LanternIllustration(size: 70, glass: tone.background),
            child: Text(
              title,
              style: textTheme.headlineMedium?.copyWith(color: tone.foreground),
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          EmptyView(
            icon: icon,
            title: AppStrings.comingSoon,
            message: 'Halaman "$title" akan dibangun pada $plannedPhase.',
          ),
        ],
      ),
    );
  }
}
