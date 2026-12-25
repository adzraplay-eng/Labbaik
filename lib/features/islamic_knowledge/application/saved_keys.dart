import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/bookmarks/bookmark_store.dart';

/// A list of bookmarks, oldest first.
class SavedKeys extends Notifier<List<String>> {
  SavedKeys(this.storageKey, this.field);

  /// Where guests keep it on the phone.
  final String storageKey;

  /// Its name in the user's account.
  final String field;

  late BookmarkStore _store;
  late Future<void> _loaded;

  @override
  List<String> build() {
    _store = BookmarkStore.of(ref, prefsKey: storageKey, field: field);
    _loaded = _store.listen(ref, (ids) => state = ids);
    return const [];
  }

  Future<void> toggle(String key) async {
    await _loaded;
    if (!ref.mounted) return;
    final next = [...state];
    final saved = !next.remove(key);
    if (saved) next.add(key);
    state = next;
    await _store.setSaved(key, saved);
  }
}
