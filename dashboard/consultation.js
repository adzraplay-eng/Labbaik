// The Konsultasi and FAQ panels, for Rohis members and admins. firestore.rules
// decides what they may do.
import {
  addDoc, collection, deleteDoc, doc, getDocFromServer, getDocsFromServer, onSnapshot, runTransaction, serverTimestamp, updateDoc,
} from 'https://www.gstatic.com/firebasejs/12.6.0/firebase-firestore.js';

// Text is always added as text, never as HTML.
export function element(tag, text) {
  const node = document.createElement(tag);
  if (text !== undefined) node.textContent = text;
  return node;
}

const categories = [
  'Akidah dan keimanan',
  'Fikih dan ibadah',
  'Akhlak dan adab',
  'Muamalah dan hubungan sosial',
  'Permasalahan sehari-hari',
  'Keluarga dan hubungan antarmanusia',
  'Lainnya',
];
// In queue order.
const statuses = {
  waiting: 'Menunggu Diproses',
  consulting: 'Sedang Diproses',
  answered: 'Sudah Dijawab',
};

const $ = (id) => document.getElementById(id);
const say = (message) => {
  $('status').textContent = message;
  $('status').scrollIntoView({ block: 'nearest' });
};
const millis = (time) => time?.toMillis() ?? Date.now();
const asker = (item) => (typeof item.name === 'string' && item.name) || 'Anonim';
const when = (time) => (time ? time.toDate().toLocaleDateString('id-ID', { dateStyle: 'medium' }) : '');

function button(label, onClick, className = 'plain') {
  const node = element('button', label);
  node.type = 'button';
  node.className = className;
  node.addEventListener('click', onClick);
  return node;
}

function fillRows(body, rows, columns) {
  if (!rows.length) {
    const cell = element('td', 'Belum ada data.');
    cell.colSpan = columns;
    cell.className = 'empty';
    const row = element('tr');
    row.append(cell);
    rows.push(row);
  }
  $(body).replaceChildren(...rows);
}

// One write at a time. Offline it would wait for ever, and so would a server
// that never answers: the first is refused, the second reported.
async function save(form, work, done, failed) {
  const fields = form.querySelector('fieldset');
  if (fields.disabled) return;
  if (!navigator.onLine) return say('Tidak ada internet.');
  fields.disabled = true;
  const stall = setTimeout(
    () => say('Belum ada jawaban dari server. Periksa internet. Jika tetap begini, muat ulang halaman.'),
    60000,
  );
  try {
    say((await work()) ?? done);
  } catch {
    say(failed);
  } finally {
    clearTimeout(stall);
    fields.disabled = false;
  }
}

export function consultation(db, user) {
  for (const select of [$('filter-category'), $('faq-form').elements.category]) {
    select.append(...categories.map((name) => new Option(name, name)));
  }
  $('filter-status').append(...Object.entries(statuses).map(([value, label]) => new Option(label, value)));
  questions(db, user);
  faq(db, user);
}

