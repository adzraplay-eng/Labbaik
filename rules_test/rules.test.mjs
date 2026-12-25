import { after, before, beforeEach, test } from 'node:test';
import { readFileSync } from 'node:fs';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection, deleteDoc, doc, getDoc, getDocs, serverTimestamp, setDoc,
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
