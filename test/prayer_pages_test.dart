import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labbaik/app.dart';
import 'package:labbaik/core/theme/theme_providers.dart';
import 'package:labbaik/features/prayer_schedule/application/prayer_provider.dart';
import 'package:labbaik/features/prayer_schedule/data/location_service.dart';
import 'package:labbaik/features/prayer_schedule/domain/prayer.dart';
import 'package:labbaik/features/prayer_schedule/presentation/location_intro.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeLocation implements LocationService {
  FakeLocation({this.problem, this.spot});

  LocationProblem? problem;
  ({double latitude, double longitude})? spot;

  /// When set, GPS waits until the test completes it.
  Completer<void>? gate;

  /// The city the geocoder can name later, for a place saved offline.
  String? laterCity;

  /// A GPS answer without its city, as when offline.
  bool offlineGeocoder = false;

  /// Where the phone is.
  String town = 'Kota Bandung';
  double latitude = -6.9175;
  double longitude = 107.6191;

  /// How often the permission question could have appeared.
  var asked = 0;

  @override
  Future<PrayerPlace> current(List<CityEntry> cities, {bool ask = true}) async {
    if (ask) asked++;
    await gate?.future;
    if (problem != null) throw LocationFailure(problem!);
    final city = matchCity(town, cities)!;
    return PrayerPlace(
      name: offlineGeocoder ? 'Lokasimu' : city.name,
      cityId: offlineGeocoder ? null : city.id,
      province: offlineGeocoder ? null : city.province,
      latitude: latitude,
      longitude: longitude,
      fromGps: true,
    );
  }

  @override
  Future<({double latitude, double longitude})?> lookup(
    CityEntry city,
    List<CityEntry> cities,
  ) async => spot;

  @override
  Future<PrayerPlace> identify(
    PrayerPlace place,
    List<CityEntry> cities,
  ) async {
    final city = matchCity(laterCity, cities);
    if (city == null) return place;
    return PrayerPlace(
      name: city.name,
      cityId: city.id,
      province: city.province,
      latitude: place.latitude,
      longitude: place.longitude,
      fromGps: true,
    );
  }

  @override
  Future<void> openSettings() async {}
}

/// Every day of the asked month, with the same times.
Future<String> month(String cityId, String month) async => jsonEncode({
  'status': true,
  'data': {
    'jadwal': {
      for (var d = 1; d <= 31; d++)
        '$month-${d.toString().padLeft(2, '0')}': {
          'subuh': '04:02',
          'dzuhur': '11:42',
          'ashar': '15:06',
          'maghrib': '18:01',
          'isya': '19:11',
        },
    },
  },
});

Future<String> offline(String cityId, String month) async =>
    throw Exception('offline');

/// Noon in Bandung (WIB) on 1 December 2026.
final noon = DateTime.utc(2026, 12, 1, 5);

