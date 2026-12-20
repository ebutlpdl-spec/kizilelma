// Kızılelma — Uyku widget'ı (iPhone, Scriptable uygulaması için)
// Kurulum: docs/iPhone_Widget.md (widget kodu gerekir)
// Gösterir: yatış hedefi, uyku serisi ve son gecelerin yatış-kalkış çubukları.
// Uyku saatlerin sadece senin widget'ında görünür; odada asla görünmez.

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

const KISA_GUN = ["Paz", "Pzt", "Sal", "Çar", "Per", "Cum", "Cmt"]; // Date.getUTCDay() sırası
const gunAdiKisa = tarih => { const [y, a, g] = tarih.split("-").map(Number); return KISA_GUN[new Date(Date.UTC(y, a - 1, g)).getUTCDay()]; };
const saatDk = dk => String(Math.floor(dk / 60) % 24).padStart(2, "0") + ":" + String(dk % 60).padStart(2, "0");
// Gece ekseni: 20:00 ile ertesi gün 12:00 arası. Gece yarısından sonrası +24 saat.
const EKSEN_BAS = 20 * 60, EKSEN_SON = 36 * 60;
const yatisEkseni = m => (m >= 12 * 60 ? m : m + 1440);
const kalkisEkseni = m => m + 1440;
const eksenX = (dk, genislik) => Math.max(0, Math.min(1, (dk - EKSEN_BAS) / (EKSEN_SON - EKSEN_BAS))) * genislik;

