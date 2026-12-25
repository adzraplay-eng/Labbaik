import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/hadith_index.dart';
import '../domain/hadith.dart';
import 'ayah_provider.dart';
import 'saved_keys.dart';

/// One file of 100 hadith, read once and shared.
final _fileProvider = FutureProvider.autoDispose.family<List<dynamic>, int>((
  ref,
  file,
) async {
  final data = await ref
      .watch(quranBundleProvider)
      .load('assets/hadith/$file.json');
  return jsonDecode(utf8.decode(Uint8List.sublistView(data))) as List;
});

/// The hadith with this HadeethEnc id, which must be one of [hadithIds].
final hadithProvider = FutureProvider.autoDispose.family<Hadith, int>((
  ref,
  id,
) async {
  final at = hadithIds.indexOf(id);
  final rows = await ref.watch(_fileProvider(at ~/ 100).future);
  final row = (rows[at % 100] as List).cast<String>();
  return Hadith(
    id: id,
    arabic: row[0],
    translation: row[1],
    explanation: row[2],
    lessons: row[3],
    grade: row[4],
    source: row[5],
  );
});

/// The bookmarked hadith ids, oldest first.
final savedHadithProvider = NotifierProvider<SavedKeys, List<String>>(
  () => SavedKeys('saved_hadith_ids', 'savedHadith'),
);
