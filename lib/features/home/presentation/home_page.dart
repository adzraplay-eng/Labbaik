import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_features.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/services/backend/backend_status.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_format.dart';
import '../../../shared/models/feature_link.dart';
import '../../../shared/widgets/arabic_text.dart';
import '../../../shared/widgets/feature_tile.dart';
import '../../../shared/widgets/illustrations.dart';
import '../../../shared/widgets/labbaik_card.dart';
import '../../../shared/widgets/pattern_banner.dart';
import '../../../shared/widgets/section_header.dart';
import '../../authentication/presentation/auth_providers.dart';

/// The Home dashboard (CLAUDE.md feature 10).
///
/// Phase 4 builds the layout and navigation only. Prayer times, the daily
/// verse and hadith, and worship progress show clearly labelled "Segera"
/// cards: nothing here is invented data.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backendStatus = ref.watch(backendStatusProvider);
    final name = ref.watch(authStateProvider).value?.name;
    final firstName = (name == null || name.trim().isEmpty)
        ? null
        : name.trim().split(RegExp(r'\s+')).first;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            _GreetingHeader(firstName: firstName),
            const SizedBox(height: AppSpacing.lg),
            const _HeroBanner(),
            const SizedBox(height: AppSpacing.md),
            const _NextPrayerCard(),
            const SizedBox(height: AppSpacing.lg),
            const SectionHeader(title: 'Akses cepat'),
            _QuickAccessRow(
              links: [
                ibadahFeatures[0],
                ibadahFeatures[1],
                ibadahFeatures[2],
                ibadahFeatures[4],
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            const SectionHeader(title: 'Hari ini'),
            _TodayTile(link: knowledgeFeatures[0]),
            const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
            _TodayTile(link: knowledgeFeatures[1]),
            const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
            FeatureTile(
              title: 'Progres ibadah hari ini',
              subtitle: 'Ringkasan jurnal ibadahmu',
              icon: Icons.edit_note_outlined,
              tone: AppTone.mint,
              comingSoon: true,
              onTap: () => context.go(AppRoutes.journal),
            ),
            const SizedBox(height: AppSpacing.lg),
            const SectionHeader(title: 'Kebaikan'),
            FeatureTile(
              title: AppStrings.sedekah,
              subtitle: 'Palestina, Seribu Sehari, dan masjid',
              icon: Icons.volunteer_activism_outlined,
              tone: AppTone.rose,
              onTap: () => context.go(AppRoutes.sedekah),
            ),
            const SizedBox(height: AppSpacing.lg),
            const SectionHeader(title: 'Pengumuman'),
            const LabbaikCard(child: Text('Belum ada pengumuman.')),
            const SizedBox(height: AppSpacing.lg),
            _BackendStatusLine(status: backendStatus),
          ],
        ),
      ),
    );
  }
}

/// Gold "L" avatar, greeting, and today's date, like the top of the prototype.
class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({this.firstName});

  final String? firstName;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.goldGradient,
            border: Border.all(color: AppColors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: AppColors.mutedGold.withValues(alpha: 0.35),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Text(
            'L',
            style: textTheme.headlineSmall?.copyWith(
              color: AppColors.darkGreen,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppStrings.greeting, style: textTheme.headlineSmall),
              Text(
                [
                  ?firstName,
                  AppDateFormat.fullDate(DateTime.now()),
                ].join(' · '),
                style: textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return PatternBanner(
      trailing: const KaabaIllustration(size: 84),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ArabicText(
            AppStrings.appNameArabic,
            fontSize: 30,
            color: AppColors.goldDeep,
            textAlign: TextAlign.left,
          ),
          Text(
            AppStrings.appName,
            style: textTheme.displaySmall?.copyWith(color: AppColors.darkGreen),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            AppStrings.tagline,
            style: textTheme.bodyMedium?.copyWith(color: AppColors.emerald),
          ),
        ],
      ),
    );
  }
}

/// Next prayer and countdown. Real times need location and a calculation
/// library (Phase 5), and invented times are forbidden, so this says so.
class _NextPrayerCard extends StatelessWidget {
  const _NextPrayerCard();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tone = AppTone.mint;
    return LabbaikCard(
      tone: tone,
      showPattern: true,
      onTap: () => context.go(AppRoutes.prayerTimes),
      child: Row(
        children: [
          Icon(Icons.schedule_outlined, color: tone.foreground, size: 32),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Waktu salat berikutnya',
                  style: textTheme.titleSmall?.copyWith(color: tone.foreground),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Jadwal sesuai lokasimu belum aktif. '
                  'Fitur ini dibangun di Fase 5.',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: tone.foreground),
        ],
      ),
    );
  }
}

class _QuickAccessRow extends StatelessWidget {
  const _QuickAccessRow({required this.links});

  final List<FeatureLink> links;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final link in links) Expanded(child: _QuickAccessItem(link: link)),
      ],
    );
  }
}

class _QuickAccessItem extends StatelessWidget {
  const _QuickAccessItem({required this.link});

  final FeatureLink link;

  @override
  Widget build(BuildContext context) {
    final tone = link.tone;
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.md),
      onTap: () => context.go(link.route),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: tone.background,
                shape: BoxShape.circle,
                border: Border.all(color: tone.border),
              ),
              child: Icon(link.icon, color: tone.foreground),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              link.title,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _TodayTile extends StatelessWidget {
  const _TodayTile({required this.link});

  final FeatureLink link;

  @override
  Widget build(BuildContext context) {
    return FeatureTile(
      title: link.title,
      subtitle: link.subtitle,
      icon: link.icon,
      tone: link.tone,
      comingSoon: !link.available,
      onTap: () => context.go(link.route),
    );
  }
}

class _BackendStatusLine extends StatelessWidget {
  const _BackendStatusLine({required this.status});

  final BackendStatus status;

  @override
  Widget build(BuildContext context) {
    final (icon, text) = switch (status) {
      BackendStatus.notConfigured => (
        Icons.cloud_off_outlined,
        'Server belum terhubung (akun belum aktif).',
      ),
      BackendStatus.connected => (
        Icons.cloud_done_outlined,
        'Server terhubung.',
      ),
      BackendStatus.failed => (
        Icons.cloud_off_outlined,
        'Gagal terhubung ke server.',
      ),
    };
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.greyText),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
    );
  }
}
