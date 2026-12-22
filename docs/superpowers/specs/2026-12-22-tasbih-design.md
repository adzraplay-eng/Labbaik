# Tasbih Digital: design

Status: approved. Colours: the app's light cream theme.

## Intent
Build the tasbih counter (Feature 7) to match the owner's reference video
(`WhatsApp Video 2026-12-22 at 11.34.44.mp4`) in layout, animation and content.
Only the colours change. No name or logo from the reference app is used.

## Entry
A third card, "Tasbih Digital", on Ibadah > Dzikir dan Tasbih. It opens a
full-screen page with its own bar: History, Tasbih, Settings.

## Tasbih screen
- Header: Hijri date, Gregorian date, total counted today.
- "After prayer" badge, then a sliding row of dhikr beads joined by a line.
  The selected bead is gold. Each bead has a thin arc showing its round progress.
  Page dots under the names. Swipe or tap to switch.
- Arabic text and one-line translation.
- Large ring with the count, "of {target} · round {n}" ("TAP ANYWHERE" at 0).
- Tap anywhere counts. Undo (bottom left). Target badge (bottom right).

## Dhikr (order, default target)
| Name | Arabic | Translation | Target | Scene |
|---|---|---|---|---|
| SubhanAllah | سُبْحَانَ ٱللَّٰهِ | Glory be to Allah | 33 | praying hands |
| Alhamdulillah | ٱلْحَمْدُ لِلَّٰهِ | All praise is due to Allah | 33 | garden |
| Allahu Akbar | ٱللَّٰهُ أَكْبَرُ | Allah is the Greatest | 34 | lantern road |
| Astaghfirullah | أَسْتَغْفِرُ ٱللَّٰهَ | I seek forgiveness from Allah | 100 | heart on black |
| La ilaha illa Allah | لَا إِلَٰهَ إِلَّا ٱللَّٰهُ | There is no god but Allah | 100 | moonlit night |
| Salawat | ٱللَّٰهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ | O Allah, send blessings upon Muhammad ﷺ | 100 | road to Madinah |

The Arabic is for the PAI teacher to check.

## Animation
- Tap: the number changes, the ring arc eases forward, the scene grows, a ripple
  appears on the ground.
- Garden: trees grow and blossom with the count, petals drift.
- Lantern road: more lanterns light along the path, soft light rays.
The owner's own scenes (2026-12-22), replacing the video's for these four:
- Hands: a drop of light falls into two joined palms on every count.
- Heart: black background; the heart gets brighter and shinier.
- Moon: the moonlight gets brighter.
- Madinah: the road brings Masjid Nabawi closer.

Each reaches its fullest when the target is reached.
- Switching dhikr cross-fades the background and text.
- Round complete: vibration, ring starts again, round number goes up.

## Round target sheet
Bottom sheet: title, Arabic, minus / number / plus, the hint "A round completes
every {n} — you'll feel it.", presets 33, 34, 99, 100, 500, 1,000,
"Reset to {default}", Done.

## History screen
- Day streak card with this week's seven days.
- Selected day: each dhikr with count, rounds badge (×n) and bar.
- Month calendar with "this month", "active days", "best day"; arrows and
  collapse; tapping a day shows it above.

## Not shown in the video (my calls)
- "After prayer": runs SubhanAllah 33, Alhamdulillah 33, Allahu Akbar 34.
- Settings tab: vibration on or off, and reset today's count.

## Data
Counts per day and per dhikr, targets and settings are saved on the phone with
`shared_preferences`. Account sync comes in Phase 6. Hijri date comes from the
`hijri` package (Umm al-Qura calendar), a new dependency.

## Approaches considered
1. Scenes drawn in Flutter with `CustomPainter` (chosen): small, animates with
   the count, recolourable. Close to the reference, not pixel identical.
2. Image or animation files: none exist, and the reference app's art is not ours.
