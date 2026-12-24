import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/arabic_text.dart';
import '../../../shared/widgets/labbaik_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/state_views.dart';
import '../data/guide_data.dart';
import '../domain/guide.dart';
import 'guides_page.dart';

/// One guide, read from top to bottom.
class GuidePage extends StatelessWidget {
  const GuidePage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final guide = worshipGuides.where((g) => g.id == id).firstOrNull;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(guide?.title ?? 'Panduan Ibadah')),
      body: SafeArea(
        child: guide == null
            ? const EmptyView(message: 'Panduan tidak ditemukan.')
            : ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  Text(guideNotice, style: text.bodySmall),
                  for (final section in guide.sections) ...[
                    const SizedBox(height: AppSpacing.lg),
                    SectionHeader(title: section.title),
                    for (final item in section.items) ...[
                      _Item(item),
                      const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
                    ],
                  ],
                  const SizedBox(height: AppSpacing.md),
                  Text('Sumber', style: text.titleSmall),
                  for (final source in guide.sources)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xs),
                      child: Text('• $source', style: text.bodySmall),
                    ),
                ],
              ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item(this.item);

  final GuideItem item;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return LabbaikCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            item.title,
            style: text.titleSmall?.copyWith(color: AppColors.darkGreen),
          ),
          if (item.text.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(item.text, style: text.bodyMedium),
          ],
          if (item.arabic != null) ...[
            const SizedBox(height: AppSpacing.md),
            ArabicText(item.arabic!),
            const SizedBox(height: AppSpacing.sm),
            Text(
              item.latin!,
              style: text.bodyMedium?.copyWith(
                color: AppColors.emerald,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(item.meaning!, style: text.bodyMedium),
          ],
          if (item.source != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(item.source!, style: text.bodySmall),
          ],
        ],
      ),
    );
  }
}
