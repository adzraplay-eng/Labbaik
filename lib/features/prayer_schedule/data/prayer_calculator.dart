import 'package:adhan_dart/adhan_dart.dart' as adhan;

import '../domain/prayer.dart';

/// Prayer times worked out on the phone with the adhan library.
///
/// [date] gives the calendar day, [offset] the time zone of the place.
///
/// Null when the sun gives no usable order of prayers (near the poles).
PrayerDay? calculateDay(
  DateTime date, {
  required double latitude,
  required double longitude,
  required Duration offset,
  required PrayerMethod method,
}) {
  final times = adhan.PrayerTimes(
    date: DateTime.utc(date.year, date.month, date.day),
    coordinates: adhan.Coordinates(latitude, longitude),
    calculationParameters: _parameters(method),
  );
  final order = [times.fajr, times.dhuhr, times.asr, times.maghrib, times.isha];
  for (var i = 1; i < order.length; i++) {
    if (!order[i].isAfter(order[i - 1])) return null;
  }
  String clock(DateTime utc) {
    final local = utc.toUtc().add(offset);
    return '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }

  return PrayerDay(
    date: dateKey(date),
    times: {
      Prayer.subuh: clock(times.fajr),
      Prayer.dzuhur: clock(times.dhuhr),
      Prayer.ashar: clock(times.asr),
      Prayer.maghrib: clock(times.maghrib),
      Prayer.isya: clock(times.isha),
    },
    source: ScheduleSource.calculated,
  );
}

adhan.CalculationParameters _parameters(PrayerMethod method) {
  switch (method) {
    case PrayerMethod.kemenag:
      // Kemenag angles plus a safety margin (ihtiyat), compared with the
      // Kemenag schedule of eight cities. Altitude is not known here, so the
      // Maghrib margin is large: up to 6 minutes late in lowlands, never
      // early in highland towns, so no fast is broken too soon.
      return adhan.CalculationParameters(
        method: adhan.CalculationMethod.other,
        fajrAngle: 20,
        ishaAngle: 18,
        rounding: adhan.Rounding.up,
        adjustments: {
          adhan.Prayer.fajr: 2,
          adhan.Prayer.sunrise: 0,
          adhan.Prayer.dhuhr: 3,
          adhan.Prayer.asr: 2,
          adhan.Prayer.maghrib: 8,
          adhan.Prayer.isha: 2,
        },
      );
    case PrayerMethod.muslimWorldLeague:
      return adhan.CalculationMethodParameters.muslimWorldLeague();
    case PrayerMethod.singapore:
      return adhan.CalculationMethodParameters.singapore();
    case PrayerMethod.ummAlQura:
      return adhan.CalculationMethodParameters.ummAlQura();
  }
}
