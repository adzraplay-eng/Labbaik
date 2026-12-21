import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/arabic_text.dart';
import '../../../shared/widgets/labbaik_card.dart';
import '../application/saved_doa_provider.dart';
import '../domain/doa.dart';

/// One doa as a card: Arabic, Latin, meaning (in gold), the source and a
/// bookmark. Long texts are cut; tapping opens the full doa.
class DoaCard extends ConsumerWidget {
  const DoaCard({super.key, required this.doa, required this.onTap});

  final Doa doa;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final source = doa.source;
    return LabbaikCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  doa.title,
                  style: textTheme.titleSmall?.copyWith(color: AppColors.emerald),
                ),
              ),
              if (doa.repeat != null) ...[
                DoaChip(label: 'Dibaca ${doa.repeat}'),
                const SizedBox(width: AppSpacing.xs),
              ],
              SaveDoaButton(doaId: doa.id),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: ArabicText(doa.arabic, fontSize: 24, maxLines: 4),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            doa.latin,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            doa.translation,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodyMedium?.copyWith(color: AppColors.goldDeep),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              if (source != null) Flexible(child: DoaChip(label: shortSource(source))),
              const Spacer(),
              Text(
                AppStrings.doaSeeFull,
                style: textTheme.labelMedium?.copyWith(color: AppColors.emerald),
              ),
              const Icon(Icons.chevron_right, size: 18, color: AppColors.emerald),
            ],
          ),
        ],
      ),
    );
  }
}

/// The bookmark button. Gold and filled when the doa is saved.
class SaveDoaButton extends ConsumerWidget {
  const SaveDoaButton({super.key, required this.doaId});

  final String doaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(savedDoaProvider).contains(doaId);
    return IconButton(
      tooltip: saved ? AppStrings.doaUnsave : AppStrings.doaSave,
      visualDensity: VisualDensity.compact,
      onPressed: () => ref.read(savedDoaProvider.notifier).toggle(doaId),
      icon: Icon(
        saved ? Icons.bookmark : Icons.bookmark_border,
        color: saved ? AppColors.mutedGold : AppColors.greyText,
      ),
    );
  }
}

/// A small rounded label, for the source and "Dibaca 3x".
class DoaChip extends StatelessWidget {
  const DoaChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.goldLight.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: AppColors.goldDeep),
      ),
    );
  }
}
