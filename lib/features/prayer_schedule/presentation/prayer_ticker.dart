import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../application/prayer_provider.dart';

/// Rebuilds every second with the clock of the chosen place, and reloads the
/// schedule when the date or time zone there changes.
class PrayerTicker extends ConsumerStatefulWidget {
  const PrayerTicker({super.key, required this.builder});

  final Widget Function(BuildContext context, DateTime now) builder;

  @override
  ConsumerState<PrayerTicker> createState() => _PrayerTickerState();
}

class _PrayerTickerState extends ConsumerState<PrayerTicker> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final notifier = ref.read(prayerProvider.notifier);
      final today = ref.read(prayerProvider).today;
      if (today != null && notifier.isStale(today)) {
        notifier.refresh();
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(prayerProvider);
    return widget.builder(context, ref.read(prayerProvider.notifier).placeNow);
  }
}
