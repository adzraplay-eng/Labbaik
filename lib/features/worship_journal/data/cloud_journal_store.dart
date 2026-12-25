import 'dart:async';

import '../../../core/services/backend/account_cloud.dart';
import '../domain/journal.dart';
import 'journal_store.dart';

/// The journal in the user's account. A journal written on this phone before
/// accounts synced is uploaded once, without replacing days the account has.
class CloudJournalStore implements JournalData {
  CloudJournalStore(this._cloud, this._phone);

  final AccountCloud _cloud;
  final JournalStore _phone;

  static const _wait = Duration(seconds: 10);

  @override
  Future<Map<String, DayRecord>?> load(String uid) async {
    // An unreadable phone copy is left alone and not uploaded.
    final phone = await _phone.load(uid) ?? {};
    try {
      if (phone.isEmpty) return _read(await _cloud.days(uid));
      try {
        final server = await _cloud.days(uid, serverOnly: true).timeout(_wait);
        final missing = {
          for (final e in phone.entries)
            if (!server.containsKey(e.key)) e.key: e.value,
        };
        await Future.wait([
          for (final e in missing.entries)
            _cloud.setDay(uid, e.key, e.value.toJson()),
        ]).timeout(_wait);
        await _phone.delete(uid);
        return {..._read(server), ...missing};
      } catch (_) {
        // No server yet: keep the phone copy and try again next time.
        return {...phone, ..._read(await _cloud.days(uid))};
      }
    } catch (_) {
      return null;
    }
  }

  static Map<String, DayRecord> _read(Map<String, Day> days) => {
    for (final e in days.entries) e.key: DayRecord.fromJson(e.value),
  };

  @override
  Future<bool> saveDay(
    String uid,
    String date,
    DayRecord? record, {
    void Function()? onRejected,
  }) async {
    // A day still waiting for upload must not come back with its old content.
    if ((await _phone.load(uid))?.containsKey(date) ?? false) {
      await _phone.saveDay(uid, date, null);
    }
    // Not awaited: offline, this only finishes once the server is reached.
    unawaited(
      _cloud
          .setDay(uid, date, record?.toJson())
          .catchError((Object _) => onRejected?.call()),
    );
    return true;
  }

  /// The account's data is removed with the account; this clears the phone.
  @override
  Future<void> delete(String uid) => _phone.delete(uid);
}
