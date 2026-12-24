# Ayat Hari Ini

Intent: one new ayat every day, with the whole Quran stored in the app.

- Data: all 114 surahs, 6236 ayat: Arabic, Latin, Indonesian meaning and
  tafsir of Kementerian Agama RI, from equran.id API v2, copied by
  `tool/generate_quran.py`, never typed. The ruku' sign (U+08D6) is left
  out: the font cannot draw it. Stored as one asset per surah.
- Short explanation: Tafsir Jalalayn (Indonesian) from api.alquran.cloud,
  shown openly; the long Kemenag tafsir opens on tap. No terms of use were
  found for it: check before publishing. It follows the Syafi'i school.
- Daily ayat: Al-Fatihah 1 on 2026-12-25, then a fixed shuffle of all the
  rest, the same for everyone, by the phone's date. After 6236 days the
  order starts over, without end.
- Screens: Home card, detail page, bookmarks kept on the phone.
- Approaches: (a) bundle everything: offline, about 13 MB of assets; chosen.
  (b) fetch each day online: smaller, but needs internet and a third party.
- Not in scope: a Quran reader, audio, syncing bookmarks (Phase 6).
