import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/services/backend/account_cloud.dart';
import '../domain/journal.dart';
import 'journal_store.dart';

/// The journal in the user's account.
///
/// Until this phone has read the account from the server once, nothing online
/// is written: the phone's own copy may not know what the account holds. After
/// that first read, a journal written on the phone before is uploaded and the
/// database is used, online or offline.
class CloudJournalStore implements JournalData {
  CloudJournalStore(this._cloud, this._phone);

  final AccountCloud _cloud;
  final JournalStore _phone;

  static const _wait = Duration(seconds: 10);

  /// Set once the account has been read from the server on this phone.
  static String _syncedKey(String uid) => 'journal_synced_$uid';

  /// Days changed on the phone while waiting for that first read.
  static String _editedKey(String uid) => 'journal_edited_$uid';

  @override
  Future<Map<String, DayRecord>?> load(String uid) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final synced = prefs.getBool(_syncedKey(uid)) ?? false;
      // An unreadable phone copy is left alone and not uploaded.
      final phone = await _phone.load(uid) ?? {};
      final Map<String, Day> server;
      try {
        server = await _cloud.days(uid, serverOnly: true).timeout(_wait);
      } catch (_) {
        if (synced) return _read(await _cloud.days(uid));
        // Never read: show what the phone has. With nothing to show, say the
        // journal cannot be read rather than pretend it is empty.
        return phone.isEmpty ? null : phone;
      }
      // Read everything before changing anything.
      final records = _read(server);
      final edited = {...?prefs.getStringList(_editedKey(uid))};
      final upload = <String, DayRecord?>{
        for (final e in phone.entries)
          if (!server.containsKey(e.key)) e.key: e.value,
        // A change made while waiting is newer than the account's day.
        for (final date in edited) date: phone[date],
      };
      if (upload.isNotEmpty) {
        try {
          await Future.wait([
            for (final e in upload.entries)
              _cloud.setDay(uid, e.key, e.value?.toJson()),
          ]).timeout(_wait);
        } catch (_) {
          // Not confirmed: keep the phone copy and try again next time.
          return phone.isEmpty ? records : {...records, ...phone};
        }
        for (final e in upload.entries) {
          final record = e.value;
          if (record == null) {
            records.remove(e.key);
          } else {
            records[e.key] = record;
          }
        }
      }
      await _phone.delete(uid);
      await prefs.remove(_editedKey(uid));
      await prefs.setBool(_syncedKey(uid), true);
      return records;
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
    final SharedPreferences prefs;
    try {
      prefs = await SharedPreferences.getInstance();
    } catch (_) {
      return false;
    }
    if (!(prefs.getBool(_syncedKey(uid)) ?? false)) {
      final edited = {...?prefs.getStringList(_editedKey(uid)), date};
      await prefs.setStringList(_editedKey(uid), [...edited]);
      return _phone.saveDay(uid, date, record);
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
  Future<void> delete(String uid) async {
    await _phone.delete(uid);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_syncedKey(uid));
      await prefs.remove(_editedKey(uid));
    } catch (_) {
      // Only markers are left, and the account is gone.
    }
  }
}
