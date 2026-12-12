// Offline use, and the install hint for iPhone.
if ('serviceWorker' in navigator) {
  navigator.serviceWorker.register('sw.js').catch((e) => console.warn('offline off:', e));
  // The first launch loaded before the worker was in charge, so save what it
  // used. This picks up the renderer build this browser actually chose.
  window.addEventListener('flutter-first-frame', () => setTimeout(async () => {
    try {
      await navigator.serviceWorker.ready;
      const used = performance.getEntriesByType('resource')
        .map((e) => e.name)
        .filter((u) => u.startsWith(location.origin));
      const cache = await caches.open('workout');
      const urls = new Set(['./', 'manifest.json', 'favicon.png', 'sqlite3.wasm', 'drift_worker.js', ...used]);
      await Promise.all([...urls].map((u) => cache.add(u).catch(() => {})));
      console.log('offline ready');
    } catch (e) {
      console.warn('offline save failed:', e);
    }
  }, 3000));
}

const ios = /iPhone|iPad|iPod/.test(navigator.userAgent) ||
  (navigator.userAgent.includes('Macintosh') && navigator.maxTouchPoints > 1);
const installed = navigator.standalone ||
  window.matchMedia('(display-mode: standalone)').matches;
if (ios && !installed && !localStorage.getItem('installHintClosed')) {
  const bar = document.createElement('div');
  bar.id = 'install';
  bar.innerHTML = '<span>Install first: tap Share, then Add to Home Screen. The installed app keeps its own data.</span>' +
    '<button aria-label="Close">&times;</button>';
  bar.querySelector('button').onclick = () => {
    localStorage.setItem('installHintClosed', '1');
    bar.remove();
  };
  document.body.appendChild(bar);
}
