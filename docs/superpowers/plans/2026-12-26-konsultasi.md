# Konsultasi Islami Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Students ask private religious questions; Rohis members answer in the web dashboard; a reviewed FAQ is public.

**Architecture:** Firestore `consultations/{id}` with a `messages` subcollection, plus `faq/{id}`. The app reaches them through the existing `AccountCloud` door; the dashboard uses the Firebase JS SDK. `firestore.rules` decides access.

**Tech Stack:** Flutter, Riverpod, GoRouter, Cloud Firestore, plain HTML/CSS/JS dashboard, Node rules tests. No new packages.

**Spec:** `docs/superpowers/specs/2026-12-26-konsultasi-design.md`

## Global Constraints

- Work in `D:\dev\labbaik`, branch `konsultasi`. No push, no publishing of rules or dashboard without the owner's OK.
- Categories, verbatim: `Akidah dan Keimanan`, `Fikih dan Tata Cara Ibadah`, `Akhlak dan Adab dalam Kehidupan`, `Muamalah dan Hubungan Sosial`, `Permasalahan Kehidupan Sehari-hari`, `Keluarga dan Hubungan Antarmanusia`.
- Status `waiting` / `consulting` / `answered` shows as `Menunggu Diproses` / `Sedang Diproses` / `Sudah Dijawab`.
- Limits: question 1 to 2000, message 1 to 4000, reference up to 500.
- No name or email on a question or message.
- Privacy note, verbatim: `Pertanyaanmu dibaca oleh tim Rohis dan bisa dibicarakan dengan guru PAI.`
- Send confirmation (dashboard), verbatim: `Sudah dikonsultasikan dengan guru PAI?`
- UI text is Indonesian. Dashboard text goes in as text, never HTML.
- `dashboard/index.html`, `login.html`, `style.css` hold the owner's **uncommitted** changes. Build on them. Ask the owner before Task 4 whether to commit them first; never discard them.
- `dart format` only on files you changed.
- Commits: `git -c user.name="Muhammad Adzra" -c user.email=adzraplay@gmail.com commit`, ending `Co-Authored-By: Claude Sonnet 5.6 <noreply@anthropic.com>`.
- App tests: `flutter test`. Rules tests: in `rules_test/`, `npm test` (`JAVA_HOME` = Android Studio `jbr`).

## Review Focus

1. Offline send: an error shows, the typed text stays, nothing is queued.
2. Double tap on send: exactly one question or message.
3. Account switch on one phone: the previous user's questions never appear.
4. Account deletion with staff replies, or offline: everything goes, or the account stays.
5. A question document with an unknown category or status, or a missing field: skipped or shown safely, no crash.

---

### Task 1: Rules

**Files:**
- Modify: `firestore.rules`
- Test: `rules_test/rules.test.mjs`

**Produces:** `consultations/{id}` = `{uid, category, question, status, createdAt, updatedAt}`; `consultations/{id}/messages/{mid}` = `{from: 'user'|'staff', author, text, createdAt, reference?}`; `faq/{id}` = `{category, question, answer, reference, explanation, updatedAt, updatedBy}`; staff = `roles` contains `consultant` or `admin`.

- [ ] **Step 1: Write failing tests**, one per line, following the file's existing style:
  - owner can create, read, list (`where uid ==`) and delete own question; another user can do none of these
  - listing without the `uid` filter fails for a user, succeeds for a consultant
  - create fails with `status: 'answered'`, someone else's `uid`, an unknown category, a 2001-character question, an extra `name` field, or a non-server time
  - owner can add a `user` message; fails with `from: 'staff'`, another `author`, or a `reference`
  - owner can set `status: 'waiting'` + `updatedAt`; cannot set `answered` or change `question`
  - consultant can add a `staff` message and change `status`/`updatedAt`; cannot change `question` or `uid`, or delete
  - nobody can update a message
  - owner can delete a `staff` message in own thread
  - consultant cannot write `pai_materials`
  - guest reads `faq`, cannot read `consultations`; only staff write `faq`
