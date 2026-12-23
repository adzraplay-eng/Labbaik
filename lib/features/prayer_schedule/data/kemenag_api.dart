import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/prayer.dart';

/// Returns the raw answer for one city and one month ("yyyy-MM").
typedef MonthFetcher = Future<String> Function(String cityId, String month);

/// api.myquran.com republishes the Kemenag schedule. It is not an official
/// Kemenag API. Only the city id and month are sent.
Future<String> fetchKemenagMonth(String cityId, String month) async {
  final uri = Uri.https('api.myquran.com', '/v3/sholat/jadwal/$cityId/$month');
  final response = await http.get(uri).timeout(const Duration(seconds: 12));
  if (response.statusCode != 200) {
    throw http.ClientException('HTTP ${response.statusCode}', uri);
  }
  return response.body;
}

final _time = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');

/// The days of a month, keyed by "yyyy-MM-dd". A day with a missing or odd
/// time is left out. Null when nothing usable is in [body].
Map<String, PrayerDay>? parseKemenagMonth(String body) {
  try {
    final json = jsonDecode(body) as Map<String, dynamic>;
    if (json['status'] != true) return null;
    final schedule = (json['data'] as Map)['jadwal'] as Map;
    final days = <String, PrayerDay>{};
    for (final entry in schedule.entries) {
      final date = entry.key as String;
      final raw = entry.value as Map;
      final times = {
        for (final p in Prayer.values)
          if (raw[p.name] case final String t when _time.hasMatch(t)) p: t,
      };
      if (times.length == Prayer.values.length) {
        days[date] = PrayerDay(
          date: date,
          times: times,
          source: ScheduleSource.kemenag,
        );
      }
    }
    return days.isEmpty ? null : days;
  } catch (_) {
    return null;
  }
}
