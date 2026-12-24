import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/arabic_text.dart';
import '../../../shared/widgets/labbaik_card.dart';
import '../../../shared/widgets/state_views.dart';
import '../application/ayah_provider.dart';
import '../domain/ayah.dart';
import 'day_builder.dart';

const ayahSource =
    'Teks, terjemahan, dan tafsir lengkap: Kementerian Agama RI, melalui '
    'equran.id. Penjelasan singkat: Tafsir Jalalayn, melalui alquran.cloud.';

/// One ayah in full: today's, or the bookmarked one at [at].
class AyahPage extends ConsumerWidget {
  const AyahPage({super.key, this.at});

  final AyahRef? at;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chosen = at;
    if (chosen != null) return _page(context, ref, chosen, 'Ayat Tersimpan');
    return DayBuilder(
      builder: (today) =>
          _page(context, ref, ayahForDay(today), 'Ayat Hari Ini'),
    );
  }

  Widget _page(BuildContext context, WidgetRef ref, AyahRef of, String title) {
    final saved = ref.watch(savedAyahProvider).contains(of.key);
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            tooltip: saved ? 'Hapus dari tersimpan' : 'Simpan ayat',
            icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
            onPressed: () =>
                ref.read(savedAyahProvider.notifier).toggle(of.key),
          ),
        ],
      ),
      body: SafeArea(
        child: ref
            .watch(ayahProvider(of))
            .when(
              loading: () => const LoadingView(),
              error: (_, _) => ErrorView(
                title: 'Ayat gagal dimuat',
                message: of.label,
                onRetry: () => ref.invalidate(ayahProvider(of)),
              ),
              data: (ayah) => _AyahBody(ayah, showSavedLink: at == null),
            ),
      ),
    );
  }
}

class _AyahBody extends StatelessWidget {
  const _AyahBody(this.ayah, {required this.showSavedLink});

  final Ayah ayah;
  final bool showSavedLink;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text(
          ayah.ref.label,
          style: text.titleMedium?.copyWith(color: AppColors.darkGreen),
        ),
        const SizedBox(height: AppSpacing.md),
        LabbaikCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ArabicText(ayah.arabic, fontSize: 28),
              const SizedBox(height: AppSpacing.md),
              Text(
                ayah.latin,
                style: text.bodyMedium?.copyWith(
                  color: AppColors.emerald,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(ayah.meaning, style: text.bodyLarge),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        LabbaikCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Penjelasan singkat', style: text.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              Text(ayah.summary, style: text.bodyMedium),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _Tafsir(ayah.tafsir, key: ValueKey(ayah.ref)),
        const SizedBox(height: AppSpacing.md),
        Text(ayahSource, style: text.bodySmall),
        if (showSavedLink) ...[
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            icon: const Icon(Icons.bookmarks_outlined),
            label: const Text('Ayat tersimpan'),
            onPressed: () => context.go('${AppRoutes.ayatOfTheDay}/tersimpan'),
          ),
        ],
      ],
    );
  }
}

/// The long tafsir, closed until the reader asks for it.
class _Tafsir extends StatefulWidget {
  const _Tafsir(this.tafsir, {super.key});

  final String tafsir;

  @override
  State<_Tafsir> createState() => _TafsirState();
}

class _TafsirState extends State<_Tafsir> {
  var _open = false;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return LabbaikCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextButton.icon(
            icon: Icon(_open ? Icons.expand_less : Icons.expand_more),
            label: Text(_open ? 'Tutup tafsir' : 'Baca tafsir lengkap'),
            onPressed: () => setState(() => _open = !_open),
          ),
          if (_open)
            for (final paragraph in widget.tafsir.split('\n'))
              if (paragraph.trim().isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(paragraph.trim(), style: text.bodyMedium),
              ],
        ],
      ),
    );
  }
}