- [ ] **Step 2:** `npm test`. Expected: the new allow cases FAIL.
- [ ] **Step 3: Add `isStaff()` and the three matches.** Use `request.resource.data.diff(resource.data).affectedKeys().hasOnly([...])` for updates, `get()` on the parent for message ownership. `createdAt`/`updatedAt` must equal `request.time`.
- [ ] **Step 4:** `npm test`. Expected: all PASS.
- [ ] **Step 5: Commit** `Add consultation and FAQ rules`.

### Task 2: App data layer

**Files:**
- Create: `lib/features/consultation/domain/consultation.dart`, `lib/features/consultation/application/consultation_providers.dart`
- Modify: `lib/core/services/backend/account_cloud.dart`, `firestore_account_cloud.dart`, `backend_collections.dart` (drop `consultationAnswers`, add `faq`, `messages`), `test/fake_account_cloud.dart`
- Test: `test/consultation_test.dart`

**Produces:**
```dart
// account_cloud.dart. Times arrive as DateTime, never a Firebase type.
Stream<Map<String, Day>> consultations(String uid);
Stream<Map<String, Day>> messages(String consultationId);
Stream<Map<String, Day>> faq();
Future<void> ask(String uid, String category, String question);
Future<void> reply(String uid, String consultationId, String text); // also sets waiting

// consultation.dart
enum ConsultationStatus { waiting, consulting, answered } // .label
const consultationCategories = <String>[...];
class Consultation { id, category, question, status, createdAt, updatedAt; static tryParse(MapEntry<String, Day>) }
class Message { id, fromStaff, text, reference, createdAt; static tryParse(...) }
class FaqEntry { id, category, question, answer, reference, explanation; static tryParse(...) }

// consultation_providers.dart
consultationsProvider   // StreamProvider<List<Consultation>>, newest first, keyed to the signed-in uid
messagesProvider(id)    // StreamProvider.family<List<Message>, String>, oldest first
faqProvider             // StreamProvider<List<FaqEntry>>
```

