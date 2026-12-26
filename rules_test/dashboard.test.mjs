// The dashboard in a real browser (headless Edge) against the local emulators.
// Run: npm run test:dashboard
import { spawn } from 'node:child_process';
import { mkdtempSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { after, before, test } from 'node:test';
import assert from 'node:assert/strict';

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

after(() => edge.kill());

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
