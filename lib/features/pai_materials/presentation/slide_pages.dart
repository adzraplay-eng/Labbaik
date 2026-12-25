import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/routing/app_routes.dart';
import '../../../shared/widgets/feature_tile.dart';
import '../domain/deck.dart';

/// The slide decks of one class.
class DeckListPage extends StatelessWidget {
  const DeckListPage({super.key, required this.grade, required this.decks});

  final String grade;
  final List<Deck> decks;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Materi PAI Kelas $grade')),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: decks.length,
          separatorBuilder: (_, _) =>
              const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
          itemBuilder: (context, index) {
            final deck = decks[index];
            return FeatureTile(
              title: deck.title,
              subtitle: '${deck.pages} slide',
              icon: Icons.slideshow_outlined,
              onTap: () => context.go(
                '${AppRoutes.paiMaterials}/$grade/materi/${deck.id}',
              ),
            );
          },
        ),
      ),
    );
  }
}

/// All slides of one deck, one under the other. Tap a slide to enlarge it.
class DeckPage extends StatelessWidget {
  const DeckPage({super.key, required this.deck});

  final Deck deck;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(deck.title)),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: deck.pages,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (context, index) {
            final asset = deck.slide(index + 1);
            return Semantics(
              button: true,
              label: 'Slide ${index + 1} dari ${deck.pages}',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(context, rootNavigator: true).push(
                  MaterialPageRoute<void>(
                    fullscreenDialog: true,
                    builder: (_) => _ZoomPage(deck: deck, first: index),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  // Every deck is 16:9, so the list does not jump while the
                  // images load.
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Image.asset(
                      asset,
                      fit: BoxFit.contain,
                      // Decode at the size shown, not the file's size, so long
                      // decks stay light on memory.
                      cacheWidth:
                          (MediaQuery.sizeOf(context).width *
                                  MediaQuery.devicePixelRatioOf(context))
                              .round(),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// The slides on the whole screen: swipe up or down for the next one, pinch to
/// zoom. While a slide is zoomed, a drag moves around it instead.
class _ZoomPage extends StatefulWidget {
  const _ZoomPage({required this.deck, required this.first});

  final Deck deck;

  /// Index of the tapped slide, from 0.
  final int first;

  @override
  State<_ZoomPage> createState() => _ZoomPageState();
}

class _ZoomPageState extends State<_ZoomPage> {
  late final _pages = PageController(initialPage: widget.first);
  final _transform = TransformationController();
  late int _page = widget.first;
  bool _zoomed = false;

  @override
  void initState() {
    super.initState();
    _transform.addListener(() {
      final zoomed = _transform.value.getMaxScaleOnAxis() > 1.01;
      if (zoomed != _zoomed) setState(() => _zoomed = zoomed);
    });
  }

  @override
  void dispose() {
    _pages.dispose();
    _transform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        title: Text('${_page + 1} / ${widget.deck.pages}'),
      ),
      // The zoom wraps the pages, not the other way round: the inner gesture
      // wins a tie, so a one-finger flick always turns the page.
      body: InteractiveViewer(
        transformationController: _transform,
        panEnabled: _zoomed,
        maxScale: 5,
        child: PageView.builder(
          controller: _pages,
          scrollDirection: Axis.vertical,
          physics: _zoomed ? const NeverScrollableScrollPhysics() : null,
          itemCount: widget.deck.pages,
          onPageChanged: (page) => setState(() => _page = page),
          itemBuilder: (context, index) =>
              Center(child: Image.asset(widget.deck.slide(index + 1))),
        ),
      ),
    );
  }
}
