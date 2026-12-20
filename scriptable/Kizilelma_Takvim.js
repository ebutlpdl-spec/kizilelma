// Kızılelma — Takvim widget'ı (iPhone, Scriptable uygulaması için)
// Kurulum: docs/iPhone_Widget.md (widget kodu gerekir)
// Gösterir: bu haftanın günleri (yeşil nokta: hepsi yapıldı, turuncu: yapılmayan var), sıradaki görevler,
// bugün ve yarının görevleri. Sadece görev başlığı, ders, saat ve süre okunur.

// ---- Ortak kısım (iki Kızılelma widget'ında da aynıdır) ----
const SAAT_DILIMI = "Europe/Istanbul";
const AYLAR = ["Ocak", "Şubat", "Mart", "Nisan", "Mayıs", "Haziran", "Temmuz", "Ağustos", "Eylül", "Ekim", "Kasım", "Aralık"];
const GUNLER = ["Pazar", "Pazartesi", "Salı", "Çarşamba", "Perşembe", "Cuma", "Cumartesi"];
const ANAHTAR = "kizilelma_widget_kodu";   // Anahtarlıkta saklanır, bir kez girilir
const ONBELLEK = "kizilelma_";            // İnternet yoksa son veri buradan okunur (her widget türü için ayrı dosya)

// Renkler (uygulamanın tasarım dili)
const LACIVERT = new Color("#1B1F3B");
const KIZIL = new Color("#E5383B");
const MERCAN = new Color("#FF7A7C");
const YESIL = new Color("#69DB7C");
const TURUNCU = new Color("#FF922B");
const BEYAZ = new Color("#FFFFFF");
const GRI = new Color("#FFFFFF", 0.78);
const SOLUK = new Color("#FFFFFF", 0.2);

function yazi(kap, metin, boyut, kalin, renk = BEYAZ) {
  const t = kap.addText(metin);
  t.font = kalin ? Font.boldSystemFont(boyut) : Font.systemFont(boyut);
  t.textColor = renk;
  t.lineLimit = 1;
  t.minimumScaleFactor = 0.7;
  return t;
}
function sembol(kap, ad, boyut, renk) {
  const i = kap.addImage(SFSymbol.named(ad).image);
  i.imageSize = new Size(boyut, boyut);
  i.tintColor = renk;
  return i;
}
// "2s 10dk" biçimi
function sureYazi(dk) {
  dk = Math.max(0, Math.round(dk));
  const s = Math.floor(dk / 60), m = dk % 60;
  if (s === 0) return m + "dk";
  return m === 0 ? s + "s" : s + "s " + m + "dk";
}
function tarihYazi(gun) {
  // gun: "2026-12-19"
  const [y, a, g] = gun.split("-").map(Number);
  const hg = new Date(Date.UTC(y, a - 1, g)).getUTCDay();
  return g + " " + AYLAR[a - 1] + " " + y + " " + GUNLER[hg];
}
function saatYazi(dk) {
  if (dk === null || dk === undefined) return "";
  const s = Math.floor(dk / 60), m = dk % 60;
  return String(s).padStart(2, "0") + ":" + String(m).padStart(2, "0");
}

// Halka çizimi. Scriptable'da yay çizimi yok; kısa çizgilerle çizilir.
function halka(boyut, oran, renk, izRenk, kalinlik, metin, metinBoyut, metinRenk) {
  const dc = new DrawContext();
  dc.size = new Size(boyut, boyut);
  dc.opaque = false;
  dc.respectScreenScale = true;
  const kenar = kalinlik / 2;
  const r = (boyut - kalinlik) / 2, c = boyut / 2;
  dc.setLineWidth(kalinlik);
  dc.setStrokeColor(izRenk);
  dc.strokeEllipse(new Rect(kenar, kenar, boyut - kalinlik, boyut - kalinlik));
  oran = Math.max(0, Math.min(1, oran));
  if (oran >= 0.999) {
    dc.setStrokeColor(renk);
    dc.strokeEllipse(new Rect(kenar, kenar, boyut - kalinlik, boyut - kalinlik));
  } else if (oran > 0) {
    const nokta = a => new Point(c + r * Math.cos(a), c + r * Math.sin(a));
    const bas = -Math.PI / 2, son = bas + 2 * Math.PI * oran;
    const adim = Math.max(8, Math.ceil(120 * oran));
    const yol = new Path();
    yol.move(nokta(bas));
    const noktalar = [];
    for (let i = 1; i <= adim; i++) noktalar.push(nokta(bas + (son - bas) * i / adim));
    yol.addLines(noktalar);
    dc.addPath(yol);
    dc.setStrokeColor(renk);
    dc.setLineWidth(kalinlik);
    dc.strokePath();
    dc.setFillColor(renk);
    for (const p of [nokta(bas), nokta(son)]) dc.fillEllipse(new Rect(p.x - kenar, p.y - kenar, kalinlik, kalinlik));
  }
  if (metin) {
    dc.setFont(Font.boldSystemFont(metinBoyut));
    dc.setTextColor(metinRenk);
    dc.setTextAlignedCenter();
    dc.drawTextInRect(metin, new Rect(0, c - metinBoyut * 0.62, boyut, metinBoyut * 1.4));
  }
  return dc.getImage();
}
// İlerleme çubuğu
function cubuk(genislik, oran, renk) {
  const dc = new DrawContext();
  dc.size = new Size(genislik, 8);
  dc.opaque = false;
  dc.respectScreenScale = true;
  const yuvarla = (cl, w) => { const p = new Path(); p.addRoundedRect(new Rect(0, 0, w, 8), 4, 4); dc.addPath(p); dc.setFillColor(cl); dc.fillPath(); };
  yuvarla(SOLUK, genislik);
  if (oran > 0) yuvarla(renk, Math.max(8, genislik * Math.min(1, oran)));
  return dc.getImage();
}

