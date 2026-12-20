// Kızılelma — Günlük hedef ve seri widget'ı (iPhone, Scriptable uygulaması için)
// Kurulum: docs/iPhone_Widget.md (widget kodu gerekir)
// Gösterir: bugün ölçülen ve elle eklenen süre / günlük hedef, çalışma serisi, kalan dondurma hakkı.
// Sadece bu bilgileri okur: soru sayıları, notlar, uyku saatleri okunmaz.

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

function hedefWidget(v, aile, eski) {
  const olculen = Number(v.bugun_olculen_dk) || 0;
  const hedef = Number(v.hedef_dk) || 0;
  const oran = hedef > 0 ? olculen / hedef : 0;
  const yuzde = Math.round(Math.min(oran, 9.99) * 100);
  const seri = Number(v.seri) || 0;
  const hak = Number(v.kalan_hak) || 0;
  const tamam = hedef > 0 && olculen >= hedef;
  const ozet = sureYazi(olculen) + " / " + (hedef > 0 ? sureYazi(hedef) : "—");
  const seriYazi = seri > 0 ? seri + " gün seri" : "Seri yok";

  const w = new ListWidget();
  w.refreshAfterDate = yarinGeceYarisi();

  if (aile === "accessoryInline") { w.addText("Hedef %" + yuzde + (seri > 0 ? " · seri " + seri : "")); return w; }
  if (aile === "accessoryCircular") {
    w.addAccessoryWidgetBackground = true;
    const i = w.addImage(halka(56, oran, BEYAZ, new Color("#FFFFFF", 0.3), 6, "%" + yuzde, 15, BEYAZ));
    i.imageSize = new Size(56, 56);
    i.centerAlignImage();
    return w;
  }
  if (aile === "accessoryRectangular") {
    const b = w.addText("Günlük hedef"); b.font = Font.boldSystemFont(15);
    const k = w.addText(ozet); k.font = Font.systemFont(15);
    const t = w.addText("%" + yuzde + " · " + seriYazi); t.font = Font.systemFont(13); t.textOpacity = 0.7;
    return w;
  }

  // Ana ekran
  w.backgroundColor = LACIVERT;
  w.setPadding(16, 16, 16, 16);
  const renk = tamam ? YESIL : MERCAN;
  if (aile === "small") {
    const ust = w.addStack(); ust.centerAlignContent();
    sembol(ust, "flame.fill", 15, MERCAN);
    ust.addSpacer(5);
    yazi(ust, seriYazi, 15, true);
    w.addSpacer();
    const h = w.addImage(halka(78, oran, renk, SOLUK, 9, "%" + yuzde, 20, BEYAZ));
    h.imageSize = new Size(78, 78);
    h.centerAlignImage();
    w.addSpacer();
    const alt = yazi(w, ozet, 14, true); alt.centerAlignText();
    return w;
  }
  // Orta (büyük de aynı düzeni kullanır)
  const satir = w.addStack(); satir.centerAlignContent();
  const h = satir.addImage(halka(104, oran, renk, SOLUK, 11, "%" + yuzde, 26, BEYAZ));
  h.imageSize = new Size(104, 104);
  satir.addSpacer(18);
  const sag = satir.addStack(); sag.layoutVertically();
  yazi(sag, "Bugün", 15, false, GRI);
  yazi(sag, ozet, 22, true);
  sag.addSpacer(8);
  const s1 = sag.addStack(); s1.centerAlignContent();
  sembol(s1, "flame.fill", 15, MERCAN); s1.addSpacer(6);
  yazi(s1, seriYazi, 15, true);
  sag.addSpacer(4);
  const s2 = sag.addStack(); s2.centerAlignContent();
  sembol(s2, "snowflake", 15, GRI); s2.addSpacer(6);
  yazi(s2, hak + " dondurma hakkı", 15, false, GRI);
  if (eski) { sag.addSpacer(4); yazi(sag, "İnternet yok · son veri", 11, false, GRI); }
  return w;
}

const aile = config.widgetFamily || "medium";
const sonuc = await ozetAl();
const widget = sonuc.hata ? hataWidget(sonuc.hata, aile) : hedefWidget(sonuc.veri, aile, sonuc.eski);
if (config.runsInWidget) Script.setWidget(widget);
else await widget.presentMedium();
Script.complete();
