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

/// The day Al-Fatihah 1 was shown.
final _firstDay = DateTime.utc(2026, 12, 25);

/// Every ayah once, in the mixed order the days follow: Al-Fatihah 1, then a
/// shuffle of the rest. The same on every phone, so it is made with our own
/// numbers, not Dart's Random, whose sequence may change between versions.
final List<AyahRef> ayahOrder = _shuffled();

List<AyahRef> _shuffled() {
  final all = [
    for (var s = 0; s < surahIndex.length; s++)
      for (var n = 1; n <= surahIndex[s].count; n++) AyahRef(s + 1, n),
  ];
  // Park-Miller generator. Changing the seed changes every day's ayah.
  var seed = 20261225;
  for (var i = all.length - 1; i > 1; i--) {
    seed = seed * 48271 % 2147483647;
    final j = 1 + seed % i;
    final kept = all[i];
    all[i] = all[j];
    all[j] = kept;
  }
  return all;
}

/// The ayah of [day]: one a day, and after the last one the order starts over.
AyahRef ayahForDay(DateTime day) {
  final date = DateTime.utc(day.year, day.month, day.day);
  return ayahOrder[date.difference(_firstDay).inDays % ayahOrder.length];
}
