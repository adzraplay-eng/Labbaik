import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../application/tasbih_provider.dart';
import '../data/tasbih_data.dart';
import 'tasbih_ring.dart';
import 'tasbih_strings.dart';

/// "After prayer", then the sliding row of dhikr beads and the page dots.
class DhikrSelector extends ConsumerWidget {
  const DhikrSelector({super.key});

  static const double _itemWidth = 96;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tasbihProvider);
    final now = ref.watch(tasbihClockProvider)();
    final notifier = ref.read(tasbihProvider.notifier);
    final text = Theme.of(context).textTheme;

    return Column(
      children: [
        SizedBox(
          // Grows with the phone's text size.
          height: 60 + MediaQuery.textScalerOf(context).scale(11) * 1.6,
          child: Row(
            children: [
              SizedBox(
                width: 80,
                child: Column(
                  children: [
                    StarBadge(
                      label: '۞',
                      size: 46,
                      semanticLabel: TasbihStrings.afterPrayer,
                      onTap: notifier.startAfterPrayer,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      TasbihStrings.afterPrayer,
                      maxLines: 1,
                      style: text.bodySmall?.copyWith(
                        fontSize: 11,
                        color: AppColors.goldDeep,
                        fontWeight: state.guided == null
                            ? FontWeight.w500
                            : FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    final centre = box.maxWidth / 2;
                    return ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.black,
                          Colors.black,
                          Colors.transparent,
                        ],
                        stops: [0, 0.18, 0.82, 1],
                      ).createShader(bounds),
                      child: Stack(
                        clipBehavior: Clip.hardEdge,
                        children: [
                          Positioned(
                            left: 0,
                            right: 0,
                            top: 23,
                            height: 1,
                            child: ColoredBox(
                              color: AppColors.mutedGold.withValues(alpha: 0.5),
                            ),
                          ),
                          for (var i = 0; i < tasbihDhikr.length; i++)
                            AnimatedPositioned(
                              key: ValueKey(tasbihDhikr[i].id),
                              duration: const Duration(milliseconds: 320),
                              curve: Curves.easeOutCubic,
                              left:
                                  centre -
                                  _itemWidth / 2 +
                                  (i - state.selected) * _itemWidth,
                              width: _itemWidth,
                              top: 0,
                              bottom: 0,
                              child: _Bead(
                                name: tasbihDhikr[i].name,
                                dark: tasbihDhikr[state.selected].scene.dark,
                                selected: i == state.selected,
                                progress: _progress(
                                  state.countOn(now, tasbihDhikr[i].id),
                                  state.targetFor(tasbihDhikr[i]),
                                ),
                                onTap: () => notifier.select(i),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < tasbihDhikr.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == state.selected ? 16 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == state.selected
                      ? AppColors.mutedGold
                      : AppColors.mutedGold.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ],
        ),
      ],
    );
  }

  static double _progress(int count, int target) {
    if (count == 0) return 0;
    final rest = count % target;
    return rest == 0 ? 1 : rest / target;
  }
}

class _Bead extends StatelessWidget {
  const _Bead({
    required this.name,
    required this.dark,
    required this.selected,
    required this.progress,
    required this.onTap,
  });

  final String name;
  final bool dark;
  final bool selected;
  final double progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          children: [
            SizedBox.square(
              dimension: 46,
              child: CustomPaint(
                painter: _ArcPainter(progress),
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: selected ? 36 : 30,
                    height: selected ? 36 : 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: selected ? AppColors.goldGradient : null,
                      color: selected
                          ? null
                          : dark
                          ? Colors.white24
                          : const Color(0xFFE2F4EC),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: AppColors.mutedGold.withValues(
                                  alpha: 0.5,
                                ),
                                blurRadius: 12,
                              ),
                            ]
                          : null,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.fade,
              softWrap: false,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 11,
                color: dark
                    ? (selected ? AppColors.white : Colors.white60)
                    : (selected ? AppColors.darkGreen : AppColors.greyText),
                fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  const _ArcPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    canvas.drawArc(
      (Offset.zero & size).deflate(1.5),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..color = AppColors.goldDeep,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter old) => old.progress != progress;
}
