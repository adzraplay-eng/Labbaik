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
