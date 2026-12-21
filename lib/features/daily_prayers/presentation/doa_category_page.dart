import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/routing/app_routes.dart';
import '../../../shared/widgets/state_views.dart';
import '../data/doa_data.dart';
import 'doa_card.dart';

/// All doa of one category, as cards.
class DoaCategoryPage extends StatelessWidget {
  const DoaCategoryPage({super.key, required this.categoryId});

  final String categoryId;

  @override
  Widget build(BuildContext context) {
    final category = findDoaCategory(categoryId);
    if (category == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyView(
          icon: Icons.search_off,
          title: AppStrings.doaCategoryMissing,
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(category.title)),
      body: ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: category.items.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, i) {
          final doa = category.items[i];
          return DoaCard(
            doa: doa,
            onTap: () => context.push(AppRoutes.dailyPrayerDetail(doa.id)),
          );
        },
      ),
    );
  }
}
