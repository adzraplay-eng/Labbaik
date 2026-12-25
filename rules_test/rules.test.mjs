import { after, before, beforeEach, test } from 'node:test';
import { readFileSync } from 'node:fs';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  Bytes, collection, deleteDoc, doc, getDoc, getDocs, serverTimestamp, setDoc,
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
