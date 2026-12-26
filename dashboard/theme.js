// Light or dark, remembered on this computer. Loaded before the page is drawn,
// so a dark page never flashes white.
const root = document.documentElement;
try { root.dataset.theme = localStorage.getItem('theme') ?? 'light'; } catch { /* blocked storage: stay light */ }
addEventListener('DOMContentLoaded', () => {
  document.getElementById('theme')?.addEventListener('click', () => {
    root.dataset.theme = root.dataset.theme === 'dark' ? 'light' : 'dark';
    try { localStorage.setItem('theme', root.dataset.theme); } catch { /* not remembered */ }
  });
});
