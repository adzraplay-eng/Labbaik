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
  test('the guides are the seven from the supplied material', () {
    expect(worshipGuides.map((g) => g.id), [
      'wudhu',
      'tayamum',
      'mandi',
      'salat',
      'zikir',
      'puasa',
      'haid',
    ]);
    for (final guide in worshipGuides) {
      for (final item in guide.sections.expand((s) => s.items)) {
        final where = '${guide.id}: ${item.title}';
        expect(
          item.text.isNotEmpty || item.arabic != null || item.latin != null,
          isTrue,
          reason: where,
        );
        if (item.arabic == null) continue;
        expect(item.arabic, isNot(contains('\uFFFD')), reason: where);
        expect(RegExp('[A-Za-z]').hasMatch(item.arabic!), isFalse);
      }
    }
  });

  testWidgets('the list opens a guide', (tester) async {
    await open(tester, AppRoutes.worshipGuides);
    expect(find.textContaining('belum direview'), findsOneWidget);
    await tester.tap(find.text('Panduan Cara Wudhu'));
    await tester.pumpAndSettle();
    expect(find.text('Rukun Wudhu'), findsOneWidget);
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
        find.text(guide.sections.last.items.last.title),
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
