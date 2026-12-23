import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_format.dart';
import '../../../shared/widgets/labbaik_button.dart';
import '../../../shared/widgets/labbaik_card.dart';
import '../../../shared/widgets/state_views.dart';
import '../application/prayer_provider.dart';
import '../data/location_service.dart';
import '../domain/prayer.dart';
import 'city_sheet.dart';
import 'prayer_text.dart';
import 'prayer_ticker.dart';

/// Jadwal Salat (CLAUDE.md feature 6).
class PrayerPage extends ConsumerStatefulWidget {
  const PrayerPage({super.key});

  @override
  ConsumerState<PrayerPage> createState() => _PrayerPageState();
}

class _PrayerPageState extends ConsumerState<PrayerPage> {
  @override
  void initState() {
    super.initState();
    // Opening the page retries: saved calculated times can become Kemenag's.
    Future.microtask(() {
      if (mounted) ref.read(prayerProvider.notifier).refresh();
    });
  }

  Future<void> _chooseCity() async {
    final city = await showCitySheet(context);
    if (city == null || !mounted) return;
    await ref.read(prayerProvider.notifier).chooseCity(city);
  }

  Future<void> _chooseMethod() async {
    final current = ref.read(prayerProvider).method;
    final method = await showModalBottomSheet<PrayerMethod>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final m in PrayerMethod.values)
              ListTile(
                title: Text(m.label),
                subtitle: Text(
                  m == PrayerMethod.kemenag
                      ? '${m.detail}. Memakai jadwal Kemenag bila tersedia.'
                      : '${m.detail}. Dihitung di ponsel.',
                ),
                trailing: m == current
                    ? const Icon(Icons.check, color: AppColors.emerald)
                    : null,
                onTap: () => Navigator.pop(context, m),
              ),
          ],
        ),
      ),
    );
    if (method == null || !mounted) return;
    await ref.read(prayerProvider.notifier).setMethod(method);
  }

  String _whyEmpty(PrayerPlace place) {
    final longitude = place.longitude;
    final offset = ref.read(prayerProvider.notifier).offset;
    return longitude != null &&
            zoneOffset(place.province) == null &&
            !zoneMatches(offset, longitude)
        ? 'Zona waktu ponsel tidak cocok dengan lokasi ini. '
              'Perbarui lokasi atau pilih kota.'
        : 'Sambungkan internet, lalu coba lagi.';
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(prayerProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal Salat'),
        actions: [
          IconButton(
            tooltip: 'Metode perhitungan',
            onPressed: _chooseMethod,
            icon: const Icon(Icons.tune),
          ),
        ],
      ),
      body: SafeArea(child: _body(state)),
    );
  }

  Widget _body(PrayerState state) {
    if (!state.ready) return const LoadingView();
    final place = state.place;
    final notifier = ref.read(prayerProvider.notifier);
    final problem = state.problem;
    final today = state.today;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        if (place != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  color: AppColors.emerald,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    cityTitle(place.name),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
          ),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            LabbaikButton(
              label: place == null ? 'Gunakan lokasiku' : 'Perbarui lokasi',
              icon: Icons.my_location,
              expand: false,
              outlined: place != null,
              onPressed: state.busy || state.locating
                  ? null
                  : notifier.useMyLocation,
            ),
            LabbaikButton(
              label: place == null ? 'Pilih kota' : 'Ubah kota',
              icon: Icons.search,
              expand: false,
              outlined: true,
              onPressed: state.busy || state.locating ? null : _chooseCity,
            ),
          ],
        ),
        if (state.locating || (state.busy && today != null)) ...[
          const SizedBox(height: AppSpacing.sm),
          const LinearProgressIndicator(key: Key('prayer-progress')),
        ],
        if (problem != null) ...[
          const SizedBox(height: AppSpacing.md),
          LabbaikCard(
            tone: AppTone.sand,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(problem.message),
                if (problem == LocationProblem.deniedForever)
                  TextButton(
                    onPressed: notifier.openSettings,
                    child: const Text('Buka pengaturan'),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        if (state.busy && today == null)
          const Padding(
            padding: EdgeInsets.all(AppSpacing.xl),
            child: LoadingView(),
          )
        else if (place == null)
          const EmptyView(
            icon: Icons.schedule_outlined,
            title: 'Atur lokasimu',
            message:
                'Izinkan lokasi atau pilih kota untuk melihat jadwal salat.',
          )
        else if (today == null)
          ErrorView(
            title: 'Jadwal belum tersedia',
            message: _whyEmpty(place),
            onRetry: notifier.refresh,
          )
        else
          PrayerTicker(
            builder: (context, now) => notifier.isStale(today)
                // Old times are never shown while the right ones load.
                ? const LoadingView()
                : _Schedule(today: today, tomorrow: state.tomorrow, now: now),
          ),
      ],
    );
  }
}

class _Schedule extends StatelessWidget {
  const _Schedule({
    required this.today,
    required this.tomorrow,
    required this.now,
  });

  final PrayerDay today;
  final PrayerDay? tomorrow;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final next = nextPrayer(today, tomorrow, now);
    // After Isya the next one is tomorrow's Subuh, which is not a row here.
    final nextToday = next != null && next.day.date == today.date
        ? next.prayer
        : null;
    final source = next?.day.source ?? today.source;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (next == null)
          const LabbaikCard(
            tone: AppTone.sand,
            child: Text(
              'Jadwal besok belum tersedia. Sambungkan internet, lalu buka '
              'lagi.',
            ),
          )
        else
          LabbaikCard(
            tone: AppTone.mint,
            showPattern: true,
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                children: [
                  Text(
                    nextToday == null
                        ? 'Berikutnya, besok'
                        : 'Salat berikutnya',
                    style: text.titleSmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${next.prayer.label} ${next.day.times[next.prayer]}',
                    key: const Key('prayer-next'),
                    // The display font has old-style numerals; times need the
                    // plain ones.
                    style: text.titleLarge?.copyWith(
                      fontSize: 32,
                      color: AppColors.darkGreen,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${countdownText(next.at.difference(now))} lagi',
                    key: const Key('prayer-countdown'),
                    style: text.titleMedium?.copyWith(
                      color: AppColors.goldDeep,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.md),
        LabbaikCard(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            children: [
              for (final prayer in Prayer.values)
                _PrayerRow(
                  label: prayer.label,
                  time: today.times[prayer]!,
                  highlighted: prayer == nextToday,
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          AppDateFormat.fullDate(now),
          style: text.bodyMedium,
          textAlign: TextAlign.center,
        ),
        Text(
          '${hijriText(now)} (bisa berbeda satu hari)',
          style: text.bodySmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          // The rows are today's; after Isya the big time is tomorrow's.
          source == today.source
              ? today.source.label
              : '${today.source.label}\nBesok: ${source.label}',
          style: text.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _PrayerRow extends StatelessWidget {
  const _PrayerRow({
    required this.label,
    required this.time,
    required this.highlighted,
  });

  final String label;
  final String time;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleMedium?.copyWith(
      color: highlighted ? AppColors.darkGreen : null,
      fontWeight: highlighted ? FontWeight.w700 : null,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Semantics(
      selected: highlighted,
      child: Container(
        decoration: BoxDecoration(
          color: highlighted ? AppTone.mint.background : null,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm + AppSpacing.xs,
        ),
        child: Row(
          children: [
            Expanded(child: Text(label, style: style)),
            Text(time, style: style),
          ],
        ),
      ),
    );
  }
}
