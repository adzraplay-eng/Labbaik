# Phase 6A Account Sync Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** The worship journal and bookmarks follow the signed-in account.

**Architecture:** One interface, `AccountCloud`, is the only door to Firestore. Journal and bookmark stores use it when a user is signed in and keep using shared preferences for guests or when Firebase is not configured. Tests use an in-memory fake.

**Tech Stack:** Flutter, Riverpod 3, `cloud_firestore` (new), shared_preferences, Firebase emulator for rules tests.

**Spec:** `docs/superpowers/specs/2026-12-25-account-sync-design.md` (6B, the dashboard, gets its own plan).

## Global Constraints

- Collection names come from `BackendCollections`; add `roles` and use `worshipJournals` as `users/{uid}/worship_journals/{yyyy-MM-dd}`.
- A write never awaits the server in the UI path.
- A journal that cannot be read is never written over.
- Note at most 1000 characters; pages >= 0; bookmark lists at most 2000 ids.
- Messages in Indonesian.
- Commit after each task; push only when the owner says.

## Review Focus

1. Offline at first sign-in: phone journal stays on the phone and is shown.
2. User A signs out, user B signs in on the same phone: B sees none of A's journal or bookmarks.
3. Local bookmarks merged twice (app killed mid-merge): no duplicates.
4. A cloud day with a missing or unknown field: that journal reports "cannot be read", no crash.
5. Delete account while offline: account and data both remain.

---

### Task 1: AccountCloud and its fake

**Files:**
- Modify: `pubspec.yaml`, `lib/main.dart`, `lib/core/services/backend/backend_collections.dart`
- Create: `lib/core/services/backend/account_cloud.dart`, `lib/core/services/backend/firestore_account_cloud.dart`, `test/fake_account_cloud.dart`

**Interfaces (produces):**

```dart
typedef Day = Map<String, dynamic>;

abstract interface class AccountCloud {
  Future<Map<String, Day>> days(String uid, {bool serverOnly = false});
  /// null removes the day.
  Future<void> setDay(String uid, String date, Day? day);
  Stream<List<String>> bookmarks(String uid, String field);
  Future<void> addBookmarks(String uid, String field, List<String> ids);
  Future<void> removeBookmark(String uid, String field, String id);
  Future<void> deleteAll(String uid);
}

/// null: everything stays on the phone.
final accountCloudProvider = Provider<AccountCloud?>((ref) => null);
```

`FakeAccountCloud implements AccountCloud` with `bool offline` (server reads throw, write futures never complete) and `bool reject` (writes fail).

- [ ] Add `cloud_firestore`; `flutter pub get`.
- [ ] Write the interface, the Firestore class (`arrayUnion`, `arrayRemove`, server timestamp on every write) and the fake.
- [ ] Override `accountCloudProvider` in `main.dart` inside `if (connected)`.
- [ ] `flutter analyze` clean, `flutter test` green, `flutter build apk --debug` succeeds. Commit.

### Task 2: Journal sync

**Files:**
- Modify: `lib/features/worship_journal/data/journal_store.dart`, `application/journal_provider.dart`
- Create: `data/cloud_journal_store.dart`
- Test: `test/journal_sync_test.dart`, update `test/journal_test.dart`

**Interfaces (produces):**

```dart
class JournalStore {            // phone copy
  Future<Map<String, DayRecord>?> load(String uid);
  Future<bool> saveDay(String uid, String date, DayRecord? record);
  Future<void> delete(String uid);
}
class CloudJournalStore implements JournalStore {
  CloudJournalStore(AccountCloud cloud, JournalStore phone);
}
```

`journalStoreProvider` returns the cloud store when `accountCloudProvider` is not null. `saveDay` on the cloud store returns at once; a later rejection reaches the notifier so `saveFailed` turns true. The notifier keeps the set of unsaved dates for `retrySave`.

- [ ] Tests first: `uploads phone days missing on the server and keeps server days`, `removes the phone copy only after upload`, `offline first load shows the phone journal and keeps it`, `offline edit returns`, `rejected write sets saveFailed, retry clears it`, `bad cloud day means failed, not crash`.
- [ ] See them fail, implement, see all tests pass. Commit.

### Task 3: Bookmark sync

**Files:**
- Create: `lib/core/services/bookmarks/bookmark_store.dart`
- Modify: `saved_doa_provider.dart`, `saved_keys.dart`
- Test: `test/bookmark_sync_test.dart`

**Interfaces (produces):**

```dart
class BookmarkStore {
  BookmarkStore({required String prefsKey, required String field,
      AccountCloud? cloud, String? uid});
  Stream<List<String>> watch();
  Future<void> setSaved(String id, bool saved);
}
```

Fields: `savedDoa`, `savedAyah`, `savedHadith`. Both notifiers watch `authStateProvider` and `accountCloudProvider` and rebuild on change. On the first watch with a uid: add phone ids to the account, then clear the phone list.

- [ ] Tests first: `guest keeps bookmarks on the phone`, `sign-in merges once, no duplicates`, `second account on the phone sees nothing of the first`, `toggle offline shows at once`.
- [ ] See them fail, implement, see all tests pass. Commit.

### Task 4: Delete account removes cloud data

**Files:**
- Modify: `auth_repository.dart`, `firebase_auth_repository.dart`, `unconfigured_auth_repository.dart`, `profile_page.dart`, `test/fake_auth_repository.dart`
- Test: `test/auth_test.dart`

**Interfaces:** `Future<void> deleteAccount(String password, {Future<void> Function()? beforeDelete});` called after the password check and before the account is deleted. The page passes `cloud.deleteAll(uid)` with a 20 second timeout.

- [ ] Tests first: `wrong password deletes nothing`, `data is deleted before the account`, `failed data delete keeps the account` (message: "Data belum bisa dihapus. Periksa internet, lalu coba lagi.").
- [ ] See them fail, implement, see all tests pass. Commit.

### Task 5: Security rules and their tests

**Files:**
- Create: `firestore.rules`, `firebase.json`, `rules_test/package.json`, `rules_test/rules.test.mjs`

- [ ] Install `firebase-tools`, `firebase`, `@firebase/rules-unit-testing` with npm (owner's permission first). Java 21 from Android Studio's `jbr`.
- [ ] Tests first: owner reads and writes own user doc and days; other user and guest refused; unknown field, wrong type, long note, negative pages, bad date id, 2001 bookmarks refused; `roles/{uid}` readable by owner, never writable; any other path refused.
- [ ] Run against deny-all rules (allow cases fail), write `firestore.rules`, run until all pass. Commit.

### Task 6: Live check with the owner

- [ ] Owner creates the database (production mode, `asia-southeast2`) and publishes `firestore.rules`; give exact console steps.
- [ ] Owner signs in on the emulator. Check: phone journal appears in the console; airplane-mode edit syncs after reconnect (restore airplane mode to off); bookmarks appear.
- [ ] Record results in the spec, update the progress note, ask before pushing.
