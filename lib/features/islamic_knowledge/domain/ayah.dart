import '../../../core/utils/daily_order.dart';
import '../data/surah_index.dart';

/// Where an ayah is: surah and ayah number, both from 1.
class AyahRef {
  const AyahRef(this.surah, this.number);

  final int surah;
  final int number;

  /// Null when there is no such ayah.
  static AyahRef? tryParse(String surah, String number) {
    final s = int.tryParse(surah);
    final n = int.tryParse(number);
    if (s == null || n == null || s < 1 || s > surahIndex.length) return null;
    if (n < 1 || n > surahIndex[s - 1].count) return null;
    return AyahRef(s, n);
  }

  String get key => '$surah:$number';

  String get label => 'QS. ${surahIndex[surah - 1].name} $surah:$number';

  @override
  bool operator ==(Object other) =>
      other is AyahRef && other.surah == surah && other.number == number;

  @override
  int get hashCode => Object.hash(surah, number);
}

/// The text of one ayah.
class Ayah {
  const Ayah({
    required this.ref,
    required this.arabic,
    required this.latin,
    required this.meaning,
    required this.tafsir,
    required this.summary,
  });

  final AyahRef ref;
  final String arabic;
  final String latin;
  final String meaning;
  final String tafsir;

  /// The short explanation, from Tafsir Jalalayn.
  final String summary;
}

/// Every ayah once, in the mixed order the days follow, from Al-Fatihah 1.
final List<AyahRef> ayahOrder = () {
  final all = [
    for (var s = 0; s < surahIndex.length; s++)
      for (var n = 1; n <= surahIndex[s].count; n++) AyahRef(s + 1, n),
  ];
  return [for (final at in dailyOrder(all.length)) all[at]];
}();

/// The ayah of [day].
AyahRef ayahForDay(DateTime day) => itemForDay(ayahOrder, day);
