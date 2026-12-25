import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/backend/account_cloud.dart';
import '../../prayer_schedule/domain/prayer.dart' show dateKey;
import '../data/cloud_journal_store.dart';
import '../data/journal_store.dart';
import '../domain/journal.dart';

/// The clock, replaced in tests.
final journalClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

final journalStoreProvider = Provider<JournalData>((ref) {
  final cloud = ref.watch(accountCloudProvider);
  return cloud == null
      ? JournalStore()
      : CloudJournalStore(cloud, JournalStore());
});

class JournalState {
  const JournalState({
    this.ready = false,
    this.failed = false,
    this.saveFailed = false,
    this.records = const {},
  });

  final bool ready;

  /// The saved journal could not be read.
  final bool failed;

  /// The last change could not be saved.
  final bool saveFailed;
  final Map<String, DayRecord> records;

  DayRecord day(DateTime date) => records[dateKey(date)] ?? const DayRecord();
}

/// The journal of one account.
final journalProvider =
    NotifierProvider.family<JournalNotifier, JournalState, String>(
      JournalNotifier.new,
    );

class JournalNotifier extends Notifier<JournalState> {
  JournalNotifier(this.uid);

  final String uid;

  late Future<void> loaded;

  /// Saves run one after another, so an older one never lands last.
  Future<void> _saving = Future.value();

  /// Days changed but not yet saved.
  final _unsaved = <String>{};

  /// Days the server refused.
  final _refused = <String>{};

  @override
  JournalState build() {
    loaded = _load();
    return const JournalState();
  }

  Future<void> _load() async {
    final records = await ref.read(journalStoreProvider).load(uid);
    if (!ref.mounted) return;
    state = records == null
        ? const JournalState(failed: true)
        : JournalState(ready: true, records: records);
  }

  /// Changes one day. Days that have not come yet cannot be written.
  Future<void> edit(
    DateTime date,
    DayRecord Function(DayRecord day) change,
  ) async {
    await loaded;
    if (!ref.mounted || !state.ready) return;
    final key = dateKey(date);
    if (key.compareTo(dateKey(ref.read(journalClockProvider)())) > 0) return;
    final next = change(state.day(date));
    final records = {...state.records};
    if (next.isEmpty) {
      records.remove(key);
    } else {
      records[key] = next;
    }
    state = JournalState(
      ready: true,
      saveFailed: state.saveFailed,
      records: records,
    );
    _unsaved.add(key);
    await retrySave();
  }

  /// Writes the changed days as they are now.
  Future<void> retrySave() {
    final store = ref.read(journalStoreProvider);
    return _saving = _saving.then((_) async {
      if (!ref.mounted || !state.ready) return;
      var saved = true;
      for (final date in [..._unsaved]) {
        _unsaved.remove(date);
        _refused.remove(date);
        final ok = await store.saveDay(
          uid,
          date,
          state.records[date],
          onRejected: () {
            _unsaved.add(date);
            _refused.add(date);
            _setSaveFailed(true);
          },
        );
        if (!ok) {
          _unsaved.add(date);
          saved = false;
        }
        if (!ref.mounted) return;
      }
      _setSaveFailed(!saved || _refused.isNotEmpty);
    });
  }

  void _setSaveFailed(bool failed) {
    if (!ref.mounted || state.saveFailed == failed) return;
    state = JournalState(
      ready: true,
      saveFailed: failed,
      records: state.records,
    );
  }
}
