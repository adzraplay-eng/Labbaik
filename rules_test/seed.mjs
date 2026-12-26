// Fills the LOCAL emulators with test accounts and questions, for trying the dashboard.
import { initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { doc, setDoc, Timestamp } from 'firebase/firestore';

async function signUp(email) {
  const response = await fetch(
    'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:signUp?key=demo',
    {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({ email, password: 'uji-coba-123' }),
    },
  );
  return (await response.json()).localId;
}
const localId = await signUp('admin@labbaik.test');
const consultant = await signUp('rohis@labbaik.test');
await signUp('siswa@labbaik.test'); // no role
const env = await initializeTestEnvironment({
  projectId: 'demo-labbaik',
  firestore: { host: '127.0.0.1', port: 8080 },
});
await env.withSecurityRulesDisabled(async (c) => {
  await setDoc(doc(c.firestore(), 'roles', localId), { roles: ['admin'] });
  await setDoc(doc(c.firestore(), 'secrets/admin'), { key: 'kunci-uji-coba-123' });
  await setDoc(doc(c.firestore(), 'roles', consultant), { roles: ['consultant'] });
  // Three people: one here now, one an hour ago, one two days ago.
  const day = (ago) => new Date(Date.now() - ago * 86400000).toLocaleDateString('en-CA');
  const used = (id, minutes, days) => setDoc(doc(c.firestore(), 'presence', id), {
    lastSeen: Timestamp.fromMillis(Date.now() - minutes * 60000), days,
  });
  await used('satu', 0, [day(1), day(0)]);
  await used('dua', 60, [day(0)]);
  await used('tiga', 2 * 1440, [day(2)]);
  // updatedAt runs against createdAt, so a wrong sort shows.
  const ask = (id, category, question, status, created, updated, name) => setDoc(
    doc(c.firestore(), 'consultations', id), {
      uid: 'siswa-uji', category, question, status, ...(name && { name }),
      createdAt: Timestamp.fromDate(new Date(created)),
      updatedAt: Timestamp.fromDate(new Date(updated)),
    },
  );
  await ask('dijawab', 'Akidah dan keimanan', 'Sudah dijawab?', 'answered', '2026-12-01', '2026-12-02');
  await ask('lama', 'Fikih dan ibadah', 'Pertanyaan lama', 'waiting', '2026-12-03', '2026-12-20', 'Aisyah');
  await ask('baru', 'Akidah dan keimanan', '<img src=x onerror="window.pwned=1">', 'waiting', '2026-12-10', '2026-12-10');
  await ask('rusak', 'Akidah dan keimanan', 'Status aneh', 'entah', '2026-12-01', '2026-12-01');
});
await env.cleanup();
console.log('seeded', localId);
