import { after, before, beforeEach, test } from 'node:test';
import { readFileSync } from 'node:fs';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  Bytes, collection, deleteDoc, doc, getDoc, getDocs, query, serverTimestamp,
  setDoc, updateDoc, where, writeBatch,
} from 'firebase/firestore';

let env;
before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-labbaik',
    firestore: { rules: readFileSync('../firestore.rules', 'utf8') },
  });
});
after(() => env.cleanup());
beforeEach(() => env.clearFirestore());

const ana = () => env.authenticatedContext('ana').firestore();
const budi = () => env.authenticatedContext('budi').firestore();
const guest = () => env.unauthenticatedContext().firestore();

const day = (change = {}) => ({
  salat: { subuh: { status: 'onTime', jamaah: true } },
  excused: false,
  fasting: true,
  dzikirPagi: false,
  dzikirPetang: false,
  pages: 3,
  note: 'alhamdulillah',
  updatedAt: serverTimestamp(),
  ...change,
});
const saved = (change = {}) => ({
  savedDoa: ['a'],
  updatedAt: serverTimestamp(),
  ...change,
});
const journal = (db, id = '2026-12-24') =>
  doc(db, 'users/ana/worship_journals', id);

test('the owner reads, writes and deletes their own data', async () => {
  await assertSucceeds(setDoc(journal(ana()), day()));
  await assertSucceeds(setDoc(journal(ana()), day({ salat: {}, pages: 0 })));
  await assertSucceeds(getDocs(collection(ana(), 'users/ana/worship_journals')));
  await assertSucceeds(setDoc(doc(ana(), 'users/ana'), saved(), { merge: true }));
  await assertSucceeds(
    setDoc(doc(ana(), 'users/ana'), { savedAyah: ['1:1'], updatedAt: serverTimestamp() }, { merge: true }),
  );
  await assertSucceeds(getDoc(doc(ana(), 'users/ana')));
  await assertSucceeds(deleteDoc(journal(ana())));
  await assertSucceeds(deleteDoc(doc(ana(), 'users/ana')));
});

test('other users and guests get nothing', async () => {
  await env.withSecurityRulesDisabled(async (c) => {
    await setDoc(journal(c.firestore()), day());
    await setDoc(doc(c.firestore(), 'users/ana'), saved());
  });
  for (const db of [budi(), guest()]) {
    await assertFails(getDoc(journal(db)));
    await assertFails(getDocs(collection(db, 'users/ana/worship_journals')));
    await assertFails(getDoc(doc(db, 'users/ana')));
    await assertFails(setDoc(journal(db), day()));
    await assertFails(setDoc(doc(db, 'users/ana'), saved()));
    await assertFails(deleteDoc(journal(db)));
    await assertFails(deleteDoc(doc(db, 'users/ana')));
  }
});

test('bad journal days are refused', async () => {
  const bad = [
    day({ extra: 1 }),
    day({ pages: -1 }),
    day({ pages: 1.5 }),
    day({ pages: '3' }),
    day({ fasting: 'yes' }),
    day({ note: 'x'.repeat(4001) }),
    day({ note: 5 }),
    day({ salat: { tengahMalam: {} } }),
    day({ salat: 'all' }),
    day({ updatedAt: new Date(2000, 0, 1) }),
    { pages: 1, updatedAt: serverTimestamp() },
  ];
  for (const data of bad) await assertFails(setDoc(journal(ana()), data));
  await assertFails(setDoc(journal(ana(), 'today'), day()));
});

test('bad user documents are refused', async () => {
  const bad = [
    saved({ admin: true }),
    saved({ savedDoa: 'a' }),
    saved({ savedHadith: Array.from({ length: 2001 }, (_, i) => `${i}`) }),
    { savedDoa: ['a'] },
  ];
  for (const data of bad) await assertFails(setDoc(doc(ana(), 'users/ana'), data));
});

test('nobody can give themselves a role', async () => {
  await assertFails(setDoc(doc(ana(), 'roles/ana'), { roles: ['admin'] }));
  await assertSucceeds(getDoc(doc(ana(), 'roles/ana')));
  await assertFails(getDoc(doc(budi(), 'roles/ana')));
  await assertFails(getDocs(collection(ana(), 'roles')));
  await env.withSecurityRulesDisabled((c) =>
    setDoc(doc(c.firestore(), 'roles/ana'), { roles: [] }),
  );
  await assertFails(deleteDoc(doc(ana(), 'roles/ana')));
});

