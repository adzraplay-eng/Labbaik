import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_features.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/feature_tile.dart';
import '../../../shared/widgets/labbaik_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/tab_page.dart';

/// The Sedekah tab: the three donation programs, the mosque documentation
/// page, and a transparency card.
///
/// No donation total is shown. CLAUDE.md allows only verified totals, and
/// verification does not exist until Phase 6, so the card says so honestly.
class SedekahPage extends StatelessWidget {
  const SedekahPage({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return TabPage(
      title: AppStrings.sedekah,
      subtitle: 'Berbagi kebaikan, sedikit demi sedikit.',
      tone: AppTone.rose,
      children: [
        const SectionHeader(title: 'Program sedekah'),
        const FeatureLinkList(links: sedekahPrograms),
        const SizedBox(height: AppSpacing.sm),
        const SectionHeader(title: 'Transparansi'),
        const FeatureLinkList(links: [helpedMosquesFeature]),
        LabbaikCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Total donasi terverifikasi', style: textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Belum ada data terverifikasi. Angka akan tampil di sini '
                'setelah bendahara memverifikasi donasi.',
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
        LabbaikCard(
          tone: AppTone.sand,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: AppTone.sand.foreground),
              const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
              Expanded(
                child: Text(
                  'Donasi dikonfirmasi lewat formulir resmi dan dibayar '
                  'melalui QRIS resmi. Donasi dianggap sah setelah '
                  'diverifikasi, bukan hanya setelah formulir dikirim.',
                  style: textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
