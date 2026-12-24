import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labbaik/app.dart';
import 'package:labbaik/core/routing/app_router.dart';
import 'package:labbaik/core/routing/app_routes.dart';
import 'package:labbaik/core/theme/theme_providers.dart';
import 'package:labbaik/features/islamic_knowledge/application/ayah_provider.dart';
import 'package:labbaik/features/islamic_knowledge/application/hadith_provider.dart';
import 'package:labbaik/features/islamic_knowledge/data/hadith_index.dart';
import 'package:labbaik/features/islamic_knowledge/domain/hadith.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> open(WidgetTester tester, String location) async {
  final container = ProviderContainer(
    overrides: [
      useGoogleFontsProvider.overrideWithValue(false),
      ayahClockProvider.overrideWithValue(() => DateTime(2026, 12, 25, 9)),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const LabbaikApp()),
  );
  await tester.pumpAndSettle();
  container.read(appRouterProvider).go(location);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('one mixed hadith a day, every hadith once, then over again', () {
    expect(hadithOrder.toSet(), hasLength(hadithIds.length));
    expect(hadithForDay(DateTime(2026, 12, 25)), hadithOrder.first);
    expect(hadithForDay(DateTime(2026, 12, 26)), hadithOrder[1]);
    final again = DateTime(2026, 12, 25 + hadithIds.length);
    expect(hadithForDay(again), hadithOrder.first);
  });

  testWidgets('every hadith loads with its text and grading', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.runAsync(() async {
      for (final id in hadithIds) {
        final sub = container.listen(hadithProvider(id), (_, _) {});
        final hadith = await container.read(hadithProvider(id).future);
        sub.close();
        for (final part in [
          hadith.arabic,
          hadith.translation,
          hadith.explanation,
          hadith.grade,
          hadith.source,
        ]) {
          expect(part, isNotEmpty, reason: '$id');
        }
      }
    });
  });

  testWidgets('a hadith can be saved, opened again, and Back returns', (
    tester,
  ) async {
    final id = hadithOrder.first;
    await open(tester, AppRoutes.hadithOfTheDay);
    await tester.tap(find.byTooltip('Simpan hadis'));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('saved_hadith_ids'), ['$id']);

    await open(tester, '${AppRoutes.hadithOfTheDay}/tersimpan/$id');
    expect(find.byTooltip('Hapus dari tersimpan'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Hadis Tersimpan'), findsOneWidget);
    expect(find.byIcon(Icons.bookmark), findsOneWidget);
  });

  testWidgets('long hadith fit a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final id in [1751, hadithOrder.first]) {
      if (!hadithIds.contains(id)) continue;
      await tester.pumpWidget(const SizedBox());
      await open(tester, '${AppRoutes.hadithOfTheDay}/tersimpan/$id');
      await tester.scrollUntilVisible(
        find.textContaining('HadeethEnc.com'),
        200,
        scrollable: find.byType(Scrollable).last,
        maxScrolls: 400,
      );
      expect(tester.takeException(), isNull, reason: '$id');
    }
  });

  testWidgets('an unknown hadith address shows today\'s hadith', (
    tester,
  ) async {
    await open(tester, '${AppRoutes.hadithOfTheDay}/tersimpan/0');
    expect(find.byTooltip('Simpan hadis'), findsOneWidget);
  });
}
