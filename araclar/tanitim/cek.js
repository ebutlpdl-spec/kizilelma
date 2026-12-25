// Örnek verili uygulamanın gerçek ekran görüntülerini alır.
// node cek.js <web klasörü> <çıktı klasörü> [grup adı ...]
const { chromium } = require('playwright');
const http = require('http'), fs = require('fs'), path = require('path');
const [kok, cikti, ...secili] = process.argv.slice(2);
const SAAT = Date.UTC(2026, 11, 23, 15, 41); // Çarşamba 18.41 (İstanbul)
const tur = { '.html': 'text/html', '.js': 'text/javascript', '.json': 'application/json', '.wasm': 'application/wasm', '.png': 'image/png' };
fs.mkdirSync(cikti, { recursive: true });

const gruplar = {
  ana: [async (s) => { await s.git('/ana'); await s.cek('ana'); await s.bul('Bugünün görevleri'); await s.cek('ana_gorev'); await s.bul('Kısayollar'); await s.cek('ana_alt'); }],
  hedef: ['?hedef', async (s) => { await s.bekle(8000); await s.cek('gunluk_hedef'); }],
  koyu: ['?koyu', async (s) => { await s.git('/ana'); await s.cek('koyu_ana'); await s.git('/takvim'); await s.cek('koyu_takvim'); await s.it('/istatistik'); await s.cek('koyu_istatistik'); }],
  mavi: ['?mavi', async (s) => { await s.git('/ana'); await s.cek('mavi_ana'); }],
  soru: [async (s) => { await s.it('/soru'); await s.arti(329, 17); await s.arti(385, 2); await s.arti(441, 1); await s.arti(591, 4); await s.cek('soru'); await s.bul('Yanlışların sebebi'); await s.cek('soru_alt'); }],
  odak: [async (s) => { await s.it('/odak'); await s.tikla(/Şu an çalıştığın ders/); await s.bekle(700); await s.tikla(/^Fizik/); await s.bekle(700); await s.cek('odak_hazir'); await s.tikla(/başlat/i); await s.bekle(1500); await s.ileri(18 * 60); await s.bekle(1500); await s.cek('odak_suren'); await s.ileri(33 * 60); await s.bekle(2500); await s.cek('odak_mola'); }],
  serbest: [async (s) => { await s.it('/odak'); await s.tikla(/^Serbest/); await s.bekle(500); await s.cek('odak_serbest_hazir'); await s.tikla(/başlat/i); await s.bekle(1200); await s.ileri(26 * 60 + 12); await s.bekle(1500); await s.cek('odak_serbest'); }],
  takvim: [async (s) => {
    await s.git('/takvim');
    for (const [ad, d] of [[/^Gün/, 'gun'], [/^3 gün/i, '3gun'], [/^Hafta/, 'hafta'], [/^Ay/, 'ay'], [/^Plan/, 'plan']]) {
      await s.tikla(/Görünüm/); await s.bekle(500); await s.tikla(ad); await s.bekle(900); await s.cek('takvim_' + d);
    }
  }],
  gorev: [async (s) => { await s.git('/takvim'); await s.tikla(/^Görev ekle/); await s.bekle(900); await s.cek('gorev_ekle'); }],
  gorevdetay: [async (s) => { await s.git('/takvim'); await s.tikla(/Hareket problemleri/); await s.bekle(900); await s.cek('gorev_detay'); }],
  program: [async (s) => { await s.it('/programlar'); await s.cek('programlar'); await s.tikla(/Program ekle/); await s.bekle(900); await s.cek('program_ekle'); }],
  defter: [async (s) => { await s.git('/defterler'); await s.cek('defter_yanlislar'); await s.tikla(/^İyi sorular/); await s.bekle(900); await s.cek('defter_iyi'); await s.tikla(/^Notlar/); await s.bekle(900); await s.cek('defter_notlar'); await s.tikla(/^Önemli/); await s.bekle(900); await s.cek('defter_onemli'); }],
  defterkayit: [async (s) => { await s.it('/defter-kaydi?defter=yanlislar&id=d0'); await s.cek('defter_kayit'); }],
  tekrar: [async (s) => { await s.it('/tekrar'); await s.cek('tekrar'); }],
  konutekrar: [async (s) => { await s.it('/konu-tekrari'); await s.tikla(/^AYT/); await s.bekle(500); await s.tikla(/^Matematik/); await s.bekle(700); await s.cek('konu_tekrari'); await s.it('/konu-tekrari/t2'); await s.cek('konu_plani'); }],
  aralik: [async (s) => { await s.it('/konu-tekrari'); await s.tikla(/Tekrar aralıkları/); await s.bekle(900); await s.cek('tekrar_araliklari'); }],
  kaynak: [async (s) => { await s.it('/kaynaklar'); await s.cek('kaynaklar'); await s.it('/kaynaklar/k1'); await s.cek('kaynak_detay'); }],
  deneme: [async (s) => { await s.it('/denemeler'); await s.cek('deneme_genel'); await s.bul('Çözüş kombinasyonları'); await s.cek('deneme_genel_alt'); await s.git('/ana'); await s.it('/denemeler'); await s.tikla(/^Branş/); await s.bekle(900); await s.cek('deneme_brans'); await s.bul('Çözüş stratejileri'); await s.cek('deneme_brans_alt'); await s.git('/ana'); await s.it('/denemeler'); await s.tikla(/^Özel/); await s.bekle(900); await s.cek('deneme_ozel'); }],
  denemeekle: [async (s) => { await s.it('/deneme-ekle?tur=genel&alan=TYT'); await s.doldur([[332, 31, 5, 4], [447, 4, 1, 0], [503, 4, 0, 1], [559, 3, 1, 1], [615, 5, 0, 0]]); await s.cek('deneme_ekle');  }],
  konular: [async (s) => { await s.it('/konular'); await s.tikla(/^Matematik/); await s.bekle(700); await s.cek('konular'); }],
  istatistik: [async (s) => { await s.it('/istatistik'); await s.cek('ist_1'); for (const [i, m] of [[2, 'Derslere göre'], [3, 'Yanlış sebepleri'], [4, 'Aylık görünüm'], [5, 'Son 7 gün']]) { await s.bul(m); await s.cek('ist_' + i); } }],
  uyku: [async (s) => { await s.it('/uyku'); await s.cek('uyku'); await s.bul('Hedefler'); await s.cek('uyku_alt'); }],
  oda: [async (s) => { await s.git('/oda'); await s.bekle(800); await s.cek('oda'); await s.bul('Bu hafta'); await s.cek('oda_alt'); }],
  odaseans: [async (s) => { await s.git('/oda'); await s.bekle(800); await s.tikla(/Birlikte seans başlat/); await s.bekle(900); await s.cek('oda_seans'); }],
  ayarlar: [async (s) => { await s.it('/ayarlar'); await s.cek('ayar_1'); for (const [i, m] of [[2, 'Odada görünenler'], [3, 'Görünüm'], [4, 'iPhone widget'], [5, 'Hesap ve veriler']]) { await s.bul(m); await s.cek('ayar_' + i); } }],
  hesap: [async (s) => { await s.it('/hesap'); await s.cek('hesap'); }],
};

