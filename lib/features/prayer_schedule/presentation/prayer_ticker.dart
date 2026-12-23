import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../application/prayer_provider.dart';
import '../domain/prayer.dart';

/// Rebuilds every second with the clock of the chosen place, and reloads the
/// schedule when the date there changes.
class PrayerTicker extends ConsumerStatefulWidget {
  const PrayerTicker({super.key, required this.builder});

  final Widget Function(BuildContext context, DateTime now) builder;

  @override
  ConsumerState<PrayerTicker> createState() => _PrayerTickerState();
}

class _PrayerTickerState extends ConsumerState<PrayerTicker> {
  late final Timer _timer;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Back in the app: the connection or the time zone may have changed.
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.read(prayerProvider.notifier).refresh(),
    );
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final notifier = ref.read(prayerProvider.notifier);
      final state = ref.read(prayerProvider);
      final today = state.today;
      if (today != null &&
          (today.date != dateKey(notifier.placeNow) ||
              state.zone != notifier.offset)) {
        notifier.refresh();
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(prayerProvider);
    return widget.builder(context, ref.read(prayerProvider.notifier).placeNow);
  }
}
