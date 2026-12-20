// Kızılelma — YKS sayacı widget'ı (iPhone, Scriptable uygulaması için)
// Kurulum: docs/iPhone_Widget.md
// Sınav tarihlerini uygulamanın kendi listesinden (lib/core/yks_sayaci.dart) okur.
// İnternet yoksa en son okunan listeyi, o da yoksa aşağıdaki yedek listeyi kullanır.
// Arka plan rengi: widget'ın "Parameter" kutusuna lacivert (varsayılan), mavi, kizil ya da siyah yaz.

const KAYNAK = "https://raw.githubusercontent.com/ebutlpdl-spec/kizilelma/main/lib/core/yks_sayaci.dart";
const YEDEK = [
  { yil: 2027, tyt: "2027-06-19", ayt: "2027-06-20", tahmini: false },
  { yil: 2028, tyt: "2028-06-17", ayt: "2028-06-18", tahmini: true },
];
const SAAT_DILIMI = "Europe/Istanbul";
const AYLAR = ["Ocak", "Şubat", "Mart", "Nisan", "Mayıs", "Haziran", "Temmuz", "Ağustos", "Eylül", "Ekim", "Kasım", "Aralık"];
const GUNLER = ["Pazar", "Pazartesi", "Salı", "Çarşamba", "Perşembe", "Cuma", "Cumartesi"];

// Renkler (uygulamanın tasarım dili)
const LACIVERT = new Color("#1B1F3B");
const KIZIL = new Color("#E5383B");
const MERCAN = new Color("#FF7A7C");
const BEYAZ = new Color("#FFFFFF");
const GRI = new Color("#FFFFFF", 0.78);
const SOLUK = new Color("#FFFFFF", 0.2);
const ARKA_PLANLAR = { lacivert: LACIVERT, mavi: new Color("#3B5BDB"), kizil: new Color("#C92A2A"), siyah: new Color("#0B0C12") };
const ARKA = ARKA_PLANLAR[(args.widgetParameter || "").trim().toLowerCase()] || LACIVERT;

// ---- Tarih yardımcıları: bir gün = 1970'ten beri geçen takvim günü sayısı ----
const GUN_MS = 86400000;
const gunNo = (y, a, g) => Date.UTC(y, a - 1, g) / GUN_MS;
const metindenGun = s => gunNo(+s.slice(0, 4), +s.slice(5, 7), +s.slice(8, 10));
function bugunNo(simdi) {
  const p = {};
  for (const { type, value } of new Intl.DateTimeFormat("en-US", { timeZone: SAAT_DILIMI, year: "numeric", month: "numeric", day: "numeric" }).formatToParts(simdi)) p[type] = +value;
  return gunNo(p.year, p.month, p.day);
}
const parcalar = gun => { const d = new Date(gun * GUN_MS); return { yil: d.getUTCFullYear(), ay: d.getUTCMonth() + 1, gun: d.getUTCDate(), haftaGunu: d.getUTCDay() }; };
const tarihYazi = (gun, yilli = true) => { const p = parcalar(gun); return p.gun + " " + AYLAR[p.ay - 1] + (yilli ? " " + p.yil : ""); };
const kisaTarih = gun => { const p = parcalar(gun); return p.gun + " " + AYLAR[p.ay - 1].slice(0, 3); };
const gunAdi = gun => GUNLER[parcalar(gun).haftaGunu];

