// Network first, so a new version arrives on the next online launch. The saved
// copy answers when there is no signal, or a signal too weak to be useful.
const CACHE = 'workout';

self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', (e) => e.waitUntil(self.clients.claim()));

self.addEventListener('fetch', (event) => {
  const { request } = event;
  if (request.method !== 'GET' || !request.url.startsWith(self.location.origin)) return;
  event.respondWith((async () => {
    const cache = await caches.open(CACHE);
    const saved = await cache.match(request, { ignoreSearch: true });
    try {
      const signal = saved ? AbortSignal.timeout(4000) : undefined;
      const response = await fetch(request, { signal });
      if (response.status === 200) event.waitUntil(cache.put(request, response.clone()));
      return response;
    } catch (e) {
      if (saved) return saved;
      throw e;
    }
  })());
});
