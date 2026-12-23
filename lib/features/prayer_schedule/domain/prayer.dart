/// The five daily prayers. The enum names are also the keys the Kemenag
/// service uses.
enum Prayer {
  subuh('Subuh'),
  dzuhur('Dzuhur'),
  ashar('Ashar'),
  maghrib('Maghrib'),
  isya('Isya');

  const Prayer(this.label);

  final String label;
}

enum ScheduleSource {
  kemenag('Sumber: jadwal Kemenag (via myquran.com)', 'Kemenag'),
  calculated(
    'Sumber: perhitungan di ponsel. Bisa selisih beberapa menit dari jadwal '
        'resmi. Ikuti azan setempat.',
    'Perhitungan',
  );

  const ScheduleSource(this.label, this.short);

  final String label;
  final String short;
}

/// How the phone calculates times. Only [kemenag] also uses the online
/// Kemenag schedule.
enum PrayerMethod {
  kemenag('Kemenag RI', 'Subuh 20°, Isya 18°'),
  muslimWorldLeague('Muslim World League', 'Subuh 18°, Isya 17°'),
  singapore('MUIS Singapura', 'Subuh 20°, Isya 18°'),
  ummAlQura('Umm al-Qura, Makkah', 'Subuh 18,5°, Isya 90 menit');

  const PrayerMethod(this.label, this.detail);

  final String label;
  final String detail;
}

/// The times of one day, as "HH:mm" on the clock of the place.
class PrayerDay {
  const PrayerDay({
    required this.date,
    required this.times,
    required this.source,
  });

  /// "yyyy-MM-dd".
  final String date;
  final Map<Prayer, String> times;
  final ScheduleSource source;

  /// Far from the equator Isya can fall after midnight.
  bool get isyaAfterMidnight =>
      times[Prayer.isya]!.compareTo(times[Prayer.maghrib]!) < 0;

  /// The moment of [prayer] of this day, in the "wall clock kept in a UTC
  /// DateTime" form that [nextPrayer] compares.
  DateTime at(Prayer prayer) {
    final moment = DateTime.parse('${date}T${times[prayer]}:00Z');
    return prayer == Prayer.isya && isyaAfterMidnight
        ? moment.add(const Duration(days: 1))
        : moment;
  }
}

/// Where the times are for.
class PrayerPlace {
  const PrayerPlace({
    required this.name,
    this.cityId,
    this.province,
    this.latitude,
    this.longitude,
    this.fromGps = false,
  });

  final String name;

  /// Id in the Kemenag service. Null outside Indonesia or for an unknown town.
  final String? cityId;
  final String? province;
  final double? latitude;
  final double? longitude;
  final bool fromGps;

  Map<String, dynamic> toJson() => {
    'name': name,
    'cityId': cityId,
    'province': province,
    'latitude': latitude,
    'longitude': longitude,
    'fromGps': fromGps,
  };

  factory PrayerPlace.fromJson(Map<String, dynamic> json) => PrayerPlace(
    name: json['name'] as String,
    cityId: json['cityId'] as String?,
    province: json['province'] as String?,
    latitude: (json['latitude'] as num?)?.toDouble(),
    longitude: (json['longitude'] as num?)?.toDouble(),
    fromGps: json['fromGps'] as bool? ?? false,
  );
}

/// One kabupaten or kota of the Kemenag service.
class CityEntry {
  const CityEntry(this.id, this.name, this.province);

  final String id;

  /// As the service writes it, for example "KOTA BANDUNG".
  final String name;
  final String province;
}

/// "yyyy-MM-dd".
String dateKey(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

/// WIB, WITA or WIT of an Indonesian province. Null when there is no province.
Duration? zoneOffset(String? province) {
  if (province == null) return null;
  final p = province.toUpperCase();
  const wita = ['BALI', 'NUSA TENGGARA', 'SULAWESI', 'GORONTALO'];
  const witaKalimantan = [
    'KALIMANTAN SELATAN',
    'KALIMANTAN TIMUR',
    'KALIMANTAN UTARA',
  ];
  if (p.startsWith('MALUKU') || p.startsWith('PAPUA')) {
    return const Duration(hours: 9);
  }
  if (wita.any(p.startsWith) || witaKalimantan.contains(p)) {
    return const Duration(hours: 8);
  }
  return const Duration(hours: 7);
}

/// The next prayer. [day] is the schedule it belongs to.
typedef NextPrayer = ({Prayer prayer, DateTime at, PrayerDay day});

/// The first prayer after [now] (the clock of the place, in a UTC DateTime).
/// After Isya that is tomorrow's Subuh.
NextPrayer? nextPrayer(PrayerDay today, PrayerDay? tomorrow, DateTime now) {
  if (today.isyaAfterMidnight) {
    // Last night's Isya is still ahead. Today's clock time stands in for it.
    final lastNight = DateTime.parse(
      '${today.date}T${today.times[Prayer.isya]}:00Z',
    );
    if (lastNight.isAfter(now)) {
      return (prayer: Prayer.isya, at: lastNight, day: today);
    }
  }
  for (final prayer in Prayer.values) {
    final at = today.at(prayer);
    if (at.isAfter(now)) return (prayer: prayer, at: at, day: today);
  }
  if (tomorrow == null) return null;
  return (prayer: Prayer.subuh, at: tomorrow.at(Prayer.subuh), day: tomorrow);
}

/// False when a zone cannot belong to a longitude, for example a phone still
/// on Jakarta time with a position saved in Makkah. Real zones stay within
/// about 3.2 hours of the sun's time.
bool zoneMatches(Duration offset, double longitude) {
  var hours = (offset.inMinutes / 60 - longitude / 15) % 24;
  if (hours > 12) hours -= 24;
  return hours.abs() <= 3.5;
}

/// Finds the service's city for the name the phone's geocoder returns, such as
/// "Kota Bandung", "Bandung Regency" or plain "Sleman".
CityEntry? matchCity(String? adminArea, List<CityEntry> cities) {
  if (adminArea == null) return null;
  var name = adminArea.toUpperCase().replaceAll('.', ' ').trim();
  final kota = name.startsWith('KOTA ') || name.endsWith(' CITY');
  final kab =
      name.startsWith('KABUPATEN ') ||
      name.startsWith('KAB ') ||
      name.endsWith(' REGENCY');
  name = name
      .replaceFirst(RegExp(r'^(KOTA|KABUPATEN|KAB) +'), '')
      .replaceFirst(RegExp(r'^(ADMINISTRASI|ADM) +'), '')
      .replaceFirst(RegExp(r' +(CITY|REGENCY)$'), '')
      .trim();
  if (name.isEmpty) return null;
  // The service has one entry for the five mainland parts of Jakarta.
  if (RegExp(r'^(JAKARTA( .*)?|(SOUTH|NORTH|EAST|WEST|CENTRAL) JAKARTA)$')
      .hasMatch(name)) {
    name = 'JAKARTA';
  }
  // Spelling differs in spaces and hyphens ("Toli-Toli", "Tolitoli").
  String key(String text) => text.replaceAll(RegExp('[ .-]'), '');
  final wanted = [if (!kab) 'KOTA $name', if (!kota) 'KAB. $name'];
  for (final candidate in wanted) {
    for (final city in cities) {
      if (key(city.name) == key(candidate)) return city;
    }
  }
  return null;
}