// ---- Sınav listesini uygulamanın kaynak dosyasından oku ----
function listeyiAyikla(metin) {
  const liste = [];
  const kalip = /YksSinavi\(\s*(\d{4})\s*,\s*'(\d{4}-\d{2}-\d{2})'\s*,\s*'(\d{4}-\d{2}-\d{2})'\s*(,\s*tahmini:\s*true)?/g;
  let m;
  while ((m = kalip.exec(metin))) liste.push({ yil: +m[1], tyt: m[2], ayt: m[3], tahmini: !!m[4] });
  return liste;
}
async function sinavListesi() {
  const fm = FileManager.local();
  const yol = fm.joinPath(fm.documentsDirectory(), "kizilelma_yks.json");
  try {
    const istek = new Request(KAYNAK);
    istek.timeoutInterval = 8;
    const liste = listeyiAyikla(await istek.loadString());
    if (liste.length) { fm.writeString(yol, JSON.stringify(liste)); return liste; }
  } catch (e) { /* internet yok: kayıtlı listeye düş */ }
  try { if (fm.fileExists(yol)) { const l = JSON.parse(fm.readString(yol)); if (l.length) return l; } } catch (e) {}
  return YEDEK;
}

// Uygulamadaki kural: listedeki ilk bitmemiş sınava say; AYT gününün ertesi günü sonraki yıla geç.
function durum(liste, bugun) {
  const sirali = [...liste].sort((a, b) => a.yil - b.yil);
  for (const s of sirali) {
    const tyt = metindenGun(s.tyt), ayt = metindenGun(s.ayt);
    if (ayt >= bugun) return { yil: s.yil, tahmini: s.tahmini, tyt, ayt, bugun, kalan: Math.max(0, tyt - bugun) };
  }
  return { yil: (sirali.length ? sirali[sirali.length - 1].yil : parcalar(bugun).yil) + 1, tyt: null, bugun };
}
const gunMetni = d => (d.kalan > 0 ? d.kalan + " gün" : d.bugun >= d.ayt ? "AYT bugün" : d.bugun >= d.tyt ? "TYT bugün" : "Bugün");

// ---- Çizim ----
function yazi(kap, metin, boyut, kalin, renk = BEYAZ) {
  const t = kap.addText(metin);
  t.font = kalin ? Font.boldSystemFont(boyut) : Font.systemFont(boyut);
  t.textColor = renk;
  t.lineLimit = 1;
  t.minimumScaleFactor = 0.7;
  return t;
}
function baslik(kap, metin, boyut = 15) {
  const s = kap.addStack();
  s.centerAlignContent();
  const ikon = s.addImage(SFSymbol.named("flag.fill").image);
  ikon.imageSize = new Size(boyut, boyut);
  ikon.tintColor = MERCAN;
  s.addSpacer(6);
  yazi(s, metin, boyut, true);
}
// Menzil cetveli: son 52 hafta tek şerit; kalan kısım kızıl, üstte 4 haftada bir çentik.
function cetvel(d, genislik) {
  const kalanHafta = Math.min(52, Math.ceil(d.kalan / 7));
  const dc = new DrawContext();
  dc.size = new Size(genislik, 22);
  dc.opaque = false;
  dc.respectScreenScale = true;
  const yuvarla = (renk, x, y, w, h, r) => { const p = new Path(); p.addRoundedRect(new Rect(x, y, w, h), r, r); dc.addPath(p); dc.setFillColor(renk); dc.fillPath(); };
  for (let i = 0; i <= 13; i++) yuvarla(new Color("#FFFFFF", 0.35), Math.min(genislik - 2, i * (genislik - 2) / 13), 0, 2, 6, 1);
  yuvarla(SOLUK, 0, 10, genislik, 12, 6);
  const kalanW = Math.max(12, genislik * kalanHafta / 52);
  yuvarla(KIZIL, genislik - kalanW, 10, kalanW, 12, 6);
  return dc.getImage();
}

function widgetKur(d, aile) {
  const w = new ListWidget();
  // Yarın gece yarısından hemen sonra yenilensin.
  const yarin = new Date(); yarin.setHours(24, 1, 0, 0);
  w.refreshAfterDate = yarin;

  // Kilit ekranı boyutları (renk yok, duvar kağıdı zemin)
  if (aile === "accessoryInline") { w.addText(d.tyt ? (d.kalan > 0 ? "YKS'ye " + d.kalan + " gün" : gunMetni(d)) : d.yil + " YKS · tarih bekleniyor"); return w; }
  if (aile === "accessoryCircular") {
    w.addAccessoryWidgetBackground = true;
    const u = w.addText("YKS"); u.font = Font.systemFont(11); u.centerAlignText();
    const s = w.addText(d.tyt ? String(d.kalan) : "?"); s.font = Font.boldSystemFont(20); s.minimumScaleFactor = 0.6; s.centerAlignText();
    const a = w.addText("gün"); a.font = Font.systemFont(11); a.centerAlignText();
    return w;
  }
  if (aile === "accessoryRectangular") {
    const b = w.addText(d.yil + " YKS"); b.font = Font.boldSystemFont(15);
    const k = w.addText(d.tyt ? (d.kalan > 0 ? d.kalan + " gün kaldı" : gunMetni(d)) : "Tarih bekleniyor"); k.font = Font.systemFont(15);
    const t = w.addText(d.tyt ? "TYT " + tarihYazi(d.tyt, false) : "ÖSYM açıklayınca"); t.font = Font.systemFont(13); t.textOpacity = 0.7;
    return w;
  }

  // Ana ekran
  w.backgroundColor = ARKA;
  w.setPadding(16, 16, 16, 16);
  if (!d.tyt) {
    baslik(w, d.yil + " YKS");
    w.addSpacer();
    yazi(w, "Tarih bekleniyor", aile === "small" ? 17 : 28, true);
    w.addSpacer(4);
    yazi(w, "ÖSYM açıklayınca", 15, false, GRI);
    return w;
  }
  const hafta = d.kalan >= 7 ? Math.floor(d.kalan / 7) + " hafta" : "son hafta";
  if (aile === "small") {
    baslik(w, d.yil + " YKS" + (d.tahmini ? " (tahmini)" : ""));
    w.addSpacer();
    yazi(w, "Kalan", 15, false, GRI);
    yazi(w, gunMetni(d), 28, true);
    w.addSpacer(2);
    yazi(w, "TYT " + tarihYazi(d.tyt, false), 13, false, GRI);
    return w;
  }
  // Orta ve büyük
  const genislik = 290; // en küçük iPhone ekranında da sığar
  yazi(w, d.yil + " YKS'ye kalan" + (d.tahmini ? " (tahmini)" : ""), 15, false, GRI);
  const satir = w.addStack();
  satir.bottomAlignContent();
  yazi(satir, gunMetni(d), 34, true);
  satir.addSpacer();
  yazi(satir, hafta, 17, true, MERCAN);
  if (aile === "medium") w.addSpacer(); else w.addSpacer(10);
  const c = w.addImage(cetvel(d, genislik));
  c.imageSize = new Size(genislik, 22);
  w.addSpacer(4);
  const uc = w.addStack();
  yazi(uc, "TYT " + kisaTarih(d.tyt), 13, false, GRI);
  uc.addSpacer();
  yazi(uc, "AYT · YDT " + kisaTarih(d.ayt), 13, false, GRI);
  if (aile === "medium") return w;

  // Büyük: oturumlar
  w.addSpacer(16);
  yazi(w, "Oturumlar", 17, true);
  for (const [ad, uzun, gun] of [["TYT", "Temel Yeterlilik", d.tyt], ["AYT", "Alan Yeterlilik", d.ayt], ["YDT", "Yabancı Dil", d.ayt]]) {
    w.addSpacer(10);
    const s = w.addStack();
    s.centerAlignContent();
    const etiket = s.addStack();
    etiket.size = new Size(48, 32);
    etiket.backgroundColor = new Color("#FFFFFF", 0.14);
    etiket.cornerRadius = 10;
    etiket.centerAlignContent();
    yazi(etiket, ad, 13, true);
    s.addSpacer(12);
    const orta = s.addStack();
    orta.layoutVertically();
    yazi(orta, uzun, 13, true);
    yazi(orta, tarihYazi(gun, false) + " " + gunAdi(gun), 13, false, GRI);
    s.addSpacer();
    yazi(s, Math.max(0, gun - d.bugun) + " gün", 13, true);
  }
  w.addSpacer();
  return w;
}

const liste = await sinavListesi();
const d = durum(liste, bugunNo(new Date()));
const aile = config.widgetFamily || "medium";
const widget = widgetKur(d, aile);
if (config.runsInWidget) Script.setWidget(widget);
else await widget.presentMedium();
Script.complete();
