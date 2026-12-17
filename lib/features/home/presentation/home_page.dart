import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/services/backend/backend_status.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_format.dart';
import '../../../shared/widgets/arabic_text.dart';
import '../../../shared/widgets/illustrations.dart';
import '../../../shared/widgets/labbaik_card.dart';
import '../../../shared/widgets/pattern_banner.dart';
import '../../../shared/widgets/section_header.dart';

/// Phase 2 home page: shows the design system and links to every main
/// section so routing can be tested. The real Home dashboard (prayer times,
/// Ayat and Hadith of the Day, ...) replaces the middle part in Phase 4.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backendStatus = ref.watch(backendStatusProvider);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            const _GreetingHeader(),
            const SizedBox(height: AppSpacing.lg),
            const _HeroBanner(),
            const SizedBox(height: AppSpacing.xl),
            const SectionHeader(title: AppStrings.mainSections),
            _SectionRow(first: _sections[0], second: _sections[1]),
            const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
            _SectionRow(first: _sections[2], second: _sections[3]),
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
  const _GreetingHeader();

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
                AppDateFormat.fullDate(DateTime.now()),
                style: textTheme.bodySmall,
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

class _Section {
  const _Section(this.title, this.subtitle, this.icon, this.route, this.tone);

  final String title;
  final String subtitle;
  final IconData icon;
  final String route;
  final AppTone tone;
}

const _sections = [
  _Section(
    AppStrings.ibadah,
    'Jadwal salat, doa, dzikir, jurnal',
    Icons.mosque_outlined,
    AppRoutes.ibadah,
    AppTone.mint,
  ),
  _Section(
    AppStrings.sedekah,
    'Palestina, Seribu Sehari, Masjid',
    Icons.volunteer_activism_outlined,
    AppRoutes.sedekah,
    AppTone.rose,
  ),
  _Section(
    AppStrings.knowledge,
    'Ayat, hadis, kisah nabi, PAI',
    Icons.menu_book_outlined,
    AppRoutes.knowledge,
    AppTone.sand,
  ),
  _Section(
    AppStrings.profile,
    'Akun, bookmark, riwayat',
    Icons.person_outline,
    AppRoutes.profile,
    AppTone.sky,
  ),
];

/// Two section cards side by side with equal height.
class _SectionRow extends StatelessWidget {
  const _SectionRow({required this.first, required this.second});

  final _Section first;
  final _Section second;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _SectionCard(section: first)),
          const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
          Expanded(child: _SectionCard(section: second)),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.section});

  final _Section section;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tone = section.tone;
    return LabbaikCard(
      tone: tone,
      showPattern: true,
      onTap: () => context.push(section.route),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.goldLight, width: 2),
            ),
            child: Icon(section.icon, color: tone.foreground),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            section.title,
            style: textTheme.titleSmall?.copyWith(color: tone.foreground),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(section.subtitle, style: textTheme.bodySmall),
        ],
      ),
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
