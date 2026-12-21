import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

/// One doa or dzikir. The text comes from the owner's doc (tool/doa_source.txt)
/// through tool/generate_doa.py; it is never typed in by hand.
class Doa {
  const Doa({
    required this.id,
    required this.title,
    required this.arabic,
    required this.latin,
    required this.translation,
    this.source,
    this.note,
    this.repeat,
  });

  /// Stable id used for bookmarks and routes: `doa-3`, `pagi-5`, `petang-5`.
  final String id;
  final String title;
  final String arabic;
  final String latin;

  /// The Indonesian meaning ("Artinya").
  final String translation;

  /// Hadith or Quran reference, when the doc gives one. Null shows no chip.
  final String? source;

  /// The owner's "Keterangan" and longer explanations.
  final String? note;

  /// How often it is read, for example `3x`. Only dzikir has this.
  final String? repeat;

  /// Searchable text: title, Latin and meaning.
  bool matches(String query) {
    final q = foldLatin(query.trim());
    if (q.isEmpty) return true;
    return foldLatin(title).contains(q) ||
        foldLatin(latin).contains(q) ||
        foldLatin(translation).contains(q);
  }
}

/// A group of doa shown as one row on the Doa Harian page.
class DoaCategory {
  const DoaCategory({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.tone,
    required this.items,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final AppTone tone;
  final List<Doa> items;
}

const _latinFolds = {
  'ā': 'a', 'ī': 'i', 'ū': 'u', 'ḥ': 'h', 'ṣ': 's', 'ṡ': 's', 'ż': 'z',
  'ẓ': 'z', 'ḍ': 'd', 'ṭ': 't', 'ġ': 'g', 'ʻ': "'", '`': "'", '’': "'",
  '‘': "'",
};

/// Lower-cases and removes Latin diacritics, so "raḥmān" is found by "rahman".
String foldLatin(String text) {
  final buffer = StringBuffer();
  for (final rune in text.toLowerCase().runes) {
    final char = String.fromCharCode(rune);
    buffer.write(_latinFolds[char] ?? char);
  }
  return buffer.toString();
}

/// A short label for the source chip, for example
/// `HR. Abu Dawud 4/322, At-Tirmidzi 5/567 ...` becomes `HR. Abu Dawud`.
String shortSource(String source) {
  var s = source.split(' · ').first.trim();
  if (s.startsWith('(') && s.endsWith(')')) {
    s = s.substring(1, s.length - 1);
  }
  s = s.replaceAll(RegExp(r'\.$'), '');
  s = s.split(RegExp(r', | dan | lihat ', caseSensitive: false)).first;
  if (!s.contains('[')) {
    s = s.replaceAll(RegExp(r'\s+\d[\d/\-]*.*$'), '');
    s = s.replaceAll(RegExp(r'\s+no\.?$', caseSensitive: false), '');
  }
  return s.trim();
}
