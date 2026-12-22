import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/feature_tile.dart';
import '../../../shared/widgets/state_views.dart';
import '../application/saved_doa_provider.dart';
import '../domain/doa.dart';
import 'doa_card.dart';

/// Ibadah → Doa Harian: search, the Semua / Tersimpan switch and the
/// categories. Searching shows matching doa from every category.
class DoaHomePage extends ConsumerStatefulWidget {
  const DoaHomePage({super.key, required this.section});

  final DoaSection section;

  @override
  ConsumerState<DoaHomePage> createState() => _DoaHomePageState();
}

class _DoaHomePageState extends ConsumerState<DoaHomePage> {
  final _search = TextEditingController();
  bool _savedTab = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final savedIds = ref.watch(savedDoaProvider);
    final query = _search.text.trim();

    final List<Widget> content;
    if (_savedTab) {
      final saved = widget.section.items
          .where((d) => savedIds.contains(d.id) && d.matches(query))
          .toList();
      content = saved.isEmpty
          ? [
              _padded(
                query.isEmpty
                    ? const EmptyView(
                        icon: Icons.bookmark_border,
                        title: AppStrings.doaNoSaved,
                        message: AppStrings.doaNoSavedHint,
                      )
                    : const EmptyView(
                        icon: Icons.search_off,
                        title: AppStrings.doaNotFound,
                        message: AppStrings.doaNotFoundHint,
                      ),
              ),
            ]
          : _cards(saved);
    } else if (query.isNotEmpty) {
      final found = widget.section.items
          .where((d) => d.matches(query))
          .toList();
      content = found.isEmpty
          ? [
              _padded(
                const EmptyView(
                  icon: Icons.search_off,
                  title: AppStrings.doaNotFound,
                  message: AppStrings.doaNotFoundHint,
                ),
              ),
            ]
          : _cards(found);
    } else {
      content = [
        for (final category in widget.section.categories) ...[
          FeatureTile(
            title: category.title,
            subtitle: '${category.items.length} doa · ${category.subtitle}',
            icon: category.icon,
            tone: category.tone,
            onTap: () =>
                context.push(widget.section.categoryRoute(category.id)),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        // The counter sits below dzikir pagi and petang.
        if (widget.section.basePath == AppRoutes.dhikr)
          FeatureTile(
            title: AppStrings.tasbihTitle,
            subtitle: AppStrings.tasbihSubtitle,
            icon: Icons.radio_button_checked,
            tone: AppTone.sand,
            onTap: () => context.push(AppRoutes.tasbih),
          ),
      ];
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.section.title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.lg,
        ),
        children: [
          TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: AppStrings.doaSearchHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Hapus pencarian',
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(_search.clear),
                    ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _TabSwitch(
            savedSelected: _savedTab,
            savedCount: savedIds.length,
            onChanged: (saved) => setState(() => _savedTab = saved),
          ),
          const SizedBox(height: AppSpacing.md),
          ...content,
        ],
      ),
    );
  }

  Widget _padded(Widget child) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xl),
    child: child,
  );

  List<Widget> _cards(List<Doa> doa) => [
    for (final d in doa) ...[
      DoaCard(
        doa: d,
        onTap: () => context.push(widget.section.detailRoute(d.id)),
      ),
      const SizedBox(height: AppSpacing.sm),
    ],
  ];
}

/// The "Semua | Tersimpan" switch.
class _TabSwitch extends StatelessWidget {
  const _TabSwitch({
    required this.savedSelected,
    required this.savedCount,
    required this.onChanged,
  });

  final bool savedSelected;
  final int savedCount;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.border.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        children: [
          _TabButton(
            label: AppStrings.doaTabAll,
            selected: !savedSelected,
            onTap: () => onChanged(false),
          ),
          _TabButton(
            label: savedCount == 0
                ? AppStrings.doaTabSaved
                : '${AppStrings.doaTabSaved} ($savedCount)',
            selected: savedSelected,
            onTap: () => onChanged(true),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            decoration: BoxDecoration(
              color: selected ? AppColors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: selected ? AppColors.emerald : AppColors.greyText,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
