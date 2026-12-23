import 'package:shared_preferences/shared_preferences.dart';

import '../domain/prayer.dart';
import 'kemenag_api.dart';
import 'prayer_calculator.dart';

/// Gives the times of one day: the saved Kemenag month first, then the
/// service, then a calculation on the phone.
class ScheduleRepository {
  ScheduleRepository(this._fetch);

  final MonthFetcher _fetch;

  static const _prefix = 'prayer_month_';

  /// Requests on their way, so two days of one month ask only once.
  final _pending = <String, Future<String>>{};

  /// [offset] is the time zone of [place]. Null when there is neither a
  /// schedule nor coordinates to calculate from.
  Future<PrayerDay?> day(
    PrayerPlace place,
    DateTime date,
    PrayerMethod method,
    Duration offset,
  ) async {
    final cityId = place.cityId;
    if (cityId != null && method == PrayerMethod.kemenag) {
      final found = await _kemenag(cityId, dateKey(date));
      if (found != null) return found;
    }
    final latitude = place.latitude;
    final longitude = place.longitude;
    if (latitude == null || longitude == null) return null;
    // Without a province the zone is the phone's, which may be the wrong one.
    if (zoneOffset(place.province) == null && !zoneMatches(offset, longitude)) {
      return null;
    }
    return calculateDay(
      date,
      latitude: latitude,
      longitude: longitude,
      offset: offset,
      method: method,
    );
  }

  Future<PrayerDay?> _kemenag(String cityId, String date) async {
    final month = date.substring(0, 7);
    final key = '$_prefix${cityId}_$month';
    SharedPreferences? prefs;
    try {
      prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(key);
      if (saved != null) {
        final found = parseKemenagMonth(saved)?[date];
        if (found != null) return found;
      }
    } catch (_) {
      // No storage: still try the service.
    }
    try {
      final body = await (_pending[key] ??= _fetch(cityId, month).whenComplete(
        () {
          // A block, so the removed future is not returned and awaited.
          _pending.remove(key);
        },
      ));
      final found = parseKemenagMonth(body)?[date];
      if (found != null) await prefs?.setString(key, body);
      return found;
    } catch (_) {
      return null;
    }
  }
}
