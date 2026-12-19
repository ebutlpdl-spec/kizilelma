// Widget önizleme kartlarını PNG olarak kaydeder (widget_onerileri/ klasörüne).
// Kullanım (proje kökünden): node araclar/widget_onizleme/cek.js
const path = require('path');
const fs = require('fs');
const { chromium } = require('playwright');

const ADLAR = {
  k1: '1_gunluk_hedef', k2: '2_gorevler', k3: '3_takvim', k4: '4_tekrar', k5: '5_deneme',
  k6: '6_uyku', k7: '7_oda', k8: '8_yks_sayaci', k9: '9_android', k10: '10_kilit_ekrani',
};

(async () => {
  const kok = path.resolve(__dirname, '..', '..');
  const cikti = path.join(kok, 'widget_onerileri');
  fs.mkdirSync(cikti, { recursive: true });
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 820, height: 1200 }, deviceScaleFactor: 2 });
  await p.goto('file://' + path.join(__dirname, 'onizleme.html'), { waitUntil: 'load' });
  await p.evaluate(() => document.fonts.ready);
  for (const [id, ad] of Object.entries(ADLAR)) {
    await p.locator('#' + id).screenshot({ path: path.join(cikti, ad + '.png') });
    console.log(ad + '.png');
  }
  await b.close();
})();
