// Offline use, and the install hint for iPhone.
if ('serviceWorker' in navigator) {
  navigator.serviceWorker.register('sw.js').catch((e) => console.warn('offline off:', e));
}

const ios = /iPhone|iPad|iPod/.test(navigator.userAgent) ||
  (navigator.userAgent.includes('Macintosh') && navigator.maxTouchPoints > 1);
const installed = navigator.standalone ||
  window.matchMedia('(display-mode: standalone)').matches;
if (ios && !installed && !sessionStorage.getItem('installHintClosed')) {
  const bar = document.createElement('div');
  bar.id = 'install';
  bar.innerHTML = '<span>Install first: tap Share, then Add to Home Screen. In a browser tab your workouts can be lost.</span>' +
    '<button aria-label="Close">&times;</button>';
  bar.querySelector('button').onclick = () => {
    sessionStorage.setItem('installHintClosed', '1');
    bar.remove();
  };
  document.body.appendChild(bar);
}
