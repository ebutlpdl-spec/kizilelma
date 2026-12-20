// Kızılelma — Bugünün görevleri widget'ı (iPhone, Scriptable uygulaması için)
// Kurulum: docs/iPhone_Widget.md (widget kodu gerekir)
// Gösterir: bugünün görevleri ve kaçının yapıldığı. Görevleri bu widget'tan işaretleyemezsin
// (iPhone widget'ları dokunmayı desteklemez); işaretlemek için Kızılelma'yı aç.
// Sadece görev başlığı, ders, saat ve süre okunur.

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

function gorevSatiri(kap, g, ayrinti) {
  const s = kap.addStack(); s.centerAlignContent();
  sembol(s, g.yapildi ? "checkmark.square.fill" : "square", 18, g.yapildi ? YESIL : GRI);
  s.addSpacer(8);
  const sutun = s.addStack(); sutun.layoutVertically();
  const t = yazi(sutun, g.baslik || "Görev", 15, true, g.yapildi ? GRI : BEYAZ);
  if (g.yapildi) t.textOpacity = 0.7;
  const alt = [];
  if (g.ders) alt.push(g.ders);
  if (g.saat_dk !== null && g.saat_dk !== undefined) alt.push(saatYazi(g.saat_dk));
  if (g.sure_dk) alt.push(g.sure_dk + " dk");
  if (ayrinti && alt.length) yazi(sutun, alt.join(" · "), 12, false, GRI);
  if (g.aktarildi && !g.yapildi) yazi(sutun, "dünden aktarıldı", 12, true, TURUNCU);
  return s;
}

function gorevWidget(v, aile, eski) {
  const hepsi = (v.gorevler || []);
  const yapilan = hepsi.filter(g => g.yapildi).length;
  const toplam = hepsi.length;
  const oran = toplam > 0 ? yapilan / toplam : 0;
  // Yapılmayanlar önce, kendi sıralarını koruyarak
  const sirali = [...hepsi.filter(g => !g.yapildi), ...hepsi.filter(g => g.yapildi)];
  const siradaki = hepsi.find(g => !g.yapildi);

  const w = new ListWidget();
  w.refreshAfterDate = yarinGeceYarisi();

  if (aile === "accessoryInline") {
    w.addText(toplam === 0 ? "Bugün görev yok" : "Görev " + yapilan + "/" + toplam + (siradaki ? " · " + siradaki.baslik : " · hepsi tamam"));
    return w;
  }
  if (aile === "accessoryCircular") {
    w.addAccessoryWidgetBackground = true;
    const i = w.addImage(halka(56, oran, BEYAZ, new Color("#FFFFFF", 0.3), 6, yapilan + "/" + toplam, 15, BEYAZ));
    i.imageSize = new Size(56, 56);
    i.centerAlignImage();
    return w;
  }
  if (aile === "accessoryRectangular") {
    const b = w.addText(toplam === 0 ? "Bugün görev yok" : "Bugün · " + yapilan + " / " + toplam + " görev"); b.font = Font.boldSystemFont(15);
    for (const g of sirali.slice(0, 2)) {
      const t = w.addText((g.yapildi ? "✓ " : "○ ") + (g.baslik || "Görev")); t.font = Font.systemFont(13); t.lineLimit = 1;
      if (g.yapildi) t.textOpacity = 0.6;
    }
    return w;
  }

  // Ana ekran
  w.backgroundColor = LACIVERT;
  w.setPadding(16, 16, 16, 16);
  const buyuk = aile === "large";
  const sinir = buyuk ? 5 : (aile === "small" ? 0 : 3);

  if (aile === "small") {
    yazi(w, "Bugün", 15, false, GRI);
    w.addSpacer();
    const h = w.addImage(halka(78, oran, yapilan === toplam && toplam > 0 ? YESIL : MERCAN, SOLUK, 9, toplam === 0 ? "—" : yapilan + "/" + toplam, 22, BEYAZ));
    h.imageSize = new Size(78, 78);
    h.centerAlignImage();
    w.addSpacer();
    const alt = yazi(w, toplam === 0 ? "Görev yok" : "görev yapıldı", 13, false, GRI); alt.centerAlignText();
    return w;
  }

  if (buyuk) {
    yazi(w, tarihYazi(v.gun), 15, false, GRI);
    w.addSpacer(2);
    yazi(w, toplam === 0 ? "Bugün görev yok" : yapilan + " / " + toplam + " görev", 26, true);
    w.addSpacer(8);
    const c = w.addImage(cubuk(290, oran, yapilan === toplam && toplam > 0 ? YESIL : MERCAN));
    c.imageSize = new Size(290, 8);
    w.addSpacer(12);
  } else {
    const ust = w.addStack(); ust.centerAlignContent();
    yazi(ust, "Bugün", 17, true);
    ust.addSpacer();
    yazi(ust, toplam === 0 ? "görev yok" : yapilan + " / " + toplam + " görev", 15, true, MERCAN);
    w.addSpacer(8);
  }

  if (toplam === 0) {
    yazi(w, "Takvimden bugüne görev ekleyebilirsin.", 14, false, GRI);
    w.addSpacer();
    return w;
  }
  const goster = sirali.slice(0, sinir);
  goster.forEach((g, i) => { if (i) w.addSpacer(buyuk ? 10 : 6); gorevSatiri(w, g, buyuk); });
  if (toplam > goster.length) { w.addSpacer(6); yazi(w, "+ " + (toplam - goster.length) + " görev daha", 13, false, GRI); }
  w.addSpacer();
  if (eski) yazi(w, "İnternet yok · son veri", 11, false, GRI);
  return w;
}

const aile = config.widgetFamily || "medium";
const sonuc = await ozetAl();
const widget = sonuc.hata ? hataWidget(sonuc.hata, aile) : gorevWidget(sonuc.veri, aile, sonuc.eski);
if (config.runsInWidget) Script.setWidget(widget);
else await widget.presentLarge();
Script.complete();
