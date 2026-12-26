import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../shared/widgets/labbaik_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/state_views.dart';
import '../application/consultation_providers.dart';
import '../domain/consultation.dart';

/// The public, reviewed questions and answers, searchable and by category.
class FaqPage extends ConsumerStatefulWidget {
  const FaqPage({super.key});

  @override
  ConsumerState<FaqPage> createState() => _FaqPageState();
}

class _FaqPageState extends ConsumerState<FaqPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pertanyaan Umum')),
      body: SafeArea(
        child: switch (ref.watch(faqProvider)) {
          AsyncValue(:final value?) when value.isEmpty => const EmptyView(
            title: 'Belum ada tanya jawab',
            icon: Icons.help_outline,
          ),
          AsyncValue(:final value?) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  0,
                ),
                child: TextField(
                  onChanged: (text) => setState(() => _query = text),
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    hintText: 'Cari pertanyaan atau jawaban',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              Expanded(child: _results(value)),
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

  Widget _results(List<FaqEntry> all) {
    final query = _query.trim().toLowerCase();
    final found = [
      for (final entry in all)
        if (entry.question.toLowerCase().contains(query) ||
            entry.answer.toLowerCase().contains(query))
          entry,
    ];
    if (found.isEmpty) {
      // Scrolls, so an open keyboard cannot squeeze it into an overflow.
      return const SingleChildScrollView(
        child: EmptyView(
          title: 'Tidak ada yang cocok',
          message: 'Coba kata lain.',
          icon: Icons.search_off,
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        for (final category in consultationCategories)
          if (found.any((e) => e.category == category)) ...[
            SectionHeader(title: category),
            for (final entry in found)
              if (entry.category == category) ...[
                _FaqCard(entry, key: ValueKey(entry.id)),
                const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
              ],
            const SizedBox(height: AppSpacing.md),
          ],
      ],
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
