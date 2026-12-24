import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/feature_tile.dart';
import '../../../shared/widgets/state_views.dart';
import '../application/ayah_provider.dart';
import '../domain/ayah.dart';

/// The bookmarked ayat, newest first.
class SavedAyatPage extends ConsumerWidget {
  const SavedAyatPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = [
      for (final key in ref.watch(savedAyahProvider).reversed)
        if (key.split(':') case [final surah, final number])
          ?AyahRef.tryParse(surah, number),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Ayat Tersimpan')),
      body: SafeArea(
        child: saved.isEmpty
            ? const EmptyView(message: 'Belum ada ayat tersimpan.')
            : ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: saved.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
                itemBuilder: (context, index) {
                  final at = saved[index];
                  return Consumer(
                    builder: (context, ref, _) => FeatureTile(
                      title: at.label,
                      subtitle:
                          ref.watch(ayahProvider(at)).value?.meaning ?? '',
                      icon: Icons.bookmark,
                      tone: AppTone.sand,
                      onTap: () => context.go(
                        '${AppRoutes.ayatOfTheDay}/tersimpan/'
                        '${at.surah}/${at.number}',
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
