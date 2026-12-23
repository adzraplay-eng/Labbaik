import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/kemenag_api.dart';
import '../data/location_service.dart';
import '../data/schedule_repository.dart';
import '../domain/prayer.dart';

/// The clock, the location and the network, all replaced in tests.
final prayerClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);
final locationServiceProvider = Provider<LocationService>(
  (ref) => DeviceLocationService(),
);
final monthFetcherProvider = Provider<MonthFetcher>((ref) => fetchKemenagMonth);

final cityListProvider = FutureProvider<List<CityEntry>>((ref) async {
  final text = await rootBundle.loadString(
    'assets/data/kemenag_cities.json',
    // The provider already keeps the result.
    cache: false,
  );
  return [
    for (final c in jsonDecode(text) as List)
      CityEntry(c['id'] as String, c['lokasi'] as String, c['prov'] as String),
  ];
});

class PrayerState {
  const PrayerState({
    this.ready = false,
    this.busy = false,
    this.place,
    this.method = PrayerMethod.kemenag,
    this.today,
    this.tomorrow,
    this.zone,
    this.problem,
  });

  /// False until the saved choices have been read.
  final bool ready;
  final bool busy;
  final PrayerPlace? place;
  final PrayerMethod method;
  final PrayerDay? today;
  final PrayerDay? tomorrow;

  /// The time zone [today] was made for.
  final Duration? zone;
  final LocationProblem? problem;

  PrayerState copyWith({
    bool? ready,
    bool? busy,
    PrayerPlace? place,
    PrayerMethod? method,
    LocationProblem? problem,
    bool clearProblem = false,
  }) => PrayerState(
    ready: ready ?? this.ready,
    busy: busy ?? this.busy,
    place: place ?? this.place,
    method: method ?? this.method,
    today: today,
    tomorrow: tomorrow,
    zone: zone,
    problem: clearProblem ? null : problem ?? this.problem,
  );

  /// Replaces both days, including with "nothing".
  PrayerState withDays(
    PrayerDay? today,
    PrayerDay? tomorrow, [
    Duration? zone,
  ]) => PrayerState(
    ready: true,
    place: place,
    method: method,
    today: today,
    tomorrow: tomorrow,
    zone: zone,
    problem: problem,
  );
}

final prayerProvider = NotifierProvider<PrayerNotifier, PrayerState>(
  PrayerNotifier.new,
);

class PrayerNotifier extends Notifier<PrayerState> {
  static const placeKey = 'prayer_place';
  static const methodKey = 'prayer_method';

  late final Future<void> _restored;
  late final ScheduleRepository _repository;

  /// Only the newest load may write its result.
  var _request = 0;

  @override
  PrayerState build() {
    _repository = ScheduleRepository(ref.read(monthFetcherProvider));
    _restored = _restore();
    return const PrayerState();
  }

  /// The time zone of the chosen place, or the phone's when unknown.
  Duration get offset =>
      zoneOffset(state.place?.province) ??
      ref.read(prayerClockProvider)().timeZoneOffset;

  /// The clock of the chosen place, kept in a UTC DateTime.
  DateTime get placeNow => ref.read(prayerClockProvider)().toUtc().add(offset);

  Future<void> refresh() async {
    await _restored;
    if (!ref.mounted || state.busy) return;
    await _load();
  }

  /// GPS. Only called from a button, so the permission question never appears
  /// by itself.
  Future<void> useMyLocation() async {
    await _restored;
    if (!ref.mounted || state.busy) return;
    state = state.copyWith(busy: true, clearProblem: true);
    try {
      final cities = await ref.read(cityListProvider.future);
      final place = await ref.read(locationServiceProvider).current(cities);
      if (!ref.mounted) return;
      await _setPlace(place);
    } on LocationFailure catch (failure) {
      if (!ref.mounted) return;
      state = state.copyWith(busy: false, problem: failure.problem);
    } catch (_) {
      if (!ref.mounted) return;
      state = state.copyWith(busy: false, problem: LocationProblem.unavailable);
    }
  }