function questions(db, user) {
  const list = collection(db, 'consultations');
  const form = $('reply-form');
  // Half-typed replies, one per question, so none reaches the wrong student.
  const drafts = new Map();
  let items = [];
  let openId = null;
  let stop = () => {};
  let refused = null;
  // "Seen" writes still on their way, by question.
  const seeing = new Map();
  // The asker's message ids in the open thread: null until loaded. firstLoad
  // resolves with the first ones.
  let askerIds = null;
  let firstLoad = null;
  let loaded = () => {};
  const fromAsker = (snapshot) => snapshot.docs.filter((d) => d.data().from === 'user').map((d) => d.id);

  const current = () => items.find((item) => item.id === openId);

  // Seen by staff: a waiting question on screen becomes consulting. A
  // transaction, because a plain write queued on bad Wi-Fi would land later on
  // top of an answer or a follow-up.
  function markSeen() {
    const item = current();
    // Not while the tab is hidden or another panel is shown.
    if (document.visibilityState !== 'visible' || !$('thread').checkVisibility()) return;
    if (item?.status !== 'waiting' || item.id === refused || seeing.has(item.id) || !navigator.onLine) return;
    const ref = doc(list, item.id);
    seeing.set(item.id, runTransaction(db, async (transaction) => {
      const data = (await transaction.get(ref)).data();
      // Changed since it was drawn: the next snapshot tries again.
      if (data?.status !== 'waiting' || !data.updatedAt.isEqual(item.updatedAt)) return;
      transaction.update(ref, { status: 'consulting', updatedAt: serverTimestamp() });
    }).catch((error) => {
      // A dropped connection may be tried again, a refusal not.
      if (error.code !== 'permission-denied') return;
      refused = item.id;
      say('Status tidak bisa diubah.');
    }).finally(() => seeing.delete(item.id)));
  }

  function renderList() {
    const status = $('filter-status').value;
    const category = $('filter-category').value;
    const rows = items
      .filter((item) => (!status || item.status === status) && (!category || item.category === category))
      .map((item) => {
        const row = element('tr');
        const title = element('td');
        const open_ = button(item.question, () => open(item.id), 'plain question');
        if (item.id === openId) open_.setAttribute('aria-current', 'true');
        title.append(open_);
        row.append(title, element('td', asker(item)), element('td', item.category), element('td', statuses[item.status]),
          element('td', when(item.createdAt)));
        return row;
      });
    fillRows('question-rows', rows, 5);
  }

  function renderThread() {
    const item = current();
    $('thread').hidden = !item;
    if (!item) return;
    $('thread-meta').textContent = `${asker(item)} · ${item.category} · ${statuses[item.status]} · ${when(item.createdAt)}`;
    $('thread-question').textContent = item.question;
  }

  function renderMessages(messages) {
    $('messages').replaceChildren(...messages.map((message) => {
      const node = element('li');
      node.className = message.from === 'staff' ? 'staff' : '';
      node.append(
        element('strong', message.from === 'staff' ? 'Tim Rohis' : 'Penanya'),
        element('p', message.text),
      );
      if (message.reference) node.append(element('small', `Rujukan: ${message.reference}`));
      return node;
    }));
  }

  const keepDraft = () => {
    if (openId) drafts.set(openId, [form.elements.text.value, form.elements.reference.value]);
  };

  function open(id) {
    keepDraft();
    stop();
    openId = id;
    refused = null;
    // Let a send still waiting on the last thread end.
    loaded([]);
    askerIds = null;
    let failLoad;
    firstLoad = new Promise((done, fail) => { loaded = done; failLoad = fail; });
    firstLoad.catch(() => {});
    [form.elements.text.value, form.elements.reference.value] = drafts.get(id) ?? ['', ''];
    renderMessages([]);
    renderList();
    renderThread();
    stop = onSnapshot(collection(list, id, 'messages'), (snapshot) => {
      askerIds = fromAsker(snapshot);
      loaded(askerIds);
      renderMessages(snapshot.docs
        .map((d) => d.data({ serverTimestamps: 'estimate' }))
        .sort((a, b) => millis(a.createdAt) - millis(b.createdAt)));
    }, (error) => {
      failLoad(error);
      say('Percakapan tidak bisa dimuat.');
    });
    markSeen();
    $('thread').scrollIntoView({ behavior: 'smooth', block: 'nearest' });
  }

  form.addEventListener('submit', (event) => {
    event.preventDefault();
    const id = openId;
    const text = form.elements.text.value.trim();
    const reference = form.elements.reference.value.trim();
    if (!id || form.querySelector('fieldset').disabled) return;
    if (!text) return say('Tulis balasannya dulu.');
    // The asker's messages on screen at the click, or the first to load.
    const known = askerIds ?? firstLoad;
    save(form, async () => {
      const before = new Set(await known);
      // Our own "seen" write first, or its time would look like a new message.
      await seeing.get(id);
      // What is there now. confirm() holds back new data, so read it first.
      const seen = (await getDocFromServer(doc(list, id))).data()?.updatedAt;
      // A follow-up during that wait hides behind our own "seen" time.
      const latest = fromAsker(await getDocsFromServer(collection(list, id, 'messages')));
      // Never ask over another question.
      if (openId !== id) return '';
      if (latest.some((mid) => !before.has(mid))) return 'Ada pesan baru, baca dulu.';
      if (!confirm('Sudah dikonsultasikan dengan guru PAI?')) return '';
      // A follow-up nobody has read must not end up marked answered.
      const sent = await runTransaction(db, async (transaction) => {
        const snapshot = await transaction.get(doc(list, id));
        if (!seen || !snapshot.data().updatedAt.isEqual(seen)) return false;
        transaction.set(doc(collection(list, id, 'messages')), {
          from: 'staff',
          author: user.uid,
          text,
          ...(reference && { reference }),
          createdAt: serverTimestamp(),
        });
        transaction.update(doc(list, id), { status: 'answered', updatedAt: serverTimestamp() });
        return true;
      });
      if (!sent) return 'Ada pesan baru, baca dulu.';
      drafts.delete(id);
      // Another question may be on screen by now; leave its text alone.
      if (openId === id) form.reset();
    }, 'Balasan terkirim.', 'Tidak terkirim. Coba lagi.');
  });

  $('filter-status').addEventListener('change', renderList);
  $('filter-category').addEventListener('change', renderList);
  addEventListener('online', markSeen);
  document.addEventListener('visibilitychange', markSeen);
  addEventListener('hashchange', markSeen);

  const order = Object.keys(statuses);
  onSnapshot(list, (snapshot) => {
    items = snapshot.docs
      .map((d) => ({ id: d.id, ...d.data({ serverTimestamps: 'estimate' }) }))
      // A damaged document is left out rather than breaking the list.
      .filter((item) => statuses[item.status] && typeof item.question === 'string')
      .sort((a, b) => order.indexOf(a.status) - order.indexOf(b.status)
        || millis(a.createdAt) - millis(b.createdAt));
    renderList();
    renderThread();
    markSeen();
  }, () => say('Daftar pertanyaan tidak bisa dimuat.'));
}

