import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/journal.dart';

/// The journals on this phone, one per account. In Phase 6 they move to the
/// database.
class JournalStore {
  static String _key(String uid) => 'journal_$uid';

  /// Days by "yyyy-MM-dd". Empty for a new journal, null when it cannot be
  /// read; a journal that cannot be read must not be written over.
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

  Future<void> delete(String uid) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key(uid));
    } catch (_) {
      // Nothing to show: the account is gone and nobody else can open it.
    }
  }
}
