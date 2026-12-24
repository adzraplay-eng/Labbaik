import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/widgets/state_views.dart';
import '../../authentication/presentation/auth_providers.dart';
import '../../prayer_schedule/domain/prayer.dart' show dateKey;
import '../application/journal_provider.dart';
import 'day_view.dart';
import 'summary_view.dart';

/// Jurnal Ibadah (CLAUDE.md feature 8). The router only lets signed-in users
/// here.
class JournalPage extends ConsumerWidget {
  const JournalPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Jurnal Ibadah')),
        body: const LoadingView(),
      );
    }
    // Keyed, so another account starts fresh: no chosen day or period stays.
    return _Journal(key: ValueKey(user.id), uid: user.id);
  }
}

class _Journal extends ConsumerStatefulWidget {
  const _Journal({super.key, required this.uid});

  final String uid;

  @override
  ConsumerState<_Journal> createState() => _JournalState();
}

class _JournalState extends ConsumerState<_Journal>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  late final AppLifecycleListener _lifecycle;

  /// "Today" only moves on coming back or changing day, never in the middle of
  /// writing: after midnight an open page keeps the day it shows.
  late DateTime _today;

  /// A day picked by the user. Null means today.
  DateTime? _date;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _today = ref.read(journalClockProvider)();
    _lifecycle = AppLifecycleListener(
      onResume: () => setState(() => _today = ref.read(journalClockProvider)()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _tabs.dispose();
    super.dispose();
  }

  void _open(DateTime date) {
    setState(() {
      _today = ref.read(journalClockProvider)();
      _date = dateKey(date) == dateKey(_today) ? null : date;
    });
    _tabs.animateTo(0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jurnal Ibadah'),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Harian'),
            Tab(text: 'Ringkasan'),
          ],
        ),
      ),
      body: SafeArea(child: _body()),
    );
  }

  Widget _body() {
    final uid = widget.uid;
    final journal = ref.watch(journalProvider(uid));
    if (journal.failed) {
      return ErrorView(
        message:
            'Jurnal tidak terbaca. Catatanmu tidak diubah. Coba lagi nanti.',
        onRetry: () => ref.invalidate(journalProvider(uid)),
      );
    }
    if (!journal.ready) return const LoadingView();
    return Column(
      children: [
        if (journal.saveFailed)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text('Perubahan terakhir belum tersimpan.'),
                TextButton(
                  onPressed: ref.read(journalProvider(uid).notifier).retrySave,
                  child: const Text('Simpan lagi'),
                ),
              ],
            ),
          ),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              DayView(
                uid: uid,
                date: _date ?? _today,
                today: _today,
                onDate: _open,
              ),
              SummaryView(uid: uid, today: _today, onDate: _open),
            ],
          ),
        ),
      ],
    );
  }
}
