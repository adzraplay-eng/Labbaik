import 'package:flutter_test/flutter_test.dart';
import 'package:labbaik/features/daily_prayers/data/doa_data.dart';
import 'package:labbaik/features/daily_prayers/data/doa_sections.dart';
import 'package:labbaik/features/daily_prayers/domain/doa.dart';

void main() {
  group('Doa data', () {
    test('has 8 doa categories and 2 dzikir categories of the right size', () {
      expect(doaCategories.map((c) => c.items.length), [3, 7, 4, 9, 6, 13, 6, 5]);
      expect(dzikirCategories.map((c) => c.title), [
        'Dzikir Pagi',
        'Dzikir Petang',
      ]);
      expect(dzikirCategories.map((c) => c.items.length), [20, 19]);
    });

    test('doa harian holds no dzikir and the dzikir page holds only dzikir', () {
      expect(doaSection.items.every((d) => d.id.startsWith('doa-')), isTrue);
      expect(
        dzikirSection.items.every(
          (d) => d.id.startsWith('pagi-') || d.id.startsWith('petang-'),
        ),
        isTrue,
      );
    });

    test('has 53 doa harian and 39 dzikir', () {
      final doa = allDoa();
      expect(doa.where((d) => d.id.startsWith('doa-')), hasLength(53));
      expect(doa.where((d) => d.id.startsWith('pagi-')), hasLength(20));
      expect(doa.where((d) => d.id.startsWith('petang-')), hasLength(19));
    });

    test('every doa has Arabic, Latin and a translation', () {
      for (final d in allDoa()) {
        expect(d.arabic.trim(), isNotEmpty, reason: d.id);
        expect(d.latin.trim(), isNotEmpty, reason: d.id);
        expect(d.translation.trim(), isNotEmpty, reason: d.id);
      }
    });

    test('ids are unique', () {
      final ids = allDoa().map((d) => d.id).toList();
      expect(ids.toSet(), hasLength(ids.length));
    });

    test('owner corrections: toilet and masjid start with Bismillah', () {
      expect(findDoa('doa-3')!.arabic, startsWith('بِسْمِ اللَّهِ'));
      expect(findDoa('doa-3')!.latin, startsWith('Bismillah'));
      expect(findDoa('doa-13')!.arabic, startsWith('بِسْمِ اللَّهِ'));
      expect(findDoa('doa-13')!.latin, startsWith('Bismillah'));
      expect(findDoa('doa-13')!.translation, contains('wajah-Nya'));
      expect(findDoa('doa-13')!.translation, contains('kekuasaan-Nya'));
    });

    test('the three surahs have Latin and a clean translation', () {
      for (final id in ['pagi-3', 'pagi-4', 'pagi-5', 'petang-3', 'petang-4']) {
        expect(findDoa(id)!.latin, contains('Bismillāhir'), reason: id);
        expect(findDoa(id)!.translation, isNot(startsWith('“')), reason: id);
      }
    });

    test('findDoa and findDoaCategory return null for unknown ids', () {
      expect(findDoa('nope'), isNull);
      expect(findDoaCategory('nope'), isNull);
      expect(findDoaCategory('pagi')!.title, 'Dzikir Pagi');
    });

    test('search ignores Latin diacritics', () {
      expect(findDoa('pagi-3')!.matches('rahman'), isTrue);
      expect(findDoa('pagi-3')!.matches('AHAD'), isTrue);
      expect(findDoa('doa-1')!.matches('xyz'), isFalse);
    });

    test('a daily count keeps "per day"', () {
      expect(findDoa('pagi-20')!.repeat, '100x dalam sehari');
    });

    test('sources have no stray closing bracket', () {
      for (final d in allDoa()) {
        final s = d.source;
        if (s == null) continue;
        expect(
          RegExp(r'\)').allMatches(s).length <=
              RegExp(r'\(').allMatches(s).length,
          isTrue,
          reason: d.id,
        );
      }
    });

    test('dzikir keep how often they are read', () {
      expect(findDoa('pagi-3')!.repeat, '3x');
      expect(findDoa('doa-1')!.repeat, isNull);
    });
  });

  group('shortSource', () {
    test('drops a trailing "no."', () {
      expect(shortSource('HR. Al Bukhari no. 5522, at-Tirmidzi'), 'HR. Al Bukhari');
    });

    test('keeps a short hadith source', () {
      expect(shortSource('HR. Al-Bukhari'), 'HR. Al-Bukhari');
      expect(shortSource('HR. Al-Bukhari dan Muslim'), 'HR. Al-Bukhari');
    });

    test('cuts a long source to its first book', () {
      expect(
        shortSource('HR. Abu Dawud 4/322, At-Tirmidzi 5/567 dan lihat Shahih'),
        'HR. Abu Dawud',
      );
    });

    test('keeps a Quran reference whole', () {
      expect(
        shortSource('Al-Ikhlas [112]: 1-4 · HR. Abu Dawud 4/322'),
        'Al-Ikhlas [112]: 1-4',
      );
    });

    test('removes surrounding brackets', () {
      expect(
        shortSource('(Lihat Al-Mughni karya Ibnu Qudamah)'),
        'Lihat Al-Mughni karya Ibnu Qudamah',
      );
    });
  });
}