// ---- Widget kodu ve veri ----
// Kodun yeri: widget'ın "Parameter" kutusu. Bir kez girilince anahtarlığa kaydolur.
function kodAl() {
  const p = (args.widgetParameter || "").trim();
  if (p) { Keychain.set(ANAHTAR, p); return p; }
  if (Keychain.contains(ANAHTAR)) return Keychain.get(ANAHTAR);
  return null;
}
function kodCoz(kod) {
  try {
    let b = kod.replace(/-/g, "+").replace(/_/g, "/");
    while (b.length % 4) b += "=";
    const o = JSON.parse(Data.fromBase64String(b).toRawString());
    if (o.u && o.k && o.t) return o;
  } catch (e) {}
  return null;
}
function bugunIstanbul() {
  const p = {};
  for (const { type, value } of new Intl.DateTimeFormat("en-US", { timeZone: SAAT_DILIMI, year: "numeric", month: "2-digit", day: "2-digit" }).formatToParts(new Date())) p[type] = value;
  return p.year + "-" + p.month + "-" + p.day;
}
// Sonuç: { veri } ya da { hata: "mesaj" }
async function ozetAl(rpc = "widget_ozeti") {
  const kod = kodAl();
  if (!kod) return { hata: "Widget kodu yok. Kızılelma > Ayarlar > Widget kodu oluştur, sonra widget'ı düzenleyip Parameter kutusuna yapıştır." };
  const ayar = kodCoz(kod);
  if (!ayar) return { hata: "Widget kodu okunamadı. Yeni kod oluşturup tamamını yapıştır." };
  const fm = FileManager.local();
  const yol = fm.joinPath(fm.documentsDirectory(), ONBELLEK + rpc + ".json");
  try {
    const istek = new Request(ayar.u.replace(/\/$/, "") + "/rest/v1/rpc/" + rpc);
    istek.method = "POST";
    istek.timeoutInterval = 10;
    istek.headers = { apikey: ayar.k, Authorization: "Bearer " + ayar.k, "Content-Type": "application/json" };
    istek.body = JSON.stringify({ p_kod: ayar.t });
    const json = await istek.loadJSON();
    const durum = istek.response ? istek.response.statusCode : 0;
    if (durum === 200 && json && json.gun) {
      fm.writeString(yol, JSON.stringify(json));
      return { veri: json };
    }
    if (json && json.code === "28000") return { hata: "Widget kodu geçersiz ya da iptal edilmiş. Kızılelma > Ayarlar'dan yeni kod oluştur." };
  } catch (e) { /* internet yok: kayıtlı özete düş */ }
  try {
    if (fm.fileExists(yol)) {
      const v = JSON.parse(fm.readString(yol));
      // Eski günün görevlerini bugünküymüş gibi gösterme.
      if (v.gun === bugunIstanbul()) return { veri: v, eski: true };
    }
  } catch (e) {}
  return { hata: "Veri alınamadı. İnternete bağlanınca yenilenir." };
}
// Hata ya da kod yoksa gösterilen kutu
function hataWidget(mesaj, aile) {
  const w = new ListWidget();
  if (aile.startsWith("accessory")) {
    const t = w.addText(aile === "accessoryInline" ? "Kızılelma: veri yok" : "Kızılelma\nveri yok");
    t.font = Font.systemFont(12);
    return w;
  }
  w.backgroundColor = LACIVERT;
  w.setPadding(16, 16, 16, 16);
  yazi(w, "Kızılelma", 17, true);
  w.addSpacer(6);
  const t = w.addText(mesaj);
  t.font = Font.systemFont(13);
  t.textColor = GRI;
  t.minimumScaleFactor = 0.7;
  return w;
}
function yarinGeceYarisi() {
  // Yarın gece yarısından hemen sonra, ya da en geç 30 dakika sonra yenilensin.
  const a = new Date(Date.now() + 30 * 60 * 1000);
  return a;
}

