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

  /// Guest ids on their way into one account, so a refused or interrupted
  /// move is sent again, and only to that account.
  String _pendingKey(String uid) => '${prefsKey}_pending_$uid';

  Stream<List<String>> watch() async* {
    final cloud = this.cloud, uid = this.uid;
    if (cloud == null || uid == null) {
      yield await _read(prefsKey);
      return;
    }
    final pendingKey = _pendingKey(uid);
    final guest = await _read(prefsKey);
    final pending = {...await _read(pendingKey), ...guest}.toList();
    if (pending.isNotEmpty) {
      await _write(pendingKey, pending);
      await _write(prefsKey, const []);
      // Not awaited: offline it only finishes once the server is reached.
      unawaited(
        cloud
            .addBookmarks(uid, field, pending)
            .then((_) => _forget(pendingKey, pending))
            .catchError((Object _) {
              // Kept for the next time.
            }),
      );
    }
    yield* cloud.bookmarks(uid, field);
  }

  Future<void> setSaved(String id, bool saved) async {
    final cloud = this.cloud, uid = this.uid;
    if (cloud == null || uid == null) {
      final list = await _read(prefsKey);
      list.remove(id);
      await _write(prefsKey, [...list, if (saved) id]);
      return;
    }
    if (!saved) await _forget(_pendingKey(uid), [id]);
    unawaited(
      (saved
              ? cloud.addBookmarks(uid, field, [id])
              : cloud.removeBookmark(uid, field, id))
          .catchError((Object _) {
            // Refused: the list shows what the account really holds.
          }),
    );
  }

  Future<List<String>> _read(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return [...?prefs.getStringList(key)];
    } catch (_) {
      // Unreadable or wrong-typed data: start with an empty list.
      return [];
    }
  }

  Future<void> _write(String key, List<String> ids) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (ids.isEmpty) {
        await prefs.remove(key);
      } else {
        await prefs.setStringList(key, ids);
      }
    } catch (_) {
      // Saving failed. The bookmark stays until the app closes.
    }
  }

  Future<void> _forget(String key, List<String> ids) async {
    final left = await _read(key);
    left.removeWhere(ids.contains);
    await _write(key, left);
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