test('everything else is closed', async () => {
  await assertFails(setDoc(doc(ana(), 'secrets/admin'), { key: 'x' }));
  await assertFails(getDoc(doc(ana(), 'secrets/admin')));
  await assertFails(setDoc(doc(ana(), 'users/ana/other/x'), { a: 1 }));
});

// ---- Admin dashboard: Materi PAI ----

const KEY = 'kunci-rahasia-123';

async function seedAdmin({ sessionAge } = {}) {
  await env.withSecurityRulesDisabled(async (c) => {
    const db = c.firestore();
    await setDoc(doc(db, 'roles/ana'), { roles: ['admin'] });
    await setDoc(doc(db, 'secrets/admin'), { key: KEY });
    if (sessionAge !== undefined) {
      await setDoc(doc(db, 'admin_sessions/ana'), {
        key: KEY,
        at: new Date(Date.now() - sessionAge),
      });
    }
  });
}
const unlock = (db, uid, key = KEY) =>
  setDoc(doc(db, 'admin_sessions', uid), { key, at: serverTimestamp() });
const material = (change = {}) => ({
  title: 'Iman',
  description: '',
  grade: 'X',
  section: 'Materi PAI',
  topic: '',
  link: 'https://drive.google.com/file/d/abc',
  date: '2026-12-25',
  updatedAt: serverTimestamp(),
  updatedBy: 'ana',
  ...change,
});

test('an admin with the key adds, edits and deletes materials', async () => {
  await seedAdmin();
  await assertSucceeds(unlock(ana(), 'ana'));
  const item = doc(ana(), 'pai_materials/a');
  await assertSucceeds(setDoc(item, material()));
  await assertSucceeds(setDoc(item, material({ title: 'Ihsan' })));
  await assertSucceeds(deleteDoc(item));
});

test('everyone may read materials', async () => {
  await assertSucceeds(getDocs(collection(guest(), 'pai_materials')));
});

test('without both locks nothing can be changed', async () => {
  await seedAdmin();
  const add = (db) => setDoc(doc(db, 'pai_materials/a'), material());
  await assertFails(add(ana()));
  await assertFails(unlock(ana(), 'ana', 'kunci-yang-salah'));
  await assertFails(add(ana()));
  // Knowing the key is not enough without the role.
  await assertFails(unlock(budi(), 'budi'));
  await assertFails(add(budi()));
  await assertFails(add(guest()));
  await assertFails(unlock(budi(), 'ana'));
});

test('a session ends after an hour and when the key changes', async () => {
  await seedAdmin({ sessionAge: 61 * 60 * 1000 });
  await assertFails(setDoc(doc(ana(), 'pai_materials/a'), material()));
  await assertSucceeds(unlock(ana(), 'ana'));
  await env.withSecurityRulesDisabled((c) =>
    setDoc(doc(c.firestore(), 'secrets/admin'), { key: 'kunci-baru-456789' }),
  );
  await assertFails(setDoc(doc(ana(), 'pai_materials/a'), material()));
});

test('a short key opens nothing', async () => {
  await seedAdmin();
  await env.withSecurityRulesDisabled((c) =>
    setDoc(doc(c.firestore(), 'secrets/admin'), { key: 'pendek' }),
  );
  await assertFails(unlock(ana(), 'ana', 'pendek'));
});

test('the key and the sessions cannot be read', async () => {
  await seedAdmin({ sessionAge: 0 });
  await assertFails(getDoc(doc(ana(), 'secrets/admin')));
  await assertFails(getDoc(doc(ana(), 'admin_sessions/ana')));
});

test('bad materials are refused', async () => {
  await seedAdmin({ sessionAge: 0 });
  const bad = [
    material({ link: 'http://x.id' }),
    material({ link: 'javascript:alert(1)' }),
    material({ grade: 'IX' }),
    material({ section: 'Lain' }),
    material({ title: '' }),
    material({ title: 'x'.repeat(201) }),
    material({ updatedBy: 'budi' }),
    material({ extra: 1 }),
    material({ date: 'kemarin' }),
  ];
  for (const data of bad) {
    await assertFails(setDoc(doc(ana(), 'pai_materials/a'), data));
  }
});

// ---- PDF uploads ----

const piece = (bytes = 10) => ({ data: Bytes.fromUint8Array(new Uint8Array(bytes)) });
const pdf = (change = {}) =>
  material({ link: '', fileId: 'f1', fileName: 'iman.pdf', fileParts: 2, ...change });
const part = (db, n = '0') => doc(db, 'pai_files/f1/parts', n);

