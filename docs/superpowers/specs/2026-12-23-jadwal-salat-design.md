# Jadwal Salat (Prayer Schedule) design

Date: 2026-12-23. Status: approved.

## Intent
Show the user's correct prayer times, the next prayer and a countdown, as
CLAUDE.md Feature 6 asks. Never show invented times. Keep working without
internet.

## Approaches
1. Calculate on the phone only. Offline and private, but can differ from the
   printed Kemenag schedule by a few minutes.
2. Online Kemenag schedule only. Matches the printed schedule, but fails
   without internet and depends on a third-party service.
3. Both: online Kemenag first, calculation as fallback. **Picked by the owner.**

## Goals
- Subuh, Dzuhur, Ashar, Maghrib, Isya for today, plus next prayer and countdown.
- Location by GPS, or manual city choice (also when permission is denied).
- "Update location" button.
- Hijri date (existing `hijri` package), labelled as possibly one day off.
- Live Home "next prayer" card.
- The screen always says where the times came from: "Kemenag" or "Perhitungan".

## Non-goals
Reminders/notifications (Phase 8), adzan audio, qibla, monthly table,
background location.

## How times are chosen
1. Kemenag schedule from `https://api.myquran.com/v3/sholat/` (tested
   2026-12-23). It republishes Kemenag data and is not an official API.
   - City list: `kabkota/semua` (517 entries).
   - Month: `jadwal/{cityId}/{yyyy-MM}`. Fetched once, cached on the phone.
2. If there is no cached or fetched Kemenag month (offline, service down, bad
   data, or outside Indonesia): calculate with `adhan_dart`.
   - Default: Subuh 20°, Isya 18° (Kemenag angles) plus a safety margin.
     Checked against eight cities: within 2 minutes, except Maghrib. Altitude
     is unknown, so calculated Maghrib carries a larger margin: up to 6 minutes
     late in lowlands, never early in highlands. A late Maghrib is safe for
     fasting; an early one is not.
   - No calculation when the phone's time zone cannot belong to the position
     (place without an Indonesian province), or near the poles.
   - Other methods selectable. A chosen method applies to calculated times only,
     and picking a non-Kemenag method switches the screen to calculated times.

## Location
- On first opening, one screen explains why the location helps and then shows
  Android's permission question. It can be skipped.
- A GPS place updates itself when the app opens or comes back (at most every 5
  minutes), without any dialog. A chosen city stays. Nothing runs in the
  background.
- `geolocator` for GPS (coarse accuracy is enough). `geocoding` turns the
  position into a kabupaten/kota name, matched to the Kemenag list. No match
  means calculated times.
- Manual: searchable city list, bundled in the app so it opens offline.
  Coordinates for the fallback come from `geocoding` once and are saved. If
  that fails and there is no Kemenag data, the screen says to connect to the
  internet.
- Only the city id is sent to the schedule service, never coordinates. The
  phone's geocoder (Google on Android) does receive the position.

## Time zones
Kemenag times are local to the city. The countdown uses the city's zone
(WIB/WITA/WIT, from its province), not the phone's, so a manual city in another
zone counts down correctly. Outside Indonesia the phone's zone is used.

## Screen
Cream and light, existing cards. Top: city, "Ubah" and "Perbarui lokasi".
Hero card: next prayer, its time, countdown. Below: five rows with the next one
highlighted. Footer: Gregorian and Hijri date, source label. After Isya, the
next prayer is tomorrow's Subuh. Loading, permission-denied, no-location and
error states.

## Left to the builder
File layout (follow `lib/features/dhikr`), storage keys, widget details.

## Testing
Unit: response parsing, fallback order, next-prayer and midnight rollover, time
zones, city-name matching, calculation against the sample. Widget: permission
denied, offline, small screen, large text. Emulator: GPS and manual city.
