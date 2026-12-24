import '../../../core/utils/daily_order.dart';
import '../data/hadith_index.dart';

/// One hadith, as HadeethEnc publishes it.
class Hadith {
  const Hadith({
    required this.id,
    required this.arabic,
    required this.translation,
    required this.explanation,
    required this.lessons,
    required this.grade,
    required this.source,
  });

  final int id;
  final String arabic;

  /// Indonesian text, which names the narrator.
  final String translation;
  final String explanation;

  /// May be empty.
  final String lessons;
  final String grade;

  /// The collection it is taken from.
  final String source;
}

/// Every hadith id once, in the mixed order the days follow.
final List<int> hadithOrder = [
  for (final at in dailyOrder(hadithIds.length)) hadithIds[at],
];

/// The id of the hadith of [day].
int hadithForDay(DateTime day) => itemForDay(hadithOrder, day);
