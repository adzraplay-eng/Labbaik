import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labbaik/features/prayer_schedule/domain/prayer.dart';
import 'package:labbaik/features/worship_journal/application/journal_provider.dart';
import 'package:labbaik/features/worship_journal/data/journal_store.dart';
import 'package:labbaik/features/worship_journal/domain/journal.dart';
import 'package:shared_preferences/shared_preferences.dart';

const onTime = SalatEntry(status: SalatStatus.onTime);
const late = SalatEntry(status: SalatStatus.late);

/// Thursday.
final today = DateTime(2026, 12, 24, 10);

ProviderContainer container() {
  final c = ProviderContainer(
    overrides: [journalClockProvider.overrideWithValue(() => today)],
  );
  addTearDown(c.dispose);
  return c;
}

Future<void> loaded(ProviderContainer c, String uid) async {
  c.listen(journalProvider(uid), (_, _) {});
  await c.read(journalProvider(uid).notifier).loaded;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('a day survives JSON', () {
    const day = DayRecord(
      salat: {
        Prayer.subuh: SalatEntry(status: SalatStatus.onTime, jamaah: true),
        Prayer.isya: late,
      },
      excused: true,
      fasting: true,
      dzikirPagi: true,
      pages: 3,
      note: 'Alhamdulillah',
    );
    final back = DayRecord.fromJson(day.toJson());
    expect(back.toJson(), day.toJson());
    expect(back.salatOf(Prayer.subuh).jamaah, isTrue);
    expect(back.salatOf(Prayer.dzuhur).status, SalatStatus.none);
    expect(const DayRecord().isEmpty, isTrue);
    expect(day.isEmpty, isFalse);
  });

  test('periods run Monday to Sunday and first to last of the month', () {
    final week = weekOf(today);
    expect(
      (week.from, week.to),
      (DateTime(2026, 12, 21), DateTime(2026, 12, 27)),
    );
    final month = monthOf(DateTime(2028, 2, 10));
    expect(
      (month.from, month.to),
      (DateTime(2028, 2, 1), DateTime(2028, 2, 29)),
    );
  });

  test('a summary counts from the first entry up to today', () {
    final records = {
      '2026-12-22': const DayRecord(
        salat: {Prayer.subuh: onTime, Prayer.dzuhur: late},
        fasting: true,
        pages: 2,
      ),
      // 23 December is empty and counts as unmarked.
      '2026-12-24': const DayRecord(
        salat: {Prayer.subuh: onTime},
        dzikirPetang: true,
      ),
    };
    final s = summarise(records, weekOf(today), today);
    // Today counts only the one that is marked.
    expect(s.expected, 11);
    expect((s.onTime, s.late, s.unmarked), (2, 1, 8));
    expect((s.fastingDays, s.dzikirDays, s.pages), (1, 1, 2));
    expect(s.percent, 27);
  });

  test('excused days are left out of salat and fasting', () {
    final records = {
      '2026-12-23': const DayRecord(
        salat: {Prayer.subuh: onTime},
        excused: true,
        fasting: true,
        pages: 4,
      ),
      '2026-12-24': const DayRecord(salat: {Prayer.subuh: onTime}),
    };
    final s = summarise(records, weekOf(today), today);
    expect((s.expected, s.onTime, s.excusedDays), (1, 1, 1));
    expect((s.fastingDays, s.pages), (0, 4));
  });

  test('nothing recorded means nothing expected', () {
    final s = summarise({}, weekOf(today), today);
    expect((s.expected, s.percent), (0, null));
  });

  test('entries are saved per account', () async {
    final c = container();
    await loaded(c, 'a');
    await c
        .read(journalProvider('a').notifier)
        .edit(today, (d) => d.copyWith(pages: 5));
    await loaded(c, 'b');
    expect(c.read(journalProvider('b')).records, isEmpty);

    final again = container();
    await loaded(again, 'a');
    expect(again.read(journalProvider('a')).day(today).pages, 5);
  });

  test('quick edits all survive', () async {
    final c = container();
    await loaded(c, 'a');
    final notifier = c.read(journalProvider('a').notifier);
    await Future.wait([
      for (var i = 0; i < 5; i++)
        notifier.edit(today, (d) => d.copyWith(pages: d.pages + 1)),
    ]);
    final records = await JournalStore().load('a');
    expect(records!['2026-12-24']!.pages, 5);
  });

  test('a future day cannot be written', () async {
    final c = container();
    await loaded(c, 'a');
    await c
        .read(journalProvider('a').notifier)
        .edit(DateTime(2026, 12, 25), (d) => d.copyWith(pages: 1));
    expect(c.read(journalProvider('a')).records, isEmpty);
  });

  test('unreadable data is reported and never overwritten', () async {
    SharedPreferences.setMockInitialValues({'journal_a': '{broken'});
    final c = container();
    await loaded(c, 'a');
    expect(c.read(journalProvider('a')).failed, isTrue);
    await c
        .read(journalProvider('a').notifier)
        .edit(today, (d) => d.copyWith(pages: 1));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('journal_a'), '{broken');
  });

  test('deleting removes only that account', () async {
    final store = JournalStore();
    await store.save('a', {'2026-12-24': const DayRecord(pages: 1)});
    await store.save('b', {'2026-12-24': const DayRecord(pages: 2)});
    await store.delete('a');
    expect(await store.load('a'), isEmpty);
    expect((await store.load('b'))!.length, 1);
  });
}
