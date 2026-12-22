// Çevrimdışı açılış: sayfa ve kütüphaneler önbelleğe alınır. Supabase istekleri asla önbelleğe alınmaz.
const V = 'antrenman-v1';
const SHELL = ['/', '/manifest.webmanifest', '/icon-180.png', '/icon-192.png'];
const LIB = 'https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2';
const CDN_HOSTS = ['cdn.jsdelivr.net', 'fonts.googleapis.com', 'fonts.gstatic.com'];

self.addEventListener('install', e => e.waitUntil((async () => {
  const c = await caches.open(V);
  await c.addAll(SHELL);
  await c.add(LIB).catch(() => {});
  await self.skipWaiting();
})()));

self.addEventListener('activate', e => e.waitUntil((async () => {
  for (const k of await caches.keys()) if (k !== V) await caches.delete(k);
  await self.clients.claim();
})()));

async function networkFirst(req, isPage){ // güncel sürümü al; internet yoksa/yavaşsa önbellekten aç
  const c = await caches.open(V);
  const net = fetch(req).then(r => { if (r.ok) c.put(isPage ? '/' : req, r.clone()); return r; });
  const cached = await c.match(isPage ? '/' : req);
  if (!cached) return net;
  return Promise.race([net, new Promise(res => setTimeout(() => res(cached), 3000))]).catch(() => cached);
}
async function staleWhileRevalidate(req){
  const c = await caches.open(V);
  const cached = await c.match(req);
  const net = fetch(req).then(r => { if (r.ok || r.type === 'opaque') c.put(req, r.clone()); return r; });
  if (cached) { net.catch(() => {}); return cached; }
  return net;
}
self.addEventListener('fetch', e => {
  const req = e.request; if (req.method !== 'GET') return;
  const url = new URL(req.url);
  if (req.mode === 'navigate') e.respondWith(networkFirst(req, true));
  else if (url.origin === location.origin) e.respondWith(networkFirst(req, false));
  else if (CDN_HOSTS.includes(url.hostname)) e.respondWith(staleWhileRevalidate(req));
});
