import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A list of bookmarks, oldest first.
///
/// Kept on the phone for now. In Phase 6 they move to the user's account.
class SavedKeys extends Notifier<List<String>> {
  SavedKeys(this.storageKey);

  final String storageKey;

  late Future<void> _loaded;

  @override
  List<String> build() {
    _loaded = _load();
    return const [];
  }

  Future<void> toggle(String key) async {
    await _loaded;
    if (!ref.mounted) return;
    final next = [...state];
    if (!next.remove(key)) next.add(key);
    state = next;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(storageKey, next);
    } catch (_) {
      // Saving failed. The bookmark stays until the app closes.
    }
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getStringList(storageKey);
      if (stored != null && ref.mounted) state = stored;
    } catch (_) {
      // Unreadable data: start with an empty list.
    }
  }
}
