import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/feature_tile.dart';
import '../../../shared/widgets/state_views.dart';
import '../application/hadith_provider.dart';
import '../data/hadith_index.dart';

/// The bookmarked hadith, newest first.
class SavedHadithPage extends ConsumerWidget {
  const SavedHadithPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = [
      for (final key in ref.watch(savedHadithProvider).reversed)
        if (hadithIds.contains(int.tryParse(key))) int.parse(key),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Hadis Tersimpan')),
      body: SafeArea(
        child: saved.isEmpty
            ? const EmptyView(message: 'Belum ada hadis tersimpan.')
            : ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: saved.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
                itemBuilder: (context, index) {
                  final id = saved[index];
                  return Consumer(
                    builder: (context, ref, _) {
                      final hadith = ref.watch(hadithProvider(id)).value;
                      final words = hadith?.translation ?? '';
                      return FeatureTile(
                        title: hadith == null
                            ? 'Hadis'
                            : '${hadith.grade} ${hadith.source}',
                        subtitle: words.length > 120
                            ? '${words.substring(0, 120)}…'
                            : words,
                        icon: Icons.bookmark,
                        tone: AppTone.lilac,
                        onTap: () => context.go(
                          '${AppRoutes.hadithOfTheDay}/tersimpan/$id',
                        ),
                      );
                    },
                  );
                },
              ),
      ),
    );
  }
}
