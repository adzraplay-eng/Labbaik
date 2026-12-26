import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'account_cloud.dart';
import 'backend_collections.dart';

/// [AccountCloud] on Cloud Firestore. Firestore keeps its own copy on the
/// phone and sends offline changes when the internet is back.
class FirestoreAccountCloud implements AccountCloud {
  FirestoreAccountCloud([FirebaseFirestore? firestore])
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _user(String uid) =>
      _db.collection(BackendCollections.users).doc(uid);

  CollectionReference<Map<String, dynamic>> _journal(String uid) =>
      _user(uid).collection(BackendCollections.worshipJournals);

  @override
  Future<Map<String, Day>> days(String uid, {bool serverOnly = false}) async {
    final snapshot = await _journal(uid).get(
      serverOnly ? const GetOptions(source: Source.server) : const GetOptions(),
    );
    return {for (final doc in snapshot.docs) doc.id: doc.data()};
  }

  @override
  Future<void> setDay(String uid, String date, Day? day) {
    final doc = _journal(uid).doc(date);
    if (day == null) return doc.delete();
    return doc.set({...day, 'updatedAt': FieldValue.serverTimestamp()});
  }

  @override
  Stream<Map<String, Day>> materials() => _db
      .collection(BackendCollections.paiMaterials)
      .snapshots()
      .map((all) => {for (final doc in all.docs) doc.id: doc.data()});

  @override
  Future<Uint8List> file(String fileId, int parts) async {
    final pieces = _db
        .collection(BackendCollections.paiFiles)
        .doc(fileId)
        .collection('parts');
    // One piece at a time, each with its own time limit, so a slow
    // connection still finishes.
    final file = BytesBuilder(copy: false);
    for (var n = 0; n < parts; n++) {
      file.add(await _piece(pieces.doc('$n')));
    }
    return file.takeBytes();
  }

  /// A piece never changes, so the phone's copy is used when it has one; that
  /// also saves the free download allowance.
  Future<Uint8List> _piece(DocumentReference<Map<String, dynamic>> ref) async {
    DocumentSnapshot<Map<String, dynamic>>? doc;
    try {
      doc = await ref.get(const GetOptions(source: Source.cache));
    } on FirebaseException {
      // Not on the phone yet.
    }
    if (doc == null || !doc.exists) {
      doc = await ref
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 60));
    }
    return (doc.data()!['data'] as Blob).bytes;
  }

  @override
  Stream<List<String>> bookmarks(String uid, String field) => _user(uid)
      .snapshots()
      .map((doc) => [...?(doc.data()?[field] as List?)?.whereType<String>()]);

  @override
  Future<void> addBookmarks(String uid, String field, List<String> ids) =>
      _write(uid, field, FieldValue.arrayUnion(ids));

  @override
  Future<void> removeBookmark(String uid, String field, String id) =>
      _write(uid, field, FieldValue.arrayRemove([id]));

  Future<void> _write(String uid, String field, FieldValue value) => _user(uid)
      .set({
        field: value,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

  CollectionReference<Map<String, dynamic>> get _consultations =>
      _db.collection(BackendCollections.consultations);

  CollectionReference<Map<String, dynamic>> _messages(String consultationId) =>
      _consultations
          .doc(consultationId)
          .collection(BackendCollections.messages);

  /// Documents by id, with Firebase times turned into [DateTime].
  Stream<Map<String, Day>> _live(Query<Map<String, dynamic>> query) =>
      query.snapshots().map(
        (all) => {
          for (final doc in all.docs)
            doc.id: {
              for (final MapEntry(:key, :value) in doc.data().entries)
                key: value is Timestamp ? value.toDate() : value,
            },
        },
      );

  @override
  Stream<Map<String, Day>> consultations(String uid) =>
      _live(_consultations.where('uid', isEqualTo: uid));

  @override
  Stream<Map<String, Day>> messages(String consultationId) =>
      _live(_messages(consultationId));

  @override
  Stream<Map<String, Day>> faq() =>
      _live(_db.collection(BackendCollections.faq));

  // Transactions, so that offline these fail instead of sending later.

  @override
  Future<void> ask(
    String uid,
    String category,
    String question, {
    String? name,
  }) {
    final doc = _consultations.doc();
    return _db.runTransaction((transaction) async {
      transaction.set(doc, {
        'uid': uid,
        'category': category,
        'question': question.trim(),
        if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
        'status': 'waiting',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  @override
  Future<void> reply(String uid, String consultationId, String text) {
    final message = _messages(consultationId).doc();
    return _db.runTransaction((transaction) async {
      transaction.set(message, {
        'from': 'user',
        'author': uid,
        'text': text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });
      transaction.update(_consultations.doc(consultationId), {
        'status': 'waiting',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  DocumentReference<Map<String, dynamic>> _presence(String uid) =>
      _db.collection(BackendCollections.presence).doc(uid);

  @override
  Future<void> seen(String uid) async {
    final doc = _presence(uid);
    final old = (await doc.get()).data()?['days'];
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final days = {...?(old as List?)?.whereType<String>(), today}.toList()
      ..sort();
    await doc.set({
      'lastSeen': FieldValue.serverTimestamp(),
      'days': days.length > 5 ? days.sublist(days.length - 5) : days,
    });
  }

  @override
  Future<void> deleteAll(String uid) async {
    const server = GetOptions(source: Source.server);
    final threads = await _consultations
        .where('uid', isEqualTo: uid)
        .get(server);
    // One question at a time: the rules look up each question, and allow only
    // 20 lookups per transaction. Its messages go first, since without it they
    // could no longer be deleted.
    // shortcut: an answer sent between the read and the delete stays behind,
    // unreadable to students; a Cloud Function would be needed to close that.
    for (final thread in threads.docs) {
      final messages = await _messages(thread.id).get(server);
      await _delete([
        for (final doc in messages.docs) doc.reference,
        thread.reference,
      ]);
    }
    final days = await _journal(uid).get(server);
    await _delete([
      for (final doc in days.docs) doc.reference,
      _user(uid),
      _presence(uid),
    ]);
  }

  /// Deletes [docs] in order. Transactions, not batches: a transaction fails
  /// without the server, while a batch would wait and delete later, after the
  /// app said it had not. Each takes at most 500 changes.
  Future<void> _delete(
    List<DocumentReference<Map<String, dynamic>>> docs,
  ) async {
    for (var start = 0; start < docs.length; start += 500) {
      await _db.runTransaction((transaction) async {
        for (final doc in docs.skip(start).take(500)) {
          transaction.delete(doc);
        }
      });
    }
  }
}
