import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/labbaik_card.dart';
import '../application/prayer_provider.dart';
import '../domain/prayer.dart';
import 'prayer_text.dart';
import 'prayer_ticker.dart';

/// The "next prayer" card of the Home page. It never asks for permission: the
/// location is chosen on the Jadwal Salat page.
class NextPrayerCard extends ConsumerStatefulWidget {
  const NextPrayerCard({super.key});

  @override
  ConsumerState<NextPrayerCard> createState() => _NextPrayerCardState();
}

class _NextPrayerCardState extends ConsumerState<NextPrayerCard> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) ref.read(prayerProvider.notifier).refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final state = ref.watch(prayerProvider);
    final today = state.today;
    final tone = AppTone.mint;

    Widget details;
    if (today != null) {
      details = PrayerTicker(
        builder: (context, now) {
          // Old times are never shown while the right ones load.
          final stale = ref.read(prayerProvider.notifier).isStale(today);
          final next = stale ? null : nextPrayer(today, state.tomorrow, now);
          if (next == null) {
            return Text(
              stale || state.busy
                  ? 'Memuat jadwal…'
                  : 'Jadwal besok belum tersedia.',
              style: textTheme.bodySmall,
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${next.prayer.label} ${next.day.times[next.prayer]}',
                style: textTheme.titleLarge,
              ),
              Text(
                '${countdownText(next.at.difference(now))} lagi · '
                '${cityTitle(state.place!.name)} · ${next.day.source.short}',
                style: textTheme.bodySmall,
              ),
            ],
          );
        },
      );
    } else {
      details = Text(
        state.busy || state.locating || !state.ready
            ? 'Memuat jadwal…'
            : state.place == null
            ? 'Atur lokasi untuk melihat jadwal salat.'
            : 'Jadwal belum tersedia. Ketuk untuk mencoba lagi.',
        style: textTheme.bodySmall,
      );
    }

    return LabbaikCard(
      tone: tone,
      showPattern: true,
      onTap: () => context.go(AppRoutes.prayerTimes),
      child: Row(
        children: [
          Icon(Icons.schedule_outlined, color: tone.foreground, size: 32),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Waktu salat berikutnya',
                  style: textTheme.titleSmall?.copyWith(color: tone.foreground),
                ),
                const SizedBox(height: AppSpacing.xs),
                details,
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: tone.foreground),
        ],
      ),
    );
  }
}
