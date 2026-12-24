import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/feature_tile.dart';
import '../data/guide_data.dart';

/// Shown on the list and on every guide.
const guideNotice =
    'Materi ini belum direview guru PAI. Tanyakan kepada guru bila ragu.';

const _icons = {
  'wudhu': Icons.water_drop_outlined,
  'tayamum': Icons.back_hand_outlined,
  'mandi': Icons.shower_outlined,
  'salat': Icons.mosque_outlined,
  'zikir': Icons.auto_awesome_outlined,
  'puasa': Icons.nightlight_outlined,
  'haid': Icons.favorite_outline,
};

/// The list of guides.
class GuidesPage extends StatelessWidget {
  const GuidesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Panduan Ibadah')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Text(guideNotice, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: AppSpacing.md),
            for (final (index, guide) in worshipGuides.indexed) ...[
              FeatureTile(
                title: guide.title,
                subtitle: guide.subtitle,
                icon: _icons[guide.id] ?? Icons.menu_book_outlined,
                tone: AppTone.values[index % AppTone.values.length],
                onTap: () =>
                    context.go('${AppRoutes.worshipGuides}/${guide.id}'),
              ),
              const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
            ],
          ],
        ),
      ),
    );
  }
}
