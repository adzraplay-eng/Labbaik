# Jadwal Salat implementation plan

Spec: `docs/superpowers/specs/2026-12-23-jadwal-salat-design.md`
Base: `lib/features/prayer_schedule/`. Each task: tests first, then code.

## 1. Packages
`adhan_dart`, `geolocator`, `geocoding`, `http`. Android: `INTERNET`,
`ACCESS_COARSE_LOCATION`. Asset: `assets/data/kemenag_cities.json`.

## 2. Logic (pure Dart, `domain/`, `data/`)
- `PrayerDay(date, times{Prayer: "HH:mm"}, source: kemenag|calculated)`
- `PrayerPlace(cityId?, name, province?, lat?, lng?, inIndonesia)`
- `zoneOffset(province)`: WIB +7, WITA +8, WIT +9; null = phone zone
- `nextPrayer(today, tomorrow, nowAtPlace)`: after Isya, tomorrow's Subuh
- `parseKemenagMonth(json)`: rejects missing or badly formed times
- `matchCity(adminArea, cities)`: "Kota Bandung" / "Kabupaten Bandung"
- `calculateDay(date, lat, lng, offset, method)`
- `ScheduleRepository.day(place, date, method)`: cache, then fetch, then calculate

## 3. State and UI (`application/`, `presentation/`)
- Notifier: saved place, method, today + tomorrow, GPS / manual, errors
- Page (next prayer, five rows, source, Hijri), city sheet, method sheet
- Live Home card; route replaces the placeholder

## Review focus
Midnight and month boundary; manual city in another zone; offline first run;
permission denied forever; broken or partial service data.
