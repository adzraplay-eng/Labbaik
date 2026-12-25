import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/feature_tile.dart';
import '../data/deck_data.dart';

const paiGrades = ['X', 'XI', 'XII'];

/// What every class page holds. A section is empty until the real files or
/// links are supplied; nothing here is made up.
const _sections = [
  ('Materi PAI', Icons.menu_book_outlined),
  ('Rangkuman', Icons.summarize_outlined),
  ('Quizizz', Icons.quiz_outlined),
  ('Kisi-kisi STS', Icons.checklist_outlined),
  ('Kisi-kisi SAS', Icons.fact_check_outlined),
];

/// The list of classes.
class PaiPage extends StatelessWidget {
  const PaiPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _PaiScaffold(
      title: 'Materi PAI',
      children: [
        for (final (index, grade) in paiGrades.indexed)
          FeatureTile(
            title: 'Kelas $grade',
            subtitle: 'Materi, rangkuman, dan kisi-kisi',
            icon: Icons.school_outlined,
            tone: AppTone.values[index % AppTone.values.length],
            onTap: () => context.go('${AppRoutes.paiMaterials}/$grade'),
          ),
      ],
    );
  }
}

/// The learning page of one class.
class PaiGradePage extends StatelessWidget {
  const PaiGradePage({super.key, required this.grade});

  final String grade;

  @override
  Widget build(BuildContext context) {
    final decks = paiDecks.where((d) => d.grade == grade).length;
    return _PaiScaffold(
      title: 'Kelas $grade',
      children: [
        for (final (title, icon) in _sections)
          if (title == 'Materi PAI' && decks > 0)
            FeatureTile(
              title: title,
              subtitle: '$decks presentasi',
              icon: icon,
              tone: AppTone.mint,
              onTap: () =>
                  context.go('${AppRoutes.paiMaterials}/$grade/materi'),
            )
          else
            // No onTap: there is nothing to open yet.
            FeatureTile(title: title, subtitle: 'Belum tersedia', icon: icon),
      ],
    );
  }
}

class _PaiScaffold extends StatelessWidget {
  const _PaiScaffold({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: children.length,
          separatorBuilder: (_, _) =>
              const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
          itemBuilder: (_, index) => children[index],
        ),
      ),
    );
  }
}
