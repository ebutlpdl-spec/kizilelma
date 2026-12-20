// Kızılelma YKS sayacı: uygulamadaki sayaçla aynı kural.
// Listedeki ilk bitmemiş sınava sayar; AYT gününün ertesi günü sonraki yıla geçer.
const SINAVLAR = [
  { yil: 2027, tyt: "2027-06-19", ayt: "2027-06-20", tahmini: false },
  { yil: 2028, tyt: "2028-06-17", ayt: "2028-06-18", tahmini: true },
];
const ZONE = "Europe/Istanbul";
const AYLAR = ["Ocak", "Şubat", "Mart", "Nisan", "Mayıs", "Haziran", "Temmuz", "Ağustos", "Eylül", "Ekim", "Kasım", "Aralık"];
const GUNLER = ["Pazar", "Pazartesi", "Salı", "Çarşamba", "Perşembe", "Cuma", "Cumartesi"];

const DAY = 86400000;
const dayAt = (year, month, day) => Date.UTC(year, month - 1, day) / DAY;
const FORMATS = new Map(), formatOf = (locale, options) => { const key = locale + JSON.stringify(options); if (!FORMATS.has(key)) FORMATS.set(key, new Intl.DateTimeFormat(locale, options)); return FORMATS.get(key); };
const dayOf = (when, zone) => {
  if (typeof when === "string" && /^\d{4}-\d{2}-\d{2}([T ][\d:.]+)?$/.test(when)) return dayAt(+when.slice(0, 4), +when.slice(5, 7), +when.slice(8, 10));
  if (typeof when === "number" && Math.abs(when) < 1e7) return when;
  const date = new Date(typeof when === "number" && when >= 1e9 && when < 4e9 ? when * 1000 : when ?? NaN), p = {};
  if (isNaN(date)) return NaN;
  for (const { type, value } of formatOf("en-US", { timeZone: zone, year: "numeric", month: "numeric", day: "numeric" }).formatToParts(date)) p[type] = +value;
  return dayAt(p.year, p.month, p.day);
};
const partsOf = day => { const d = new Date(day * DAY); return { year: d.getUTCFullYear(), month: d.getUTCMonth() + 1, n: d.getUTCDate(), weekday: d.getUTCDay() }; };
const midnights = (now, n = 3) => Array.from({ length: n }, (_, i) => { const d = new Date(now); return { at: new Date(d.getFullYear(), d.getMonth(), d.getDate() + i + 1).getTime() + 1000, state: {} }; });

const FULL = { maxWidth: "infinity", maxHeight: "infinity" };
const system = ({ ground = { light: "#FFFFFF", dark: "#1F1F1F" }, well = { light: "#F4F4F4", dark: "#2C2C2C" }, ink = { light: "#1A1A1A", dark: "#EFEFEF" }, gray = { light: "#1A1A1AB3", dark: "#EFEFEFB3" }, accent = ink, muted = { light: "#1A1A1A9E", dark: "#EFEFEF8C" } } = {}) => {
  const t = (s, font, weight, o = {}) => Text(String(s), { font, weight, color: ink, lineLimit: 1, ...o });
  return { ground, well, ink, gray, accent, muted, t, second: (s, font = 15, o = {}) => t(s, font, "regular", { color: gray, ...o }),
    hero: (label, value, font = 34, o = {}) => VStack({ align: "leading", spacing: 2 }, t(label, 15, "regular", { color: gray }), t(value, font, "bold", { contentTransition: "numericText", accentable: true, ...o })),
    pair: (title, line, font = 15, o = {}) => VStack({ align: "leading", spacing: font > 13 ? 6 : 4, maxWidth: "infinity", frameAlign: "leading" }, t(title, font, "semibold", o), line ? t(line, font, "regular", { color: gray, ...o }) : null),
    root: { containerBackground: { linear: [ground, ground] }, tint: accent, color: ink, lineGap: 3, padding: 4, ...FULL } }; };

const P = (light, dark) => ({ light, dark }), LEFT = { maxWidth: "infinity", frameAlign: "leading" };
const RED = "#E5383B", CORAL = "#FF7A7C", WHITE = "#FFFFFF";
const S = system({ ground: P("#1B1F3B", "#12152A"), well: P("#262B52", "#1E2240"), ink: WHITE, gray: "#FFFFFFC7", accent: CORAL, muted: "#FFFFFFA8" });
const { t, second, hero, pair, root: base } = S;

