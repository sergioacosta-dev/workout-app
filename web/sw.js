// Offline use. Each build is saved whole under its own name and served from
// there, so old and new files never mix and a weak signal cannot leave a
// half-loaded app. A new build downloads in the background and takes over the
// next time the app is opened. tool/build_web.sh fills in BUILD and FILES.
const BUILD = '__BUILD__';
const FILES = __FILES__;
const CACHE = 'workout-' + BUILD;

self.addEventListener('install', (event) => event.waitUntil((async () => {
  const cache = await caches.open(CACHE);
  // All or nothing: if one download fails, the old build stays in charge.
  await cache.addAll(FILES.map((f) => new Request(f, { cache: 'no-cache' })));
})()));

self.addEventListener('activate', (event) => event.waitUntil((async () => {
  for (const name of await caches.keys()) {
    if (name !== CACHE) await caches.delete(name);
  }
  await self.clients.claim();
})()));

self.addEventListener('fetch', (event) => {
  const { request } = event;
  if (request.method !== 'GET' || !request.url.startsWith(self.location.origin)) return;
  event.respondWith((async () => {
    const cache = await caches.open(CACHE);
    const saved = await cache.match(request.mode === 'navigate' ? './' : request,
      { ignoreSearch: true });
    return saved || fetch(request);
  })());
});
