import 'package:flutter_test/flutter_test.dart';
import 'package:labbaik/core/routing/app_routes.dart';
import 'package:material_ui/material_ui.dart';

import 'guides_test.dart' show open;

void main() {
  testWidgets('each class opens its own page of empty sections', (
    tester,
  ) async {
    await open(tester, AppRoutes.paiMaterials);
    for (final grade in ['X', 'XI', 'XII']) {
      await tester.tap(find.text('Kelas $grade'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Kelas $grade'), findsOneWidget);
      for (final section in [
        'Materi PAI',
        'Rangkuman',
        'Quizizz',
        'Kisi-kisi STS',
        'Kisi-kisi SAS',
      ]) {
        await tester.scrollUntilVisible(find.text(section), 100);
        expect(find.text(section), findsOneWidget);
      }
      expect(find.text('Belum tersedia'), findsWidgets);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('an unknown class or section shows the class list', (
    tester,
  ) async {
    await open(tester, '${AppRoutes.paiMaterials}/IX');
    expect(find.text('Kelas X'), findsOneWidget);
  });
}
