import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/feature_tile.dart';
import '../application/materials_provider.dart';
import '../data/deck_data.dart';
import '../domain/pai_material.dart';

const paiGrades = ['X', 'XI', 'XII'];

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

/// The learning page of one class. A section shows "Belum tersedia" until it
/// has a bundled deck or something published from the admin dashboard.
class PaiGradePage extends ConsumerWidget {
  const PaiGradePage({super.key, required this.grade});

  final String grade;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final materials = ref.watch(materialsProvider);
    final decks = paiDecks.where((d) => d.grade == grade).length;
    return _PaiScaffold(
      title: 'Kelas $grade',
      children: [
        for (final section in PaiSection.values)
          _tile(
            context,
            section,
            (materials.value ?? const [])
                    .where((m) => m.grade == grade && m.section == section)
                    .length +
                (section == PaiSection.materi ? decks : 0),
            materials.hasError ? 'Tidak bisa dimuat' : 'Belum tersedia',
          ),
      ],
    );
  }

  Widget _tile(
    BuildContext context,
    PaiSection section,
    int count,
    String empty,
  ) => FeatureTile(
    title: section.label,
    subtitle: count == 0 ? empty : '$count materi',
    icon: section.icon,
    tone: count == 0 ? null : AppTone.mint,
    // No onTap when empty: there is nothing to open yet.
    onTap: count == 0
        ? null
        : () => context.go('${AppRoutes.paiMaterials}/$grade/${section.slug}'),
  );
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
