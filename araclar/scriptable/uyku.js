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
