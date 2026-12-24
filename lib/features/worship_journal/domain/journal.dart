import '../../prayer_schedule/domain/prayer.dart';

enum SalatStatus { none, onTime, late }

class SalatEntry {
  const SalatEntry({this.status = SalatStatus.none, this.jamaah = false});

  final SalatStatus status;
  final bool jamaah;
}

/// What the user wrote down for one day.
class DayRecord {
  const DayRecord({
    this.salat = const {},
    this.excused = false,
    this.fasting = false,
    this.dzikirPagi = false,
    this.dzikirPetang = false,
    this.pages = 0,
    this.note = '',
  });

  final Map<Prayer, SalatEntry> salat;

  /// "Sedang berhalangan": salat and fasting are not expected.
  final bool excused;
  final bool fasting;
  final bool dzikirPagi;
  final bool dzikirPetang;

  /// Pages of the Quran read.
  final int pages;
  final String note;

  SalatEntry salatOf(Prayer prayer) => salat[prayer] ?? const SalatEntry();

  /// How many of the five are marked done.
  int get salatDone =>
      Prayer.values.where((p) => salatOf(p).status != SalatStatus.none).length;

  bool get isEmpty =>
      salat.values.every((e) => e.status == SalatStatus.none) &&
      !excused &&
      !fasting &&
      !dzikirPagi &&
      !dzikirPetang &&
      pages == 0 &&
      note.trim().isEmpty;

  DayRecord copyWith({
    Map<Prayer, SalatEntry>? salat,
    bool? excused,
    bool? fasting,
    bool? dzikirPagi,
    bool? dzikirPetang,
    int? pages,
    String? note,
  }) => DayRecord(
    salat: salat ?? this.salat,
    excused: excused ?? this.excused,
    fasting: fasting ?? this.fasting,
    dzikirPagi: dzikirPagi ?? this.dzikirPagi,
    dzikirPetang: dzikirPetang ?? this.dzikirPetang,
    pages: pages ?? this.pages,
    note: note ?? this.note,
  );

  /// Marks one salat. "Berjamaah" only makes sense for a salat that was done.
  DayRecord withSalat(Prayer prayer, SalatStatus status, {bool? jamaah}) =>
      copyWith(
        salat: {
          ...salat,
          prayer: SalatEntry(
            status: status,
            jamaah:
                status != SalatStatus.none &&
                (jamaah ?? salatOf(prayer).jamaah),
          ),
        },
      );

  Map<String, dynamic> toJson() => {
    'salat': {
      for (final MapEntry(key: prayer, value: entry) in salat.entries)
        if (entry.status != SalatStatus.none)
          prayer.name: {'status': entry.status.name, 'jamaah': entry.jamaah},
    },
    'excused': excused,
    'fasting': fasting,
    'dzikirPagi': dzikirPagi,
    'dzikirPetang': dzikirPetang,
    'pages': pages,
    'note': note,
  };

  factory DayRecord.fromJson(Map<String, dynamic> json) => DayRecord(
    salat: {
      for (final MapEntry(:key, :value)
          in (json['salat'] as Map<String, dynamic>).entries)
        Prayer.values.byName(key): SalatEntry(
          status: SalatStatus.values.byName((value as Map)['status'] as String),
          jamaah: value['jamaah'] as bool,
        ),
    },
    excused: json['excused'] as bool,
    fasting: json['fasting'] as bool,
    dzikirPagi: json['dzikirPagi'] as bool,
    dzikirPetang: json['dzikirPetang'] as bool,
    pages: json['pages'] as int,
    note: json['note'] as String,
  );
}

typedef Period = ({DateTime from, DateTime to});

/// Monday to Sunday around [date].
Period weekOf(DateTime date) {
  final monday = DateTime(
    date.year,
    date.month,
    date.day - (date.weekday - DateTime.monday),
  );
  return (
    from: monday,
    to: DateTime(monday.year, monday.month, monday.day + 6),
  );
}

Period monthOf(DateTime date) => (
  from: DateTime(date.year, date.month),
  to: DateTime(date.year, date.month + 1, 0),
);

class JournalSummary {
  const JournalSummary({
    this.expected = 0,
    this.onTime = 0,
    this.late = 0,
    this.fastingDays = 0,
    this.dzikirDays = 0,
    this.excusedDays = 0,
    this.pages = 0,
  });

  /// Salat that could have been marked.
  final int expected;
  final int onTime;
  final int late;
  final int fastingDays;
  final int dzikirDays;
  final int excusedDays;
  final int pages;

  int get unmarked => expected - onTime - late;

  /// Share of salat done, or null when none was expected.
  int? get percent =>
      expected == 0 ? null : ((onTime + late) * 100 / expected).round();
}

/// Counts the days of [period] from the first entry of the journal up to
/// [today]. Days before the journal was started are not held against anyone,
/// and neither are today's salat that are not marked yet.
JournalSummary summarise(
  Map<String, DayRecord> records,
  Period period,
  DateTime today,
) {
  if (records.isEmpty) return const JournalSummary();
  // "yyyy-MM-dd" sorts like the dates themselves.
  final first = records.keys.reduce((a, b) => a.compareTo(b) < 0 ? a : b);
  final last = dateKey(today);
  var expected = 0, onTime = 0, late = 0, pages = 0;
  var fasting = 0, dzikir = 0, excused = 0;
  for (
    var day = period.from;
    !day.isAfter(period.to);
    day = DateTime(day.year, day.month, day.day + 1)
  ) {
    final key = dateKey(day);
    if (key.compareTo(first) < 0 || key.compareTo(last) > 0) continue;
    final record = records[key] ?? const DayRecord();
    if (record.dzikirPagi || record.dzikirPetang) dzikir++;
    pages += record.pages;
    if (record.excused) {
      excused++;
      continue;
    }
    if (record.fasting) fasting++;
    // Today is not over, so its unmarked salat are not held against anyone.
    expected += key == last ? record.salatDone : Prayer.values.length;
    for (final prayer in Prayer.values) {
      switch (record.salatOf(prayer).status) {
        case SalatStatus.onTime:
          onTime++;
        case SalatStatus.late:
          late++;
        case SalatStatus.none:
          break;
      }
    }
  }
  return JournalSummary(
    expected: expected,
    onTime: onTime,
    late: late,
    fastingDays: fasting,
    dzikirDays: dzikir,
    excusedDays: excused,
    pages: pages,
  );
}