const KISA_GUN = ["Pzt", "Sal", "Çar", "Per", "Cum", "Cmt", "Paz"];
function parcala(tarih) { const [y, a, g] = tarih.split("-").map(Number); return { y, a, g }; }
function bitisYazi(g) {
  if (g.saat_dk === null || g.saat_dk === undefined) return g.sure_dk ? g.sure_dk + " dk" : "";
  return saatYazi(g.saat_dk) + (g.sure_dk ? "–" + saatYazi(g.saat_dk + g.sure_dk) : "");
}
// Haftanın bir günü: kısa ad, gün numarası, durum noktası; bugün kızıl çerçeve
function gunKutusu(kap, gun, bugun, indeks) {
  const p = parcala(gun.tarih);
  const bu = gun.tarih === bugun;
  const k = kap.addStack();
  k.layoutVertically();
  k.centerAlignContent();
  k.size = new Size(40, 56);
  if (bu) { k.backgroundColor = KIZIL; k.cornerRadius = 10; }
  const a = yazi(k, KISA_GUN[indeks], 12, false, bu ? BEYAZ : GRI); a.centerAlignText();
  k.addSpacer(2);
  const n = yazi(k, String(p.g), 17, true); n.centerAlignText();
  k.addSpacer(3);
  const n2 = k.addStack(); n2.centerAlignContent();
  n2.addSpacer();
  if (gun.toplam > 0) sembol(n2, "circle.fill", 7, gun.yapilan >= gun.toplam ? YESIL : TURUNCU);
  else sembol(n2, "circle", 7, new Color("#FFFFFF", 0.0));
  n2.addSpacer();
}
function gorevSatiriTakvim(kap, g, buyuk) {
  const s = kap.addStack(); s.centerAlignContent();
  const cizgi = s.addStack(); cizgi.size = new Size(3, buyuk ? 34 : 18); cizgi.cornerRadius = 1.5;
  cizgi.backgroundColor = g.yapildi ? YESIL : MERCAN;
  s.addSpacer(8);
  const sutun = s.addStack(); sutun.layoutVertically();
  const t = yazi(sutun, g.baslik || "Görev", buyuk ? 15 : 14, true, g.yapildi ? GRI : BEYAZ);
  if (g.yapildi) t.textOpacity = 0.7;
  if (buyuk) { const b = bitisYazi(g); if (b) yazi(sutun, b, 12, false, GRI); }
  return s;
}
function takvimWidget(v, aile, eski) {
  const bugun = v.gun;
  const p = parcala(bugun);
  const hepsi = v.gorevler || [];
  const bugunku = hepsi.filter(g => g.tarih === bugun);
  const yarinki = hepsi.filter(g => g.tarih !== bugun);
  const siradaki = bugunku.find(g => !g.yapildi) || null;
  const sonraki = siradaki || yarinki[0] || null;
  const haftaGunu = (new Date(Date.UTC(p.y, p.a - 1, p.g)).getUTCDay() + 6) % 7; // Pzt = 0

  const w = new ListWidget();
  w.refreshAfterDate = yarinGeceYarisi();
  const zaman = g => (g && g.saat_dk !== null && g.saat_dk !== undefined ? saatYazi(g.saat_dk) + " " : "");

  if (aile === "accessoryInline") {
    w.addText(sonraki ? (siradaki ? "Sıradaki: " : "Yarın: ") + zaman(sonraki) + sonraki.baslik : "Bugün görev yok");
    return w;
  }
  if (aile === "accessoryCircular") {
    w.addAccessoryWidgetBackground = true;
    const a = w.addText(sonraki && sonraki.saat_dk !== null && sonraki.saat_dk !== undefined ? saatYazi(sonraki.saat_dk) : String(p.g));
    a.font = Font.boldSystemFont(15); a.centerAlignText(); a.minimumScaleFactor = 0.6;
    const b = w.addText(sonraki ? (sonraki.ders || sonraki.baslik) : AYLAR[p.a - 1].slice(0, 3));
    b.font = Font.systemFont(11); b.centerAlignText(); b.lineLimit = 1; b.minimumScaleFactor = 0.6;
    return w;
  }
  if (accessoryRect(aile)) {
    const b = w.addText(sonraki ? zaman(sonraki).trim() + (zaman(sonraki) ? " " : "") + sonraki.baslik : "Bugün görev yok");
    b.font = Font.boldSystemFont(15); b.lineLimit = 1;
    if (sonraki) {
      const k = w.addText(bitisYazi(sonraki) || (sonraki.ders || "")); k.font = Font.systemFont(14); k.lineLimit = 1;
      const diger = bugunku.filter(g => !g.yapildi && g !== sonraki);
      const t = w.addText(diger.length ? "sonra " + diger[0].baslik : (siradaki ? "bugünün sonuncusu" : "yarının ilk görevi")); t.font = Font.systemFont(13); t.textOpacity = 0.7; t.lineLimit = 1;
    }
    return w;
  }

  // Ana ekran
  w.backgroundColor = LACIVERT;
  w.setPadding(16, 16, 16, 16);
  if (aile === "small") {
    yazi(w, GUNLER[new Date(Date.UTC(p.y, p.a - 1, p.g)).getUTCDay()].toLocaleUpperCase("tr-TR"), 13, true, MERCAN);
    yazi(w, String(p.g), 40, true);
    yazi(w, AYLAR[p.a - 1], 14, false, GRI);
    w.addSpacer();
    if (!bugunku.length) yazi(w, "Bugün görev yok", 13, false, GRI);
    for (const g of bugunku.filter(x => !x.yapildi).slice(0, 2)) {
      const s = w.addStack(); s.centerAlignContent();
      sembol(s, "circle.fill", 7, MERCAN); s.addSpacer(6);
      yazi(s, (zaman(g) + g.baslik).trim(), 13, true);
      w.addSpacer(2);
    }
    return w;
  }
  if (aile === "medium") {
    const ust = w.addStack(); ust.centerAlignContent();
    yazi(ust, AYLAR[p.a - 1] + " " + p.y, 17, true);
    ust.addSpacer();
    sembol(ust, "calendar", 16, MERCAN);
    w.addSpacer(8);
    const sira = w.addStack();
    (v.hafta || []).forEach((g, i) => { if (i) sira.addSpacer(); gunKutusu(sira, g, bugun, i); });
    w.addSpacer(8);
    if (sonraki) {
      const s = w.addStack(); s.centerAlignContent();
      sembol(s, "circle.fill", 8, siradaki ? MERCAN : GRI); s.addSpacer(8);
      yazi(s, (siradaki ? "" : "Yarın · ") + (zaman(sonraki) + sonraki.baslik).trim(), 14, true);
      s.addSpacer();
      if (sonraki.sure_dk) yazi(s, sonraki.sure_dk + " dk", 13, false, GRI);
    } else yazi(w, "Bugün için görev yok", 14, false, GRI);
    w.addSpacer();
    return w;
  }
  // Büyük: bugün ve yarın
  const ust = w.addStack(); ust.centerAlignContent();
  yazi(ust, "Bugün ve yarın", 20, true);
  ust.addSpacer();
  sembol(ust, "calendar", 18, MERCAN);
  const bolum = (baslik, liste) => {
    w.addSpacer(12);
    yazi(w, baslik, 13, true, GRI);
    w.addSpacer(6);
    if (!liste.length) { yazi(w, "Görev yok", 14, false, GRI); return; }
    liste.slice(0, 4).forEach((g, i) => { if (i) w.addSpacer(8); gorevSatiriTakvim(w, g, true); });
    if (liste.length > 4) { w.addSpacer(4); yazi(w, "+ " + (liste.length - 4) + " görev daha", 12, false, GRI); }
  };
  bolum(tarihYazi(bugun).toLocaleUpperCase("tr-TR"), bugunku);
  const y = new Date(Date.UTC(p.y, p.a - 1, p.g + 1));
  const yt = y.getUTCFullYear() + "-" + String(y.getUTCMonth() + 1).padStart(2, "0") + "-" + String(y.getUTCDate()).padStart(2, "0");
  bolum(tarihYazi(yt).toLocaleUpperCase("tr-TR"), yarinki);
  w.addSpacer();
  if (eski) yazi(w, "İnternet yok · son veri", 11, false, GRI);
  return w;
}
function accessoryRect(a) { return a === "accessoryRectangular"; }

const aile = config.widgetFamily || "medium";
const sonuc = await ozetAl("widget_takvim");
const widget = sonuc.hata ? hataWidget(sonuc.hata, aile) : takvimWidget(sonuc.veri, aile, sonuc.eski);
if (config.runsInWidget) Script.setWidget(widget);
else await widget.presentLarge();
Script.complete();