- [ ] **Step 1: Write failing tests:** `lists only my questions, newest first`; `status labels are the three Indonesian strings`; `reply sets status back to waiting`; `switching user drops the old list`; `bad document is skipped`; `deleteAll removes questions and messages`; `deleteAll offline throws and removes nothing`.
- [ ] **Step 2:** `flutter test test/consultation_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.** `ask`, `reply` and deletion use `runTransaction`, so they fail offline instead of queueing (same reason as `deleteAll`). `deleteAll` removes each question's messages before the question, at most 500 changes per transaction.
- [ ] **Step 4:** `flutter test`. Expected: all PASS.
- [ ] **Step 5: Commit** `Add consultation data layer`.

### Task 3: App screens

**Files:**
- Create: `lib/features/consultation/presentation/consultation_page.dart`, `ask_page.dart`, `thread_page.dart`, `faq_page.dart`
- Modify: `app_router.dart` (`konsultasi`, `konsultasi/tanya`, `konsultasi/:id`, `tanya-jawab`; remove the now-empty knowledge `_featureRoutes`), `auth_redirect.dart`, `app_features.dart` (`available: true` for both), `profile_page.dart` ("Riwayat konsultasi" opens the list, leaves `_upcoming`)
- Test: `test/consultation_pages_test.dart`, `test/auth_test.dart`

**Consumes:** Task 2. Reuse `LoadingView`, `EmptyView`, `ErrorView`, `LabbaikCard`, `LabbaikButton`.

- [ ] **Step 1: Write failing tests:**
  - guest opening `/pengetahuan/konsultasi` or `/pengetahuan/konsultasi/abc` lands on login; `/pengetahuan/tanya-jawab` stays public
  - empty list shows an empty state and the "Tanya" button
  - ask: privacy note visible; empty question is rejected; valid one appears with `Menunggu Diproses`
  - thread shows question, staff reply and its reference; replying adds one message
  - double tap sends once
  - offline send shows an error and keeps the text
  - unknown thread id shows a not-found state
  - FAQ groups by category; empty shows an empty state
  - deleting the account calls `deleteAll`
- [ ] **Step 2:** run the file. Expected: FAIL.
- [ ] **Step 3: Implement.** Protection covers sub-paths: a path is protected when it equals a protected route or starts with `'$route/'`; `afterLoginLocation` uses the same test. Send buttons are disabled while sending; give up with an error after a timeout.
- [ ] **Step 4:** `flutter test` and `flutter analyze`. Expected: all PASS, no issues.
- [ ] **Step 5: Commit** `Add Konsultasi and Tanya Jawab pages`.

### Task 4: Dashboard

**Files:**
- Create: `dashboard/consultation.js` (both panels; `app.js` is already 300 lines)
- Modify: `dashboard/app.js`, `index.html`, `style.css`, `rules_test/seed.mjs`
- Test: `rules_test/dashboard.test.mjs`

**Produces:** `consultation(db, user)` exported from `consultation.js`, called by `dashboard()` for any staff.

- [ ] **Step 1: Write failing tests** (seed a consultant `rohis@labbaik.test` and one waiting question):
  - consultant sees only the Konsultasi and FAQ panels, no admin key card
  - oldest waiting question is listed first; status and category filters work
  - opening a `waiting` question sets `consulting` (no button); opening an `answered` one changes nothing
  - sending asks `Sudah dikonsultasikan dengan guru PAI?`; cancel sends nothing; OK adds a `staff` message and sets `answered`
  - `<img src=x onerror=...>` in a question shows as text
  - FAQ add, edit, delete
  - account with no role still sees the refusal
- [ ] **Step 2:** `npm run test:dashboard`. Expected: new tests FAIL.
- [ ] **Step 3: Implement.** Reply + status go in one `writeBatch`. A body class hides admin-only sections from consultants. Check `navigator.onLine` before writing, as `app.js` does.
- [ ] **Step 4:** `npm run test:dashboard` and `npm test`. Expected: all PASS.
- [ ] **Step 5: Commit** `Add consultation and FAQ panels to the dashboard`.

### Task 5: Live check (owner)

- [ ] **Step 1:** Ask the owner to approve publishing `firestore.rules` and the dashboard; publish only after a yes.
- [ ] **Step 2:** Owner registers a Rohis account and adds `roles/{uid}` = `{roles: ['consultant']}` in the Firebase console.
- [ ] **Step 3:** Student asks on the emulator, Rohis answers in the dashboard, student replies. Expected: each side sees the message and the right status.

### Task 6: Owner's requirements (runs after Task 4, before Task 5)

**Spec:** section "Owner's requirements" in the design doc; it overrides the
Global Constraints on categories, the privacy note and "no name".

**Files:** `firestore.rules`, `rules_test/`, `lib/features/consultation/`,
`app_features.dart`, `dashboard/`, `test/consultation*_test.dart`

**Produces:** `consultations/{id}.name` (optional string, 1 to 60, absent when
anonymous); `ask(uid, category, question, {String? name})`.

- [ ] Rules: the seven new categories (questions and FAQ), optional `name`.
- [ ] Form: verbatim description, name, category, question with hint, required
  consent checkbox (send is refused without it). The old privacy note goes.
- [ ] History and thread: show category, date sent, status, answer, reference.
- [ ] FAQ: titled "Pertanyaan Umum", search box over question and answer,
  grouped by category, empty-result state.
- [ ] Dashboard: show name or "Anonim"; new categories; saving a FAQ entry asks
  "Sudah disetujui guru PAI?".
- [ ] Tests first; `flutter test`, `flutter analyze`, `npm test`,
  `npm run test:dashboard` all pass. Commit.
