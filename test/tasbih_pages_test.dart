import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'widget_test.dart' show pumpApp;

Future<void> settle(WidgetTester tester) async {
  // Scenes animate for ever, so pumpAndSettle cannot be used on them.
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> openTasbih(WidgetTester tester) async {
  await pumpApp(tester);
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Ibadah'),
    ),
  );
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Dzikir dan Tasbih'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Dzikir dan Tasbih'));
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(
    find.text('Tasbih Digital'),
    100,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Tasbih Digital'));
  await settle(tester);
}

String count(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('tasbih-count'))).data!;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('tap anywhere counts, undo takes it back', (tester) async {
    await openTasbih(tester);
    expect(find.text('TAP ANYWHERE'), findsOneWidget);

    await tester.tap(find.byKey(const Key('tasbih-count')));
    await settle(tester);
    await tester.tap(find.text('Glory be to Allah'));
    await settle(tester);
    expect(count(tester), '2');
    expect(find.text('of 33 · round 1'), findsOneWidget);

    await tester.tap(find.byTooltip('Undo'));
    await settle(tester);
    expect(count(tester), '1');
  });

  testWidgets('a disabled Undo does not count', (tester) async {
    await openTasbih(tester);
    await tester.tap(find.byTooltip('Undo'), warnIfMissed: false);
    await settle(tester);
    expect(count(tester), '0');
  });

  testWidgets('every dhikr scene draws, by swiping through them', (
    tester,
  ) async {
    await openTasbih(tester);
    for (final translation in [
      'All praise is due to Allah',
      'Allah is the Greatest',
      'I seek forgiveness from Allah',
      'There is no god but Allah',
      'O Allah, send blessings upon Muhammad ﷺ',
    ]) {
      await tester.fling(
        find.byKey(const Key('tasbih-count')),
        const Offset(-200, 0),
        1000,
      );
      await settle(tester);
      expect(find.text(translation), findsOneWidget);
      await tester.tap(find.byKey(const Key('tasbih-count')));
      await settle(tester);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('the target sheet changes the round', (tester) async {
    await openTasbih(tester);
    await tester.tap(find.bySemanticsLabel(RegExp('Round target')));
    await settle(tester);
    await tester.tap(find.text('99'));
    await settle(tester);
    await tester.tap(find.text('Done'));
    await settle(tester);
    await tester.tap(find.byKey(const Key('tasbih-count')));
    await settle(tester);
    expect(find.text('of 99 · round 1'), findsOneWidget);
  });

  testWidgets('History and Settings show and reset today', (tester) async {
    await openTasbih(tester);
    await tester.tap(find.byKey(const Key('tasbih-count')));
    await settle(tester);

    await tester.tap(find.text('History'));
    await settle(tester);
    expect(find.text('Days streak'), findsOneWidget);
    expect(find.text('SubhanAllah'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await settle(tester);
    await tester.tap(find.text("Reset today's count"));
    await settle(tester);
    await tester.tap(find.text('Reset'));
    await settle(tester);
    await tester.tap(find.text('Tasbih'));
    await settle(tester);
    expect(count(tester), '0');
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await openTasbih(tester);
    // Large text, set once the page is open.
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await settle(tester);
    await tester.tap(find.byKey(const Key('tasbih-count')));
    await settle(tester);
    expect(tester.takeException(), isNull);
  });
}
