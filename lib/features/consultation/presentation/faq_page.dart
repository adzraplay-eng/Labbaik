import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../shared/widgets/labbaik_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/state_views.dart';
import '../application/consultation_providers.dart';
import '../domain/consultation.dart';

/// The public, reviewed questions and answers, by category.
class FaqPage extends ConsumerWidget {
  const FaqPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tanya Jawab')),
      body: SafeArea(
        child: switch (ref.watch(faqProvider)) {
          AsyncValue(:final value?) when value.isEmpty => const EmptyView(
            title: 'Belum ada tanya jawab',
            icon: Icons.help_outline,
          ),
          AsyncValue(:final value?) => ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              for (final category in consultationCategories)
                if (value.any((e) => e.category == category)) ...[
                  SectionHeader(title: category),
                  for (final entry in value)
                    if (entry.category == category) ...[
                      _FaqCard(entry, key: ValueKey(entry.id)),
                      const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
                    ],
                  const SizedBox(height: AppSpacing.md),
                ],
            ],
          ),
          AsyncValue(hasError: true) => ErrorView(
            message: 'Tanya jawab tidak bisa dimuat.',
            onRetry: () => ref.invalidate(faqProvider),
          ),
          _ => const LoadingView(),
        },
      ),
    );
  }
}

class _FaqCard extends StatelessWidget {
  const _FaqCard(this.entry, {super.key});

  final FaqEntry entry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return LabbaikCard(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        title: Text(entry.question, style: textTheme.titleSmall),
        shape: const Border(),
        collapsedShape: const Border(),
        childrenPadding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md,
        ),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(entry.answer),
          if (entry.explanation.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(entry.explanation),
          ],
          if (entry.reference.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text('Rujukan: ${entry.reference}', style: textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}
