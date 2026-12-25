// Fills the LOCAL emulators with a test admin, for trying the dashboard.
import { initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { doc, setDoc } from 'firebase/firestore';

const response = await fetch(
  'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:signUp?key=demo',
  {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ email: 'admin@labbaik.test', password: 'uji-coba-123' }),
  },
);
const { localId } = await response.json();
const env = await initializeTestEnvironment({
  projectId: 'demo-labbaik',
  firestore: { host: '127.0.0.1', port: 8080 },
});
await env.withSecurityRulesDisabled(async (c) => {
  await setDoc(doc(c.firestore(), 'roles', localId), { roles: ['admin'] });
  await setDoc(doc(c.firestore(), 'secrets/admin'), { key: 'kunci-uji-coba-123' });
});
await env.cleanup();
console.log('seeded', localId);
