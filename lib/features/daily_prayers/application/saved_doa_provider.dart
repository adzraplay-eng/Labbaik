import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The ids of the doa the user saved (the "Tersimpan" tab).
///
/// They are kept on the phone for now. In Phase 6 they move to the user's
/// account, so the same doa is saved on every device.
final savedDoaProvider = NotifierProvider<SavedDoaNotifier, Set<String>>(
  SavedDoaNotifier.new,
);

class SavedDoaNotifier extends Notifier<Set<String>> {
  static const storageKey = 'saved_doa_ids';

  late final Future<void> _loaded;

  @override
  Set<String> build() {
    _loaded = _load();
    return const {};
  }

  bool isSaved(String id) => state.contains(id);

  /// Saves the doa, or removes it when it is already saved.
  Future<void> toggle(String id) async {
    await _loaded;
    if (!ref.mounted) return;
    final next = {...state};
    if (!next.remove(id)) next.add(id);
    state = next;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(storageKey, next.toList());
    } catch (_) {
      // Saving to the phone failed. The doa stays saved until the app closes.
    }
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getStringList(storageKey);
      if (stored != null && ref.mounted) {
        state = {...stored, ...state};
      }
    } catch (_) {
      // Unreadable or wrong-typed data: start with an empty list.
    }
  }
}
