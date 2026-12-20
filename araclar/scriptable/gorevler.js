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
