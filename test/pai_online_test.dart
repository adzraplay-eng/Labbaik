import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labbaik/app.dart';
import 'package:labbaik/core/routing/app_router.dart';
import 'package:labbaik/core/routing/app_routes.dart';
import 'package:labbaik/core/services/backend/account_cloud.dart';
import 'package:labbaik/core/theme/theme_providers.dart';
import 'package:labbaik/features/pai_materials/application/materials_provider.dart';

import 'fake_account_cloud.dart';

Map<String, dynamic> material(String title, String grade, String section) => {
  'title': title,
  'description': '',
  'grade': grade,
  'section': section,
  'topic': 'Akidah',
  'link': 'https://example.com/$title',
  'date': '2026-12-25',
};

final opened = <String>[];
final pdfs = <(String, List<int>)>[];

Future<void> open(
  WidgetTester tester,
  FakeAccountCloud cloud,
  String location, {
  bool canOpen = true,
}) async {
  opened.clear();
  pdfs.clear();
  final container = ProviderContainer(
    overrides: [
      useGoogleFontsProvider.overrideWithValue(false),
      accountCloudProvider.overrideWithValue(cloud),
      pdfOpenerProvider.overrideWithValue((name, bytes) async {
        pdfs.add((name, bytes));
        return canOpen;
      }),
      linkOpenerProvider.overrideWithValue((url) async {
        opened.add(url);
        return canOpen;
      }),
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
  testWidgets('a material added now appears without reopening', (tester) async {
    final cloud = FakeAccountCloud();
    await open(tester, cloud, '${AppRoutes.paiMaterials}/XI');
    expect(find.text('Belum tersedia'), findsNWidgets(5));

    cloud.publish('a', material('Kuis Iman', 'XI', 'Quizizz'));
    await tester.pumpAndSettle();
    expect(find.text('1 materi'), findsOneWidget);

    await tester.tap(find.text('Quizizz'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kuis Iman'));
    await tester.pumpAndSettle();
    expect(opened, ['https://example.com/Kuis Iman']);

    cloud.unpublish('a');
    await tester.pumpAndSettle();
    expect(find.text('Kuis Iman'), findsNothing);
    expect(find.text('Belum tersedia'), findsOneWidget);
  });

  testWidgets('materials sit in their own class and section', (tester) async {
    final cloud = FakeAccountCloud()
      ..publish('a', material('Ringkas', 'X', 'Rangkuman'))
      ..publish('b', material('Kisi', 'XII', 'Kisi-kisi SAS'))
      ..publish('c', material('Slide baru', 'X', 'PowerPoint'));
    await open(tester, cloud, '${AppRoutes.paiMaterials}/X/rangkuman');
    expect(find.text('Ringkas'), findsOneWidget);
    expect(find.text('Kisi'), findsNothing);
    expect(find.text('Slide baru'), findsNothing);
  });

  testWidgets('PowerPoint entries appear under Materi PAI', (tester) async {
    final cloud = FakeAccountCloud()
      ..publish('c', material('Slide baru', 'X', 'PowerPoint'));
    await open(tester, cloud, '${AppRoutes.paiMaterials}/X');
    expect(find.text('1 materi'), findsOneWidget);
    await tester.tap(find.text('Materi PAI'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Slide baru'), 300);
    expect(find.text('Slide baru'), findsOneWidget);
  });

  testWidgets('a broken or unsafe entry is left out', (tester) async {
    final cloud = FakeAccountCloud()
      ..publish('a', {'title': 5})
      ..publish('b', {
        ...material('Jahat', 'XI', 'Quizizz'),
        'link': 'javascript:alert(1)',
      });
    await open(tester, cloud, '${AppRoutes.paiMaterials}/XI');
    expect(find.text('Belum tersedia'), findsNWidgets(5));
  });

  Map<String, dynamic> pdf(String title) => {
    ...material(title, 'X', 'Rangkuman'),
    'link': '',
    'fileId': 'f1',
    'fileName': 'iman.pdf',
    'fileParts': 2,
  };

  testWidgets('an uploaded PDF is put together and opened', (tester) async {
    final cloud = FakeAccountCloud()
      ..files['f1'] = [
        [1, 2],
        [3],
      ]
      ..publish('a', pdf('Berkas'));
    await open(tester, cloud, '${AppRoutes.paiMaterials}/X/rangkuman');
    await tester.tap(find.text('Berkas'));
    await tester.pumpAndSettle();
    expect(pdfs.single.$1, 'iman.pdf');
    expect(pdfs.single.$2, [1, 2, 3]);
  });

  testWidgets('tapping twice opens a PDF once', (tester) async {
    final gate = Completer<void>();
    final cloud = FakeAccountCloud()
      ..files['f1'] = [
        [1],
        [2],
      ]
      ..fileGate = gate.future
      ..publish('a', pdf('Berkas'));
    await open(tester, cloud, '${AppRoutes.paiMaterials}/X/rangkuman');
    await tester.tap(find.text('Berkas'));
    await tester.pump();
    await tester.tap(find.text('Berkas'));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(find.text('Masih mengunduh...'), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();
    expect(pdfs, hasLength(1));
  });

  testWidgets('a PDF with a missing piece says so', (tester) async {
    final cloud = FakeAccountCloud()
      ..files['f1'] = [
        [1],
      ]
      ..publish('a', pdf('Berkas'));
    await open(tester, cloud, '${AppRoutes.paiMaterials}/X/rangkuman');
    await tester.tap(find.text('Berkas'));
    await tester.pumpAndSettle();
    expect(pdfs, isEmpty);
    expect(find.textContaining('PDF tidak bisa dibuka'), findsOneWidget);
  });

  testWidgets('a link that cannot open says so', (tester) async {
    final cloud = FakeAccountCloud()
      ..publish('a', material('Kisi', 'XII', 'Kisi-kisi STS'));
    await open(
      tester,
      cloud,
      '${AppRoutes.paiMaterials}/XII/sts',
      canOpen: false,
    );
    await tester.tap(find.text('Kisi'));
    await tester.pumpAndSettle();
    expect(find.text('Tautan tidak bisa dibuka.'), findsOneWidget);
  });
}
