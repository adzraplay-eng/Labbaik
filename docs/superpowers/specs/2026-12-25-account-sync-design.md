# Phase 6: accounts, automatic sync and admin dashboard

Built in two parts, each tested on its own: **6A** accounts and sync, then
**6B** the admin dashboard.

## Why

The worship journal and bookmarks live only on the phone. A lost or new phone
loses them. Signed-in users should get them back on any phone.

## Goals

- Journal and bookmarks (doa, ayat, hadis) follow the account.
- Writing works offline and syncs later.
- Each user can read and write only their own data, enforced by the database.
- An admin role that no user can give to themselves.
- Admins add, edit and delete Materi PAI and Sedekah content from a dashboard,
  without an app update. Changing anything also needs a special admin key.

## Not in this part

Donation submissions and payment verification, consultations, announcements,
file upload, dhikr counts, prayer settings, the gender choice (stays phone-wide
on the phone).

## Approaches

1. **Firestore with its offline copy (chosen).** Little code, works offline,
   adds `cloud_firestore`.
2. Phone stays the main copy, own sync code. More control, much more code and
   more ways to lose an entry.
3. Manual backup and restore buttons. Simple, but people forget.

## Data

| Path | Content |
|---|---|
| `users/{uid}` | `savedDoa`, `savedAyah`, `savedHadith` (lists of ids), `updatedAt` |
| `users/{uid}/worship_journals/{yyyy-MM-dd}` | one day: the fields of `DayRecord`, `updatedAt` |
| `roles/{uid}` | `roles: ['admin']`, added by hand in the Firebase console |

Name, email and photo stay in Firebase Authentication.

## Behaviour

**Journal.** The screens keep using the journal provider. Its store reads and
writes Firestore instead of shared preferences. A write never waits for the
server, so offline writing does not hang. If two phones change the same day,
the last write wins. A journal that cannot be read is never written over.

**First use on a phone.** Nothing online is written until this phone has read
the account from the server once. Until then the journal on the phone is shown
and edited on the phone only; with nothing on the phone it says the journal
cannot be read and offers a retry. After that read, phone days are uploaded if
the account has none for that date, days edited while waiting replace the
account's, and the phone copy is removed once the server confirms. The upload
is tried when the journal loads, so at the latest at the next app start.

**Bookmarks.** Guests keep them on the phone, as now. At sign-in they are added
to the account (kept for that account on the phone until the server confirms), so the next account on that phone
does not get them. After sign-out the guest list starts empty. Adding and
removing changes single ids, so two phones do not overwrite each other's list.

**Delete account.** Order: check the password, delete the journal and user
document, then delete the account. It needs internet. If deleting the data
fails, the account is kept and a message says so.

**Errors.** A refused or failed write shows the existing "not saved" message.
Without Firebase configured, everything stays on the phone as today.

## Admin dashboard (6B)

A separate website in `dashboard/`, plain HTML and CSS in the app's colours and
fonts (the owner's choice), so the phone app carries no admin screens. The
pages exist; they get JavaScript with the Firebase web SDK when 6B is built.
Admins sign in with their Labbaik account; other accounts get "tidak punya
akses". It is hosted on Firebase Hosting's free plan and published only when
the owner says so. It needs a web app added in the Firebase console.

**Two locks.** To change anything you need both:

1. an account with the admin role, set by hand in the Firebase console, and
2. the admin key, typed in the dashboard. It opens editing for 1 hour.

A key alone would be unsafe: anyone who learned it could replace the donation
QRIS with their own. The database checks both locks, not just the app. The key
is stored only in the database, where no app user can read it, never in the app
or on GitHub. You choose it and type it into the console; use at least 12
characters. To change it, edit it there.

**Materi PAI.** Add, edit and delete entries: title, description, class,
section (materi, rangkuman, PowerPoint, Quizizz, kisi-kisi STS or SAS), topic,
link, upload date. The nine class X decks stay built into the app.

A material has either an `https` link or an uploaded PDF of at most 15 MB,
stored free in the database as pieces of 900 KB (`pai_files/{id}/parts/{n}`).
The phone app puts them together and opens the PDF in the phone's PDF app.

**Sedekah.** Edit each programme's description, news and Google Form link,
and the donation QRIS. Add, edit and delete helped mosques: name, place, description,
date, photo links, amount only if verified. No totals are typed in here; they
come with payment verification later. The public Sedekah screens stay
"Segera" until that feature is built.

**QRIS limit.** One QRIS for all programmes. The first one set is free; after
that it can be replaced 3 times, then nobody can change or delete it from the
app, admins included. The database counts and enforces this. Only the Firebase
project owner can change it, in the console. The picture itself is stored in the
database (small image, under 500 KB), not as a link, because the picture behind
a Drive link can be swapped without changing the link. Picking the picture
needs an official image picker package.

Known gap: the Google Form also shows a QRIS, and it is edited in Google, not in
the app. The limit cannot cover it, so keep edit access to that form tight.

**Users.** Shows how many are online, offline and in total. While a signed-in
user has the app open, it writes the time to `presence/{uid}` every 5 minutes.
Online means written in the last 5 minutes; offline is the rest. Guests are not
counted. The page shows counts only; an entry holds no name, just the account id
and time. Only the user writes their own entry,
with the server's time. The entry is removed with the account.

**Links, not uploads.** Other files and photos are Google Drive or other `https`
links. Uploading files needs Firebase's paid plan.

**Records.** Every change stores who made it and when.

| Path | Content |
|---|---|
| `pai_materials/{id}` | one material entry |
| `donation_programs/{id}` | palestina, seribu_sehari, masjid |
| `mosque_assistance/{id}` | one helped mosque |
| `presence/{uid}` | when this user last had the app open |
| `settings/qris` | the QRIS picture and how many times it was replaced |
| `secrets/admin` | the key; no app access at all |
| `admin_sessions/{uid}` | proof that this admin typed the key, with server time |

Anyone may read the three content collections and the QRIS. Writing needs both locks.

## Security rules

`firestore.rules`, kept in the repository:

- Everything is denied unless a rule allows it.
- `users/{uid}` and what is under it: only that signed-in user.
- Writes are checked: known fields only, correct types, note at most 1000
  characters, pages a non-negative number, bookmark lists at most 2000 ids,
  journal id shaped like a date.
- `roles/{uid}`: the owner may read it; nobody may write it from the app.

Content collections are public to read; writing needs the admin role and a
session less than 1 hour old. Admins get no access to anyone's journal. The Firebase project owner can still
see all data in the console.

Known limit: the phone keeps Firestore's offline copy after sign-out. The app
never shows it to another account. Clearing it is left for Phase 9.

## Testing

- Dart tests with a fake store: upload once, no overwrite of server days,
  bookmark merge, delete-account order, offline write does not hang.
- Rules tests against the local Firebase emulator: own data allowed, other
  user and guest refused, bad fields refused, role writes refused. Needs
  `firebase-tools` (downloaded with npm; I ask first).
- Rules tests for the dashboard: no role, wrong key, old session and normal
  users are all refused. A fourth QRIS replacement, deleting it, or resetting
  its counter is refused.
- On the Android emulator: write offline, go online, check the console.

## What you do in the Firebase console

1. Create the Firestore database: production mode, location `asia-southeast2`
   (Jakarta). The location cannot be changed later.
2. Publish the security rules.
3. Sign in on the emulator so the signed-in screens can be checked.
4. Give your account the admin role and set the admin key.

I give exact steps when we get there.