test('an unlocked admin stores a PDF, and everyone may read it', async () => {
  await seedAdmin({ sessionAge: 0 });
  await assertSucceeds(setDoc(part(ana()), piece(900000)));
  await assertSucceeds(setDoc(doc(ana(), 'pai_materials/a'), pdf()));
  await assertSucceeds(getDoc(part(guest())));
  await assertSucceeds(deleteDoc(part(ana())));
});

test('PDF pieces need both locks and stay within limits', async () => {
  await seedAdmin();
  await assertFails(setDoc(part(ana()), piece()));
  await assertFails(setDoc(part(budi()), piece()));
  await unlock(ana(), 'ana');
  await assertFails(setDoc(part(ana()), piece(900001)));
  await assertFails(setDoc(part(ana(), '18'), piece()));
  await assertFails(setDoc(part(ana()), { data: 'teks' }));
  await assertFails(setDoc(part(ana()), { ...piece(), extra: 1 }));
  const item = doc(ana(), 'pai_materials/a');
  await assertFails(setDoc(item, pdf({ fileParts: 19 })));
  await assertFails(setDoc(item, pdf({ fileParts: 0 })));
  await assertFails(setDoc(item, pdf({ fileName: '' })));
  await assertFails(setDoc(item, material({ link: '' })));
  await assertFails(setDoc(item, pdf({ link: 'https://x.id' })));
});

// ---- Konsultasi Islami and FAQ ----

const question = (change = {}) => ({
  uid: 'ana',
  category: 'Akidah dan keimanan',
  question: 'Bagaimana menjaga iman?',
  status: 'waiting',
  createdAt: serverTimestamp(),
  updatedAt: serverTimestamp(),
  ...change,
});
const message = (change = {}) => ({
  from: 'user',
  author: 'ana',
  text: 'Terima kasih',
  createdAt: serverTimestamp(),
  ...change,
});
const reply = (change = {}) =>
  message({ from: 'staff', author: 'sari', ...change });
const faq = (change = {}) => ({
  category: 'Fikih dan ibadah',
  question: 'Kapan boleh tayamum?',
  answer: 'Saat tidak ada air.',
  reference: '',
  explanation: '',
  updatedAt: serverTimestamp(),
  updatedBy: 'sari',
  ...change,
});

// sari is a consultant, ana asks, budi is someone else.
const sari = () => env.authenticatedContext('sari').firestore();
const thread = (db, id = 'q1') => doc(db, 'consultations', id);
const msg = (db, id = 'm1') => doc(db, 'consultations/q1/messages', id);
const msgs = (db) => collection(db, 'consultations/q1/messages');
const mine = (db, uid = 'ana') =>
  query(collection(db, 'consultations'), where('uid', '==', uid));

async function seedThread() {
  await env.withSecurityRulesDisabled(async (c) => {
    const db = c.firestore();
    await setDoc(doc(db, 'roles/sari'), { roles: ['consultant'] });
    await setDoc(thread(db), question());
    await setDoc(msg(db), message());
    await setDoc(msg(db, 's1'), reply());
  });
}

test('the owner creates, reads, lists and deletes their question', async () => {
  await assertSucceeds(setDoc(thread(ana()), question()));
  await assertSucceeds(getDoc(thread(ana())));
  await assertSucceeds(getDocs(mine(ana())));
  await assertSucceeds(deleteDoc(thread(ana())));
});

test('nobody else touches a question or its messages', async () => {
  await seedThread();
  for (const db of [budi(), guest()]) {
    await assertFails(getDoc(thread(db)));
    await assertFails(getDocs(mine(db)));
    await assertFails(getDoc(msg(db)));
    await assertFails(getDocs(msgs(db)));
    await assertFails(setDoc(msg(db, 'x'), message({ author: 'budi' })));
    await assertFails(updateDoc(thread(db), { status: 'waiting', updatedAt: serverTimestamp() }));
    await assertFails(deleteDoc(msg(db)));
    await assertFails(deleteDoc(thread(db)));
  }
  await assertFails(setDoc(thread(guest(), 'q2'), question()));
});

test('only staff list every question', async () => {
  await seedThread();
  await assertFails(getDocs(collection(ana(), 'consultations')));
  await assertSucceeds(getDocs(collection(sari(), 'consultations')));
  await assertSucceeds(getDoc(thread(sari())));
  await assertSucceeds(getDocs(msgs(sari())));
});