(async () => {
  const sunucu = http.createServer((q, r) => {
    let u = decodeURIComponent(q.url.split('?')[0]); if (u === '/') u = '/index.html';
    const d = path.join(kok, u);
    if (!fs.existsSync(d)) { r.writeHead(404); return r.end(); }
    r.writeHead(200, { 'Content-Type': tur[path.extname(d)] || 'application/octet-stream' }); fs.createReadStream(d).pipe(r);
  }).listen(0);
  const port = sunucu.address().port;
  const b = await chromium.launch();
  const kuyruk = Object.entries(gruplar).filter(([k]) => !secili.length || secili.includes(k));
  const isci = async () => {
    for (let g; (g = kuyruk.shift());) {
      const [ad, t] = g; const is = t[t.length - 1]; const sorgu = t.length > 1 ? t[0] : '';
      const c = await b.newContext({ userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.0 Mobile/15E148 Safari/604.1', viewport: { width: 390, height: 786 }, deviceScaleFactor: 2, locale: 'tr-TR', timezoneId: 'Europe/Istanbul', serviceWorkers: 'block' });
      const p = await c.newPage(); p.setDefaultTimeout(8000);
      p.on('pageerror', (e) => console.log('HATA', ad, String(e).slice(0, 200)));
      await p.addInitScript((hedef) => {
        Object.defineProperty(navigator, 'platform', { get: () => 'iPhone' });
        // Bildirimi açmış birinin telefonu gibi görünsün.
        Object.defineProperty(navigator, 'standalone', { get: () => true });
        Object.defineProperty(Notification, 'permission', { get: () => 'granted' });
        const abone = { endpoint: 'ornek' };
        Object.defineProperty(navigator.serviceWorker, 'getRegistration', { value: async () => ({ pushManager: { getSubscription: async () => abone } }) });
        const G = Date; let kay = hedef - G.now(); window.__ileri = (sn) => { kay += sn * 1000; };
        window.Date = class extends G { constructor(...a) { if (a.length) super(...a); else super(G.now() + kay); } static now() { return G.now() + kay; } };
      }, SAAT);
      const s = {
        bekle: (ms) => p.waitForTimeout(ms),
        git: async (y) => { await p.evaluate((y) => window.git(y), y); await p.waitForTimeout(1400); },
        it: async (y) => { await p.evaluate((y) => window.it(y), y); await p.waitForTimeout(1600); },
        bul: async (m) => { await p.evaluate((m) => window.bul(m), m); await p.waitForTimeout(1300); },
        ileri: (sn) => p.evaluate((x) => window.__ileri(x), sn),
        arti: async (y, n) => { for (let i = 0; i < n; i++) { await p.mouse.click(333, y); await p.waitForTimeout(60); } },
        doldur: async (l) => { for (const [y, ...v] of l) for (const [i, x] of [215, 274, 332].entries()) { await p.mouse.click(x, y); await p.waitForTimeout(150); await p.keyboard.type(String(v[i])); await p.waitForTimeout(80); } },
        tikla: async (re) => {
          // Adı uyan en küçük öğenin ortasına dokunur.
          const k = await p.evaluate(([kaynak, f]) => {
            const re = new RegExp(kaynak, f); let en = null;
            for (const e of document.querySelectorAll('flt-semantics,flt-semantics *')) {
              const m = (e.getAttribute('aria-label') || e.textContent || '').trim(); if (!re.test(m)) continue;
              const r = e.getBoundingClientRect(); if (r.width < 8 || r.bottom < 0 || r.top > innerHeight) continue;
              const dugme = e.closest('[role=button],[role=tab],[role=radio],[role=menuitemcheckbox],[role=menuitem],[role=checkbox]');
              const a = r.width * r.height + (dugme ? 0 : 1e6);
              if (!en || a < en.a) en = { a, x: r.x + r.width / 2, y: r.y + r.height / 2 };
            }
            return en;
          }, [re.source, re.flags]);
          if (!k) throw new Error('bulunamadı: ' + re);
          await p.mouse.click(k.x, k.y); await p.waitForTimeout(300);
        },
        cek: async (d) => { await p.mouse.move(389, 1); await p.waitForTimeout(400); await p.screenshot({ path: path.join(cikti, d + '.png') }); },
      };
      try {
        await p.goto(`http://localhost:${port}/${sorgu}`, { timeout: 60000 });
        await p.waitForFunction(() => window.git, null, { timeout: 60000 });
        await p.waitForTimeout(3500);
        await p.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
        await p.waitForTimeout(500);
        await is(s); console.log('tamam', ad);
      } catch (e) { console.log('OLMADI', ad, String(e).split('\n')[0]); await p.screenshot({ path: path.join(cikti, '_hata_' + ad + '.png') }).catch(() => {}); }
      await c.close();
    }
  };
  await Promise.all([isci(), isci(), isci(), isci()]);
  await b.close(); sunucu.close();
})();