function faq(db, user) {
  const list = collection(db, 'faq');
  const form = $('faq-form');
  const names = ['category', 'question', 'answer', 'reference', 'explanation'];
  let editing = null;

  const reset = () => {
    editing = null;
    form.reset();
    $('faq-heading').textContent = 'Tambah tanya jawab';
    $('faq-save').textContent = 'Tambah';
    $('faq-cancel').hidden = true;
  };

  function edit(item) {
    // A save in progress resets the form when it ends.
    if (form.querySelector('fieldset').disabled) return;
    editing = item.id;
    for (const name of names) form.elements[name].value = item[name] ?? '';
    $('faq-heading').textContent = 'Ubah tanya jawab';
    $('faq-save').textContent = 'Simpan perubahan';
    $('faq-cancel').hidden = false;
    form.scrollIntoView({ behavior: 'smooth' });
  }

  async function remove(item) {
    if (!confirm(`Hapus tanya jawab "${item.question}"? Tidak bisa dikembalikan.`)) return;
    if (!navigator.onLine) return say('Tidak ada internet.');
    try {
      await deleteDoc(doc(list, item.id));
      if (editing === item.id) reset();
      say('Terhapus.');
    } catch {
      say('Tidak terhapus. Coba lagi.');
    }
  }

  form.addEventListener('submit', (event) => {
    event.preventDefault();
    const data = Object.fromEntries(names.map((name) => [name, form.elements[name].value.trim()]));
    if (!data.question || !data.answer) return say('Isi pertanyaan dan jawaban.');
    if (form.querySelector('fieldset').disabled || !confirm('Sudah disetujui guru PAI?')) return;
    save(form, async () => {
      const entry = { ...data, updatedBy: user.uid, updatedAt: serverTimestamp() };
      // Update, so an entry someone else deleted is not brought back.
      await (editing ? updateDoc(doc(list, editing), entry) : addDoc(list, entry));
      reset();
    }, 'Tersimpan.', 'Tidak tersimpan. Periksa isian, lalu coba lagi.');
  });
  $('faq-cancel').addEventListener('click', reset);

  form.querySelector('fieldset').disabled = false;
  reset();
  onSnapshot(list, (snapshot) => {
    const rows = snapshot.docs
      .map((d) => ({ id: d.id, ...d.data() }))
      .sort((a, b) => `${a.category} ${a.question}`.localeCompare(`${b.category} ${b.question}`))
      .map((item) => {
        const row = element('tr');
        const actions = element('td');
        actions.append(button('Ubah', () => edit(item)), button('Hapus', () => remove(item)));
        row.append(element('td', item.question), element('td', item.category), actions);
        return row;
      });
    fillRows('faq-rows', rows, 3);
  }, () => say('Daftar tanya jawab tidak bisa dimuat.'));
}
