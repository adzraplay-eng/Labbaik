# Labbaik: test run and review, 26 December 2026

## Verdict

Good for trying out with a few people. Not ready for the whole school yet: it
has never run on a real phone, the religious content has not been reviewed by a
PAI teacher, and security hardening (Phase 9) has not started.

## Tests

Five rounds of each:

| Check | Result |
|---|---|
| Code analysis | 5/5 clean |
| App tests | 5/5, 188 tests each |
| Database security rules | 5/5, 15 tests each |
| Dashboard upload, edit lock, delete (local Firebase) | 5/5 |
| App on the Android emulator: normal (2x), rotation, large text, offline | 5/5, no crashes or errors |

The five code rounds ran before the review fixes; after the fixes the app tests
(191) passed once and the five dashboard and emulator rounds ran on the fixed
version. Two emulator failures along the way were mistakes in the test script,
not in the app.

## Bugs found and fixed

1. **Serious:** editing another material while a PDF uploaded could overwrite
   the wrong one and break the first.
2. Nabi Nuh's Quran verse stopped one ayah early.
3. About 15 lesson points in the prophet stories were cut into two pieces.
4. Large PDFs could fail on slow connections, and were downloaded again each
   time.
5. Tapping a PDF twice opened it twice.

## Still open

- **Dashboard online is out of date:** fix 1 is not published yet.
- **Download allowance:** anyone can read the PDFs, and the free plan allows
  about 10 GB a month. Heavy use of large files could use it up.
- **Dashboard panels:** only Materi PAI works. Pengguna, Sedekah, QRIS and
  Masjid are design only.
- **Small ones:** a refused bookmark save is silent; the rules do not check
  every value inside a user's own journal; a failed cleanup can leave unused
  PDF pieces in the database.

## Before real students use it

1. PAI teacher reviews the prophet stories, guides, doa, dzikir and hadith.
2. Check permission to show the school's slides, and the terms for the tafsir
   texts.
3. Test on a real phone, including opening a PDF.
4. Phase 9 security hardening.
