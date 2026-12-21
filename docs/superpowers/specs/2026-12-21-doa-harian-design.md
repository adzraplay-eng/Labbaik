# Doa Harian — design (approved 2026-12-21)

## Intent
Phase 5, feature 4 (CLAUDE.md). Let students browse daily doa and dzikir offline and save the ones they need. Layout follows the owner's reference video; colours and look stay Labbaik's.

## Goals
- Ibadah → Doa Harian opens a page with a search bar and a **Semua | Tersimpan** switch.
- Semua: list of categories (icon tile, name, count, chevron). Category page: doa cards (Arabic RTL, Latin, artinya in gold, source chip, bookmark). Tap a card for the detail page with keterangan.
- Tersimpan: all bookmarked doa, across categories.
- Search matches title, Latin and artinya.
- Content comes from the owner's Google Doc, converted by a script. Text is not retyped.
- Every doa has Latin.

## Owner's corrections (2026-12-21)
- Doa Masuk Toilet starts with Bismillah (Arabic, Latin, artinya).
- Doa Masuk Masjid starts with Bismillah (Arabic, Latin) and its artinya translates every phrase.
- Every doa has Latin. The doc already has Latin for all 53 doa. Only Al-Ikhlas, Al-Falaq and An-Nas (pagi and petang) lack it; Claude adds standard Kemenag-style transliteration for these, flagged for the PAI teacher to review.

## Change (2026-12-21, owner)
Dzikir Pagi (20) and Dzikir Petang (19) moved out of Doa Harian to Ibadah > Dzikir dan Tasbih, which sits right below Doa Harian. It reuses the same pages (search, Semua/Tersimpan, cards, detail). The tasbih counter is still Feature 7.

## Non-goals
- No tasbih counter (Feature 7). No accounts or sync (Phase 6). No audio.
- No other text edits: further translation/source issues are reported to the owner.

## Constraints
- Offline: content is bundled in the app as Dart data.
- Bookmarks live on the device (`shared_preferences`), moved to the user's account in Phase 6.
- Never invent Arabic text or references. Items without a source show no source chip.

## Categories (Claude's grouping; the doc has none)
Tidur & Bangun 1,2,41 · Kebiasaan Harian 3,4,6,7,8,9,10 · Bepergian & Keluar Rumah 11,12,15,46 · Ibadah & Salat 5,13,14,16,18,19,20,21,22 · Ilmu, Rezeki & Iman 23,36,37,38,40,44 · Kesulitan & Perlindungan 17,24,25,26,28,29,30,31,42,43,45,47,48 · Ampunan & Kasih Sayang 27,32,33,34,35,39 · Sakit & Kematian 49–53 · Dzikir Pagi (20) · Dzikir Petang (19). Numbers are the doc's numbering.

## Approaches
1. **Bundled Dart data from a conversion script (chosen):** offline, fast, exact text, no backend yet.
2. Firestore from day one: needs Phase 6 rules and admin tools first.
3. JSON asset parsed at runtime: same as 1 but adds loading and error states for no gain.

## Left to the builder
Icon per category, card spacing, wording of empty states.
