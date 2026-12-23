# Jadwal Salat review

Date: 2026-12-23. Code: commit `fa4a3f1`.

## Verdict
Ready for internal testing. Not ready for release until it has run on a real
phone.

## What works
- Five prayer times, next prayer and countdown, on the page and on Home.
- Kemenag schedule online, saved by month. Calculation on the phone otherwise.
- The source of the times is shown on the page and on Home.
- GPS or manual city (517 kabupaten and kota).

## Tested
`flutter analyze`: no issues. `flutter test`: 111 passed.

On the Android emulator:

| Check | Result |
|---|---|
| GPS, Bandung position | Kota Bandung |
| GPS, Makassar position, phone on UTC+7 | Kota Makassar, WITA times and countdown |
| GPS, US position | calculated times, but shown on the phone's Indonesian clock (now refused with a message; only unit and widget tested) |
| Manual city, online | Kemenag times |
| Offline, saved month | Kemenag times |
| Offline, another method | calculated times, labelled |

Indonesian GPS positions were injected with Android's test location provider.

## Defects found and fixed
Two independent code reviews found 14 and then 10 defects. The important ones:
- Old times shown after a new day, or for the previous city.
- Wrong times when the phone's time zone did not fit the location.
- Calculated Maghrib early in highland towns, so a fast could end too soon.
- A slow geocoder held back a schedule that was already saved.
- A late GPS answer could replace a city chosen afterwards.

## Not tested
- A real phone.
- The phone-side rules: rejecting a GPS position older than one hour, rejecting
  coordinates of another city, and the 10 second geocoder timeout.
- Android's "Location Accuracy" prompt answered with "Turn on".
- Battery use of the one-second countdown.

## Known limits
- `api.myquran.com` is a third party, not an official Kemenag API. If it stops,
  the app falls back to calculation.
- Calculated Maghrib runs up to 6 minutes late in lowland towns, on purpose.
- Android caches coarse positions for some minutes, so "Perbarui lokasi" right
  after travelling can return the earlier place.
- A kabupaten renamed since the service's list was made may not be matched by
  GPS; its times are then calculated.
- The Hijri date can differ by one day from the official one.

## Before release
1. Test on a real phone: GPS, a day change, and offline use.
2. Compare one week of times with the official Kemenag schedule for your city.
3. Name the schedule service and Google's geocoder in the privacy policy
   (Phase 10).

## Added later the same day
- A first-opening screen asks for the location, and can be skipped.
- A GPS place updates itself when the app opens or comes back, at most every 5
  minutes and without dialogs. A chosen city stays.
- 116 tests pass. On the emulator: first screen, permission, Bandung, then
  after a restart in Surabaya the app changed city by itself.
- Not tested: the automatic update on a real phone.
