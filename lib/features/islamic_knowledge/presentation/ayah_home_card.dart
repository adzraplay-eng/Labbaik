import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/arabic_text.dart';
import '../../../shared/widgets/labbaik_card.dart';
import '../application/ayah_provider.dart';
import '../domain/ayah.dart';
import 'day_builder.dart';

/// "Ayat Hari Ini" on the Home page.
class AyahHomeCard extends ConsumerWidget {
  const AyahHomeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return DayBuilder(
      builder: (now) {
        final today = ayahForDay(now);
        final ayah = ref.watch(ayahProvider(today)).value;
        return LabbaikCard(
          onTap: () => context.go(AppRoutes.ayatOfTheDay),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Ayat Hari Ini',
                style: text.titleSmall?.copyWith(color: AppColors.darkGreen),
              ),
              Text(today.label, style: text.bodySmall),
              if (ayah != null) ...[
                const SizedBox(height: AppSpacing.sm),
                ArabicText(ayah.arabic, maxLines: 2),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  ayah.meaning,
                  style: text.bodyMedium,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Baca selengkapnya',
                style: text.labelLarge?.copyWith(color: AppColors.emerald),
              ),
            ],
          ),
        );
      },
    );
  }
}