test('bad questions are refused', async () => {
  const bad = [
    question({ status: 'answered' }),
    question({ uid: 'budi' }),
    question({ category: 'Lain' }),
    question({ question: '' }),
    question({ question: 'x'.repeat(2001) }),
    question({ question: 5 }),
    question({ category: 'Akidah dan Keimanan' }),
    question({ name: '' }),
    question({ name: 'x'.repeat(61) }),
    question({ name: 5 }),
    question({ name: null }),
    question({ email: 'ana@x.id' }),
    question({ createdAt: new Date(2000, 0, 1) }),
    question({ updatedAt: new Date(2000, 0, 1) }),
  ];
  for (const data of bad) await assertFails(setDoc(thread(ana()), data));
  await assertSucceeds(setDoc(thread(ana()), question({ question: 'x'.repeat(2000) })));
});

test('the seven categories and an optional name are accepted', async () => {
  const categories = ['Akidah dan keimanan', 'Fikih dan ibadah', 'Akhlak dan adab',
    'Muamalah dan hubungan sosial', 'Permasalahan sehari-hari',
    'Keluarga dan hubungan antarmanusia', 'Lainnya'];
  await seedThread();
  for (const [i, category] of categories.entries()) {
    await assertSucceeds(setDoc(thread(ana(), `c${i}`), question({ category })));
    await assertSucceeds(setDoc(doc(sari(), `faq/c${i}`), faq({ category })));
  }
  await assertSucceeds(setDoc(thread(ana(), 'named'), question({ name: 'x'.repeat(60) })));
  // Nobody adds or changes a name afterwards.
  for (const db of [ana(), sari()]) {
    await assertFails(updateDoc(thread(db), { name: 'Lain', status: 'waiting', updatedAt: serverTimestamp() }));
  }
});

test('the owner adds user messages only', async () => {
  await seedThread();
  await assertSucceeds(setDoc(msg(ana(), 'ok'), message({ text: 'x'.repeat(4000) })));
  await assertSucceeds(getDocs(msgs(ana())));
  const bad = [
    message({ from: 'staff' }),
    message({ author: 'sari' }),
    message({ reference: 'QS 2:1' }),
    message({ text: '' }),
    message({ text: 'x'.repeat(4001) }),
    message({ name: 'Ana' }),
    message({ createdAt: new Date(2000, 0, 1) }),
  ];
  for (const data of bad) await assertFails(setDoc(msg(ana(), 'bad'), data));
});

test('the owner only sets a question back to waiting', async () => {
  await seedThread();
  const change = (data) =>
    updateDoc(thread(ana()), { updatedAt: serverTimestamp(), ...data });
  await assertSucceeds(change({ status: 'waiting' }));
  await assertFails(change({ status: 'answered' }));
  await assertFails(change({ status: 'consulting' }));
  await assertFails(change({ question: 'Lain' }));
  await assertFails(updateDoc(thread(ana()), { status: 'waiting' }));
});

test('a consultant replies and changes the status', async () => {
  await seedThread();
  await assertSucceeds(setDoc(msg(sari(), 's2'), reply()));
  await assertSucceeds(setDoc(msg(sari(), 's3'), reply({ reference: 'x'.repeat(500) })));
  const change = (data) =>
    updateDoc(thread(sari()), { updatedAt: serverTimestamp(), ...data });
  await assertSucceeds(change({ status: 'consulting' }));
  await assertSucceeds(change({ status: 'answered' }));
  // An answered question is not merely "seen" again.
  await assertFails(change({ status: 'consulting' }));
  await assertFails(change({ status: 'closed' }));
  await assertFails(change({ question: 'Lain' }));
  await assertFails(change({ uid: 'sari' }));
  await assertFails(updateDoc(thread(sari()), { status: 'waiting' }));
  await assertFails(setDoc(msg(sari(), 'bad'), reply({ author: 'ana' })));
  await assertFails(setDoc(msg(sari(), 'bad'), reply({ from: 'user' })));
  await assertFails(setDoc(msg(sari(), 'bad'), reply({ reference: 'x'.repeat(501) })));
  // No reply lands under a question that is gone.
  await assertFails(setDoc(doc(sari(), 'consultations/gone/messages/a'), reply()));
  await assertFails(deleteDoc(thread(sari())));
  await assertFails(deleteDoc(msg(sari(), 's1')));
});

