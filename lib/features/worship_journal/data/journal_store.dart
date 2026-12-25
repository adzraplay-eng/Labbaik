import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/journal.dart';

/// Where the journal of an account is kept.
abstract interface class JournalData {
  /// Days by "yyyy-MM-dd". Empty for a new journal, null when it cannot be
  /// read; a journal that cannot be read must not be written over.
  Future<Map<String, DayRecord>?> load(String uid);

  /// Writes one day; null removes it. False when it could not be saved.
  /// [onRejected] is called if the save is refused later.
  Future<bool> saveDay(
    String uid,
    String date,
    DayRecord? record, {
    void Function()? onRejected,
  });

  /// Removes what this phone holds of the journal.
  Future<void> delete(String uid);
}

/// The journals on this phone, one per account. Used when there is no
/// database.
class JournalStore implements JournalData {
  static String _key(String uid) => 'journal_$uid';

  @override
  Future<Map<String, DayRecord>?> load(String uid) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final text = prefs.getString(_key(uid));
      if (text == null) return {};
      return {
        for (final MapEntry(:key, :value)
            in (jsonDecode(text) as Map<String, dynamic>).entries)
          key: DayRecord.fromJson(value as Map<String, dynamic>),
      };
    } catch (_) {
      return null;
    }
  }

  /// False when the phone could not save.
  Future<bool> save(String uid, Map<String, DayRecord> records) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.setString(
        _key(uid),
        jsonEncode({for (final e in records.entries) e.key: e.value.toJson()}),
      );
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> saveDay(
    String uid,
    String date,
    DayRecord? record, {
    void Function()? onRejected,
  }) async {
    final records = await load(uid);
    if (records == null) return false;
    if (record == null) {
      records.remove(date);
    } else {
      records[date] = record;
    }
    return save(uid, records);
  }

  @override
  Future<void> delete(String uid) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key(uid));
    } catch (_) {
      // Nothing to show: the account is gone and nobody else can open it.
    }
  }
}
