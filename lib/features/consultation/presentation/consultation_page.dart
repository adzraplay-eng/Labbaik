import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_format.dart';
import '../../../shared/widgets/feature_tile.dart';
import '../../../shared/widgets/labbaik_button.dart';
import '../../../shared/widgets/labbaik_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/state_views.dart';
import '../application/consultation_providers.dart';
import '../domain/consultation.dart';

/// Konsultasi Islami: what it is, the way to ask, and the user's own questions.
class ConsultationPage extends ConsumerWidget {
  const ConsultationPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Konsultasi Islami')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            const Text(
              'Tanyakan hal seputar Islam secara pribadi. Tim Rohis '
              'mengonsultasikannya dengan guru PAI, lalu menjawab di sini.',
            ),
            const SizedBox(height: AppSpacing.lg),
            LabbaikButton(
              label: 'Tanya',
              icon: Icons.edit_outlined,
              onPressed: () => context.go('${AppRoutes.consultation}/tanya'),
            ),
            const SizedBox(height: AppSpacing.md),
            FeatureTile(
              title: 'Pertanyaan Umum',
              subtitle: 'Lihat pertanyaan yang sering diajukan',
              icon: Icons.help_outline,
              onTap: () => context.go(AppRoutes.faq),
            ),
            const SizedBox(height: AppSpacing.lg),
            const SectionHeader(title: 'Riwayat Konsultasi'),
            ...switch (ref.watch(consultationsProvider)) {
              AsyncValue(:final value?) when value.isEmpty => const [
                EmptyView(
                  title: 'Belum ada pertanyaan',
                  message: 'Pertanyaan yang kamu kirim muncul di sini.',
                  icon: Icons.forum_outlined,
                ),
              ],
              AsyncValue(:final value?) => [
                for (final question in value) ...[
                  QuestionCard(
                    question: question,
                    maxLines: 2,
                    onTap: () =>
                        context.go('${AppRoutes.consultation}/${question.id}'),
                  ),
                  const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
                ],
              ],
              AsyncValue(hasError: true) => [
                ErrorView(
                  message: 'Pertanyaan tidak bisa dimuat.',
                  onRetry: () => ref.invalidate(consultationsOfProvider),
                ),
              ],
              _ => const [LoadingView()],
            },
          ],
        ),
      ),
    );
  }
}

/// One question: its status, category, text and date.
class QuestionCard extends StatelessWidget {
  const QuestionCard({
    super.key,
    required this.question,
    this.maxLines,
    this.onTap,
  });

  final Consultation question;
  final int? maxLines;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tone = switch (question.status) {
      ConsultationStatus.waiting => AppTone.sand,
      ConsultationStatus.consulting => AppTone.sky,
      ConsultationStatus.answered => AppTone.mint,
    };
    return LabbaikCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: tone.background,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(
                question.status.label,
                style: textTheme.labelSmall?.copyWith(color: tone.foreground),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            question.question,
            maxLines: maxLines,
            overflow: maxLines == null ? null : TextOverflow.ellipsis,
            style: textTheme.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${question.category} · '
            '${AppDateFormat.fullDate(question.createdAt)}',
            style: textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