// Yatıştan kalkışa yatay çubuklar; hedef aralıkları soluk bant, hedef dışı gece turuncu.
function cubuklar(v, genislik, satirY, adet) {
  const gec = v.geceler.slice(-adet);
  const etiketW = 34, alan = genislik - etiketW;
  const dc = new DrawContext();
  dc.size = new Size(genislik, gec.length * satirY);
  dc.opaque = false;
  dc.respectScreenScale = true;
  const yuvarla = (renk, x, y, w, h, r) => { const p = new Path(); p.addRoundedRect(new Rect(x, y, Math.max(w, 2 * r), h), r, r); dc.addPath(p); dc.setFillColor(renk); dc.fillPath(); };
  const hy = yatisEkseni(v.hedef_yatis_dk), hk = kalkisEkseni(v.hedef_kalkis_dk), t = v.tolerans_dk;
  const bant = new Color("#69DB7C", 0.16);
  const x1 = etiketW + eksenX(hy - t, alan), x2 = etiketW + eksenX(hy + t, alan);
  const x3 = etiketW + eksenX(hk - t, alan), x4 = etiketW + eksenX(hk + t, alan);
  yuvarla(bant, x1, 0, x2 - x1, gec.length * satirY, 4);
  yuvarla(bant, x3, 0, x4 - x3, gec.length * satirY, 4);
  dc.setFont(Font.systemFont(12));
  dc.setTextColor(GRI);
  gec.forEach((g, i) => {
    const y = i * satirY;
    dc.drawTextInRect(gunAdiKisa(g.gece), new Rect(0, y + (satirY - 15) / 2, etiketW, 16));
    const xa = etiketW + eksenX(yatisEkseni(g.yatis_dk), alan);
    const xb = etiketW + eksenX(kalkisEkseni(g.kalkis_dk), alan);
    yuvarla(g.hedefte ? YESIL : TURUNCU, xa, y + (satirY - 9) / 2, xb - xa, 9, 4.5);
  });
  return dc.getImage();
}
function uykuWidget(v, aile, eski) {
  const seri = Number(v.seri) || 0;
  const hedefYazi = saatDk(v.hedef_yatis_dk) + "–" + saatDk(v.hedef_kalkis_dk);
  const geceler = v.geceler || [];
  const son = geceler.length ? geceler[geceler.length - 1] : null;
  const seriYazi = seri > 0 ? "Seri " + seri + " gece" : "Seri yok";
  const sonYazi = son ? (son.hedefte ? "Son gece hedefte" : "Son gece hedef dışı") : "Henüz uyku kaydı yok";

  const w = new ListWidget();
  w.refreshAfterDate = yarinGeceYarisi();

  if (aile === "accessoryInline") { w.addText("Yatış " + saatDk(v.hedef_yatis_dk) + (seri > 0 ? " · seri " + seri : "")); return w; }
  if (aile === "accessoryCircular") {
    w.addAccessoryWidgetBackground = true;
    const i = w.addImage(SFSymbol.named("moon.fill").image);
    i.imageSize = new Size(18, 18); i.centerAlignImage();
    const t = w.addText(saatDk(v.hedef_yatis_dk)); t.font = Font.boldSystemFont(15); t.centerAlignText(); t.minimumScaleFactor = 0.6;
    return w;
  }
  if (aile === "accessoryRectangular") {
    const b = w.addText("Uyku " + (seri > 0 ? "serisi " + seri + " gece" : "serisi yok")); b.font = Font.boldSystemFont(15); b.lineLimit = 1;
    const k = w.addText("Hedef " + hedefYazi); k.font = Font.systemFont(14); k.lineLimit = 1;
    const t = w.addText(sonYazi); t.font = Font.systemFont(13); t.textOpacity = 0.7; t.lineLimit = 1;
    return w;
  }

  w.backgroundColor = new Color("#151A3D");
  w.setPadding(16, 16, 16, 16);
  if (aile === "small") {
    const ust = w.addStack(); ust.centerAlignContent();
    sembol(ust, "moon.fill", 16, new Color("#9BA8FF")); ust.addSpacer(6);
    yazi(ust, "Uyku", 16, true);
    w.addSpacer();
    yazi(w, "Yatış hedefi", 14, false, GRI);
    yazi(w, saatDk(v.hedef_yatis_dk), 36, true);
    yazi(w, seriYazi, 14, false, GRI);
    return w;
  }
  const ust = w.addStack(); ust.centerAlignContent();
  yazi(ust, "Uyku · " + (seri > 0 ? "seri " + seri + " gece" : "seri yok"), 17, true);
  ust.addSpacer();
  yazi(ust, hedefYazi, 14, false, GRI);
  w.addSpacer(8);
  if (!geceler.length) {
    yazi(w, "Henüz uyku kaydı yok.", 14, false, GRI);
    w.addSpacer(2);
    yazi(w, "Kızılelma > Uyku'da Yatıyorum ve Kalktım'a dokun.", 12, false, GRI);
    w.addSpacer();
    return w;
  }
  const buyuk = aile === "large";
  const genislik = 290;
  const satir = buyuk ? 30 : 24;
  const adet = buyuk ? 7 : 5;
  const g = w.addImage(cubuklar(v, genislik, satir, adet));
  g.imageSize = new Size(genislik, Math.min(geceler.length, adet) * satir);
  if (!buyuk) { w.addSpacer(); return w; }
  w.addSpacer(10);
  if (son) {
    yazi(w, "Son gece: " + saatDk(son.yatis_dk) + " – " + saatDk(son.kalkis_dk) + " · " + sureYazi(son.sure_dk), 15, true);
    w.addSpacer(2);
    yazi(w, sonYazi + " (hedef " + hedefYazi + " ± " + v.tolerans_dk + " dk)", 13, false, GRI);
  }
  w.addSpacer();
  if (eski) yazi(w, "İnternet yok · son veri", 11, false, GRI);
  return w;
}

const aile = config.widgetFamily || "medium";
const sonuc = await ozetAl("widget_uyku");
const widget = sonuc.hata ? hataWidget(sonuc.hata, aile) : uykuWidget(sonuc.veri, aile, sonuc.eski);
if (config.runsInWidget) Script.setWidget(widget);
else await widget.presentLarge();
Script.complete();
