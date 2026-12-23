import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:labbaik/features/prayer_schedule/data/kemenag_api.dart';
import 'package:labbaik/features/prayer_schedule/data/prayer_calculator.dart';
import 'package:labbaik/features/prayer_schedule/data/schedule_repository.dart';
import 'package:labbaik/features/prayer_schedule/domain/prayer.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Kota Bandung, 1 December 2026, as published by the Kemenag service.
const sample = {
  'subuh': '04:02',
  'dzuhur': '11:42',
  'ashar': '15:06',
  'maghrib': '18:01',
  'isya': '19:11',
};

String monthBody(Map<String, Map<String, String>> days) => jsonEncode({
  'status': true,
  'data': {'kabko': 'KOTA BANDUNG', 'prov': 'JAWA BARAT', 'jadwal': days},
});

const bandung = PrayerPlace(
  name: 'KOTA BANDUNG',
  cityId: 'abc',
  province: 'JAWA BARAT',
  latitude: -6.9175,
  longitude: 107.6191,
);

PrayerDay day(String date, [Map<String, String> times = sample]) => PrayerDay(
  date: date,
  times: {for (final p in Prayer.values) p: times[p.name]!},
  source: ScheduleSource.kemenag,
);

int minutes(String text) =>
    int.parse(text.substring(0, 2)) * 60 + int.parse(text.substring(3));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('parseKemenagMonth', () {
    test('reads the five prayers of each day', () {
      final month = parseKemenagMonth(monthBody({'2026-12-01': sample}))!;
      expect(month['2026-12-01']!.times[Prayer.ashar], '15:06');
      expect(month['2026-12-01']!.source, ScheduleSource.kemenag);
    });

    test('drops days with missing or broken times', () {
      final month = parseKemenagMonth(
        monthBody({
          '2026-12-01': sample,
          '2026-12-02': {...sample, 'isya': '-'},
          '2026-12-03': {...sample, 'subuh': '29:00'},
          '2026-12-04': {'subuh': '04:02'},
        }),
      )!;
      expect(month.keys, ['2026-12-01']);
    });

    test('rejects a body that is not a schedule', () {
      expect(parseKemenagMonth('<html>error</html>'), isNull);
      expect(parseKemenagMonth('{"status":false}'), isNull);
      expect(parseKemenagMonth(monthBody({})), isNull);
    });
  });

  test('time zones follow the province', () {
    expect(zoneOffset('JAWA BARAT'), const Duration(hours: 7));
    expect(zoneOffset('BALI'), const Duration(hours: 8));
    expect(zoneOffset('SULAWESI UTARA'), const Duration(hours: 8));
    expect(zoneOffset('KALIMANTAN BARAT'), const Duration(hours: 7));
    expect(zoneOffset('KALIMANTAN TIMUR'), const Duration(hours: 8));
    expect(zoneOffset('PAPUA BARAT'), const Duration(hours: 9));
    expect(zoneOffset(null), isNull);
  });

  group('nextPrayer', () {
    final today = day('2026-12-31');
    final tomorrow = day('2027-01-01', {...sample, 'subuh': '04:19'});

    test('is the first prayer still ahead', () {
      final next = nextPrayer(today, tomorrow, DateTime.utc(2026, 12, 31, 12))!;
      expect(next.prayer, Prayer.ashar);
      expect(next.at, DateTime.utc(2026, 12, 31, 15, 6));
    });

    test('moves on at the exact minute', () {
      final next = nextPrayer(
        today,
        tomorrow,
        DateTime.utc(2026, 12, 31, 15, 6),
      )!;
      expect(next.prayer, Prayer.maghrib);
    });

    test('after Isya is tomorrow Subuh, across a year', () {
      final next = nextPrayer(today, tomorrow, DateTime.utc(2026, 12, 31, 22))!;
      expect(next.prayer, Prayer.subuh);
      expect(next.at, DateTime.utc(2027, 1, 1, 4, 19));
    });
  });

  test('matchCity handles geocoder spellings', () {
    const cities = [
      CityEntry('1', 'KAB. BANDUNG', 'JAWA BARAT'),
      CityEntry('2', 'KOTA BANDUNG', 'JAWA BARAT'),
      CityEntry('3', 'KAB. SLEMAN', 'D.I. YOGYAKARTA'),
      CityEntry('4', 'KOTA JAKARTA', 'DKI JAKARTA'),
    ];
    expect(matchCity('Kota Bandung', cities)?.id, '2');
    expect(matchCity('Bandung City', cities)?.id, '2');
    expect(matchCity('Kabupaten Bandung', cities)?.id, '1');
    expect(matchCity('Bandung Regency', cities)?.id, '1');
    expect(matchCity('Sleman', cities)?.id, '3');
    expect(matchCity('Kota Jakarta Selatan', cities)?.id, '4');
    expect(matchCity('Singapore', cities), isNull);
    const odd = [
      CityEntry('5', 'KAB. TOLI-TOLI', 'SULAWESI TENGAH'),
      CityEntry('6', 'KAB. KEPULAUAN SERIBU', 'DKI JAKARTA'),
    ];
    expect(matchCity('Kabupaten Tolitoli', odd)?.id, '5');
    expect(matchCity('Kabupaten Administrasi Kepulauan Seribu', odd)?.id, '6');
    expect(matchCity(null, cities), isNull);
  });

  test('calculation is close to the Kemenag sample', () {
    final result = calculateDay(
      DateTime.utc(2026, 12, 1),
      latitude: -6.9175,
      longitude: 107.6191,
      offset: const Duration(hours: 7),
      method: PrayerMethod.kemenag,
    )!;
    expect(result.date, '2026-12-01');
    for (final p in Prayer.values) {
      expect(
        (minutes(result.times[p]!) - minutes(sample[p.name]!)).abs(),
        // Maghrib carries a larger margin and must never be early.
        lessThanOrEqualTo(p == Prayer.maghrib ? 3 : 2),
        reason: '${p.name}: ${result.times[p]} vs ${sample[p.name]}',
      );
    }
  });

  test('calculated Maghrib is not early in a highland town', () {
    // Kab. Wonosobo, 1 December 2026: the service says 17:52.
    final result = calculateDay(
      DateTime.utc(2026, 12, 1),
      latitude: -7.36,
      longitude: 109.9,
      offset: const Duration(hours: 7),
      method: PrayerMethod.kemenag,
    )!;
    expect(
      minutes(result.times[Prayer.maghrib]!),
      greaterThanOrEqualTo(17 * 60 + 52),
    );
  });

  test('a zone that cannot belong to a position is noticed', () {
    expect(zoneMatches(const Duration(hours: 7), 107.6), isTrue);
    expect(zoneMatches(const Duration(hours: 3), 39.8), isTrue);
    expect(zoneMatches(const Duration(hours: 7), 39.8), isFalse);
    expect(zoneMatches(const Duration(hours: 7), -122), isFalse);
    expect(zoneMatches(const Duration(hours: 13), -172), isTrue);
  });

  test('Isya after midnight stays ahead of Maghrib and past midnight', () {
    final times = {...sample, 'maghrib': '21:20', 'isya': '01:05'};
    final today = day('2026-06-20', times);
    final tomorrow = day('2026-06-21', times);
    final evening = nextPrayer(today, tomorrow, DateTime.utc(2026, 6, 20, 22))!;
    expect(evening.prayer, Prayer.isya);
    expect(evening.at, DateTime.utc(2026, 6, 21, 1, 5));
    final night = nextPrayer(
      today,
      tomorrow,
      DateTime.utc(2026, 6, 20, 0, 30),
    )!;
    expect(night.prayer, Prayer.isya);
    expect(night.at, DateTime.utc(2026, 6, 20, 1, 5));
  });

  group('ScheduleRepository', () {
    final date = DateTime.utc(2026, 12, 1);

    Future<PrayerDay?> load(
      ScheduleRepository repo, {
      PrayerPlace place = bandung,
      PrayerMethod method = PrayerMethod.kemenag,
    }) => repo.day(place, date, method, const Duration(hours: 7));

    test('fetches once, then reads the saved month', () async {
      var calls = 0;
      final repo = ScheduleRepository((id, month) async {
        calls++;
        expect((id, month), ('abc', '2026-12'));
        return monthBody({'2026-12-01': sample});
      });
      expect((await load(repo))!.source, ScheduleSource.kemenag);
      final offline = ScheduleRepository((_, _) async => throw Exception());
      expect((await load(offline))!.source, ScheduleSource.kemenag);
      expect(calls, 1);
    });

    test('calculates when the service fails or sends rubbish', () async {
      for (final fetch in <MonthFetcher>[
        (_, _) async => throw Exception('offline'),
        (_, _) async => 'oops',
        (_, _) async => monthBody({'2026-12-02': sample}),
      ]) {
        SharedPreferences.setMockInitialValues({});
        final result = await load(ScheduleRepository(fetch));
        expect(result!.source, ScheduleSource.calculated);
      }
    });

    test('another method does not ask the service', () async {
      final repo = ScheduleRepository((_, _) async => fail('fetched'));
      final result = await load(repo, method: PrayerMethod.muslimWorldLeague);
      expect(result!.source, ScheduleSource.calculated);
    });

    test('gives nothing when the phone zone is for another land', () async {
      const makkah = PrayerPlace(
        name: 'Makkah',
        latitude: 21.42,
        longitude: 39.83,
        fromGps: true,
      );
      final repo = ScheduleRepository((_, _) async => throw Exception());
      expect(await load(repo, place: makkah), isNull);
    });

    test('two days of one month ask the service once', () async {
      var calls = 0;
      final repo = ScheduleRepository((_, _) async {
        calls++;
        throw Exception('slow network');
      });
      await Future.wait([load(repo), load(repo)]);
      expect(calls, 1);
    });

    test('gives nothing without a schedule or coordinates', () async {
      final repo = ScheduleRepository((_, _) async => throw Exception());
      const place = PrayerPlace(name: 'KOTA BANDUNG', cityId: 'abc');
      expect(await load(repo, place: place), isNull);
    });
  });
}
