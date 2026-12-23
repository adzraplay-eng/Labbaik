import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart' show AppLifecycleListener;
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

/// The time zone the phone is set to.
final phoneZoneProvider = Provider<Duration Function()>((ref) {
  final clock = ref.read(prayerClockProvider);
  return () => clock().timeZoneOffset;
});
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
    this.locating = false,
    this.place,
    this.method = PrayerMethod.kemenag,
    this.today,
    this.tomorrow,
    this.zone,
    this.problem,
  });

  /// False until the saved choices have been read.
  final bool ready;

  /// The schedule is loading.
  final bool busy;

  /// Waiting for the phone's position.
  final bool locating;
  final PrayerPlace? place;
  final PrayerMethod method;
  final PrayerDay? today;
  final PrayerDay? tomorrow;

  /// The time zone [today] was made for.
  final Duration? zone;
  final LocationProblem? problem;

  PrayerState copyWith({
    bool? busy,
    bool? locating,
    PrayerPlace? place,
    PrayerMethod? method,
    LocationProblem? problem,
    bool clearProblem = false,
  }) => PrayerState(
    ready: ready,
    busy: busy ?? this.busy,
    locating: locating ?? this.locating,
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
    PrayerDay? tomorrow, {
    Duration? zone,
    required bool busy,
  }) => PrayerState(
    ready: true,
    busy: busy,
    locating: locating,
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

  /// Only the newest choice of place counts.
  var _pick = 0;

  DateTime? _followed;
  var _following = false;

  @override
  PrayerState build() {
    _repository = ScheduleRepository(ref.read(monthFetcherProvider));
    _restored = _restore();
    // Back in the app: connection, permission or time zone may have changed.
    final lifecycle = AppLifecycleListener(onResume: _resume);
    ref.onDispose(lifecycle.dispose);
    return const PrayerState();
  }

  /// The time zone of the chosen place, or the phone's when unknown.
  Duration get offset =>
      zoneOffset(state.place?.province) ?? ref.read(phoneZoneProvider)();

  /// The clock of the chosen place, kept in a UTC DateTime.
  DateTime get placeNow => ref.read(prayerClockProvider)().toUtc().add(offset);

  /// True when the loaded days are not for this date and time zone.
  bool isStale(PrayerDay today) =>
      today.date != dateKey(placeNow) || state.zone != offset;

  Future<void> refresh() async {
    await _restored;
    if (!ref.mounted || state.busy) return;
    await _load();
  }

  void _resume() {
    // A permission problem may have been fixed in the phone's settings.
    state = state.copyWith(clearProblem: true);
    refresh();
    follow();
  }

  /// Keeps a GPS place up to date when the phone has moved. Runs by itself
  /// when the app opens or comes back, so it never asks for anything and
  /// failures are silent. A city the user chose is left alone.
  Future<void> follow() async {
    await _restored;
    if (!ref.mounted || _following || state.locating) return;
    final old = state.place;
    if (old == null || !old.fromGps) return;
    final now = ref.read(prayerClockProvider)();
    final last = _followed;
    if (last != null && now.difference(last).abs() < followEvery) return;
    _followed = now;
    _following = true;
    final pick = _pick;
    try {
      final cities = await ref.read(cityListProvider.future);
      if (!ref.mounted) return;
      final found = await ref
          .read(locationServiceProvider)
          .current(cities, ask: false);
      // The user may have chosen something while the phone was looking.
      if (!ref.mounted || pick != _pick || state.locating) return;
      if (_hasMoved(old, found)) await _setPlace(found, complete: false);
    } catch (_) {
      // No permission or no position: the saved place stays.
    } finally {
      _following = false;
    }
  }

  static const followEvery = Duration(minutes: 5);

  /// About 5 km, or another city.
  bool _hasMoved(PrayerPlace old, PrayerPlace found) {
    if (found.cityId != null && found.cityId != old.cityId) return true;
    final latitude = old.latitude;
    final longitude = old.longitude;
    if (latitude == null || longitude == null) return false;
    return (found.latitude! - latitude).abs() > 0.05 ||
        (found.longitude! - longitude).abs() > 0.05;
  }

  /// GPS. Only called from a button, so the permission question never appears
  /// by itself.
  Future<void> useMyLocation() async {
    await _restored;
    if (!ref.mounted || state.locating) return;
    final pick = ++_pick;
    state = state.copyWith(locating: true, clearProblem: true);
    PrayerPlace? place;
    var problem = LocationProblem.unavailable;
    try {
      final cities = await ref.read(cityListProvider.future);
      place = await ref.read(locationServiceProvider).current(cities);
    } on LocationFailure catch (failure) {
      problem = failure.problem;
    } catch (_) {
      // Shown as "not found".
    }
    // A city chosen meanwhile wins.
    if (!ref.mounted || pick != _pick) return;
    if (place == null) {
      state = state.copyWith(locating: false, problem: problem);
      return;
    }
    state = state.copyWith(locating: false);
    // Just asked the geocoder, so no second try right away.
    await _setPlace(place, complete: false);
  }

  Future<void> chooseCity(CityEntry city) async {
    await _restored;
    if (!ref.mounted) return;
    _pick++;
    state = state.copyWith(locating: false, clearProblem: true);
    // The schedule shows at once; coordinates for offline use follow.
    await _setPlace(
      PrayerPlace(name: city.name, cityId: city.id, province: city.province),
    );
  }

  Future<void> setMethod(PrayerMethod method) async {
    await _restored;
    if (!ref.mounted || method == state.method) return;
    // A load still running belongs to the old method.
    final request = ++_request;
    state = state.copyWith(method: method).withDays(null, null, busy: true);
    await _write(methodKey, method.name);
    if (!ref.mounted || request != _request) return;
    await _load();
  }

  Future<void> openSettings() =>
      ref.read(locationServiceProvider).openSettings();

  Future<void> _setPlace(PrayerPlace place, {bool complete = true}) async {
    // The old times belong to the old place, so they go first.
    final request = ++_request;
    state = state.copyWith(place: place).withDays(null, null, busy: true);
    await _write(placeKey, jsonEncode(place.toJson()));
    if (!ref.mounted || request != _request) return;
    await _load(complete: complete);
  }

  /// Shows what can be shown first, then looks for what is missing.
  Future<void> _load({bool complete = true}) async {
    final request = ++_request;
    if (state.place == null) {
      state = state.withDays(null, null, busy: false);
      return;
    }
    state = state.copyWith(busy: true);
    await _show(request);
    if (!ref.mounted || request != _request) return;
    final missing = complete && _isIncomplete(state.place!);
    state = state.copyWith(busy: missing && state.today == null);
    if (!missing) return;
    final better = await _complete(state.place!);
    if (!ref.mounted || request != _request) return;
    if (better == null) {
      state = state.copyWith(busy: false);
      return;
    }
    state = state.copyWith(place: better, busy: true);
    await _write(placeKey, jsonEncode(better.toJson()));
    if (!ref.mounted || request != _request) return;
    await _show(request);
    if (!ref.mounted || request != _request) return;
    state = state.copyWith(busy: false);
  }

  /// Puts today on screen as soon as it is known, then tomorrow.
  Future<void> _show(int request) async {
    final place = state.place!;
    final method = state.method;
    final zone = offset;
    final now = placeNow;
    // Both start at once, so one month is asked only once.
    final todayLoad = _day(place, now, method, zone);
    final tomorrowLoad = _day(
      place,
      now.add(const Duration(days: 1)),
      method,
      zone,
    );
    final today = await todayLoad;
    if (!ref.mounted || request != _request) return;
    final sameDay = today != null && state.today?.date == today.date;
    state = state.withDays(
      today,
      sameDay ? state.tomorrow : null,
      zone: zone,
      busy: true,
    );
    final tomorrow = await tomorrowLoad;
    if (!ref.mounted || request != _request) return;
    state = state.withDays(today, tomorrow, zone: zone, busy: true);
  }

  Future<PrayerDay?> _day(
    PrayerPlace place,
    DateTime date,
    PrayerMethod method,
    Duration zone,
  ) async {
    try {
      return await _repository.day(place, date, method, zone);
    } catch (_) {
      // A calculation that fails leaves "no schedule", never a made-up one.
      return null;
    }
  }

  /// A GPS place without its city, or a city without coordinates.
  bool _isIncomplete(PrayerPlace place) =>
      place.fromGps ? place.cityId == null : place.latitude == null;

  /// Fills in what could not be found when the place was saved. Null when
  /// nothing new was found.
  Future<PrayerPlace?> _complete(PrayerPlace place) async {
    try {
      final cities = await ref.read(cityListProvider.future);
      if (!ref.mounted) return null;
      final service = ref.read(locationServiceProvider);
      if (place.fromGps) {
        final found = await service.identify(place, cities);
        return found.cityId == null ? null : found;
      }
      final city = cities.where((c) => c.id == place.cityId).firstOrNull;
      final spot = city == null ? null : await service.lookup(city, cities);
      if (spot == null) return null;
      return PrayerPlace(
        name: place.name,
        cityId: place.cityId,
        province: place.province,
        latitude: spot.latitude,
        longitude: spot.longitude,
      );
    } catch (_) {
      // Tried again on the next load.
      return null;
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
    // After this method returns, so follow() can await it.
    Future.microtask(follow);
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
