// Kızılelma önbelleği (service worker).
//
// - Sayfa kabuğu (index.html, flutter_bootstrap.js, manifest, version.json):
//   önce internetten denenir (yeni sürüm hemen gelsin), internet yoksa ya da
//   2,5 saniyede cevap gelmezse önbellekteki sürüm açılır.
// - Adında içerik özeti olan dosyalar (main.dart.ab12cd34.js gibi): hiç
//   değişmedikleri için doğrudan önbellekten verilir.
// - Diğer dosyalar (çizim motoru, sqlite3.wasm, simgeler): önce önbellekten
//   verilir, arka planda yenilenir.
// - Yeni sürüm yayınlanınca, artık kullanılmayan eski dosyalar silinir.
'use strict';

const ONBELLEK = 'kizilelma-v1';
const KAPSAM = new URL(self.registration.scope);
const KABUK = /(\/|index\.html|flutter_bootstrap\.js|manifest\.json|version\.json|precache_manifest\.json)$/;
const OZETLI = /\.[0-9a-f]{8}(\.[A-Za-z0-9]+)?$/;

self.addEventListener('install', () => self.skipWaiting());

self.addEventListener('activate', (olay) => {
  olay.waitUntil((async () => {
    for (const ad of await caches.keys()) {
      if (ad !== ONBELLEK) await caches.delete(ad);
    }
    await self.clients.claim();
    await eskileriTemizle();
  })());
});

self.addEventListener('fetch', (olay) => {
  const istek = olay.request;
  if (istek.method !== 'GET') return;
  const adres = new URL(istek.url);
  if (adres.origin !== KAPSAM.origin || !adres.pathname.startsWith(KAPSAM.pathname)) return;

  if (istek.mode === 'navigate' || KABUK.test(adres.pathname)) {
    olay.respondWith(onceInternet(istek, olay));
  } else if (OZETLI.test(adres.pathname)) {
    olay.respondWith(onceOnbellek(istek));
  } else {
    olay.respondWith(onbellekSonraYenile(istek, olay));
  }
});

async function sakla(istek, cevap) {
  if (cevap && cevap.ok && cevap.type === 'basic') {
    const kopya = cevap.clone();
    const o = await caches.open(ONBELLEK);
    await o.put(istek, kopya);
  }
  return cevap;
}

async function onceInternet(istek, olay) {
  const o = await caches.open(ONBELLEK);
  const internet = fetch(istek, { cache: 'no-cache' }).then(async (c) => {
    await sakla(istek, c);
    // Yeni bir sürüm geldiyse kullanılmayan eski dosyaları sil.
    if (new URL(istek.url).pathname.endsWith('flutter_bootstrap.js')) {
      olay.waitUntil(eskileriTemizle());
    }
    return c;
  });
  const eski = await o.match(istek, { ignoreSearch: true });
  if (!eski) return internet;
  // İnternet yavaşsa beklemeden önbellektekini aç.
  const zamanAsimi = new Promise((coz) => setTimeout(() => coz(eski), 2500));
  try {
    return await Promise.race([internet, zamanAsimi]);
  } catch (e) {
    return eski;
  }
}

async function onceOnbellek(istek) {
  const o = await caches.open(ONBELLEK);
  const var_ = await o.match(istek);
  if (var_) return var_;
  return sakla(istek, await fetch(istek));
}

async function onbellekSonraYenile(istek, olay) {
  const o = await caches.open(ONBELLEK);
  const eski = await o.match(istek);
  const yeni = fetch(istek).then((c) => sakla(istek, c));
  if (eski) {
    olay.waitUntil(yeni.catch(() => {}));
    return eski;
  }
  return yeni;
}

// precache_manifest.json, derlemedeki dosyaların listesini verir. Önbellekte
// olup bu listede olmayan (eski sürüme ait) dosyalar silinir.
async function eskileriTemizle() {
  try {
    const c = await fetch(new URL('precache_manifest.json', KAPSAM), { cache: 'no-store' });
    if (!c.ok) return;
    const liste = await c.json();
    const gecerli = new Set((liste.entries || []).map((g) => new URL(g.url, KAPSAM).pathname));
    const o = await caches.open(ONBELLEK);
    for (const istek of await o.keys()) {
      const yol = new URL(istek.url).pathname;
      if (KABUK.test(yol)) continue;
      if (!gecerli.has(yol)) await o.delete(istek);
    }
  } catch (e) {
    // Liste alınamazsa bir şey silme.
  }
}

// ---- Web bildirimi (Web Push) ----
// Sunucu (supabase/functions/push-gonder) zamanı gelen bildirimi gönderir; uygulama
// kapalıyken de burası çalışır. iPhone, her gönderilen bildirimin gösterilmesini ister.
self.addEventListener('push', (olay) => {
  let v = { baslik: 'Kızılelma', govde: '', anahtar: undefined };
  try {
    if (olay.data) v = Object.assign(v, olay.data.json());
  } catch (e) {
    // Bozuk veri gelirse varsayılan başlıkla göster.
  }
  olay.waitUntil(self.registration.showNotification(v.baslik || 'Kızılelma', {
    body: v.govde || '',
    tag: v.anahtar || undefined,
    icon: new URL('icons/Icon-192.png', KAPSAM).href,
    badge: new URL('icons/Icon-192.png', KAPSAM).href,
  }));
});

self.addEventListener('notificationclick', (olay) => {
  olay.notification.close();
  olay.waitUntil((async () => {
    const pencereler = await self.clients.matchAll({ type: 'window', includeUncontrolled: true });
    for (const p of pencereler) {
      if (p.url.startsWith(KAPSAM.href) && 'focus' in p) return p.focus();
    }
    return self.clients.openWindow(KAPSAM.href);
  })());
});
