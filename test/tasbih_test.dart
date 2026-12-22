import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labbaik/features/dhikr/application/tasbih_provider.dart';
import 'package:labbaik/features/dhikr/data/tasbih_data.dart';
import 'package:labbaik/features/dhikr/domain/tasbih.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  var now = DateTime(2026, 12, 22, 9);

  ProviderContainer container() {
    final c = ProviderContainer(
      overrides: [tasbihClockProvider.overrideWithValue(() => now)],
    );
    addTearDown(c.dispose);
    return c;
  }

  setUp(() {
    now = DateTime(2026, 12, 22, 9);
    SharedPreferences.setMockInitialValues({});
  });

  test('ring shows the round and progress like the video', () {
    const ring = RingValue(57, 33);
    expect(ring.round, 2);
    expect(ring.progress, closeTo(24 / 33, 0.001));
  });

  test('count reports a completed round, undo takes one back', () async {
    final c = container();
    final tasbih = c.read(tasbihProvider.notifier);
    for (var i = 1; i < 33; i++) {
      expect(await tasbih.count(), isFalse);
    }
    expect(await tasbih.count(), isTrue);
    await tasbih.undo();
    expect(ringValue(c.read(tasbihProvider), now).count, 32);
  });

  test('undo at zero does nothing', () async {
    final c = container();
    await c.read(tasbihProvider.notifier).undo();
    expect(c.read(tasbihProvider).totalOn(now), 0);
  });

  test('counts and targets are still there after a restart', () async {
    final first = container().read(tasbihProvider.notifier);
    await first.count();
    await first.setTarget('subhanallah', 99);

    final c = container();
    c.read(tasbihProvider);
    await Future<void>.delayed(Duration.zero);
    expect(c.read(tasbihProvider).totalOn(now), 1);
    expect(c.read(tasbihProvider).targetFor(tasbihDhikr.first), 99);
  });

  test('broken saved data starts from zero', () async {
    SharedPreferences.setMockInitialValues({'tasbih_state': '{"days": 5}'});
    final c = container();
    await c.read(tasbihProvider.notifier).count();
    expect(c.read(tasbihProvider).totalOn(now), 1);
  });

  test('After prayer walks through 33, 33, 34 and ends', () async {
    final c = container();
    final tasbih = c.read(tasbihProvider.notifier);
    await tasbih.count(); // already counted today, must not shorten the run
    await tasbih.startAfterPrayer();
    for (var i = 0; i < 33; i++) {
      await tasbih.count();
    }
    expect(c.read(tasbihProvider).selected, 1);
    for (var i = 0; i < 33 + 34; i++) {
      await tasbih.count();
    }
    expect(c.read(tasbihProvider).selected, 2);
    expect(c.read(tasbihProvider).guided, isNull);
    expect(c.read(tasbihProvider).totalOn(now), 101);
  });

  test('an unfinished After prayer run does not carry over midnight', () async {
    final c = container();
    final tasbih = c.read(tasbihProvider.notifier);
    await tasbih.count();
    await tasbih.startAfterPrayer();
    now = DateTime(2026, 12, 23, 6);
    await tasbih.count();
    expect(ringValue(c.read(tasbihProvider), now).count, 1);
    expect(c.read(tasbihProvider).guided, isNull);
  });

  test('completed rounds survive a later target change', () async {
    final c = container();
    final tasbih = c.read(tasbihProvider.notifier);
    for (var i = 0; i < 66; i++) {
      await tasbih.count();
    }
    await tasbih.setTarget('subhanallah', 100);
    expect(c.read(tasbihProvider).roundsOn(now, 'subhanallah'), 2);
  });

  test('a new day starts at zero and keeps the streak', () async {
    final c = container();
    final tasbih = c.read(tasbihProvider.notifier);
    await tasbih.count();
    now = DateTime(2026, 12, 23, 9);
    expect(c.read(tasbihProvider).totalOn(now), 0);
    expect(c.read(tasbihProvider).streak(now), 1);
    await tasbih.count();
    expect(c.read(tasbihProvider).streak(now), 2);
    expect(c.read(tasbihProvider).streak(DateTime(2026, 12, 25)), 0);
  });
}
