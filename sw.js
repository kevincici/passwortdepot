// Passwortdepot – Service Worker
// Zweck: Die App lässt sich installieren und startet auch ohne Internet.
// Er speichert NUR die Programmdateien (App, Symbole). Deine Tresor-Datei und deine Passwörter
// berührt er nie, und er sendet nichts irgendwohin.
// Strategie "zuerst Netz": Ist Internet da, kommt immer die neueste Version von GitHub;
// ohne Internet die zuletzt geladene Version.
const CACHE = 'passwortdepot-app-v5';
const FILES = ['./', './index.html', './manifest.webmanifest', './icon-192.png', './icon-512.png', './icon-maskable-512.png'];

self.addEventListener('install', e => {
  e.waitUntil(caches.open(CACHE).then(c => c.addAll(FILES)).then(() => self.skipWaiting()));
});

self.addEventListener('activate', e => {
  e.waitUntil(caches.keys()
    .then(keys => Promise.all(keys.filter(k => k !== CACHE).map(k => caches.delete(k))))
    .then(() => self.clients.claim()));
});

self.addEventListener('fetch', e => {
  const req = e.request;
  if (req.method !== 'GET' || new URL(req.url).origin !== self.location.origin) return;
  e.respondWith(
    // cache:'no-cache' = am Zwischenspeicher vorbei beim Server nachfragen, damit Updates sofort ankommen
    fetch(req, {cache: 'no-cache'})
      .then(res => { if (res.ok) { const copy = res.clone(); caches.open(CACHE).then(c => c.put(req, copy)); } return res; })
      .catch(() => caches.match(req, {ignoreSearch: true}).then(r => r || caches.match('./index.html')))
  );
});
