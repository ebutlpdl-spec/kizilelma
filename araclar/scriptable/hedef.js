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
