import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:labbaik/core/routing/app_routes.dart';
import 'package:labbaik/features/prophet_stories/data/prophet_index.dart';
import 'package:labbaik/shared/widgets/arabic_text.dart';
import 'package:material_ui/material_ui.dart';

import 'guides_test.dart' show open;

void main() {
  test('all 25 stories are there with known blocks and a hikmah part', () {
    expect(prophetNames, hasLength(25));
    for (var n = 1; n <= 25; n++) {
      final blocks = (jsonDecode(
        File('assets/kisah/$n.json').readAsStringSync(),
      ) as List).cast<List>();
      expect(
        blocks.map((b) => b[0]),
        everyElement(isIn(['h', 'p', 'li', 'ar'])),
      );
      expect(
        blocks.any((b) => b[0] == 'h' && '${b[1]}'.contains('Hikmah')),
        isTrue,
        reason: prophetNames[n - 1],
      );
    }
  });

  List<List> story(int n) =>
      (jsonDecode(File('assets/kisah/$n.json').readAsStringSync()) as List)
          .cast<List>();

  test('lessons are never cut into a heading and a leftover', () {
    for (var n = 1; n <= 25; n++) {
      final blocks = story(n);
      final start = blocks.indexWhere(
        (b) => b[0] == 'h' && '${b[1]}'.contains('Hikmah'),
      );
      final after = blocks
          .skip(start + 1)
          .where((b) => b[0] == 'h' && !'${b[1]}'.startsWith('Sumber'));
      expect(after, isEmpty, reason: prophetNames[n - 1]);
      expect(
        blocks.any((b) => RegExp(r'\w- \w').hasMatch('${b[1]}')),
        isFalse,
        reason: '${prophetNames[n - 1]}: broken hyphen',
      );
    }
  });

  test("Nuh's verse runs to the end of ayah 12", () {
    final quran = jsonDecode(File('assets/quran/71.json').readAsStringSync());
    final arabic = story(3).where((b) => b[0] == 'ar').map((b) => b[1]).join();
    expect(arabic, contains((quran[11][0] as String).trim()));
  });

  testWidgets('each prophet opens their own story', (tester) async {
    await open(tester, AppRoutes.prophetStories);
    await tester.tap(find.text('Nabi Adam'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Nabi Adam'), findsOneWidget);
    expect(find.text('1. Penciptaan Nabi Adam A.S.'), findsOneWidget);
    await tester.scrollUntilVisible(find.byType(ArabicText), 500);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Nabi Muhammad'), 500);
    await tester.tap(find.text('Nabi Muhammad'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Nabi Muhammad'), findsOneWidget);
  });

  testWidgets('an unknown story shows the list', (tester) async {
    await open(tester, '${AppRoutes.prophetStories}/99');
    expect(find.text('Nabi Adam'), findsOneWidget);
  });
}
