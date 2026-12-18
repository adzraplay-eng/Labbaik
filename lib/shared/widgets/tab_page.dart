import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import 'illustrations.dart';
import 'pattern_banner.dart';

/// The layout shared by the main tab pages (Ibadah, Sedekah, Pengetahuan):
/// a coloured banner with the title, then the page content.
class TabPage extends StatelessWidget {
  const TabPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.tone,
    required this.children,
  });

  final String title;
  final String subtitle;
  final AppTone tone;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            PatternBanner(
              gradient: tone.gradient,
              patternColor: tone.foreground.withValues(alpha: 0.13),
              trailing: LanternIllustration(size: 70, glass: tone.background),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textTheme.headlineMedium?.copyWith(
                      color: tone.foreground,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(subtitle, style: textTheme.bodyMedium),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            ...children,
          ],
        ),
      ),
    );
  }
}
