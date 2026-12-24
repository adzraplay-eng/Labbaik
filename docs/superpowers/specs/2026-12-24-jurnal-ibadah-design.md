# Jurnal Ibadah (Worship Journal) design

Date: 2026-12-24. Status: approved.

## Intent
A private daily record of worship that helps the user see their consistency
(CLAUDE.md Feature 8).

## Approaches
1. On the phone, one journal per account, login required. Works offline, no
   setup. Lost on a new phone until Phase 6. **Picked by the owner.**
2. Firebase now. Syncs, but needs a database and security rules first.

## One day holds
- Five salat, each: not marked, on time, or late (qadha). "Berjamaah" toggle.
  On Friday the second row reads "Jumat".
- "Sedang berhalangan" (for example haid): the day's salat and fasting are
  hidden and left out of the consistency numbers.
- Puasa: yes or no.
- Dzikir pagi and petang checkboxes, plus the tasbih total of that day, shown
  only. Tasbih counts belong to the phone, not the account.
- Tilawah: number of pages.
- A private note (reflection).

## Gender
On first opening the app asks "laki-laki" or "perempuan" (kept on the phone
only, changeable in Profil). "Sedang berhalangan" is offered to perempuan only.
It is one answer per phone, not per account.

## Screens
- Day: date with previous and next; past days can be edited, future days cannot.
- Summary: week (Monday to Sunday) and month: salat on time, late and unmarked,
  fasting days, dzikir days, pages read, and a calendar of consistency.
- Home card "Progres ibadah hari ini": salat done out of 5.

## Privacy
- `/ibadah/jurnal` needs login.
- Saved under the account id. Signing out keeps the data, and another account
  cannot see it. Deleting the account deletes the journal.
- Saved unencrypted in the app's private storage. Android backup and device
  transfer of saved data are switched off for the whole app.

## Non-goals
Cloud sync (Phase 6), reminders (Phase 8), rankings or sharing.

## Attendance integration (later)
An `AttendanceSource` interface with a "not connected" version only. No API is
invented and nothing is shown as recorded by the school.

## Left to the builder
File layout (follow `lib/features/prayer_schedule`), storage format, widgets.

## Testing
Unit: saving and loading, two accounts, summaries, excused days, week and month
edges. Widget: login redirect, marking, past day, small screen, large text.
Emulator check.
