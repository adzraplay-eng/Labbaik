import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:labbaik/core/routing/app_routes.dart';
import 'package:labbaik/features/pai_materials/data/deck_data.dart';
import 'package:material_ui/material_ui.dart';

import 'guides_test.dart' show open;

void main() {
  test('every slide of the nine class X decks is bundled', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(paiDecks.where((d) => d.grade == 'X'), hasLength(9));
    for (final deck in paiDecks) {
      expect(pubspec, contains('assets/pai/${deck.id}/'));
      for (var page = 1; page <= deck.pages; page++) {
        expect(File(deck.slide(page)).existsSync(), isTrue, reason: deck.id);
      }
      expect(File(deck.slide(deck.pages + 1)).existsSync(), isFalse);
    }
  });

  Future<void> openFirstSlide(WidgetTester tester) async {
    await open(tester, AppRoutes.paiMaterials);
    await tester.tap(find.text('Kelas X'));
    await tester.pumpAndSettle();
    expect(find.text('PowerPoint'), findsNothing);
    expect(find.text('9 presentasi'), findsOneWidget);
    await tester.tap(find.text('Materi PAI'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(paiDecks.first.title));
    await tester.pumpAndSettle();
    await tester.tap(
      find.bySemanticsLabel('Slide 1 dari ${paiDecks.first.pages}'),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the enlarged slide scrolls to the next one', (tester) async {
    await openFirstSlide(tester);
    final pages = paiDecks.first.pages;
    expect(find.text('1 / $pages'), findsOneWidget);

    await tester.fling(find.byType(PageView), const Offset(0, -400), 1500);
    await tester.pumpAndSettle();
    expect(find.text('2 / $pages'), findsOneWidget);

    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(find.byType(PageView), findsNothing);
  });

  // A quick flick can cover the whole distance in one touch event.
  testWidgets('a quick flick is not swallowed by the zoom', (tester) async {
    await openFirstSlide(tester);
    final finger = await tester.startGesture(
      tester.getCenter(find.byType(PageView)),
    );
    // The first event decides which gesture wins; the rest move the page.
    for (var step = 1; step <= 6; step++) {
      await finger.moveBy(
        Offset(0, step == 1 ? -100 : -80),
        timeStamp: Duration(milliseconds: 16 * step),
      );
    }
    await finger.up(timeStamp: const Duration(milliseconds: 104));
    await tester.pumpAndSettle();
    expect(find.text('2 / ${paiDecks.first.pages}'), findsOneWidget);
  });

  testWidgets('two fingers zoom the slide', (tester) async {
    await openFirstSlide(tester);
    final center = tester.getCenter(find.byType(PageView));
    final left = await tester.startGesture(center - const Offset(40, 10));
    final right = await tester.startGesture(center + const Offset(40, 10));
    for (var step = 0; step < 8; step++) {
      await left.moveBy(const Offset(-15, -4));
      await right.moveBy(const Offset(15, 4));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await left.up();
    await right.up();
    await tester.pumpAndSettle();

    final viewer = tester.widget<InteractiveViewer>(
      find.byType(InteractiveViewer),
    );
    expect(
      viewer.transformationController!.value.getMaxScaleOnAxis(),
      greaterThan(1.5),
    );
    expect(find.text('1 / ${paiDecks.first.pages}'), findsOneWidget);
  });

  testWidgets('a zoomed slide pans instead of changing page', (tester) async {
    await openFirstSlide(tester);
    final viewer = tester.widget<InteractiveViewer>(
      find.byType(InteractiveViewer).first,
    );
    viewer.transformationController!.value = Matrix4.diagonal3Values(3, 3, 1);
    await tester.pumpAndSettle();

    await tester.fling(find.byType(PageView), const Offset(0, -200), 1500);
    await tester.pumpAndSettle();
    expect(find.text('1 / ${paiDecks.first.pages}'), findsOneWidget);
  });

  testWidgets('a class without slides stays empty', (tester) async {
    await open(tester, '${AppRoutes.paiMaterials}/XI');
    expect(find.text('Belum tersedia'), findsWidgets);
    expect(find.textContaining('presentasi'), findsNothing);
  });

  testWidgets('an unknown class or deck shows a list instead', (tester) async {
    await open(tester, '${AppRoutes.paiMaterials}/IX');
    expect(find.text('Kelas X'), findsOneWidget);
  });

  testWidgets('a deck of another class is not shown', (tester) async {
    await open(tester, '${AppRoutes.paiMaterials}/XI/materi/x1');
    expect(find.text(paiDecks.first.title), findsNothing);
  });
}
