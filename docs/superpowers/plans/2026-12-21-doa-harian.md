# Doa Harian Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans (native, one session). Steps use checkbox syntax.

**Goal:** Ibadah → Doa Harian shows 10 categories of doa and dzikir (offline), with search and a Tersimpan (saved) tab.

**Architecture:** Content is generated from the owner's doc text into a Dart file by a script. Screens read it through plain Dart lookups. Bookmarks are a Riverpod `Notifier<Set<String>>` that persists to `shared_preferences`.

**Tech Stack:** Flutter, Riverpod 3, GoRouter 18, `shared_preferences` (new: keeps saved doa after the app closes).

**Spec:** `docs/superpowers/specs/2026-12-21-doa-harian-design.md`

## Global Constraints
- Text comes from `tool/doa_source.txt` (the owner's doc). Only the owner's three corrections are applied, in the script, as named overrides.
- Arabic is shown only through `ArabicText` (RTL, Amiri). No Arabic is typed in code.
- Items without a source show no source chip. Indonesian UI text, Labbaik palette and spacing constants (`AppSpacing`, `AppRadius`, `AppTone`).
- Every doa shows Latin.

## Review Focus
- Search with no match shows an empty state, not a blank page.
- Tersimpan with nothing saved shows an empty state with a hint.
- Unsaving the last saved doa while on Tersimpan updates the list at once.
- Very long doa (istikharah, doa mayat anak) scroll without overflow on a small phone.
- Corrupt or missing saved data starts with an empty saved list, no crash.

---

### Task 1: Data and converter

**Files:**
- Create: `tool/doa_source.txt` (copy of the extracted doc text), `tool/generate_doa.py`
- Create (generated): `lib/features/daily_prayers/data/doa_data.dart`
- Create: `lib/features/daily_prayers/domain/doa.dart`
- Test: `test/doa_data_test.dart`

**Interfaces:**
- Produces: `class Doa { String id; String title; String arabic; String latin; String translation; String? source; String? note; String? repeat; }` (`id` like `doa-3`, `pagi-5`, `petang-5`; `repeat` like `3x`)
- Produces: `class DoaCategory { String id; String title; String subtitle; IconData icon; AppTone tone; List<Doa> items; }`
- Produces: `const List<DoaCategory> doaCategories` and `Doa? findDoa(String id)`, `List<Doa> allDoa()`.

- [ ] **Step 1: Write failing tests** in `test/doa_data_test.dart`: 10 categories; counts 3,7,4,9,6,13,6,5,20,19; 53 + 39 = 92 doa; every `latin`, `arabic`, `translation` non-empty; ids unique; `findDoa('doa-3')!.arabic` starts with `بِسْمِ اللَّهِ`; `findDoa('doa-13')!.latin` starts with `Bismillah`; `findDoa('pagi-3')!.latin` and the two other surah entries are non-empty.
- [ ] **Step 2:** Run `flutter test test/doa_data_test.dart`; expected FAIL (files missing).
- [ ] **Step 3:** Write `tool/generate_doa.py`: parse `tool/doa_source.txt` (doa part: numbered headings, Arabic line, `Latin:`, `Artinya:`, optional `(HR...)` source line, `Keterangan:`; dzikir part: `Membaca ...` headings, `Dibaca Nx`, Arabic, Latin, translation, source line, rest as note), map doa numbers to categories per the spec, apply overrides (toilet: add `بِسْمِ اللَّهِ` / `Bismillah,` prefix; masjid: same prefix and full artinya "Aku berlindung kepada Allah Yang Maha Agung, kepada wajah-Nya Yang Mulia, dan kepada kekuasaan-Nya yang abadi, dari setan yang terkutuk."; Latin for Al-Ikhlas/Al-Falaq/An-Nas), write `doa_data.dart` with Dart-escaped strings. Run it.
- [ ] **Step 4:** Implement `doa.dart` (the two classes). Run tests; expect PASS.
- [ ] **Step 5:** Commit `Add Doa Harian data and converter`.

### Task 2: Saved doa (bookmarks)

**Files:**
- Modify: `pubspec.yaml` (add `shared_preferences`)
- Create: `lib/features/daily_prayers/application/saved_doa_provider.dart`
- Test: `test/saved_doa_test.dart`

**Interfaces:**
- Produces: `final savedDoaProvider = NotifierProvider<SavedDoaNotifier, Set<String>>`; `SavedDoaNotifier.toggle(String id)`; `bool isSaved(String id)`. Loads on build from key `saved_doa_ids`; writes on every toggle.

- [ ] **Step 1: Failing tests:** toggle adds then removes; state survives a new container using `SharedPreferences.setMockInitialValues`; a stored non-list value starts empty and does not throw.
- [ ] **Step 2:** `flutter pub add shared_preferences`; run tests, expect FAIL.
- [ ] **Step 3:** Implement the notifier (state starts empty, loads async, ignores bad data).
- [ ] **Step 4:** Run tests, expect PASS. Commit `Add saved doa bookmarks`.

### Task 3: Screens and routing

**Files:**
- Create: `lib/features/daily_prayers/presentation/doa_home_page.dart` (search + Semua/Tersimpan + category rows), `doa_category_page.dart`, `doa_detail_page.dart`, `doa_card.dart`
- Modify: `lib/core/routing/app_router.dart` (real routes `/ibadah/doa-harian`, `.../kategori/:id`, `.../:doaId` replace the placeholder for this feature), `lib/core/constants/app_strings.dart` (Indonesian labels)
- Test: `test/doa_pages_test.dart`

**Interfaces:**
- Consumes: `doaCategories`, `findDoa`, `savedDoaProvider`, `ArabicText`, `FeatureTile`, `EmptyView`, `LabbaikCard`.
- Produces: `DoaHomePage()`, `DoaCategoryPage({required String categoryId})`, `DoaDetailPage({required String doaId})`, `DoaCard({required Doa doa, VoidCallback? onTap})`.

- [ ] **Step 1: Failing widget tests:** home shows 10 categories and the Semua/Tersimpan switch; tapping a category shows its cards; tapping the bookmark moves the doa into Tersimpan; searching "ghufran" shows Doa Keluar Toilet only; searching "zzz" shows the empty state; Tersimpan empty shows the hint; detail page shows Arabic, Latin, artinya and keterangan; the route from Ibadah → Doa Harian opens `DoaHomePage`.
- [ ] **Step 2:** Run, expect FAIL.
- [ ] **Step 3:** Build the pages. Card: Arabic (RTL), Latin (italic, grey), artinya in `AppColors.goldDeep`, source chip when `source != null`, `repeat` chip for dzikir, bookmark icon filled gold when saved. Home search filters across all doa by title, Latin, artinya.
- [ ] **Step 4:** Run all tests (`flutter test`) and `flutter analyze`; expect PASS and no issues.
- [ ] **Step 5:** Run on the emulator, open Ibadah → Doa Harian, check a long doa on a small screen, save one and open Tersimpan. Commit `Build Doa Harian screens`.

### Task 4: Review and ship

- [ ] Opus review agent reads the diff; fix real findings.
- [ ] Update CLAUDE.md section 11 (Phase 5 in progress; Doa Harian done). Commit and push `main`.
