import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/arabic_text.dart';
import '../../../shared/widgets/labbaik_card.dart';
import '../../../shared/widgets/state_views.dart';
import '../data/doa_data.dart';
import 'doa_card.dart';

/// One doa in full: Arabic, Latin, meaning, source and keterangan.
class DoaDetailPage extends StatelessWidget {
  const DoaDetailPage({super.key, required this.doaId});

  final String doaId;

  @override
  Widget build(BuildContext context) {
    final doa = findDoa(doaId);
    if (doa == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyView(
          icon: Icons.search_off,
          title: AppStrings.doaMissing,
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(doa.title),
        actions: [SaveDoaButton(doaId: doa.id)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          if (doa.repeat != null)
            Align(
              alignment: Alignment.centerLeft,
              child: DoaChip(label: 'Dibaca ${doa.repeat}'),
            ),
          LabbaikCard(
            child: SizedBox(
              width: double.infinity,
              child: ArabicText(doa.arabic, fontSize: 30),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _Section(label: AppStrings.doaLatin, text: doa.latin, italic: true),
          _Section(
            label: AppStrings.doaMeaning,
            text: doa.translation,
            color: AppColors.goldDeep,
          ),
          if (doa.source != null)
            _Section(label: AppStrings.doaSourceLabel, text: doa.source!),
          if (doa.note != null)
            _Section(label: AppStrings.doaNoteLabel, text: doa.note!),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.label,
    required this.text,
    this.italic = false,
    this.color,
  });

  final String label;
  final String text;
  final bool italic;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.labelLarge?.copyWith(color: AppColors.emerald),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            text,
            style: textTheme.bodyLarge?.copyWith(
              color: color,
              fontStyle: italic ? FontStyle.italic : null,
            ),
          ),
        ],
      ),
    );
  }
}
