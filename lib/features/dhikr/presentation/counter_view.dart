import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/arabic_text.dart';
import '../application/tasbih_provider.dart';
import '../data/tasbih_data.dart';
import '../domain/tasbih.dart';
import 'dhikr_selector.dart';
import 'emblem.dart';
import 'scene_background.dart';
import 'target_sheet.dart';
import 'tasbih_dates.dart';
import 'tasbih_ring.dart';
import 'tasbih_strings.dart';

/// The counter: tap anywhere to count, swipe to change the dhikr.
class CounterView extends ConsumerWidget {
  const CounterView({super.key});

  Future<void> _count(WidgetRef ref) async {
    final vibration = ref.read(tasbihProvider).vibration;
    final completed = await ref.read(tasbihProvider.notifier).count();
    if (!vibration) return;
    unawaited(
      completed ? HapticFeedback.heavyImpact() : HapticFeedback.lightImpact(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tasbihProvider);
    ref.watch(tasbihDayProvider);
    final now = ref.watch(tasbihClockProvider)();
    final notifier = ref.read(tasbihProvider.notifier);
    final dhikr = tasbihDhikr[state.selected];
    final ring = ringValue(state, now);
    final text = Theme.of(context).textTheme;
    final dark = dhikr.scene.dark;
    final ink = dark ? AppColors.white : AppColors.darkGreen;
    final gold = dark ? AppColors.goldLight : AppColors.goldDeep;
    final muted = text.bodySmall?.copyWith(color: dark ? Colors.white70 : null);
    final count = state.countOn(now, dhikr.id);
    final level = sceneLevel(count, state.targetFor(dhikr));

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _count(ref),
      onHorizontalDragEnd: (details) {
        final v = details.primaryVelocity ?? 0;
        if (v.abs() < 100) return;
        notifier.select(state.selected + (v < 0 ? 1 : -1));
      },
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 600),
              child: SceneBackground(
                key: ValueKey(dhikr.id),
                scene: dhikr.scene,
                count: count,
                level: level,
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xs,
                    AppSpacing.sm,
                    AppSpacing.md,
                    0,
                  ),
                  child: Row(
                    children: [
                      BackButton(color: ink),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              hijriLabel(now),
                              style: text.titleMedium?.copyWith(color: gold),
                            ),
                            Text(dayLabel(now), style: muted),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${state.totalOn(now)}',
                            key: const Key('tasbih-total'),
                            style: text.titleMedium?.copyWith(color: ink),
                          ),
                          Text(TasbihStrings.today, style: muted),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                const DhikrSelector(),
                const SizedBox(height: AppSpacing.md),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Column(
                      key: ValueKey(dhikr.id),
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: ArabicText(
                            dhikr.arabic,
                            fontSize: 32,
                            color: gold,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        Text(
                          dhikr.translation,
                          textAlign: TextAlign.center,
                          style: muted,
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: TasbihRing(
                      count: ring.count,
                      progress: ring.progress,
                      round: ring.round,
                      dark: dark,
                      lowerCount: dhikr.scene == TasbihScene.moon,
                      emblem:
                          dhikr.scene == TasbihScene.heart ||
                              dhikr.scene == TasbihScene.moon
                          ? Emblem(
                              key: ValueKey(dhikr.id),
                              scene: dhikr.scene,
                              count: count,
                              level: level,
                            )
                          : null,
                      caption: ring.count == 0
                          ? TasbihStrings.tapAnywhere
                          : 'of ${ring.target} · round ${ring.round}',
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.md,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _Labelled(
                        label: TasbihStrings.undo,
                        style: muted,
                        child: IconButton.filledTonal(
                          tooltip: TasbihStrings.undo,
                          iconSize: 26,
                          onPressed: ring.count == 0 ? null : notifier.undo,
                          icon: const Icon(Icons.undo),
                        ),
                      ),
                      _Labelled(
                        label: TasbihStrings.target,
                        style: muted,
                        child: StarBadge(
                          label: '${ring.target}',
                          semanticLabel: TasbihStrings.roundTarget,
                          onTap: state.guided == null
                              ? () => showTargetSheet(context, dhikr)
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Labelled extends StatelessWidget {
  const _Labelled({
    required this.label,
    required this.style,
    required this.child,
  });

  final TextStyle? style;

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      // Swallows taps on a disabled button, so they do not count.
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        child: child,
      ),
      const SizedBox(height: AppSpacing.xs),
      Text(label, style: style),
    ],
  );
}
