// The Pengguna panel: who has the app open, and who opened it on each of the
// last five days. The app reports both (collection "presence"); nothing here
// is estimated.
import { collection, onSnapshot } from 'https://www.gstatic.com/firebasejs/12.6.0/firebase-firestore.js';

const $ = (id) => document.getElementById(id);
const online = 5 * 60 * 1000;
const colours = ['#067a46', '#eaaa08', '#1d9bd1', '#a15c07', '#65a30d'];

function node(tag, attributes = {}, text) {
  const svg = ['svg', 'path', 'circle', 'title'].includes(tag);
  const made = svg ? document.createElementNS('http://www.w3.org/2000/svg', tag) : document.createElement(tag);
  for (const [name, value] of Object.entries(attributes)) made.setAttribute(name, value);
  if (text !== undefined) made.textContent = text;
  return made;
}

// parts: [label, count, colour]
function pie(box, parts) {
  const total = parts.reduce((sum, [, count]) => sum + count, 0);
  if (!total) return $(box).replaceChildren('Belum ada data.');
  const chart = node('svg', { viewBox: '-1 -1 162 162', role: 'img', 'aria-label': parts.map(([l, c]) => `${l}: ${c}`).join(', ') });
  const point = (share) => {
    const angle = share * 2 * Math.PI - Math.PI / 2;
    return `${80 + 80 * Math.cos(angle)} ${80 + 80 * Math.sin(angle)}`;
  };
  let start = 0;
  for (const [label, count, fill] of parts) {
    if (!count) continue;
    const share = count / total;
    // One arc cannot draw a full circle.
    const slice = share === 1
      ? node('circle', { cx: 80, cy: 80, r: 80, fill })
      : node('path', { d: `M80 80L${point(start)}A80 80 0 ${share > 0.5 ? 1 : 0} 1 ${point(start + share)}Z`, fill });
    slice.append(node('title', {}, `${label}: ${count} (${Math.round(share * 100)}%)`));
    chart.append(slice);
    start += share;
  }
  const legend = node('ul');
  for (const [label, count, fill] of parts) {
    const item = node('li');
    const key = node('i');
    key.style.background = fill;
    item.append(key, `${label}: ${count}`);
    legend.append(item);
  }
  $(box).replaceChildren(chart, legend);
}

export function users(db) {
  let people = null;
  function render() {
    if (!people) return;
    const now = Date.now();
    const here = people.filter((p) => p.lastSeen && now - p.lastSeen.toMillis() < online).length;
    $('count-online').textContent = here;
    $('count-offline').textContent = people.length - here;
    $('count-total').textContent = people.length;
    pie('pie-now', [['Online', here, colours[0]], ['Offline', people.length - here, colours[1]]]);
    // Oldest first, ending today.
    pie('pie-days', colours.map((colour, i) => {
      const date = new Date();
      date.setDate(date.getDate() - (colours.length - 1 - i));
      const key = date.toLocaleDateString('en-CA');
      return [date.toLocaleDateString('id-ID', { day: 'numeric', month: 'short' }),
        people.filter((p) => p.days?.includes(key)).length, colour];
    }));
  }
  onSnapshot(collection(db, 'presence'), (snapshot) => {
    people = snapshot.docs.map((d) => d.data({ serverTimestamps: 'estimate' }));
    render();
  }, () => {
    for (const box of ['pie-now', 'pie-days']) $(box).textContent = 'Tidak bisa dimuat.';
  });
  // People go offline without anything changing in the database.
  setInterval(render, 30000);
}
