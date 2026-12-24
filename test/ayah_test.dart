import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labbaik/app.dart';
import 'package:labbaik/core/routing/app_router.dart';
import 'package:labbaik/core/routing/app_routes.dart';
import 'package:labbaik/core/theme/theme_providers.dart';
import 'package:labbaik/features/islamic_knowledge/application/ayah_provider.dart';
import 'package:labbaik/features/islamic_knowledge/data/surah_index.dart';
import 'package:labbaik/features/islamic_knowledge/domain/ayah.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> open(
  WidgetTester tester,
  String location, {
  DateTime? now,
}) async {
  final container = ProviderContainer(
    overrides: [
      useGoogleFontsProvider.overrideWithValue(false),
      ayahClockProvider.overrideWithValue(
        () => now ?? DateTime(2026, 12, 25, 9),
      ),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const LabbaikApp()),
  );
  await tester.pumpAndSettle();
  container.read(appRouterProvider).go(location);
  await tester.pumpAndSettle();
  return container;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('one mixed ayah a day, every ayah once, then over again', () {
    expect(ayahForDay(DateTime(2026, 12, 25)), const AyahRef(1, 1));
    expect(ayahForDay(DateTime(2026, 12, 25, 23, 59)), const AyahRef(1, 1));
    expect(ayahOrder.toSet(), hasLength(6236));
    expect(ayahOrder, hasLength(6236));
    // Mixed: the first month jumps between many surahs.
    expect(
      ayahOrder.take(30).map((a) => a.surah).toSet().length,
      greaterThan(15),
    );
    expect(ayahForDay(DateTime(2026, 12, 25 + 6236)), const AyahRef(1, 1));
    expect(ayahForDay(DateTime(2026, 12, 25 + 2 * 6236 + 1)), ayahOrder[1]);
    // A phone clock set before the first day still shows a real ayah.
    expect(ayahForDay(DateTime(2026, 12, 24)), ayahOrder.last);
  });

  test('only real ayat are accepted', () {
    expect(AyahRef.tryParse('2', '286'), const AyahRef(2, 286));
    for (final bad in [('0', '1'), ('115', '1'), ('2', '287'), ('a', '1')]) {
      expect(AyahRef.tryParse(bad.$1, bad.$2), isNull, reason: '$bad');
    }
  });

  testWidgets('all 6236 ayat are in the app', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    var total = 0;
    await tester.runAsync(() async {
      for (var s = 1; s <= surahIndex.length; s++) {
        final at = AyahRef(s, surahIndex[s - 1].count);
        final sub = container.listen(ayahProvider(at), (_, _) {});
        final ayah = await container.read(ayahProvider(at).future);
        sub.close();
        expect(ayah.arabic, isNotEmpty, reason: at.key);
        expect(ayah.latin, isNotEmpty, reason: at.key);
        expect(ayah.meaning, isNotEmpty, reason: at.key);
        expect(ayah.tafsir, isNotEmpty, reason: at.key);
        expect(ayah.summary, isNotEmpty, reason: at.key);
        total += at.number;
      }
    });
    expect(total, 6236);
  });

  testWidgets('the Home card opens today\'s ayah and it can be saved', (
    tester,
  ) async {
    await open(tester, AppRoutes.home);
    await tester.scrollUntilVisible(
      find.text('Baca selengkapnya'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Baca selengkapnya'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Baca selengkapnya'));
    await tester.pumpAndSettle();
    expect(find.text('QS. Al-Fatihah 1:1'), findsOneWidget);
    await tester.tap(find.byTooltip('Simpan ayat'));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('saved_ayah_keys'), ['1:1']);
    await tester.scrollUntilVisible(
      find.text('Ayat tersimpan'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Ayat tersimpan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ayat tersimpan'));
    await tester.pumpAndSettle();
    expect(find.text('QS. Al-Fatihah 1:1'), findsOneWidget);
  });

  testWidgets('Back from a saved ayah returns to the list', (tester) async {
    SharedPreferences.setMockInitialValues({
      'saved_ayah_keys': ['1:1', '2:5'],
    });
    await open(tester, '${AppRoutes.ayatOfTheDay}/tersimpan');
    await tester.tap(find.text('QS. Al-Baqarah 2:5'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Hapus dari tersimpan'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('QS. Al-Fatihah 1:1'), findsOneWidget);
    expect(find.text('QS. Al-Baqarah 2:5'), findsOneWidget);
  });

  testWidgets('the longest ayah fits a small phone with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester, '${AppRoutes.ayatOfTheDay}/tersimpan/2/282');
    await tester.scrollUntilVisible(
      find.text('Baca tafsir lengkap'),
      200,
      scrollable: find.byType(Scrollable).last,
      maxScrolls: 400,
    );
    await tester.ensureVisible(find.text('Baca tafsir lengkap'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Baca tafsir lengkap'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.textContaining('melalui alquran.cloud'),
      600,
      scrollable: find.byType(Scrollable).last,
      maxScrolls: 300,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the ayah changes after midnight', (tester) async {
    var now = DateTime(2026, 12, 25, 23, 59);
    final container = ProviderContainer(
      overrides: [
        useGoogleFontsProvider.overrideWithValue(false),
        ayahClockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const LabbaikApp(),
      ),
    );
    await tester.pumpAndSettle();
    container.read(appRouterProvider).go(AppRoutes.ayatOfTheDay);
    await tester.pumpAndSettle();
    expect(find.text('QS. Al-Fatihah 1:1'), findsOneWidget);
    now = DateTime(2026, 12, 26, 0, 0, 2);
    await tester.pump(const Duration(minutes: 2));
    await tester.pumpAndSettle();
    expect(find.text(ayahOrder[1].label), findsOneWidget);
  });

  testWidgets('an unknown ayah address shows today\'s ayah', (tester) async {
    await open(tester, '${AppRoutes.ayatOfTheDay}/tersimpan/999/1');
    expect(find.text('QS. Al-Fatihah 1:1'), findsOneWidget);
  });
}
