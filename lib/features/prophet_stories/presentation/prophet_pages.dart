import 'dart:convert';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/arabic_text.dart';
import '../../../shared/widgets/feature_tile.dart';
import '../../../shared/widgets/state_views.dart';
import '../data/prophet_index.dart';

const _notice =
    'Materi ini belum direview guru PAI. Tanyakan kepada guru bila ragu.';

/// The list of the 25 prophets.
class ProphetListPage extends StatelessWidget {
  const ProphetListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kisah Nabi dan Rasul')),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: prophetNames.length + 1,
          separatorBuilder: (_, _) =>
              const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
          itemBuilder: (context, index) {
            if (index == 0) {
              return Text(
                _notice,
                style: Theme.of(context).textTheme.bodySmall,
              );
            }
            return FeatureTile(
              title: 'Nabi ${prophetNames[index - 1]}',
              icon: Icons.history_edu_outlined,
              tone: AppTone.values[(index - 1) % AppTone.values.length],
              onTap: () => context.go('${AppRoutes.prophetStories}/$index'),
            );
          },
        ),
      ),
    );
  }
}

/// One prophet's story. [number] counts from 1.
class ProphetStoryPage extends StatefulWidget {
  const ProphetStoryPage({super.key, required this.number});

  final int number;

  @override
  State<ProphetStoryPage> createState() => _ProphetStoryPageState();
}

class _ProphetStoryPageState extends State<ProphetStoryPage> {
  /// [kind, text] pairs; the kinds are h, p, li and ar.
  Future<List<List<String>>>? _story;

  Future<List<List<String>>> _load() async {
    // Decoded here: loadString hands large files to another isolate, which
    // never answers in widget tests.
    final data = await DefaultAssetBundle.of(context)
        .load('assets/kisah/${widget.number}.json');
    final text = utf8.decode(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
    return [
      for (final block in jsonDecode(text) as List)
        (block as List).cast<String>(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text('Nabi ${prophetNames[widget.number - 1]}')),
      body: SafeArea(
        child: FutureBuilder(
          future: _story ??= _load(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return ErrorView(
                message: 'Kisah tidak bisa dibuka.',
                onRetry: () => setState(() => _story = null),
              );
            }
            final blocks = snapshot.data;
            if (blocks == null) return const LoadingView();
            return ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: blocks.length,
              itemBuilder: (context, index) {
                final [kind, content] = blocks[index];
                return Padding(
                  padding: EdgeInsets.only(
                    top: kind == 'h' ? AppSpacing.md : 0,
                    bottom: AppSpacing.sm + AppSpacing.xs,
                  ),
                  child: switch (kind) {
                    'h' => Text(
                      content,
                      style: text.titleMedium?.copyWith(
                        color: AppColors.emerald,
                      ),
                    ),
                    'ar' => ArabicText(content),
                    'li' => Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('•  ', style: text.bodyLarge),
                        Expanded(child: Text(content, style: text.bodyLarge)),
                      ],
                    ),
                    _ => Text(content, style: text.bodyLarge),
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}
