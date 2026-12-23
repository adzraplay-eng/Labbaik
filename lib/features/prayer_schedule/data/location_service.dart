import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart' show Locale;

import '../domain/prayer.dart';

enum LocationProblem {
  serviceOff('Lokasi di ponsel sedang mati. Nyalakan atau pilih kota.'),
  denied('Izin lokasi tidak diberikan. Kamu tetap bisa memilih kota.'),
  deniedForever(
    'Izin lokasi diblokir. Buka pengaturan aplikasi atau pilih kota.',
  ),
  unavailable('Lokasi belum ditemukan. Coba lagi atau pilih kota.');

  const LocationProblem(this.message);

  final String message;
}

class LocationFailure implements Exception {
  const LocationFailure(this.problem);

  final LocationProblem problem;
}

/// The phone's location features, behind an interface so tests can fake them.
abstract class LocationService {
  /// The place the phone is now. With [ask] false it never shows a
  /// permission question or a system dialog.
  Future<PrayerPlace> current(List<CityEntry> cities, {bool ask = true});

  /// Coordinates of a city, or null when the phone cannot tell (offline) or
  /// its answer is somewhere else.
  Future<({double latitude, double longitude})?> lookup(
    CityEntry city,
    List<CityEntry> cities,
  );

  /// A GPS place saved while offline, with its city filled in if it can be.
  Future<PrayerPlace> identify(PrayerPlace place, List<CityEntry> cities);

  Future<void> openSettings();
}

class DeviceLocationService implements LocationService {
  static const _locale = Locale('id', 'ID');
  static const _wait = Duration(seconds: 10);

  @override
  Future<PrayerPlace> current(List<CityEntry> cities, {bool ask = true}) async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationFailure(LocationProblem.serviceOff);
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied && ask) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationFailure(LocationProblem.deniedForever);
    }
    if (permission == LocationPermission.denied) {
      throw const LocationFailure(LocationProblem.denied);
    }

    Position? position;
    try {
      position = await Geolocator.getCurrentPosition(
        locationSettings: ask
            ? const LocationSettings(
                accuracy: LocationAccuracy.low,
                timeLimit: Duration(seconds: 20),
              )
            // Google's "Location Accuracy" dialog must not appear by itself.
            : AndroidSettings(
                accuracy: LocationAccuracy.low,
                forceLocationManager: true,
                timeLimit: const Duration(seconds: 20),
              ),
      );
    } catch (_) {
      // An old position may be another city, for example after a flight.
      final last = await Geolocator.getLastKnownPosition();
      if (last != null &&
          DateTime.now().difference(last.timestamp) <
              const Duration(hours: 1)) {
        position = last;
      }
    }
    if (position == null) {
      throw const LocationFailure(LocationProblem.unavailable);
    }
    return _describe(position.latitude, position.longitude, cities);
  }

  @override
  Future<PrayerPlace> identify(
    PrayerPlace place,
    List<CityEntry> cities,
  ) async {
    final latitude = place.latitude;
    final longitude = place.longitude;
    if (latitude == null || longitude == null) return place;
    final found = await _describe(latitude, longitude, cities);
    return found.cityId == null ? place : found;
  }

  Future<Placemark?> _mark(double latitude, double longitude) async {
    try {
      final marks = await Geocoding(locale: _locale)
          .placemarkFromCoordinates(latitude, longitude)
          .timeout(_wait);
      return marks.firstOrNull;
    } catch (_) {
      // Offline: times are calculated from the coordinates.
      return null;
    }
  }

  Future<PrayerPlace> _describe(
    double latitude,
    double longitude,
    List<CityEntry> cities,
  ) async {
    final mark = await _mark(latitude, longitude);
    final city = mark?.isoCountryCode == 'ID'
        ? matchCity(mark?.subAdministrativeArea, cities)
        : null;
    final town = [
      mark?.subAdministrativeArea,
      mark?.locality,
    ].whereType<String>().where((name) => name.isNotEmpty).firstOrNull;
    return PrayerPlace(
      name: city?.name ?? town ?? 'Lokasimu',
      cityId: city?.id,
      province: city?.province,
      latitude: latitude,
      longitude: longitude,
      fromGps: true,
    );
  }

  @override
  Future<({double latitude, double longitude})?> lookup(
    CityEntry city,
    List<CityEntry> cities,
  ) async {
    try {
      final found = await Geocoding()
          .locationFromAddress(
            '${city.name.replaceFirst('KAB.', 'Kabupaten')}, ${city.province}, '
            'Indonesia',
          )
          .timeout(_wait);
      final first = found.firstOrNull;
      if (first == null) return null;
      // The geocoder may answer with the middle of a province or country.
      final mark = await _mark(first.latitude, first.longitude);
      final match = matchCity(mark?.subAdministrativeArea, cities);
      // Island entries ("PULAU LAUT KAB. NATUNA") lie in their kabupaten.
      if (match == null ||
          (match.id != city.id && !city.name.endsWith(match.name))) {
        return null;
      }
      return (latitude: first.latitude, longitude: first.longitude);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> openSettings() => Geolocator.openAppSettings();
}
