# Hadis Hari Ini

Intent: one hadith every day, working offline.

- Data: HadeethEnc.com's Indonesian CSV download, built into assets by
  `tool/generate_hadith.py`, never typed. Only sahih or hasan gradings with
  an explanation. Terms: offline use allowed; no change to the text, credit
  HadeethEnc.com, show the version.
- Daily: a fixed mixed order that loops, the same for everyone
  (`lib/core/utils/daily_order.dart`, shared with Ayat Hari Ini).
- Screens: Home card, detail page (Arabic, translation, grading, source,
  explanation, lessons), bookmarks on the phone.
