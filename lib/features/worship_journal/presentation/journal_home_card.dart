import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/feature_tile.dart';
import '../../authentication/presentation/auth_providers.dart';
import '../application/journal_provider.dart';

/// "Progres ibadah hari ini" on the Home page.
class JournalHomeCard extends ConsumerStatefulWidget {
  const JournalHomeCard({super.key});

  @override
  ConsumerState<JournalHomeCard> createState() => _JournalHomeCardState();
}

class _JournalHomeCardState extends ConsumerState<JournalHomeCard> {
  late final AppLifecycleListener _lifecycle;
  Timer? _midnight;

  @override
  void initState() {
    super.initState();
    // Back in the app: it may be another day.
    _lifecycle = AppLifecycleListener(onResume: _newDay);
    _waitForMidnight();
  }

  void _newDay() {
    setState(() {});
    _waitForMidnight();
  }

  void _waitForMidnight() {
    _midnight?.cancel();
    final now = ref.read(journalClockProvider)();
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
  Widget build(BuildContext context) {
    final uid = ref.watch(authStateProvider).value?.id;
    var subtitle = 'Masuk untuk mencatat ibadahmu';
    if (uid != null) {
      final journal = ref.watch(journalProvider(uid));
      final day = journal.day(ref.read(journalClockProvider)());
      subtitle = !journal.ready
          ? 'Ringkasan jurnal ibadahmu'
          : day.excused
          ? 'Hari ini ditandai berhalangan'
          : 'Salat tercatat ${day.salatDone} dari 5';
    }
    return FeatureTile(
      title: 'Progres ibadah hari ini',
      subtitle: subtitle,
      icon: Icons.edit_note_outlined,
      tone: AppTone.mint,
      onTap: () => context.go(AppRoutes.journal),
    );
  }
}
