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
