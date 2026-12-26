# Konsultasi Islami: design

Date: 2026-12-26. Feature 2 in CLAUDE.md. Items marked **(my call)** were not
discussed; change any of them.

## Why

A student asks a religious question privately. Rohis members consult the PAI
teacher and answer it. The student can ask a follow-up in the same place.

## Goals

- Signed-in users send a question in one of the six categories, see its status,
  read the answer and reply under it.
- Rohis members, each with their own account, answer in the web dashboard.
- A user reads only their own questions.
- A FAQ page, by category, with reviewed answers only.

## Not in this version

- Free chat, typing indicators, read receipts, attachments.
- Notifications when the app is closed (needs a server sender; Notifikasi phase).
- Assigning a question to one Rohis member **(my call)**: all see one list.
- AI-written answers. Never.

## Approaches

| | What | Trade-off |
|---|---|---|
| A | One question, one answer | Simplest; a follow-up is a new question |
| **B** | Question with its own reply thread | Keeps category and status, allows follow-ups |
| C | One long chat with admin | Loses categories, statuses, history |

Owner picked **B**, with Rohis members using their own accounts.

## Data (Firestore)

`consultations/{id}`: `uid`, `category` (one of six), `question` (1 to 2000
characters), `status` (`waiting`, `consulting`, `answered`), `createdAt`,
`updatedAt`.

`consultations/{id}/messages/{messageId}`: `from` (`user` or `staff`), `author`
(uid), `text` (1 to 4000), `reference` (staff only, optional, up to 500),
`createdAt`. Messages are never edited.

`faq/{id}`: `category`, `question`, `answer`, `reference`, `explanation`,
`updatedAt`, `updatedBy`.

These replace the unused `consultation_answers` name in
`backend_collections.dart`.

## Status

- New question: Menunggu Diproses.
- A Rohis member or admin opens a waiting question: Sedang Diproses, automatically (owner, 2026-12-26).
- Rohis sends an answer: Sudah Dijawab.
- User replies: back to Menunggu Diproses.

## Access rules

- New role `consultant` in `roles/{uid}`, set by hand in the Firebase console.
  A Rohis member registers in the app first, then the owner adds the role.
- User: create, read and delete own questions; add `user` messages to them; delete every message under them (staff ones too,
  for account deletion).
  May change only `status` to `waiting`, together with `updatedAt`.
- Consultant (and admin **(my call)**): read all questions, add `staff`
  messages, change only `status` and `updatedAt`, manage `faq`.
- Consultants cannot touch Materi PAI. No admin key for them **(my call)**: the
  key guards content edits, which they do not have.
- `faq` is public to read.
- Times come from the server. Everything else is denied.

## Privacy

- **(my call)** No name or email is stored on a question. Rohis see the question,
  not who asked. A student can still name themselves in the text.
- The question form says: "Pertanyaanmu dibaca oleh tim Rohis dan bisa
  dibicarakan dengan guru PAI."
- Deleting an account also deletes the user's questions and their messages.

## Review before an answer reaches the student

**(my call)** No separate approval button. Rohis consult the PAI teacher, then
send. The send button confirms: "Sudah dikonsultasikan dengan guru PAI?" The
app cannot prove the consultation happened. If the teacher must approve inside
the system, that is a second role and a draft state: say so before the build.

## App

- Konsultasi page (`/pengetahuan/konsultasi`, sign-in required): introduction,
  "Tanya" button, own questions with status, link to FAQ.
- Question form: category, text, privacy note.
- Detail page: question, messages, reply box.
- Profil "Riwayat konsultasi" opens the list.
- Loading, empty and error states. Offline: sending fails with a message, never
  silently queued.

## Dashboard

- Konsultasi panel: list with status and category filter (oldest waiting
  first), thread, reply box with reference; opening a waiting question marks it Sedang Diproses.
- FAQ panel: add, edit, delete.
- A consultant sees only these two panels. Text is rendered as text, never HTML.

## Build order

1. Rules and rules tests.
2. App: list, form, thread, account deletion.
3. Dashboard: Konsultasi panel.
4. FAQ, both sides.

Publishing rules and dashboard needs the owner's OK.

## Checks

- Rules tests: another user cannot read or write a thread; a user cannot post as
  staff or set `answered`; a consultant cannot write `pai_materials`; a guest
  reads nothing but `faq`.
- App tests with a fake cloud: send, list, reply, status text, delete account.
- One live check with a student account and a Rohis account.

## Left to the builder

Widget layout, file names, query sorting.

## Owner's requirements (2026-12-26, from their notes)

These override anything above that disagrees.

**Form description, verbatim:** "Silakan sampaikan pertanyaanmu seputar ajaran
Islam. Pertanyaan akan ditinjau oleh anggota Rohis dan dikonsultasikan
terlebih dahulu kepada guru PAI sebelum dijawab. Riwayat konsultasi bersifat
pribadi dan hanya dapat dilihat oleh pengguna yang bersangkutan."

**Form fields, in order**
1. Nama, optional; empty means anonymous. Stored on the question, shown to
   Rohis as the name or "Anonim". This replaces "no name is stored"; email is
   still never stored.
2. Kategori: `Akidah dan keimanan`, `Fikih dan ibadah`, `Akhlak dan adab`,
   `Muamalah dan hubungan sosial`, `Permasalahan sehari-hari`,
   `Keluarga dan hubungan antarmanusia`, `Lainnya`.
3. Pertanyaan, with the hint "Jelaskan pertanyaan atau permasalahan yang ingin
   dikonsultasikan secara lengkap."
4. Persetujuan, required checkbox: "Saya memahami bahwa pertanyaan akan
   diproses oleh anggota Rohis dan dikonsultasikan kepada guru PAI."

(Their list numbers these 1, 2, 4, 5; there is no item 3.)

**Riwayat Konsultasi** shows: question, date sent, category, status (Menunggu
Diproses, Sedang Diproses, Sudah Dijawab), answer, reference or dalil.

**Pertanyaan Umum** (the FAQ): common questions already answered and approved
by the PAI teacher, with no user identity. Category, question list, answer,
dalil or reference, search box.

## Roles changed (owner, 2026-12-26, after the build)

This overrides older text about who may do what.

- `consultant` can do everything `admin` can (same sign-in, same admin key for
  changing data), plus Konsultasi and FAQ.
- `admin` alone cannot read or answer questions, or write the FAQ.
