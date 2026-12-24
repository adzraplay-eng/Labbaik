# Jurnal Ibadah implementation plan

Spec: `docs/superpowers/specs/2026-12-24-jurnal-ibadah-design.md`
Base: `lib/features/worship_journal/`. Tests first.

1. `domain/`: `DayRecord` (JSON), `JournalSummary` over a week or month,
   `AttendanceSource` (not connected).
2. `data/journal_store.dart`: one entry per account id. Unreadable data is
   never overwritten.
3. `application/journal_provider.dart`: `journalProvider(uid)`, no future days.
4. `presentation/`: day and summary tabs, Home card.
5. Login guard on `/ibadah/jurnal`; account deletion removes the journal.

Review focus: losing or leaking entries, two accounts, midnight, the first day
of the journal in summaries, excused days.
