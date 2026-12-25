import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/ayah.dart';
import 'saved_keys.dart';

/// The clock, replaced in tests.
final ayahClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Where the Quran assets are read from, replaced in tests.
final quranBundleProvider = Provider<AssetBundle>((ref) => rootBundle);

/// The rows of one surah, read once and shared by its ayat.
final _surahProvider = FutureProvider.autoDispose.family<List<dynamic>, int>((
  ref,
  surah,
) async {
  final data = await ref
      .watch(quranBundleProvider)
      .load('assets/quran/$surah.json');
  return jsonDecode(utf8.decode(Uint8List.sublistView(data))) as List;
});

/// One ayah, read from the asset of its surah.
final ayahProvider = FutureProvider.autoDispose.family<Ayah, AyahRef>((
  ref,
  at,
) async {
  final rows = await ref.watch(_surahProvider(at.surah).future);
  final row = (rows[at.number - 1] as List).cast<String>();
  return Ayah(
    ref: at,
    arabic: row[0],
    latin: row[1],
    meaning: row[2],
    tafsir: row[3],
    summary: row[4],
  );
});

/// The bookmarked ayat, oldest first, as "surah:ayah".
final savedAyahProvider = NotifierProvider<SavedKeys, List<String>>(
  () => SavedKeys('saved_ayah_keys', 'savedAyah'),
);
