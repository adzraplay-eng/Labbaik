// The Labbaik admin dashboard. What it may do is decided by firestore.rules,
// not here: this file only asks.
import { initializeApp } from 'https://www.gstatic.com/firebasejs/12.6.0/firebase-app.js';
import {
  connectAuthEmulator, getAuth, onAuthStateChanged, signInWithEmailAndPassword, signOut,
} from 'https://www.gstatic.com/firebasejs/12.6.0/firebase-auth.js';
import {
  Bytes, collection, connectFirestoreEmulator, deleteDoc, doc, getDoc, getFirestore,
  onSnapshot, serverTimestamp, setDoc,
} from 'https://www.gstatic.com/firebasejs/12.6.0/firebase-firestore.js';
import { consultation, element } from './consultation.js';
import { users } from './users.js';

const local = ['localhost', '127.0.0.1'].includes(location.hostname);
const $ = (id) => document.getElementById(id);
const say = (message) => { $('status').textContent = message; };
const onLoginPage = !!$('login-form');

// A database entry holds under 1 MB, so a PDF is stored in pieces.
const pieceSize = 900000;
const maxPdf = 15 * 1024 * 1024;

async function start() {
  // Hosting serves the project's web settings; locally the emulators are used.
  const config = local
    ? { apiKey: 'demo', projectId: 'demo-labbaik', authDomain: 'demo-labbaik.firebaseapp.com' }
    : await fetch('/__/firebase/init.json').then((r) => {
      if (!r.ok) throw new Error('no config');
      return r.json();
    });
  const app = initializeApp(config);
  const auth = getAuth(app);
  const db = getFirestore(app);
  if (local) {
    connectAuthEmulator(auth, 'http://127.0.0.1:9099', { disableWarnings: true });
    connectFirestoreEmulator(db, '127.0.0.1', 8080);
  }
  if (onLoginPage) loginPage(auth);
  else dashboard(auth, db);
}

function loginPage(auth) {
  const form = $('login-form');
  form.querySelector('fieldset').disabled = false;
  say('');
  onAuthStateChanged(auth, (user) => {
    if (user) location.replace('index.html');
  });
  // While one save runs, nothing else may change which material it is for.
  form.addEventListener('submit', async (event) => {
    event.preventDefault();
    say('');
    try {
      await signInWithEmailAndPassword(auth, form.email.value.trim(), form.password.value);
    } catch {
      say('Gagal masuk. Periksa email, kata sandi, dan internet.');
    }
  });
}

function dashboard(auth, db) {
  $('sign-out').addEventListener('click', () => signOut(auth));
  $('gate-exit').addEventListener('click', () => signOut(auth));
  let signedIn;
  onAuthStateChanged(auth, async (user) => {
    // Another tab changed account: drop the previous one's data.
    if (user && signedIn && signedIn !== user.uid) return location.reload();
    signedIn = user?.uid ?? signedIn;
    if (!user) {
      document.body.classList.add('gate');
      return location.replace('login.html');
    }
    let roles = [];
    try {
      roles = (await getDoc(doc(db, 'roles', user.uid))).data()?.roles ?? [];
    } catch {
      return say('Tidak bisa memeriksa akses. Periksa internet, lalu muat ulang.');
    }
    // A consultant is an admin who also answers questions.
    const consultant = roles.includes('consultant');
    if (!consultant && !roles.includes('admin')) {
      $('gate-exit').hidden = false;
      return say(`Akun ${user.email} tidak punya akses. ID akun: ${user.uid}`);
    }
    document.body.classList.toggle('consultant', consultant);
    document.body.classList.remove('gate');
    say('Masukkan kunci admin untuk mengubah data.');
    if (consultant) consultation(db, user);
    materials(db, user);
    users(db);
  });
}

