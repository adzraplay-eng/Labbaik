import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../prayer_schedule/domain/prayer.dart' show dateKey;
import '../data/journal_store.dart';
import '../domain/journal.dart';

/// The clock, replaced in tests.
final journalClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

final journalStoreProvider = Provider<JournalStore>((ref) => JournalStore());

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
    await retrySave();
  }

  /// Writes the journal as it is now.
  Future<void> retrySave() {
    final store = ref.read(journalStoreProvider);
    return _saving = _saving.then((_) async {
      if (!ref.mounted || !state.ready) return;
      final saved = await store.save(uid, state.records);
      if (ref.mounted && state.saveFailed == saved) {
        state = JournalState(
          ready: true,
          saveFailed: !saved,
          records: state.records,
        );
      }
    });
  }
}