Future<void> pump(
  WidgetTester tester, {
  LocationService? location,
  Future<String> Function(String, String)? fetch,
  DateTime Function()? clock,
  Duration Function()? zone,
  bool intro = false,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        useGoogleFontsProvider.overrideWithValue(false),
        locationIntroProvider.overrideWithValue(intro),
        locationServiceProvider.overrideWithValue(location ?? FakeLocation()),
        monthFetcherProvider.overrideWithValue(fetch ?? month),
        prayerClockProvider.overrideWithValue(clock ?? () => noon),
        phoneZoneProvider.overrideWithValue(
          zone ?? () => const Duration(hours: 7),
        ),
      ],
      child: const LabbaikApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> openPage(WidgetTester tester) async {
  await tester.tap(find.text('Waktu salat berikutnya'));
  await tester.pumpAndSettle();
}

Future<void> useGps(WidgetTester tester) async {
  await tester.tap(
    find.textContaining(RegExp('Gunakan lokasiku|Perbarui lokasi')),
  );
}

Future<void> pickCity(WidgetTester tester, String search, String title) async {
  await tester.tap(find.textContaining(RegExp('Pilih kota|Ubah kota')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), search);
  await tester.pumpAndSettle();
  await tester.tap(find.text(title));
}

/// Leaves the app and comes back.
Future<void> resume(WidgetTester tester) async {
  for (final state in [AppLifecycleState.inactive, AppLifecycleState.resumed]) {
    tester.binding.handleAppLifecycleStateChanged(state);
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

Future<void> scrollTo(WidgetTester tester, String text) =>
    tester.scrollUntilVisible(
      find.textContaining(text),
      100,
      scrollable: find.byType(Scrollable).last,
    );

String next(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('prayer-next'))).data!;

String countdown(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('prayer-countdown'))).data!;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('GPS shows the Kemenag schedule, and Home follows', (
    tester,
  ) async {
    await pump(tester);
    expect(
      find.text('Atur lokasi untuk melihat jadwal salat.'),
      findsOneWidget,
    );
    await openPage(tester);
    await tester.tap(find.text('Gunakan lokasiku'));
    await tester.pumpAndSettle();

    expect(find.text('Kota Bandung'), findsOneWidget);
    expect(next(tester), 'Ashar 15:06');
    expect(countdown(tester), '03:06:00 lagi');
    await tester.scrollUntilVisible(
      find.text(ScheduleSource.kemenag.label),
      100,
      scrollable: find.byType(Scrollable).last,
    );

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Beranda'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ashar 15:06'), findsOneWidget);
  });

  testWidgets('a blocked permission explains and still allows a city', (
    tester,
  ) async {
    await pump(
      tester,
      location: FakeLocation(problem: LocationProblem.deniedForever),
    );
    await openPage(tester);
    await tester.tap(find.text('Gunakan lokasiku'));
    await tester.pumpAndSettle();
    expect(find.text(LocationProblem.deniedForever.message), findsOneWidget);
    expect(find.text('Buka pengaturan'), findsOneWidget);

    await tester.tap(find.text('Pilih kota'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'denpasar');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kota Denpasar'));
    await tester.pumpAndSettle();
    // Noon in Bandung is 13:00 in Denpasar (WITA).
    expect(next(tester), 'Ashar 15:06');
    expect(countdown(tester), '02:06:00 lagi');
    expect(find.text(LocationProblem.deniedForever.message), findsNothing);
  });

  testWidgets('offline, the times are calculated and labelled so', (
    tester,
  ) async {
    await pump(tester, fetch: offline);
    await openPage(tester);
    await tester.tap(find.text('Gunakan lokasiku'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text(ScheduleSource.calculated.label),
      100,
      scrollable: find.byType(Scrollable).last,
    );
  });

  testWidgets('offline without coordinates shows no times', (tester) async {
    await pump(tester, fetch: offline);
    await openPage(tester);
    await tester.tap(find.text('Pilih kota'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'denpasar');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kota Denpasar'));
    await tester.pumpAndSettle();
    expect(find.text('Jadwal belum tersedia'), findsWidgets);
    expect(find.byKey(const Key('prayer-next')), findsNothing);
  });

  testWidgets('after Isya comes tomorrow, and a new day reloads', (
    tester,
  ) async {
    // 23:59:59 in Bandung on 31 December.
    var now = DateTime.utc(2026, 12, 31, 16, 59, 59);
    await pump(tester, clock: () => now);
    await openPage(tester);
    await tester.tap(find.text('Gunakan lokasiku'));
    await tester.pumpAndSettle();
    expect(next(tester), 'Subuh 04:02');
    expect(find.text('Berikutnya, besok'), findsOneWidget);

    now = now.add(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Salat berikutnya'), findsOneWidget);
    expect(countdown(tester), '04:01:59 lagi');
    await tester.scrollUntilVisible(
      find.text('Jumat, 1 Januari 2027'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
  });

  testWidgets('the method sheet switches to calculated times', (tester) async {
    await pump(tester);
    await openPage(tester);
    await tester.tap(find.text('Gunakan lokasiku'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Metode perhitungan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Muslim World League'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text(ScheduleSource.calculated.label),
      100,
      scrollable: find.byType(Scrollable).last,
    );
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(tester);
    await tester.ensureVisible(find.text('Waktu salat berikutnya'));
    await openPage(tester);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gunakan lokasiku'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('a city chosen while GPS runs wins, whatever the method', (
    tester,
  ) async {
    final gps = FakeLocation()..gate = Completer<void>();
    await pump(tester, location: gps);
    await openPage(tester);
    await useGps(tester);
    await tester.pump();
    expect(find.byKey(const Key('prayer-progress')), findsOneWidget);

    // Changing the method must not free the location buttons.
    // The progress bar never settles, so the sheet is pumped by hand.
    Future<void> slide() async {
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    await tester.tap(find.byTooltip('Metode perhitungan'));
    await slide();
    await tester.tap(find.text('Muslim World League'));
    await slide();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).last),
    );
    expect(
      container.read(prayerProvider).method,
      PrayerMethod.muslimWorldLeague,
    );
    expect(find.byKey(const Key('prayer-progress')), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);

    gps.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Kota Bandung'), findsOneWidget);
  });

  testWidgets('a slow answer for the old city never replaces the new one', (
    tester,
  ) async {
    final slow = Completer<String>();
    String? first;
    await pump(
      tester,
      fetch: (id, m) {
        first ??= id;
        return id == first ? slow.future : month(id, m);
      },
    );
    await openPage(tester);
    await pickCity(tester, 'denpasar', 'Kota Denpasar');
    await tester.pump(const Duration(seconds: 1));
    // The buttons are off while loading, so the choice comes from outside.
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).last),
    );
    final cities = await container.read(cityListProvider.future);
    unawaited(
      container
          .read(prayerProvider.notifier)
          .chooseCity(matchCity('Kota Bandung', cities)!),
    );
    await tester.pumpAndSettle();
    slow.complete(await month(first!, '2026-12'));
    await tester.pumpAndSettle();
    expect(find.text('Kota Bandung'), findsOneWidget);
    expect(find.text('Kota Denpasar'), findsNothing);
  });

  testWidgets('one load asks the service once when it fails', (tester) async {
    var calls = 0;
    await pump(
      tester,
      fetch: (_, _) async {
        calls++;
        throw Exception('offline');
      },
    );
    await openPage(tester);
    calls = 0;
    await useGps(tester);
    await tester.pumpAndSettle();
    expect(calls, 1);
  });

  testWidgets('coming back to the app retries an empty schedule', (
    tester,
  ) async {
    var online = false;
    await pump(
      tester,
      fetch: (id, m) => online ? month(id, m) : offline(id, m),
    );
    await openPage(tester);
    await pickCity(tester, 'denpasar', 'Kota Denpasar');
    await tester.pumpAndSettle();
    expect(find.text('Jadwal belum tersedia'), findsWidgets);
    online = true;
    await resume(tester);
    expect(next(tester), 'Ashar 15:06');
  });

  testWidgets('a new phone time zone reloads the schedule', (tester) async {
    var zone = const Duration(hours: 7);
    await pump(
      tester,
      location: FakeLocation()..offlineGeocoder = true,
      zone: () => zone,
    );
    await openPage(tester);
    await useGps(tester);
    await tester.pumpAndSettle();
    final before = next(tester);
    zone = const Duration(hours: 8);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(next(tester), isNot(before));
  });

  testWidgets('a zone that cannot fit says so', (tester) async {
    await pump(
      tester,
      location: FakeLocation()..offlineGeocoder = true,
      zone: () => const Duration(hours: -8),
    );
    await openPage(tester);
    await useGps(tester);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Zona waktu ponsel tidak cocok'),
      findsOneWidget,
    );
  });

  testWidgets('a GPS place saved offline gets its city later', (tester) async {
    final gps = FakeLocation()..offlineGeocoder = true;
    await pump(tester, location: gps);
    await openPage(tester);
    await useGps(tester);
    await tester.pumpAndSettle();
    expect(find.text('Lokasimu'), findsOneWidget);
    gps.laterCity = 'Kota Bandung';
    await resume(tester);
    expect(find.text('Kota Bandung'), findsOneWidget);
    await scrollTo(tester, 'jadwal Kemenag');
  });

  testWidgets('a city saved without coordinates gets them later', (
    tester,
  ) async {
    var online = true;
    final gps = FakeLocation();
    await pump(
      tester,
      location: gps,
      fetch: (id, m) => online ? month(id, m) : offline(id, m),
    );
    await openPage(tester);
    await pickCity(tester, 'denpasar', 'Kota Denpasar');
    await tester.pumpAndSettle();
    gps.spot = (latitude: -8.65, longitude: 115.2167);
    await resume(tester);
    online = false;
    await tester.tap(find.byTooltip('Metode perhitungan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Muslim World League'));
    await tester.pumpAndSettle();
    await scrollTo(tester, 'perhitungan di ponsel');
  });

  testWidgets("after Isya the source of tomorrow's time is named", (
    tester,
  ) async {
    // 22:00 in Bandung on 31 December, January cannot be fetched.
    await pump(
      tester,
      clock: () => DateTime.utc(2026, 12, 31, 15),
      fetch: (id, m) => m == '2026-12' ? month(id, m) : offline(id, m),
    );
    await openPage(tester);
    await useGps(tester);
    await tester.pumpAndSettle();
    await scrollTo(tester, 'Besok: Sumber: perhitungan');
  });

  testWidgets('first opening asks for the location, only once', (tester) async {
    final gps = FakeLocation();
    await pump(tester, location: gps, intro: true);
    expect(find.text('Aktifkan lokasimu'), findsOneWidget);
    expect(gps.asked, 0);
    await tester.tap(find.text('Izinkan lokasi'));
    await tester.pumpAndSettle();
    expect(find.text('Aktifkan lokasimu'), findsNothing);
    expect(gps.asked, 1);
    expect(find.text('Ashar 15:06'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await pump(tester, location: gps, intro: true);
    expect(find.text('Aktifkan lokasimu'), findsNothing);
  });

  testWidgets('the first screen can be skipped without a question', (
    tester,
  ) async {
    final gps = FakeLocation();
    await pump(tester, location: gps, intro: true);
    await tester.tap(find.text('Nanti saja'));
    await tester.pumpAndSettle();
    expect(gps.asked, 0);
    expect(
      find.text('Atur lokasi untuk melihat jadwal salat.'),
      findsOneWidget,
    );
  });

  testWidgets('a refused permission still opens the app', (tester) async {
    await pump(
      tester,
      location: FakeLocation(problem: LocationProblem.denied),
      intro: true,
    );
    await tester.tap(find.text('Izinkan lokasi'));
    await tester.pumpAndSettle();
    expect(find.text('Aktifkan lokasimu'), findsNothing);
    await openPage(tester);
    expect(find.text(LocationProblem.denied.message), findsOneWidget);
  });

  testWidgets('a GPS place follows the phone, without asking', (tester) async {
    var now = noon;
    final gps = FakeLocation();
    await pump(tester, location: gps, clock: () => now);
    await openPage(tester);
    await useGps(tester);
    await tester.pumpAndSettle();
    gps
      ..town = 'Kota Surabaya'
      ..latitude = -7.2575
      ..longitude = 112.7521;
    await resume(tester);
    expect(find.text('Kota Surabaya'), findsOneWidget);
    expect(gps.asked, 1);

    // Not again within five minutes, and a failure changes nothing.
    gps.town = 'Kota Bandung';
    await resume(tester);
    expect(find.text('Kota Surabaya'), findsOneWidget);
    gps.problem = LocationProblem.denied;
    now = now.add(const Duration(minutes: 6));
    await resume(tester);
    expect(find.text('Kota Surabaya'), findsOneWidget);
    expect(find.text(LocationProblem.denied.message), findsNothing);
  });

  testWidgets('a chosen city never follows the phone', (tester) async {
    final gps = FakeLocation();
    await pump(tester, location: gps);
    await openPage(tester);
    await pickCity(tester, 'denpasar', 'Kota Denpasar');
    await tester.pumpAndSettle();
    await resume(tester);
    expect(find.text('Kota Denpasar'), findsOneWidget);
  });
}