function materials(db, user) {
  const keyForm = $('key-form');
  const form = $('material-form');
  const list = collection(db, 'pai_materials');
  let unlocked = false;
  let editing = null;
  let items = [];
  let lockTimer;
  let busy = false;
  let stall;

  // Offline behind a working Wi-Fi, a write waits for ever. Say so, but keep
  // the form locked: the save may still finish. Every step starts over.
  const watchSave = () => {
    clearTimeout(stall);
    stall = setTimeout(
      () => say('Belum ada jawaban dari server. Periksa internet. Jika tetap begini, muat ulang halaman.'),
      60000,
    );
  };

  const setUnlocked = (value) => {
    unlocked = value;
    form.querySelector('fieldset').disabled = !value || busy;
    render();
  };

  const reset = () => {
    editing = null;
    form.reset();
    form.date.value = new Date().toLocaleDateString('en-CA');
    $('material-heading').textContent = 'Tambah materi';
    $('material-save').textContent = 'Tambah materi';
    $('material-cancel').hidden = true;
    $('file-hint').textContent = 'Maks. 15 MB.';
  };

  const pieces = (fileId, n) => doc(db, 'pai_files', fileId, 'parts', String(n));

  async function removePieces(item) {
    for (let n = 0; n < (item?.fileParts ?? 0); n++) await deleteDoc(pieces(item.fileId, n));
  }

  // Returns the fields that point to the stored file.
  async function upload(file, bytes) {
    const fileId = doc(list).id;
    const fileParts = Math.ceil(bytes.length / pieceSize);
    try {
      for (let n = 0; n < fileParts; n++) {
        say(`Mengunggah PDF ${n + 1}/${fileParts}...`);
        const data = Bytes.fromUint8Array(bytes.subarray(n * pieceSize, (n + 1) * pieceSize));
        await setDoc(pieces(fileId, n), { data });
        watchSave();
      }
    } catch (error) {
      await removePieces({ fileId, fileParts }).catch(() => {});
      throw error;
    }
    return { fileId, fileName: file.name.slice(-200), fileParts };
  }

  keyForm.querySelector('fieldset').disabled = false;
  keyForm.addEventListener('submit', async (event) => {
    event.preventDefault();
    try {
      await setDoc(doc(db, 'admin_sessions', user.uid), {
        key: keyForm.key.value,
        at: serverTimestamp(),
      });
    } catch {
      return say('Kunci salah, atau tidak ada internet.');
    } finally {
      keyForm.reset();
    }
    say('Terbuka selama 1 jam.');
    setUnlocked(true);
    clearTimeout(lockTimer);
    lockTimer = setTimeout(() => {
      setUnlocked(false);
      say('Waktu habis. Masukkan kunci lagi.');
    }, 60 * 60 * 1000);
  });

  form.addEventListener('submit', async (event) => {
    event.preventDefault();
    if (busy) return;
    // Offline, a write would wait for ever instead of failing.
    if (!navigator.onLine) return say('Tidak ada internet.');
    busy = true;
    setUnlocked(unlocked);
    try {
      watchSave();
      await saveMaterial(editing);
    } finally {
      clearTimeout(stall);
      busy = false;
      setUnlocked(unlocked);
    }
  });

  async function saveMaterial(target) {
    const value = (name) => form.elements[name].value.trim();
    const file = form.elements.pdf.files[0];
    const old = items.find((item) => item.id === target);
    let bytes;
    if (file) {
      if (value('link')) return say('Isi tautan atau PDF, jangan keduanya.');
      if (file.size > maxPdf) return say('PDF terlalu besar. Maksimal 15 MB.');
      bytes = new Uint8Array(await file.arrayBuffer());
      if (String.fromCharCode(...bytes.subarray(0, 4)) !== '%PDF') return say('Berkas itu bukan PDF.');
    } else if (!value('link') && !old?.fileParts) {
      return say('Isi tautan atau pilih berkas PDF.');
    }
    const data = {
      title: value('title'),
      grade: value('grade'),
      section: value('section'),
      topic: value('topic'),
      link: value('link'),
      date: value('date'),
      description: value('description'),
      updatedBy: user.uid,
      updatedAt: serverTimestamp(),
    };
    try {
      // The pieces go first, so students never see a half-uploaded file.
      let stored = {};
      if (file) {
        stored = await upload(file, bytes);
      } else if (!data.link) {
        const { fileId, fileName, fileParts } = old;
        stored = { fileId, fileName, fileParts };
      }
      try {
        await setDoc(target ? doc(list, target) : doc(list), { ...data, ...stored });
      } catch (error) {
        if (file) await removePieces(stored).catch(() => {});
        throw error;
      }
      if (old?.fileId && old.fileId !== stored.fileId) await removePieces(old).catch(() => {});
      say('Tersimpan.');
      reset();
    } catch {
      say('Tidak tersimpan. Periksa isian, atau masukkan kunci lagi.');
    }
  }
  $('material-cancel').addEventListener('click', reset);

  function edit(item) {
    editing = item.id;
    for (const name of ['title', 'grade', 'section', 'topic', 'link', 'date', 'description']) {
      form.elements[name].value = item[name] ?? '';
    }
    $('material-heading').textContent = 'Ubah materi';
    $('material-save').textContent = 'Simpan perubahan';
    form.elements.pdf.value = '';
    $('file-hint').textContent = item.fileName
      ? `Berkas sekarang: ${item.fileName}. Pilih berkas baru untuk mengganti.`
      : 'Maks. 15 MB.';
    $('material-cancel').hidden = false;
    form.scrollIntoView({ behavior: 'smooth' });
  }

  async function remove(item) {
    if (!confirm(`Hapus materi "${item.title}"? Tidak bisa dikembalikan.`)) return;
    try {
      await deleteDoc(doc(list, item.id));
      await removePieces(item).catch(() => {});
      if (editing === item.id) reset();
      say('Terhapus.');
    } catch {
      say('Tidak terhapus. Masukkan kunci lagi.');
    }
  }

  const button = (label, onClick) => {
    const node = element('button', label);
    node.type = 'button';
    node.className = 'plain';
    node.disabled = !unlocked || busy;
    node.addEventListener('click', onClick);
    return node;
  };

  function render() {
    const rows = items.map((item) => {
      const row = element('tr');
      const title = element('td');
      const link = element(item.fileParts ? 'span' : 'a', item.title);
      if (item.link?.startsWith('https://')) link.href = item.link;
      link.target = '_blank';
      link.rel = 'noopener noreferrer';
      title.append(link);
      if (item.fileName) title.append(element('small', ` (PDF: ${item.fileName})`));
      const actions = element('td');
      actions.append(button('Ubah', () => edit(item)), button('Hapus', () => remove(item)));
      row.append(title, element('td', item.grade), element('td', item.section), element('td', item.date), actions);
      return row;
    });
    if (!rows.length) {
      const cell = element('td', 'Belum ada data.');
      cell.colSpan = 5;
      cell.className = 'empty';
      const row = element('tr');
      row.append(cell);
      rows.push(row);
    }
    $('material-rows').replaceChildren(...rows);
  }

  reset();
  onSnapshot(list, (snapshot) => {
    items = snapshot.docs
      .map((d) => ({ id: d.id, ...d.data() }))
      .sort((a, b) => (b.date ?? '').localeCompare(a.date ?? ''));
    render();
  }, () => say('Daftar materi tidak bisa dimuat.'));
}

start().catch(() => say('Belum terhubung ke server. Tidak ada yang bisa disimpan.'));