  Future<void> chooseCity(CityEntry city) async {
    await _restored;
    if (!ref.mounted) return;
    state = state.copyWith(busy: true, clearProblem: true);
    ({double latitude, double longitude})? spot;
    try {
      final cities = await ref.read(cityListProvider.future);
      spot = await ref.read(locationServiceProvider).lookup(city, cities);
    } catch (_) {
      // No coordinates: the Kemenag schedule still works.
    }
    if (!ref.mounted) return;
    await _setPlace(
      PrayerPlace(
        name: city.name,
        cityId: city.id,
        province: city.province,
        latitude: spot?.latitude,
        longitude: spot?.longitude,
      ),
    );
  }

  Future<void> setMethod(PrayerMethod method) async {
    await _restored;
    if (!ref.mounted || method == state.method) return;
    // A load still running belongs to the old method.
    _request++;
    state = state.copyWith(method: method, busy: true).withDays(null, null);
    state = state.copyWith(busy: true);
    await _write(methodKey, method.name);
    if (!ref.mounted) return;
    await _load();
  }

  Future<void> openSettings() =>
      ref.read(locationServiceProvider).openSettings();

  Future<void> _setPlace(PrayerPlace place) async {
    // The old times belong to the old place, so they go first.
    _request++;
    state = state
        .copyWith(place: place)
        .withDays(null, null)
        .copyWith(busy: true);
    await _write(placeKey, jsonEncode(place.toJson()));
    if (!ref.mounted) return;
    await _load();
  }

  Future<void> _load() async {
    final request = ++_request;
    if (state.place == null) {
      state = state.withDays(null, null);
      return;
    }
    state = state.copyWith(busy: true);
    await _complete(request);
    if (!ref.mounted || request != _request) return;
    final place = state.place!;
    final now = placeNow;
    final method = state.method;
    final zone = offset;
    PrayerDay? today;
    PrayerDay? tomorrow;
    try {
      today = await _repository.day(place, now, method, zone);
      tomorrow = await _repository.day(
        place,
        now.add(const Duration(days: 1)),
        method,
        zone,
      );
    } catch (_) {
      // A calculation that fails leaves "no schedule", never a made-up one.
    }
    if (!ref.mounted || request != _request) return;
    state = state.withDays(today, tomorrow, zone);
  }

  /// Fills in what could not be found when the place was saved offline.
  Future<void> _complete(int request) async {
    final place = state.place!;
    final needsCity = place.fromGps && place.cityId == null;
    final needsSpot = place.cityId != null && place.latitude == null;
    if (!needsCity && !needsSpot) return;
    try {
      final cities = await ref.read(cityListProvider.future);
      final service = ref.read(locationServiceProvider);
      PrayerPlace? better;
      if (needsCity) {
        final found = await service.identify(place, cities);
        if (found.cityId != null) better = found;
      } else {
        final city = cities.where((c) => c.id == place.cityId).firstOrNull;
        final spot = city == null ? null : await service.lookup(city, cities);
        if (spot != null) {
          better = PrayerPlace(
            name: place.name,
            cityId: place.cityId,
            province: place.province,
            latitude: spot.latitude,
            longitude: spot.longitude,
          );
        }
      }
      if (better == null || !ref.mounted || request != _request) return;
      state = state.copyWith(place: better);
      await _write(placeKey, jsonEncode(better.toJson()));
    } catch (_) {
      // Tried again on the next load.
    }
  }

  Future<void> _restore() async {
    PrayerPlace? place;
    var method = PrayerMethod.kemenag;
    try {
      final prefs = await SharedPreferences.getInstance();
      final text = prefs.getString(placeKey);
      if (text != null) {
        place = PrayerPlace.fromJson(jsonDecode(text) as Map<String, dynamic>);
      }
      method =
          PrayerMethod.values.asNameMap()[prefs.getString(methodKey)] ?? method;
    } catch (_) {
      // Unreadable data: ask for the location again.
    }
    if (!ref.mounted) return;
    state = PrayerState(ready: true, place: place, method: method);
  }

  Future<void> _write(String key, String value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
    } catch (_) {
      // Not saved: the choice lasts until the app closes.
    }
  }
}
