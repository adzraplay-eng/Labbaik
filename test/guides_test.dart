import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labbaik/app.dart';
import 'package:labbaik/core/routing/app_router.dart';
import 'package:labbaik/core/routing/app_routes.dart';
import 'package:labbaik/core/theme/theme_providers.dart';
import 'package:labbaik/features/worship_guides/data/guide_data.dart';
import 'package:material_ui/material_ui.dart';

Future<void> open(WidgetTester tester, String location) async {
  final container = ProviderContainer(
    overrides: [useGoogleFontsProvider.overrideWithValue(false)],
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
  test('every Arabic text has Latin, a meaning and a source', () {
    expect(worshipGuides.map((g) => g.id).toSet().length, worshipGuides.length);
    for (final guide in worshipGuides) {
      expect(guide.sources, isNotEmpty, reason: guide.id);
      for (final item in guide.sections.expand((s) => s.items)) {
        final where = '${guide.id}: ${item.title}';
        expect(
          item.text.isNotEmpty || item.arabic != null,
          isTrue,
          reason: where,
        );
        if (item.arabic == null) continue;
        expect(item.latin, isNotEmpty, reason: where);
        expect(item.meaning, isNotEmpty, reason: where);
        expect(item.source, isNotEmpty, reason: where);
        expect(item.arabic, isNot(contains('\uFFFD')), reason: where);
        expect(RegExp('[A-Za-z]').hasMatch(item.arabic!), isFalse);
      }
    }
  });

  testWidgets('the list opens a guide', (tester) async {
    await open(tester, AppRoutes.worshipGuides);
    expect(find.textContaining('belum direview'), findsOneWidget);
    await tester.tap(find.text('Panduan Wudhu'));
    await tester.pumpAndSettle();
    expect(find.text('Syarat dan rukun'), findsOneWidget);
  });

  testWidgets('every guide fits a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final guide in worshipGuides) {
      await tester.pumpWidget(const SizedBox());
      await open(tester, '${AppRoutes.worshipGuides}/${guide.id}');
      await tester.scrollUntilVisible(
        find.text('Sumber'),
        400,
        scrollable: find.byType(Scrollable).last,
        maxScrolls: 200,
      );
      expect(tester.takeException(), isNull, reason: guide.id);
    }
  });

  testWidgets('an unknown guide says so', (tester) async {
    await open(tester, '${AppRoutes.worshipGuides}/tidak-ada');
    expect(find.text('Panduan tidak ditemukan.'), findsOneWidget);
  });
}
