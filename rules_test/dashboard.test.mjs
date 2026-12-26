// The dashboard in a real browser (headless Edge) against the local emulators.
// Run: npm run test:dashboard
import { spawn } from 'node:child_process';
import { mkdtempSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { after, before, test } from 'node:test';
import assert from 'node:assert/strict';
import { initializeTestEnvironment } from '@firebase/rules-unit-testing';
import {
  collection, doc, getDoc, getDocs, serverTimestamp, setDoc, Timestamp, updateDoc, writeBatch,
} from 'firebase/firestore';

await import('./seed.mjs');

const browser = process.env.BROWSER_PATH
  ?? 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe';
const work = mkdtempSync(join(tmpdir(), 'labbaik-dashboard-'));
const pdf = join(work, 'uji.pdf');
writeFileSync(pdf, Buffer.concat([Buffer.from('%PDF-1.4\n'), Buffer.alloc(2_000_000)]));

const sleep = (ms) => new Promise((done) => setTimeout(done, ms));
let edge, socket, id = 0;
const waiting = new Map();
const send = (method, params = {}) => new Promise((done) => {
  waiting.set(++id, done);
  socket.send(JSON.stringify({ id, method, params }));
});
const js = async (code) => (await send('Runtime.evaluate', {
  expression: code, awaitPromise: true, returnByValue: true,
})).result.result.value;

async function until(code, what) {
  for (let i = 0; i < 100; i++) {
    if (await js(code)) return;
    await sleep(200);
  }
  assert.fail(`timed out waiting for ${what}`);
}

const fill = (form, values) => js(`(() => {
  const f = document.getElementById('${form}');
  Object.entries(${JSON.stringify(values)}).forEach(([n, v]) => { f.elements[n].value = v; });
  f.requestSubmit();
})()`);
const status = `document.getElementById('status').textContent`;
const locked = `[document.querySelector('#material-form fieldset').disabled,
  [...document.querySelectorAll('#material-rows button')].every((b) => b.disabled)]`;

before(async () => {
  edge = spawn(browser, ['--headless', '--disable-gpu', '--remote-debugging-port=9334',
    `--user-data-dir=${join(work, 'profile')}`, 'about:blank']);
  let page;
  for (let i = 0; i < 50 && !page; i++) {
    await sleep(300);
    try {
      page = (await (await fetch('http://127.0.0.1:9334/json')).json()).find((t) => t.type === 'page');
    } catch { /* not up yet */ }
  }
  socket = new WebSocket(page.webSocketDebuggerUrl);
  await new Promise((done) => { socket.onopen = done; });
  socket.onmessage = (message) => {
    const data = JSON.parse(message.data);
    if (data.id) waiting.get(data.id)?.(data);
  };
  await send('Page.enable');
  await send('Network.enable');
  // The one-minute "no answer" wait is shortened to two seconds.
  await send('Page.addScriptToEvaluateOnNewDocument', {
    source: 'const wait = window.setTimeout; window.setTimeout = (f, ms, ...a) => wait(f, ms === 60000 ? 2000 : ms, ...a);',
  });
  await send('Page.navigate', { url: 'http://127.0.0.1:5055/login.html' });
  await until(`document.querySelector('#login-form fieldset')?.disabled === false`, 'sign-in form');
  await fill('login-form', { email: 'admin@labbaik.test', password: 'uji-coba-123' });
  await until(`location.pathname === '/index.html' && document.querySelector('#key-form fieldset')?.disabled === false`, 'dashboard');
  await fill('key-form', { key: 'kunci-uji-coba-123' });
  await until(`document.querySelector('#material-form fieldset').disabled === false`, 'unlock');
});

after(async () => {
  edge.kill();
  await env?.cleanup();
});

test('nothing can change which material a save is for', async () => {
  await fill('material-form', { title: 'Lain', link: 'https://example.com/a' });
  await until(`${status} === 'Tersimpan.'`, 'first save');

  const { result } = await send('DOM.getDocument');
  const input = await send('DOM.querySelector', { nodeId: result.root.nodeId, selector: 'input[name=pdf]' });
  await send('DOM.setFileInputFiles', { nodeId: input.result.nodeId, files: [pdf] });
  await js(`document.getElementById('status').textContent = ''`);
  await fill('material-form', { title: 'Berkas', link: '' });

  assert.deepEqual(await js(locked), [true, true]);
  await until(`${status} === 'Tersimpan.'`, 'upload');
  assert.deepEqual(await js(locked), [false, false]);
});

test('a save the server never answers is reported', async () => {
  await send('Network.setBlockedURLs', { urls: ['*127.0.0.1:8080*'] });
  await fill('material-form', { title: 'Diam', link: 'https://example.com/b' });
  await until(`${status}.startsWith('Belum ada jawaban')`, 'the warning');
  // Still locked: the save may yet finish.
  assert.equal((await js(locked))[0], true);
});

// ---- Konsultasi and FAQ ----

let env;
// Reads and writes past the rules, to check what the dashboard really stored.
async function stored(work) {
  env ??= await initializeTestEnvironment({
    projectId: 'demo-labbaik', firestore: { host: '127.0.0.1', port: 8080 },
  });
  let result;
  await env.withSecurityRulesDisabled(async (c) => { result = await work(c.firestore()); });
  return result;
}
const question = (qid) => stored(async (db) => (await getDoc(doc(db, 'consultations', qid))).data());
const messages = (qid) => stored(async (db) => (
  await getDocs(collection(db, 'consultations', qid, 'messages'))).docs.map((d) => d.data()));
const faqs = () => stored(async (db) => (await getDocs(collection(db, 'faq'))).docs.map((d) => d.data()));

async function eventually(check, what) {
  for (let i = 0; i < 50; i++) {
    if (await check()) return;
    await sleep(200);
  }
  assert.fail(`timed out waiting for ${what}`);
}

const seen = (selector) => js(`[...document.querySelectorAll('${selector}')]
  .filter((e) => e.getClientRects().length).map((e) => e.textContent.trim())`);
const rows = () => js(`[...document.querySelectorAll('#question-rows tr td:first-child')]
  .map((e) => e.textContent)`);
const openQuestion = (text) => js(`[...document.querySelectorAll('#question-rows button')]
  .find((b) => b.textContent === ${JSON.stringify(text)}).click()`);
const choose = (name, value) => js(`(() => {
  const select = document.getElementById('${name}');
  select.value = '${value}';
  select.dispatchEvent(new Event('change'));
})()`);
const typed = `document.getElementById('reply-form').elements.text.value`;
const xss = '<img src=x onerror="window.pwned=1">';

async function signInAs(email) {
  await send('Network.setBlockedURLs', { urls: [] });
  await js(`document.getElementById('sign-out').click()`);
  await until(`document.querySelector('#login-form fieldset')?.disabled === false`, 'sign-in form');
  await fill('login-form', { email, password: 'uji-coba-123' });
  await until(`location.pathname === '/index.html' && !document.getElementById('status').textContent.startsWith('Menghubungkan')`, 'dashboard');
}

test('an admin sees no Konsultasi or FAQ', async () => {
  await send('Network.setBlockedURLs', { urls: [] });
  await js(`location.reload()`);
  await sleep(500);
  await until(`document.querySelector('#key-form fieldset')?.disabled === false`, 'dashboard');
  assert.equal((await seen('.side a')).length, 5);
  await js(`location.hash = 'konsultasi'`);
  assert.deepEqual(await seen('section h1'), ['Materi PAI']);
  await js(`location.hash = ''`);
});

test('user counts and pies come from what the app reported', async () => {
  await js(`location.hash = 'pengguna'`);
  await until(`document.getElementById('count-total').textContent === '3'`, 'counts');
  assert.equal(await js(`document.getElementById('count-online').textContent`), '1');
  assert.equal(await js(`document.getElementById('count-offline').textContent`), '2');
  assert.deepEqual(await seen('#pie-now li'), ['Online: 1', 'Offline: 2']);
  const days = await seen('#pie-days li');
  assert.equal(days.length, 5);
  assert.deepEqual(days.map((d) => d.split(': ')[1]), ['0', '0', '1', '1', '2']);
  await js(`location.hash = ''`);
});

test('an account with no role sees only the refusal', async () => {
  await signInAs('siswa@labbaik.test');
  await until(`${status}.includes('tidak punya akses')`, 'refusal');
  assert.deepEqual(await seen('section, .side a, .key'), []);
});

test('a consultant sees every admin page, plus Konsultasi and FAQ', async () => {
  await js(`document.querySelector('#gate-exit button').click()`);
  await until(`document.querySelector('#login-form fieldset')?.disabled === false`, 'sign-in form');
  await fill('login-form', { email: 'rohis@labbaik.test', password: 'uji-coba-123' });
  await until(`location.pathname === '/index.html' && document.querySelector('#key-form fieldset')?.disabled === false`, 'dashboard');
  assert.equal((await seen('.side a')).length, 7);
  assert.equal((await seen('.key')).length, 1);
  assert.deepEqual(await seen('section h1'), ['Materi PAI']);
  await fill('key-form', { key: 'kunci-uji-coba-123' });
  await until(`document.querySelector('#material-form fieldset').disabled === false`, 'unlock');
  await js(`location.hash = 'konsultasi'`);
  await until(`document.querySelectorAll('#question-rows button').length === 3`, 'questions');
  assert.deepEqual(await seen('section h1'), ['Konsultasi']);
});

test('the oldest waiting question is first, and the filters work', async () => {
  assert.deepEqual(await rows(), ['Pertanyaan lama', xss, 'Sudah dijawab?']);
  await choose('filter-status', 'answered');
  assert.deepEqual(await rows(), ['Sudah dijawab?']);
  await choose('filter-status', '');
  await choose('filter-category', 'Fikih dan ibadah');
  assert.deepEqual(await rows(), ['Pertanyaan lama']);
  await choose('filter-category', '');
});

test('each question shows a name or Anonim', async () => {
  const names = () => js(`[...document.querySelectorAll('#question-rows tr td:nth-child(2)')]
    .map((e) => e.textContent)`);
  assert.deepEqual(await names(), ['Aisyah', 'Anonim', 'Anonim']);
});

test('a hidden page does not mark a question as seen', async () => {
  await js(`Object.defineProperty(document, 'visibilityState', { configurable: true, get: () => 'hidden' })`);
  await openQuestion('Pertanyaan lama');
  await sleep(1000);
  assert.equal((await question('lama')).status, 'waiting');
  await js(`delete document.visibilityState; document.dispatchEvent(new Event('visibilitychange'))`);
  await eventually(async () => (await question('lama')).status === 'consulting', 'seen once visible');
  // Back to how the next tests expect it.
  await stored((db) => updateDoc(doc(db, 'consultations', 'lama'), {
    status: 'waiting', updatedAt: Timestamp.fromDate(new Date('2026-12-20')),
  }));
  await openQuestion('Sudah dijawab?');
  await js(`location.reload()`);
  await sleep(500);
  await until(`document.querySelectorAll('#question-rows button').length === 3`, 'questions');
});

test('markup in a question shows as text', async () => {
  assert.equal(await js(`document.querySelectorAll('#question-rows img').length`), 0);
  assert.equal(await js('window.pwned ?? 0'), 0);
});

test('the thread names the asker', async () => {
  await openQuestion('Sudah dijawab?');
  assert.match(await js(`document.getElementById('thread-meta').textContent`), /^Anonim · Akidah dan keimanan · Sudah Dijawab/);
});

test('opening marks a waiting question, and leaves an answered one alone', async () => {
  const before = await question('dijawab');
  await openQuestion('Sudah dijawab?');
  await sleep(1000);
  assert.deepEqual(await question('dijawab'), before);

  await openQuestion('Pertanyaan lama');
  await eventually(async () => (await question('lama')).status === 'consulting', 'consulting');
  assert.ok((await question('lama')).updatedAt.toMillis() > Date.parse('2026-12-21'));
  assert.equal((await question('baru')).status, 'waiting');
});

test('a half-typed reply survives new data and belongs to its own question', async () => {
  await js(`document.getElementById('reply-form').elements.text.value = 'Setengah jadi'`);
  // The student writes again: back to waiting, and seen again at once.
  await stored((db) => updateDoc(doc(db, 'consultations', 'lama'), { status: 'waiting', updatedAt: serverTimestamp() }));
  await sleep(500);
  await eventually(async () => (await question('lama')).status === 'consulting', 'consulting again');
  assert.equal(await js(typed), 'Setengah jadi');
  await openQuestion(xss);
  assert.equal(await js(typed), '');
  await openQuestion('Pertanyaan lama');
  assert.equal(await js(typed), 'Setengah jadi');
});

test('sending asks first; cancel sends nothing, OK answers', async () => {
  await js(`window.asked = []; window.answer = false; window.confirm = (m) => { window.asked.push(m); return window.answer; }`);
  await fill('reply-form', { text: '  Boleh.  ', reference: ' QS 2:185 ' });
  await sleep(1000);
  assert.deepEqual(await js('window.asked'), ['Sudah dikonsultasikan dengan guru PAI?']);
  assert.deepEqual(await messages('lama'), []);
  assert.equal(await js(typed), '  Boleh.  ');

  // Pressed twice, one message.
  await js(`window.answer = true; const f = document.getElementById('reply-form'); f.requestSubmit(); f.requestSubmit();`);
  await until(`${status} === 'Balasan terkirim.'`, 'sent');
  const sent = await messages('lama');
  assert.equal(sent.length, 1);
  assert.equal(sent[0].from, 'staff');
  assert.equal(sent[0].text, 'Boleh.');
  assert.equal(sent[0].reference, 'QS 2:185');
  assert.equal((await question('lama')).status, 'answered');
  assert.equal(await js(typed), '');
  await until(`document.getElementById('messages').textContent.includes('Boleh.')`, 'the thread');
});

test('sending straight after opening a waiting question is not refused', async () => {
  await js(`window.confirm = () => true`);
  await send('Network.emulateNetworkConditions', {
    offline: false, latency: 1500, downloadThroughput: -1, uploadThroughput: -1,
  });
  await js(`(() => {
    document.getElementById('status').textContent = '';
    [...document.querySelectorAll('#question-rows button')]
      .find((b) => b.textContent === ${JSON.stringify(xss)}).click();
    const f = document.getElementById('reply-form');
    f.elements.text.value = 'Cepat';
    f.requestSubmit();
  })()`);
  // The shortened "no answer" warning may pass by first on this slow network.
  await until(`${status} !== '' && !${status}.startsWith('Belum ada jawaban')`, 'an outcome');
  assert.equal(await js(status), 'Balasan terkirim.');
  await send('Network.emulateNetworkConditions', {
    offline: false, latency: 0, downloadThroughput: -1, uploadThroughput: -1,
  });
  assert.equal((await question('baru')).status, 'answered');
  // The next tests work on this one.
  await openQuestion('Pertanyaan lama');
});

test('FAQ can be added, edited and deleted', async () => {
  await js(`location.hash = 'faq'; window.asked = []; window.confirm = (m) => { window.asked.push(m); return false; }`);
  await fill('faq-form', {
    category: 'Lainnya', question: 'Batal?', answer: 'Ya.', reference: '', explanation: '',
  });
  await sleep(1000);
  assert.deepEqual(await js('window.asked'), ['Sudah disetujui guru PAI?']);
  assert.deepEqual(await faqs(), []);
  await js(`window.confirm = () => true`);
  await fill('faq-form', {
    category: 'Lainnya', question: ' Apa itu iman? ', answer: ' Percaya. ', reference: '', explanation: '',
  });
  await eventually(async () => (await faqs()).length === 1, 'add');
  assert.equal((await faqs())[0].question, 'Apa itu iman?');
  assert.equal((await faqs())[0].answer, 'Percaya.');

  await until(`document.querySelectorAll('#faq-rows button').length === 2`, 'row');
  await js(`document.querySelector('#faq-rows button').click()`);
  await fill('faq-form', { answer: 'Yakin.' });
  await eventually(async () => (await faqs())[0].answer === 'Yakin.', 'edit');
  assert.equal((await faqs()).length, 1);

  await until(`!document.querySelector('#faq-form fieldset').disabled`, 'ready');
  // "Ubah" while a save is running is ignored.
  assert.equal(await js(`(() => {
    const fields = document.querySelector('#faq-form fieldset');
    fields.disabled = true;
    document.querySelector('#faq-rows button').click();
    fields.disabled = false;
    return document.getElementById('faq-heading').textContent;
  })()`), 'Tambah tanya jawab');
  await js(`window.confirm = () => true; document.querySelectorAll('#faq-rows button')[1].click()`);
  await eventually(async () => (await faqs()).length === 0, 'delete');
});

test('offline, a reply is refused and the text stays', async () => {
  const network = (offline) => send('Network.emulateNetworkConditions', {
    offline, latency: 0, downloadThroughput: -1, uploadThroughput: -1,
  });
  await js(`location.hash = 'konsultasi'; window.confirm = () => true`);
  await network(true);
  await fill('reply-form', { text: 'Nanti', reference: '' });
  assert.equal(await js(status), 'Tidak ada internet.');
  assert.equal(await js(typed), 'Nanti');
  await network(false);
  await sleep(1000);
  // Nothing was queued.
  assert.equal((await messages('lama')).length, 1);
});

test('a follow-up that lands during a send is not marked answered', async () => {
  // confirm() blocks the page, so the student's write goes through the emulator
  // synchronously ("Bearer owner" skips the rules).
  await js(`window.confirm = () => {
    const x = new XMLHttpRequest();
    x.open('PATCH', 'http://127.0.0.1:8080/v1/projects/demo-labbaik/databases/(default)/documents/consultations/lama?updateMask.fieldPaths=status&updateMask.fieldPaths=updatedAt', false);
    x.setRequestHeader('Authorization', 'Bearer owner');
    x.send(JSON.stringify({ fields: {
      status: { stringValue: 'waiting' }, updatedAt: { timestampValue: new Date().toISOString() },
    } }));
    window.wrote = x.status;
    return true;
  }`);
  await fill('reply-form', { text: 'Terlambat', reference: '' });
  await until(`${status} === 'Ada pesan baru, baca dulu.'`, 'the refusal');
  assert.equal(await js('window.wrote'), 200);
  assert.equal((await messages('lama')).length, 1);
  assert.notEqual((await question('lama')).status, 'answered');
  assert.equal(await js(typed), 'Terlambat');

  // Having seen it, the same reply goes through.
  await eventually(async () => (await question('lama')).status === 'consulting', 'seen');
  await sleep(500);
  await js(`window.confirm = () => true; document.getElementById('reply-form').requestSubmit()`);
  await until(`${status} === 'Balasan terkirim.'`, 'sent');
  assert.equal((await messages('lama')).length, 2);
  assert.equal((await question('lama')).status, 'answered');
});

const latency = (ms) => send('Network.emulateNetworkConditions', {
  offline: false, latency: ms, downloadThroughput: -1, uploadThroughput: -1,
});
const newQuestion = async (qid) => {
  await stored((db) => setDoc(doc(db, 'consultations', qid), {
    uid: 'siswa-uji', category: 'Lainnya', question: qid, status: 'waiting',
    createdAt: serverTimestamp(), updatedAt: serverTimestamp(),
  }));
  await until(`[...document.querySelectorAll('#question-rows button')]
    .some((b) => b.textContent === '${qid}')`, qid);
};
const hide = () => js(`Object.defineProperty(document, 'visibilityState', { configurable: true, get: () => 'hidden' })`);
const unhide = `delete document.visibilityState; document.dispatchEvent(new Event('visibilitychange'));`;
const submit = (text) => `{ const f = document.getElementById('reply-form');
  f.elements.text.value = '${text}'; f.requestSubmit(); }`;
const outcome = () => until(`!document.querySelector('#reply-form fieldset').disabled`, 'the send to end');

test('a follow-up that lands while "seen" is being saved is not marked answered', async () => {
  await newQuestion('susulan');
  // Hidden, so the thread loads without being marked yet.
  await hide();
  await openQuestion('susulan');
  await sleep(1000);
  await js(`window.asked = []; window.confirm = (m) => { window.asked.push(m); return true; };
    document.getElementById('status').textContent = ''`);
  await latency(3000);
  try {
    await js(`${unhide} ${submit('Terlalu cepat')}`);
    await stored((db) => {
      const batch = writeBatch(db);
      batch.set(doc(db, 'consultations/susulan/messages/lagi'), {
        from: 'user', author: 'siswa-uji', text: 'Tambahan', createdAt: serverTimestamp(),
      });
      batch.update(doc(db, 'consultations/susulan'), { status: 'waiting', updatedAt: serverTimestamp() });
      return batch.commit();
    });
    await outcome();
  } finally {
    await latency(0);
  }
  assert.equal(await js(status), 'Ada pesan baru, baca dulu.');
  assert.deepEqual(await js('window.asked'), []);
  assert.equal((await messages('susulan')).length, 1);
  assert.notEqual((await question('susulan')).status, 'answered');
});

test('no confirm appears over another question', async () => {
  await newQuestion('pindah');
  await js(`window.asked = []`);
  await latency(3000);
  try {
    await openQuestion('pindah');
    await js(submit('Jangan'));
    await openQuestion('susulan');
    await outcome();
  } finally {
    await latency(0);
  }
  assert.deepEqual(await js('window.asked'), []);
  assert.deepEqual(await messages('pindah'), []);
});

test('a thread on a panel that is not shown is not marked seen', async () => {
  await newQuestion('tersembunyi');
  await hide();
  await openQuestion('tersembunyi');
  await js(`location.hash = 'faq'`);
  await js(unhide);
  await sleep(1000);
  assert.equal((await question('tersembunyi')).status, 'waiting');
  await js(`location.hash = 'konsultasi'`);
  await eventually(async () => (await question('tersembunyi')).status === 'consulting', 'seen once shown');
});

// Someone else writes, and the same task then shows the tab for a moment, so
// "seen" runs on a screen that has not heard of it ("Bearer owner" skips rules).
const writeThenGlance = (qid, state) => js(`(() => {
  const x = new XMLHttpRequest();
  x.open('PATCH', 'http://127.0.0.1:8080/v1/projects/demo-labbaik/databases/(default)/documents/consultations/${qid}?updateMask.fieldPaths=status&updateMask.fieldPaths=updatedAt', false);
  x.setRequestHeader('Authorization', 'Bearer owner');
  x.send(JSON.stringify({ fields: {
    status: { stringValue: '${state}' }, updatedAt: { timestampValue: new Date().toISOString() },
  } }));
  ${unhide}
  Object.defineProperty(document, 'visibilityState', { configurable: true, get: () => 'hidden' });
  return x.status;
})()`);

for (const [name, qid, state] of [
  ['"seen" does not overwrite an answer from another staff', 'dijawab-orang', 'answered'],
  ['"seen" does not mark a follow-up that is not on screen yet', 'susulan-sembunyi', 'waiting'],
]) {
  test(name, async () => {
    await js(`location.hash = 'konsultasi'`);
    await newQuestion(qid);
    await hide();
    await openQuestion(qid);
    await sleep(1000);
    assert.equal(await writeThenGlance(qid, state), 200);
    await sleep(1500);
    assert.equal((await question(qid)).status, state);
    await js(unhide);
    // The failed check is not a refusal: the follow-up, now on screen, counts.
    if (state === 'waiting') {
      await eventually(async () => (await question(qid)).status === 'consulting', 'seen at the next look');
    }
  });
}
