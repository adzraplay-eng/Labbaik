import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One journal day as stored in the database.
typedef Day = Map<String, dynamic>;

/// The app's only door to the database. Calls with a [uid] are limited to
/// that user's own documents; the database rules enforce the same.
///
/// Write futures complete only when the server has the change, so they never
/// complete while offline. The screens must not wait for them.
abstract interface class AccountCloud {
  /// Journal days by "yyyy-MM-dd". With [serverOnly] it throws when the
  /// server cannot be reached, instead of answering from the phone's copy.
  Future<Map<String, Day>> days(String uid, {bool serverOnly = false});

  /// null removes the day.
  Future<void> setDay(String uid, String date, Day? day);

  /// The ids in one bookmark list ([field]), now and on every change.
  Stream<List<String>> bookmarks(String uid, String field);
  Future<void> addBookmarks(String uid, String field, List<String> ids);
  Future<void> removeBookmark(String uid, String field, String id);

  /// The PAI materials the admins published, by id, now and on every change.
  Stream<Map<String, Day>> materials();

  /// An uploaded file, put together from its [parts] pieces. Throws when a
  /// piece is missing or cannot be fetched.
  Future<Uint8List> file(String fileId, int parts);

  /// [uid]'s questions by id, now and on every change. Times are [DateTime].
  Stream<Map<String, Day>> consultations(String uid);

  /// The messages of one question by id.
  Stream<Map<String, Day>> messages(String consultationId);

  /// The public FAQ by id.
  Stream<Map<String, Day>> faq();

  /// Sends a new question, anonymous when [name] is blank. Throws without the
  /// server; nothing is queued.
  Future<void> ask(
    String uid,
    String category,
    String question, {
    String? name,
  });

  /// Adds the asker's follow-up and sets the question back to waiting. Throws
  /// without the server.
  Future<void> reply(String uid, String consultationId, String text);

  /// Notes that [uid] has the app open now, for the dashboard's user counts:
  /// the time, and the last five dates the app was used.
  Future<void> seen(String uid);

  /// Removes everything stored for [uid]. Needs the server.
  Future<void> deleteAll(String uid);
}

/// null: there is no database, so everything stays on the phone.
/// `main.dart` sets it once Firebase starts.
final accountCloudProvider = Provider<AccountCloud?>((ref) => null);
