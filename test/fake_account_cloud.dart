import 'dart:async';
import 'dart:typed_data';

import 'package:labbaik/core/services/backend/account_cloud.dart';

/// An in-memory [AccountCloud].
class FakeAccountCloud implements AccountCloud {
  /// Server reads throw and writes never finish. Changes still show in the
  /// local copy, as with Firestore.
  bool offline = false;

  /// The phone has no online copy yet, as on a new phone.
  bool cacheEmpty = false;

  /// The server refuses writes.
  bool reject = false;

  final journals = <String, Map<String, Day>>{};
  final published = <String, Day>{};
  final files = <String, List<List<int>>>{};

  /// Holds back downloads until it completes.
  Future<void>? fileGate;

  @override
  Future<Uint8List> file(String fileId, int parts) async {
    await fileGate;
    final stored = files[fileId] ?? const [];
    if (stored.length < parts) throw Exception('missing piece');
    return Uint8List.fromList([for (final p in stored.take(parts)) ...p]);
  }

  /// What the admin dashboard does.
  void publish(String id, Day data) {
    published[id] = data;
    _changes.add(null);
  }

  void unpublish(String id) {
    published.remove(id);
    _changes.add(null);
  }

  @override
  Stream<Map<String, Day>> materials() {
    late final StreamController<Map<String, Day>> out;
    StreamSubscription<void>? sub;
    out = StreamController<Map<String, Day>>(
      onListen: () {
        out.add({...published});
        sub = _changes.stream.listen((_) => out.add({...published}));
      },
      onCancel: () => sub?.cancel(),
    );
    return out.stream;
  }

  final lists = <String, Map<String, List<String>>>{};
  final _changes = StreamController<void>.broadcast();

  Future<void> _write(void Function() change) {
    if (reject) return Future.error(Exception('refused'));
    change();
    _changes.add(null);
    return offline ? Completer<void>().future : Future.value();
  }

  @override
  Future<Map<String, Day>> days(String uid, {bool serverOnly = false}) async {
    if (offline && serverOnly) throw Exception('offline');
    if (offline && cacheEmpty) return {};
    return {...?journals[uid]};
  }

  @override
  Future<void> setDay(String uid, String date, Day? day) => _write(() {
    final journal = journals.putIfAbsent(uid, () => {});
    if (day == null) {
      journal.remove(date);
    } else {
      journal[date] = day;
    }
  });

  List<String> _list(String uid, String field) =>
      lists.putIfAbsent(uid, () => {}).putIfAbsent(field, () => []);

  @override
  Stream<List<String>> bookmarks(String uid, String field) {
    late final StreamController<List<String>> out;
    StreamSubscription<void>? sub;
    out = StreamController<List<String>>(
      onListen: () {
        out.add([..._list(uid, field)]);
        sub = _changes.stream.listen((_) => out.add([..._list(uid, field)]));
      },
      onCancel: () => sub?.cancel(),
    );
    return out.stream;
  }

  @override
  Future<void> addBookmarks(String uid, String field, List<String> ids) =>
      _write(() {
        final list = _list(uid, field);
        list.addAll(ids.where((id) => !list.contains(id)));
      });

  @override
  Future<void> removeBookmark(String uid, String field, String id) =>
      _write(() => _list(uid, field).remove(id));

  /// Questions by id, each with its `uid`.
  final threads = <String, Day>{};
  final threadMessages = <String, Map<String, Day>>{};

  /// Message streams stay loading, as on a slow connection.
  bool holdMessages = false;

  /// Holds back sends until it completes.
  Future<void>? sendGate;
  final faqEntries = <String, Day>{};
  var _ids = 0;

  Stream<Map<String, Day>> _live(Map<String, Day> Function() read) {
    late final StreamController<Map<String, Day>> out;
    StreamSubscription<void>? sub;
    out = StreamController<Map<String, Day>>(
      onListen: () {
        out.add(read());
        sub = _changes.stream.listen((_) => out.add(read()));
      },
      onCancel: () => sub?.cancel(),
    );
    return out.stream;
  }

  @override
  Stream<Map<String, Day>> consultations(String uid) => _live(
    () => {
      for (final MapEntry(:key, :value) in threads.entries)
        if (value['uid'] == uid) key: value,
    },
  );

  @override
  Stream<Map<String, Day>> messages(String consultationId) => holdMessages
      ? StreamController<Map<String, Day>>().stream
      : _live(() => {...?threadMessages[consultationId]});

  @override
  Stream<Map<String, Day>> faq() => _live(() => {...faqEntries});

  /// A transaction: throws offline and changes nothing.
  Future<void> _transaction(void Function() change) async {
    await sendGate;
    if (offline) throw Exception('offline');
    await _write(change);
  }

  @override
  Future<void> ask(
    String uid,
    String category,
    String question, {
    String? name,
  }) => _transaction(() {
    final now = DateTime.now();
    threads['new${_ids++}'] = {
      'uid': uid,
      'category': category,
      'question': question.trim(),
      if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
      'status': 'waiting',
      'createdAt': now,
      'updatedAt': now,
    };
  });

  @override
  Future<void> reply(String uid, String consultationId, String text) =>
      _transaction(() {
        final now = DateTime.now();
        final thread = threads[consultationId]!;
        threads[consultationId] = {
          ...thread,
          'status': 'waiting',
          'updatedAt': now,
        };
        (threadMessages[consultationId] ??= {})['new${_ids++}'] = {
          'from': 'user',
          'author': uid,
          'text': text.trim(),
          'createdAt': now,
        };
      });

  /// Who reported being in the app, in order.
  final beats = <String>[];

  @override
  Future<void> seen(String uid) async => beats.add(uid);

  @override
  Future<void> deleteAll(String uid) async {
    await _transaction(() {
      threads.removeWhere((id, thread) {
        if (thread['uid'] != uid) return false;
        threadMessages.remove(id);
        return true;
      });
      journals.remove(uid);
      lists.remove(uid);
    });
  }
}
