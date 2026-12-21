import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:labbaik/features/daily_prayers/data/doa_sections.dart';
import 'package:labbaik/features/daily_prayers/presentation/doa_category_page.dart';
import 'package:labbaik/features/daily_prayers/presentation/doa_detail_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'widget_test.dart' show pumpApp, themed;

/// Opens Ibadah → Doa Harian in the full app.
Future<void> openDoaHarian(WidgetTester tester) async {
  await pumpApp(tester);
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Ibadah'),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Doa Harian'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('Doa Harian pages', () {
    testWidgets('Ibadah opens the category list with the two tabs', (
      tester,
    ) async {
      await openDoaHarian(tester);
      expect(find.text('Semua'), findsOneWidget);
      expect(find.text('Tersimpan'), findsOneWidget);
      expect(find.text('Tidur & Bangun'), findsOneWidget);
      expect(find.text('Kebiasaan Harian'), findsOneWidget);
    });

    testWidgets('the Home shortcut opens Doa Harian', (tester) async {
      await pumpApp(tester);
      await tester.ensureVisible(find.text('Doa Harian'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Doa Harian'));
      await tester.pumpAndSettle();
      expect(find.text('Tidur & Bangun'), findsOneWidget);
    });

    testWidgets('built features have no "Segera" badge', (tester) async {
      await pumpApp(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Ibadah'),
        ),
      );
      await tester.pumpAndSettle();
      // Jadwal Salat, Panduan, Jurnal and Pengingat are not built yet.
      expect(find.text('Segera'), findsNWidgets(4));
    });

    testWidgets('Doa Harian no longer lists dzikir', (tester) async {
      await openDoaHarian(tester);
      expect(find.text('Dzikir Pagi'), findsNothing);
      expect(find.text('Dzikir Petang'), findsNothing);
    });

    testWidgets('Dzikir dan Tasbih lists dzikir pagi and petang, below Doa', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Ibadah'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.text('Dzikir dan Tasbih')).dy,
        greaterThan(tester.getTopLeft(find.text('Doa Harian')).dy),
      );
      await tester.tap(find.text('Dzikir dan Tasbih'));
      await tester.pumpAndSettle();
      expect(find.text('Dzikir Pagi'), findsOneWidget);
      expect(find.text('Dzikir Petang'), findsOneWidget);
      expect(find.text('Tidur & Bangun'), findsNothing);

      await tester.tap(find.text('Dzikir Pagi'));
      await tester.pumpAndSettle();
      expect(find.text('Ta\'awudz'), findsOneWidget);
      await tester.tap(find.byTooltip('Simpan doa').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ta\'awudz'));
      await tester.pumpAndSettle();
      expect(find.text('Latin'), findsOneWidget);
    });

    testWidgets('a category shows its doa as cards', (tester) async {
      await openDoaHarian(tester);
      await tester.tap(find.text('Tidur & Bangun'));
      await tester.pumpAndSettle();
      expect(find.text('Doa Sebelum Tidur'), findsOneWidget);
      expect(find.text('Doa Bangun Tidur'), findsOneWidget);
      expect(find.textContaining('Bismika Allahumma'), findsOneWidget);
    });

    testWidgets('a saved doa appears in Tersimpan and can be removed', (
      tester,
    ) async {
      await openDoaHarian(tester);
      await tester.tap(find.text('Tidur & Bangun'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Simpan doa').first);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Hapus dari tersimpan'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Tersimpan'));
      await tester.pumpAndSettle();
      expect(find.text('Doa Sebelum Tidur'), findsOneWidget);

      await tester.tap(find.byTooltip('Hapus dari tersimpan'));
      await tester.pumpAndSettle();
      expect(find.text('Belum ada doa tersimpan'), findsOneWidget);
    });

    testWidgets('Tersimpan with nothing saved shows a hint', (tester) async {
      await openDoaHarian(tester);
      await tester.tap(find.text('Tersimpan'));
      await tester.pumpAndSettle();
      expect(find.text('Belum ada doa tersimpan'), findsOneWidget);
    });

    testWidgets('search finds a doa by its Latin text', (tester) async {
      await openDoaHarian(tester);
      await tester.enterText(find.byType(TextField), 'ghufran');
      await tester.pumpAndSettle();
      expect(find.text('Doa Keluar Toilet'), findsOneWidget);
      expect(find.text('Doa Masuk Toilet'), findsNothing);
      expect(find.text('Tidur & Bangun'), findsNothing);
    });

    testWidgets('search with no match shows an empty state', (tester) async {
      await openDoaHarian(tester);
      await tester.enterText(find.byType(TextField), 'zzzzqq');
      await tester.pumpAndSettle();
      expect(find.text('Doa tidak ditemukan'), findsOneWidget);
    });

    testWidgets('a card opens the full doa with Latin, meaning and note', (
      tester,
    ) async {
      await openDoaHarian(tester);
      await tester.tap(find.text('Tidur & Bangun'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Doa Sebelum Tidur'));
      await tester.pumpAndSettle();
      expect(find.text('Latin'), findsOneWidget);
      expect(find.text('Artinya'), findsOneWidget);
      expect(find.text('Keterangan'), findsOneWidget);
      expect(find.text('HR. Al-Bukhari'), findsOneWidget);
    });
  });

  group('Doa pages on a small phone', () {
    Future<void> small(WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    testWidgets('the longest doa scrolls without overflow', (tester) async {
      await small(tester);
      await tester.pumpWidget(themed(const DoaDetailPage(doaId: 'doa-21')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('a category of long dzikir cards builds without overflow', (
      tester,
    ) async {
      await small(tester);
      await tester.pumpWidget(themed(DoaCategoryPage(section: dzikirSection, categoryId: 'pagi')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(ListView), const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('unknown ids show a message instead of crashing', (
      tester,
    ) async {
      await tester.pumpWidget(themed(const DoaDetailPage(doaId: 'nope')));
      expect(find.text('Doa tidak ditemukan'), findsOneWidget);
      await tester.pumpWidget(
        themed(DoaCategoryPage(section: doaSection, categoryId: 'nope')),
      );
      expect(find.text('Kategori tidak ditemukan'), findsOneWidget);
    });
  });
}