// Sayacın durumu: hangi yıl, hangi sınav, kaç gün kaldı. Gün, telefonun saat dilimine göre biter.
const durum = (now, zone) => {
  const bugun = dayOf(now, zone || ZONE);
  for (const s of SINAVLAR) {
    const tyt = dayOf(s.tyt), ayt = dayOf(s.ayt);
    if (ayt - bugun >= 0) return { yil: s.yil, s, tyt, ayt, bugun, kalan: Math.max(0, tyt - bugun) };
  }
  return { yil: SINAVLAR[SINAVLAR.length - 1].yil + 1, s: null, bugun };
};
const tarih = (day, yil = true) => { const p = partsOf(day); return p.n + " " + AYLAR[p.month - 1] + (yil ? " " + p.year : ""); };
const kisa = day => { const p = partsOf(day); return p.n + " " + AYLAR[p.month - 1].slice(0, 3); };
const gunAdi = day => GUNLER[partsOf(day).weekday];
const gunYazi = d => (d.kalan === 0 ? (d.bugun >= d.ayt ? "AYT bugün" : d.bugun >= d.tyt ? "TYT bugün" : "Bugün") : d.kalan + " gün");
const etiket = d => d.yil + " YKS'ye kalan" + (d.s && d.s.tahmini ? " (tahmini)" : "");

// Menzil cetveli: son 52 hafta bir şerit. Geçen kısım soluk, kalan menzil kızıl, sonda bayrak; üstünde 4 haftada bir çentik.
const cetvel = (d, w) => {
  const kalanHafta = Math.min(52, Math.ceil(d.kalan / 7)), bw = w - 24, kalanW = Math.max(12, bw * kalanHafta / 52);
  const centik = Array.from({ length: 14 }, () => Capsule({ fill: { color: WHITE, opacity: 0.35 }, width: 2, height: 6 }));
  return HStack({ spacing: 4, height: 24, width: w, align: "bottom", label: kalanHafta + " hafta kaldı" },
    VStack({ spacing: 3, width: bw },
      HStack({ spacing: (bw - 28) / 13 }, centik),
      ZStack({ align: "trailing", width: bw, height: 12 }, Capsule({ fill: { color: WHITE, opacity: 0.18 }, width: bw, height: 12 }), Capsule({ fill: RED, width: kalanW, height: 12 }))),
    Icon("flag", { font: 17, style: "fill", color: CORAL, padding: { bottom: -2 } }));
};
const uclar = d => HStack({ spacing: 8 }, second("TYT " + kisa(d.tyt), 13, LEFT), second("AYT · YDT " + kisa(d.ayt), 13));

const oturumlar = d => [
  { ad: "TYT", uzun: "Temel Yeterlilik", gun: d.tyt },
  { ad: "AYT", uzun: "Alan Yeterlilik", gun: d.ayt },
  { ad: "YDT", uzun: "Yabancı Dil", gun: d.ayt },
];
const satir = (d, o, h) => HStack({ spacing: 12, height: h, ...LEFT },
  t(o.ad, 13, "bold", { width: 48, height: 32, textAlign: "center", background: S.well, cornerRadius: 10 }),
  pair(o.uzun, tarih(o.gun, false) + " " + gunAdi(o.gun), 13),
  t(Math.max(0, o.gun - d.bugun) + " gün", 13, "semibold", { monospacedDigit: true }));
const liste = (d, h) => List({ id: "oturumlar", spacing: 0 }, Header({ height: 32 }, t("Oturumlar", 17, "semibold", { ...LEFT, minScale: 0.8 })), oturumlar(d).map(o => satir(d, o, h)));

// Son 1 yılın günleri: geçenler soluk, kalanlar kızıl, bugün halkalı.
const noktalar = (d, w, cols) => {
  const ilk = d.tyt - 363, cell = w / cols, dh = Math.floor(cell * Math.ceil(364 / cols));
  const gunler = Array.from({ length: 364 }, (_, i) => (ilk + i < d.bugun ? 0.35 : 1));
  return { h: 20 + 8 + dh + 8 + 16, node: VStack({ align: "leading", spacing: 8, ...LEFT }, t("Son 1 yılın günleri", 17, "semibold", { height: 20 }),
    Dots({ data: gunler, columns: cols, gap: 0.3, color: RED, empty: { color: WHITE, opacity: 0.2 }, today: Math.max(0, Math.min(363, d.bugun - ilk)), width: w, height: dh, label: d.kalan + " gün kaldı" }),
    HStack({ ...LEFT, height: 16 }, second("Soluk: geçen günler", 13, LEFT), second("Kalan " + d.kalan, 13))) };
};

