import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../application/tasbih_provider.dart';
import 'counter_view.dart';
import 'history_view.dart';
import 'settings_view.dart';
import 'tasbih_strings.dart';

/// The full-screen tasbih with its own bar: History, Tasbih, Settings.
class TasbihPage extends ConsumerStatefulWidget {
  const TasbihPage({super.key});

  @override
  ConsumerState<TasbihPage> createState() => _TasbihPageState();
}

class _TasbihPageState extends ConsumerState<TasbihPage> {
  int _tab = 1;
  Timer? _midnight;
  late final _lifecycle = AppLifecycleListener(onResume: _newDay);

  @override
  void initState() {
    super.initState();
    _lifecycle; // Starts listening.
    _waitForMidnight();
  }

  @override
  void dispose() {
    _midnight?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _waitForMidnight() {
    final now = ref.read(tasbihClockProvider)();
    final next = DateTime(now.year, now.month, now.day + 1, 0, 0, 1);
    _midnight?.cancel();
    _midnight = Timer(next.difference(now), _newDay);
  }

  void _newDay() {
    ref.read(tasbihDayProvider.notifier).refresh();
    _waitForMidnight();
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Scaffold(
        backgroundColor: AppColors.cream,
        body: switch (_tab) {
          0 => const HistoryView(),
          1 => const CounterView(),
          _ => const SettingsView(),
        },
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              label: TasbihStrings.history,
            ),
            NavigationDestination(
              icon: Icon(Icons.radio_button_checked),
              label: TasbihStrings.tasbih,
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              label: TasbihStrings.settings,
            ),
          ],
        ),
      ),
    );
  }
}