test('an admin cannot do consultation work, even with the key', async () => {
  await seedThread();
  await seedAdmin({ sessionAge: 0 });
  await env.withSecurityRulesDisabled(async (c) => {
    await setDoc(doc(c.firestore(), 'roles/budi'), { roles: ['admin'] });
  });
  await assertFails(getDocs(collection(budi(), 'consultations')));
  await assertFails(getDoc(thread(budi())));
  await assertFails(getDocs(msgs(budi())));
  await assertFails(setDoc(msg(budi(), 'x'), reply({ author: 'budi' })));
  await assertFails(updateDoc(thread(budi()), { status: 'answered', updatedAt: serverTimestamp() }));
  await assertFails(setDoc(doc(budi(), 'faq/a'), faq({ updatedBy: 'budi' })));
});

test('nobody edits a message', async () => {
  await seedThread();
  for (const db of [ana(), sari()]) {
    await assertFails(updateDoc(msg(db), { text: 'ubah' }));
    await assertFails(updateDoc(msg(db, 's1'), { text: 'ubah' }));
  }
});

test('the owner deletes a whole thread at once, staff replies too', async () => {
  await seedThread();
  await assertSucceeds(deleteDoc(msg(ana(), 's1')));
  // More messages than the 20 lookups a batch is allowed.
  await env.withSecurityRulesDisabled(async (c) => {
    for (let i = 0; i < 25; i++) await setDoc(msg(c.firestore(), `n${i}`), reply());
  });
  const db = ana();
  const batch = writeBatch(db);
  batch.delete(msg(db));
  for (let i = 0; i < 25; i++) batch.delete(msg(db, `n${i}`));
  batch.delete(thread(db));
  await assertSucceeds(batch.commit());
});

test('a consultant writes materials, but only after typing the key', async () => {
  await seedAdmin({ sessionAge: 0 });
  await seedThread();
  const write = () =>
    setDoc(doc(sari(), 'pai_materials/a'), material({ updatedBy: 'sari' }));
  await assertFails(write());
  await assertSucceeds(unlock(sari(), 'sari'));
  await assertSucceeds(write());
});

test('everyone reads the FAQ, only staff write it', async () => {
  await seedThread();
  const item = (db) => doc(db, 'faq/a');
  await assertSucceeds(setDoc(item(sari()), faq()));
  await assertSucceeds(setDoc(item(sari()), faq({ answer: 'Baru' })));
  await assertSucceeds(getDocs(collection(guest(), 'faq')));
  await assertFails(getDocs(collection(guest(), 'consultations')));
  for (const db of [ana(), guest()]) {
    await assertFails(setDoc(item(db), faq({ updatedBy: 'ana' })));
    await assertFails(deleteDoc(item(db)));
  }
  await assertSucceeds(deleteDoc(item(sari())));
});

test('bad FAQ entries are refused', async () => {
  await seedThread();
  const bad = [
    faq({ category: 'Lain' }),
    faq({ question: '' }),
    faq({ answer: '' }),
    faq({ answer: 'x'.repeat(4001) }),
    faq({ reference: 'x'.repeat(501) }),
    faq({ explanation: 5 }),
    faq({ updatedBy: 'ana' }),
    faq({ updatedAt: new Date(2000, 0, 1) }),
    faq({ extra: 1 }),
  ];
  for (const data of bad) await assertFails(setDoc(doc(sari(), 'faq/a'), data));
});

test('users report only their own presence, and only admins list it', async () => {
  await seedAdmin();
  await env.withSecurityRulesDisabled(async (c) => {
    await setDoc(doc(c.firestore(), 'roles/sari'), { roles: ['consultant'] });
  });
  const beat = (change = {}) => ({ lastSeen: serverTimestamp(), days: ['2026-12-26'], ...change });
  const mineAt = (db, id = 'budi') => doc(db, 'presence', id);
  await assertSucceeds(setDoc(mineAt(budi()), beat()));
  await assertSucceeds(getDoc(mineAt(budi())));
  await assertSucceeds(getDocs(collection(sari(), 'presence')));
  await assertFails(getDocs(collection(budi(), 'presence')));
  await assertFails(getDoc(mineAt(guest())));
  await assertFails(setDoc(mineAt(budi(), 'other'), beat()));
  await assertFails(setDoc(mineAt(budi()), beat({ lastSeen: new Date(2000, 0, 1) })));
  await assertFails(setDoc(mineAt(budi()), beat({ days: [] })));
  await assertFails(setDoc(mineAt(budi()), beat({ days: ['a', 'b', 'c', 'd', 'e', 'f'] })));
  await assertFails(setDoc(mineAt(budi()), beat({ email: 'b@x.id' })));
  await assertSucceeds(deleteDoc(mineAt(budi())));
});
