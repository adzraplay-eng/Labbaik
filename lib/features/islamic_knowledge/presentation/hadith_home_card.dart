import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/labbaik_card.dart';
import '../application/hadith_provider.dart';
import '../domain/hadith.dart';
import 'day_builder.dart';

/// "Hadis Hari Ini" on the Home page.
class HadithHomeCard extends ConsumerWidget {
  const HadithHomeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return DayBuilder(
      builder: (today) {
        final hadith = ref.watch(hadithProvider(hadithForDay(today))).value;
        return LabbaikCard(
          onTap: () => context.go(AppRoutes.hadithOfTheDay),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Hadis Hari Ini',
                style: text.titleSmall?.copyWith(color: AppColors.darkGreen),
              ),
              if (hadith != null) ...[
                Text('${hadith.grade} ${hadith.source}', style: text.bodySmall),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  hadith.translation,
                  style: text.bodyMedium,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Baca hadisnya',
                style: text.labelLarge?.copyWith(color: AppColors.emerald),
              ),
            ],
          ),
        );
      },
    );
  }
}
