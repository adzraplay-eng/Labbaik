import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../application/ayah_provider.dart';
import '../domain/ayah.dart';

/// Builds with today's ayah, and again after midnight or on return to the app.
class TodayAyahBuilder extends ConsumerStatefulWidget {
  const TodayAyahBuilder({super.key, required this.builder});

  final Widget Function(AyahRef today) builder;

  @override
  ConsumerState<TodayAyahBuilder> createState() => _TodayAyahBuilderState();
}

class _TodayAyahBuilderState extends ConsumerState<TodayAyahBuilder> {
  late final AppLifecycleListener _lifecycle;
  Timer? _midnight;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _newDay);
    _waitForMidnight();
  }

  void _newDay() {
    setState(() {});
    _waitForMidnight();
  }

  void _waitForMidnight() {
    _midnight?.cancel();
    final now = ref.read(ayahClockProvider)();
    final next = DateTime(now.year, now.month, now.day + 1);
    _midnight = Timer(
      next.difference(now) + const Duration(seconds: 1),
      _newDay,
    );
  }

  @override
  void dispose() {
    _midnight?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(ayahForDay(ref.read(ayahClockProvider)()));
}
