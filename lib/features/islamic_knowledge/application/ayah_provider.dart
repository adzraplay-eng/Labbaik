import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/ayah.dart';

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
///
/// Kept on the phone for now. In Phase 6 they move to the user's account.
final savedAyahProvider = NotifierProvider<SavedAyahNotifier, List<String>>(
  SavedAyahNotifier.new,
);

class SavedAyahNotifier extends Notifier<List<String>> {
  static const storageKey = 'saved_ayah_keys';

  late final Future<void> _loaded;

  @override
  List<String> build() {
    _loaded = _load();
    return const [];
  }

  Future<void> toggle(AyahRef at) async {
    await _loaded;
    if (!ref.mounted) return;
    final next = [...state];
    if (!next.remove(at.key)) next.add(at.key);
    state = next;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(storageKey, next);
    } catch (_) {
      // Saving failed. The bookmark stays until the app closes.
    }
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getStringList(storageKey);
      if (stored != null && ref.mounted) state = stored;
    } catch (_) {
      // Unreadable data: start with an empty list.
    }
  }
}
