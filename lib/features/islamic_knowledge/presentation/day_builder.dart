import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../application/ayah_provider.dart';

/// Builds for today, and again after midnight or on return to the app.
class DayBuilder extends ConsumerStatefulWidget {
  const DayBuilder({super.key, required this.builder});

  final Widget Function(DateTime today) builder;

  @override
  ConsumerState<DayBuilder> createState() => _DayBuilderState();
}

class _DayBuilderState extends ConsumerState<DayBuilder> {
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
      widget.builder(ref.read(ayahClockProvider)());
}
