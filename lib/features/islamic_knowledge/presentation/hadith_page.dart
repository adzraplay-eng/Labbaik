import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/arabic_text.dart';
import '../../../shared/widgets/labbaik_card.dart';
import '../../../shared/widgets/state_views.dart';
import '../application/hadith_provider.dart';
import '../data/hadith_index.dart';
import '../domain/hadith.dart';
import 'day_builder.dart';

const hadithSourceNote =
    'Sumber: HadeethEnc.com, terjemahan Indonesia $hadithVersion.';

/// One hadith in full: today's, or the bookmarked one with [id].
class HadithPage extends ConsumerWidget {
  const HadithPage({super.key, this.id});

  final int? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chosen = id;
    if (chosen != null) return _page(context, ref, chosen, 'Hadis Tersimpan');
    return DayBuilder(
      builder: (today) =>
          _page(context, ref, hadithForDay(today), 'Hadis Hari Ini'),
    );
  }

  Widget _page(BuildContext context, WidgetRef ref, int of, String title) {
    final saved = ref.watch(savedHadithProvider).contains('$of');
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            tooltip: saved ? 'Hapus dari tersimpan' : 'Simpan hadis',
            icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
            onPressed: () =>
                ref.read(savedHadithProvider.notifier).toggle('$of'),
          ),
        ],
      ),
      body: SafeArea(
        child: ref
            .watch(hadithProvider(of))
            .when(
              loading: () => const LoadingView(),
              error: (_, _) => ErrorView(
                message: 'Hadis gagal dimuat.',
                onRetry: () => ref.invalidate(hadithProvider(of)),
              ),
              data: (hadith) => _HadithBody(
                hadith,
                key: ValueKey(hadith.id),
                showSavedLink: id == null,
              ),
            ),
      ),
    );
  }
}

class _HadithBody extends StatelessWidget {
  const _HadithBody(this.hadith, {super.key, required this.showSavedLink});

  final Hadith hadith;
  final bool showSavedLink;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text(
          '${hadith.grade} ${hadith.source}',
          style: text.titleSmall?.copyWith(color: AppColors.darkGreen),
        ),
        const SizedBox(height: AppSpacing.md),
        LabbaikCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ArabicText(hadith.arabic, fontSize: 24),
              const SizedBox(height: AppSpacing.md),
              Text(hadith.translation, style: text.bodyLarge),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _Explanation(hadith.explanation),
        if (hadith.lessons.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          _Lessons(hadith.lessons),
        ],
        const SizedBox(height: AppSpacing.md),
        Text(hadithSourceNote, style: text.bodySmall),
        if (showSavedLink) ...[
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            icon: const Icon(Icons.bookmarks_outlined),
            label: const Text('Hadis tersimpan'),
            onPressed: () =>
                context.go('${AppRoutes.hadithOfTheDay}/tersimpan'),
          ),
        ],
      ],
    );
  }
}

/// The explanation; a long one shows its beginning until asked for more.
class _Explanation extends StatefulWidget {
  const _Explanation(this.explanation);

  final String explanation;

  @override
  State<_Explanation> createState() => _ExplanationState();
}

class _ExplanationState extends State<_Explanation> {
  var _open = false;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final long = widget.explanation.length > 500;
    return LabbaikCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Penjelasan', style: text.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          Text(
            widget.explanation,
            style: text.bodyMedium,
            maxLines: long && !_open ? 6 : null,
            overflow: long && !_open ? TextOverflow.ellipsis : null,
          ),
          if (long)
            TextButton(
              onPressed: () => setState(() => _open = !_open),
              child: Text(_open ? 'Ringkas' : 'Baca selengkapnya'),
            ),
        ],
      ),
    );
  }
}

/// The lessons of the hadith, closed until asked for.
class _Lessons extends StatefulWidget {
  const _Lessons(this.lessons);

  final String lessons;

  @override
  State<_Lessons> createState() => _LessonsState();
}

class _LessonsState extends State<_Lessons> {
  var _open = false;

  @override
  Widget build(BuildContext context) {
    return LabbaikCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextButton.icon(
            icon: Icon(_open ? Icons.expand_less : Icons.expand_more),
            label: const Text('Pelajaran dari hadis'),
            onPressed: () => setState(() => _open = !_open),
          ),
          if (_open)
            Text(widget.lessons, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