const bekleniyor = (ctx, d) => VStack({ ...base, align: "leading", spacing: 6 },
  HStack({ spacing: 6 }, Icon("flag", { font: 17, style: "fill", color: CORAL }), t(d.yil + " YKS", 17, "semibold")),
  Spacer(),
  t("Tarih bekleniyor", ctx.family === "small" ? 17 : 28, "bold", { accentable: true }),
  second("ÖSYM açıklayınca", 15));

const UST = 118;
const govde = (ctx, d) => {
  const f = ctx.family, W = ctx.width, H = ctx.height, room = W - 40, hafta = Math.floor(d.kalan / 7) + " hafta";
  if (f === "small")
    return VStack({ ...base, align: "leading", spacing: 4 },
      HStack({ spacing: 6 }, Icon("flag", { font: 17, style: "fill", color: CORAL }), t(d.yil + " YKS", 15, "semibold")),
      Spacer({ minLength: 0 }),
      second("Kalan", 15),
      t(gunYazi(d), 28, "bold", { accentable: true, contentTransition: "numericText", minScale: 0.7 }),
      second("TYT " + tarih(d.tyt, false), 13));
  const top = HStack({ align: "bottom", spacing: 12 }, hero(etiket(d), gunYazi(d), 34, { minScale: 0.7 }), Spacer({ minLength: 0 }),
    t(hafta, 17, "semibold", { color: CORAL, padding: { bottom: 6 } }));
  const ust = w => VStack({ align: "leading", spacing: 12, width: w, height: UST, frameAlign: "topLeading" }, top, VStack({ align: "leading", spacing: 6 }, cetvel(d, w), uclar(d)));
  if (f === "medium")
    return VStack({ ...base, align: "leading", spacing: 0 }, top, Spacer({ minLength: 8 }), cetvel(d, room), VStack({ height: 22, frameAlign: "bottom", ...LEFT }, uclar(d)));
  if (f === "large")
    return VStack({ ...base, align: "leading", spacing: 16 }, ust(room), liste(d, (H - 40 - UST - 16 - 32) / 3));
  if (f === "extraWide") {
    const cw = (room - 32) / 2, n = noktalar(d, cw, 24);
    return HStack({ ...base, align: "top", spacing: 32 },
      VStack({ align: "leading", spacing: 16, width: cw, maxHeight: "infinity", frameAlign: "top" }, ust(cw), liste(d, (H - 40 - UST - 16 - 32) / 3)),
      VStack({ width: cw, maxHeight: "infinity", frameAlign: "top" }, n.node));
  }
  const n = noktalar(d, room, 32);
  return VStack({ ...base, align: "leading", spacing: 16 }, ust(room), liste(d, (H - 40 - UST - 16 - 32 - 16 - n.h) / 3), n.node);
};

widget = {
  layout: 2,
  initialState: {},
  refreshMinutes: 720,
  timeline(ctx) { return midnights(ctx.now); },
  render(ctx) {
    const d = durum(ctx.now, ctx.timeZone);
    return d.s ? govde(ctx, d) : bekleniyor(ctx, d);
  },
  extraWide: ctx => widget.render(ctx),
  lockScreen: {
    circular: ctx => { const d = durum(ctx.now, ctx.timeZone); return d.s
      ? Gauge({ value: Math.max(0, 364 - d.kalan), min: 0, max: 364, label: "YKS", valueLabel: String(d.kalan), style: "circularCapacity" })
      : VStack({ spacing: 0 }, Text("YKS", { font: 13 }), Text(String(d.yil), { font: 15, weight: "semibold", lineLimit: 1, minScale: 0.6 })); },
    rectangular: ctx => { const d = durum(ctx.now, ctx.timeZone); return VStack({ align: "leading", spacing: 0, maxWidth: "infinity", frameAlign: "leading" },
      Text(d.yil + " YKS", { font: 15, weight: "semibold", lineLimit: 1 }),
      Text(d.s ? (d.kalan === 0 ? gunYazi(d) : d.kalan + " gün kaldı") : "Tarih bekleniyor", { font: 15, lineLimit: 1, minScale: 0.6 }),
      Text(d.s ? "TYT " + tarih(d.tyt, false) : "ÖSYM açıklayınca", { font: 15, color: "secondary", lineLimit: 1, minScale: 0.6 })); },
    inline: ctx => { const d = durum(ctx.now, ctx.timeZone); return Text(d.s ? "YKS'ye " + d.kalan + " gün" : d.yil + " YKS · tarih bekleniyor", { lineLimit: 1 }); },
  },
};
