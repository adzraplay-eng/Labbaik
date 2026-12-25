import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../features/authentication/presentation/auth_providers.dart';
import '../backend/account_cloud.dart';

/// One list of saved ids: on the phone for guests, in the account for
/// signed-in users. Ids saved as a guest move to the account at sign-in.
class BookmarkStore {
  BookmarkStore({
    required this.prefsKey,
    required this.field,
    this.cloud,
    this.uid,
  });

  /// The store for whoever is signed in now; [ref] rebuilds when that changes.
  factory BookmarkStore.of(
    Ref ref, {
    required String prefsKey,
    required String field,
  }) {
    final cloud = ref.watch(accountCloudProvider);
    return BookmarkStore(
      prefsKey: prefsKey,
      field: field,
      cloud: cloud,
      uid: cloud == null
          ? null
          : ref.watch(authStateProvider.select((s) => s.value?.id)),
    );
  }

  final String prefsKey;
  final String field;
  final AccountCloud? cloud;
  final String? uid;

  Stream<List<String>> watch() async* {
    final cloud = this.cloud, uid = this.uid;
    if (cloud == null || uid == null) {
      yield await _phone();
      return;
    }
    final guest = await _phone();
    if (guest.isNotEmpty) {
      // Not awaited: offline it only finishes once the server is reached,
      // and Firestore keeps the change until then.
      unawaited(
        cloud
            .addBookmarks(uid, field, guest)
            .catchError((Object _) => _write(guest)),
      );
      await _write(const []);
    }
    yield* cloud.bookmarks(uid, field);
  }

  Future<void> setSaved(String id, bool saved) async {
    final cloud = this.cloud, uid = this.uid;
    if (cloud == null || uid == null) {
      final list = await _phone();
      list.remove(id);
      await _write([...list, if (saved) id]);
      return;
    }
    unawaited(
      (saved
              ? cloud.addBookmarks(uid, field, [id])
              : cloud.removeBookmark(uid, field, id))
          .catchError((Object _) {
            // Refused: the list shows what the account really holds.
          }),
    );
  }

  Future<List<String>> _phone() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return [...?prefs.getStringList(prefsKey)];
    } catch (_) {
      // Unreadable or wrong-typed data: start with an empty list.
      return [];
    }
  }

  Future<void> _write(List<String> ids) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (ids.isEmpty) {
        await prefs.remove(prefsKey);
      } else {
        await prefs.setStringList(prefsKey, ids);
      }
    } catch (_) {
      // Saving failed. The bookmark stays until the app closes.
    }
  }

  /// Passes every list to [onData] until [ref] is rebuilt. The returned future
  /// completes with the first one; changes made before it would be lost.
  Future<void> listen(Ref ref, void Function(List<String>) onData) {
    final first = Completer<void>();
    void ready() {
      if (!first.isCompleted) first.complete();
    }

    final sub = watch().listen(
      (ids) {
        onData(ids);
        ready();
      },
      onError: (Object _) => ready(),
      onDone: ready,
    );
    ref.onDispose(() {
      sub.cancel();
      ready();
    });
    return first.future;
  }
}
