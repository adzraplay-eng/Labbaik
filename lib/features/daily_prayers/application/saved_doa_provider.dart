import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/bookmarks/bookmark_store.dart';

/// The ids of the doa the user saved (the "Tersimpan" tab).
final savedDoaProvider = NotifierProvider<SavedDoaNotifier, Set<String>>(
  SavedDoaNotifier.new,
);

class SavedDoaNotifier extends Notifier<Set<String>> {
  static const storageKey = 'saved_doa_ids';

  late BookmarkStore _store;
  late Future<void> _loaded;

  @override
  Set<String> build() {
    _store = BookmarkStore.of(ref, prefsKey: storageKey, field: 'savedDoa');
    _loaded = _store.listen(ref, (ids) => state = {...ids});
    return const {};
  }

  bool isSaved(String id) => state.contains(id);

  /// Saves the doa, or removes it when it is already saved.
  Future<void> toggle(String id) async {
    await _loaded;
    if (!ref.mounted) return;
    final next = {...state};
    final saved = !next.remove(id);
    if (saved) next.add(id);
    state = next;
    await _store.setSaved(id, saved);
  }
}
