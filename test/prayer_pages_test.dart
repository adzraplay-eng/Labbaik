import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labbaik/app.dart';
import 'package:labbaik/core/theme/theme_providers.dart';
import 'package:labbaik/features/prayer_schedule/application/prayer_provider.dart';
import 'package:labbaik/features/prayer_schedule/data/location_service.dart';
import 'package:labbaik/features/prayer_schedule/domain/prayer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeLocation implements LocationService {
  FakeLocation({this.problem, this.spot});

  final LocationProblem? problem;
  final ({double latitude, double longitude})? spot;

  @override
  Future<PrayerPlace> current(List<CityEntry> cities) async {
    if (problem != null) throw LocationFailure(problem!);
    final city = matchCity('Kota Bandung', cities)!;
    return PrayerPlace(
      name: city.name,
      cityId: city.id,
      province: city.province,
      latitude: -6.9175,
      longitude: 107.6191,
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
  ) async => place;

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
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        useGoogleFontsProvider.overrideWithValue(false),
        locationServiceProvider.overrideWithValue(location ?? FakeLocation()),
        monthFetcherProvider.overrideWithValue(fetch ?? month),
        prayerClockProvider.overrideWithValue(clock ?? () => noon),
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
}
