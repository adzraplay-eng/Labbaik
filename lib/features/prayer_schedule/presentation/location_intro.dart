import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/labbaik_button.dart';
import '../application/prayer_provider.dart';

/// Whether to ask for the location on first opening. Switched on in main.
final locationIntroProvider = Provider<bool>((ref) => false);

/// Shows one screen on the first opening, explaining why the location helps,
/// before Android's own permission question. It can be skipped.
class LocationIntroGate extends ConsumerStatefulWidget {
  const LocationIntroGate({super.key, required this.child});

  static const seenKey = 'location_intro_seen';

  final Widget child;

  @override
  ConsumerState<LocationIntroGate> createState() => _LocationIntroGateState();
}

class _LocationIntroGateState extends ConsumerState<LocationIntroGate> {
  var _show = false;
  var _asking = false;

  @override
  void initState() {
    super.initState();
    if (ref.read(locationIntroProvider)) _check();
  }

  Future<void> _check() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final seen =
          prefs.getBool(LocationIntroGate.seenKey) == true ||
          // Already set up before this screen existed.
          prefs.containsKey(PrayerNotifier.placeKey);
      if (!seen && mounted) setState(() => _show = true);
    } catch (_) {
      // Without storage it would come back every time, so it stays away.
    }
  }

  Future<void> _close() async {
    if (!mounted || !_show) return;
    setState(() => _show = false);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(LocationIntroGate.seenKey, true);
    } catch (_) {
      // Asked again next time.
    }
  }

  Future<void> _allow() async {
    setState(() => _asking = true);
    // A refusal is fine: Jadwal Salat explains it and offers a city list.
    await ref.read(prayerProvider.notifier).useMyLocation();
    await _close();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ExcludeSemantics(excluding: _show, child: widget.child),
        if (_show) Positioned.fill(child: _screen(context)),
      ],
    );
  }

  Widget _screen(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 72,
                  color: AppColors.emerald,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Aktifkan lokasimu',
                  style: text.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Labbaik memakai lokasimu untuk menampilkan jadwal salat '
                  'yang tepat dan memperbaruinya saat kamu berpindah tempat. '
                  'Lokasi hanya dibaca saat aplikasi dibuka.',
                  style: text.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xl),
                LabbaikButton(
                  label: 'Izinkan lokasi',
                  isLoading: _asking,
                  onPressed: _allow,
                ),
                const SizedBox(height: AppSpacing.sm),
                TextButton(onPressed: _close, child: const Text('Nanti saja')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
