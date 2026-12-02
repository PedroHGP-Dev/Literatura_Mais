const prefix = 'literatura-offline-' + self.registration.scope + '-';
const cacheName = prefix + '1';
const files = [
  'index.html',
  'flutter_bootstrap.js',
  'main.dart.js',
  'manifest.json',
  'favicon.png',
  'icons/Icon-192.png',
  'icons/Icon-512.png',
  'icons/Icon-maskable-192.png',
  'icons/Icon-maskable-512.png',
  'canvaskit/canvaskit.js',
  'canvaskit/canvaskit.wasm',
  'canvaskit/chromium/canvaskit.js',
  'canvaskit/chromium/canvaskit.wasm',
  'fonts/roboto/v32/KFOmCnqEu92Fr1Me4GZLCzYlKw.woff2',
  'fonts/notosanssymbols/v43/rP2up3q65FkAtHfwd-eIS2brbDN6gxP34F9jRRCe4W3gfQ8gb_VFRkzrbQ.woff2',
  'assets/AssetManifest.bin.json',
  'assets/FontManifest.json',
  'assets/fonts/MaterialIcons-Regular.otf',
  'assets/shaders/ink_sparkle.frag',
  'assets/shaders/stretch_effect.frag',
  'assets/assets/images/icon.png',
  'assets/assets/data/movimentos.json',
  'assets/assets/data/obras.json',
  'assets/assets/data/questoes.json',
];

self.addEventListener('install', (event) => {
  event.waitUntil((async () => {
    const cache = await caches.open(cacheName);
    await cache.addAll(files.map((file) => new Request(
      new URL(file, self.registration.scope), { cache: 'reload' }
    )));
    await self.skipWaiting();
  })());
});

self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    for (const name of await caches.keys()) {
      if (name.startsWith(prefix) && name !== cacheName) await caches.delete(name);
    }
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', (event) => {
  const request = event.request;
  if (request.method !== 'GET' || !request.url.startsWith(self.registration.scope)) return;
  const file = new URL(request.url).pathname.slice(new URL(self.registration.scope).pathname.length);
  if (request.mode !== 'navigate' && !files.includes(file)) return;

  event.respondWith((async () => {
    const cache = await caches.open(cacheName);
    const key = new URL(request.mode === 'navigate' ? 'index.html' : file, self.registration.scope);
    try {
      const response = await fetch(request);
      if (response.ok) {
        const update = cache.put(key, response.clone());
        await update.catch(() => {});
        return response;
      }
      return (await cache.match(key)) ?? response;
    } catch {
      return (await cache.match(key)) ?? Response.error();
    }
  })());
});
