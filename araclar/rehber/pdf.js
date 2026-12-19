// Rehber HTML'ini PDF'e çevirir (Chromium / Playwright).
// Kullanım (proje kökünden): python3 araclar/rehber/olustur.py && node araclar/rehber/pdf.js
const path = require('path');
const { chromium } = require('playwright');

(async () => {
  const kok = path.resolve(__dirname, '..', '..');
  const b = await chromium.launch();
  const p = await b.newPage();
  await p.goto('file://' + path.join(kok, 'build', 'rehber', 'rehber.html'), { waitUntil: 'load' });
  await p.evaluate(() => document.fonts.ready);
  await p.pdf({
    path: path.join(kok, 'docs', 'Kizilelma_Kurulum_Rehberi.pdf'),
    format: 'A4',
    printBackground: true,
    displayHeaderFooter: true,
    headerTemplate: '<span></span>',
    footerTemplate:
      '<div style="width:100%;font-size:8px;color:#5B6070;text-align:center;font-family:Inter,sans-serif">' +
      'Kızılelma Kurulum Rehberi · <span class="pageNumber"></span> / <span class="totalPages"></span></div>',
    margin: { top: '16mm', bottom: '18mm', left: '15mm', right: '15mm' },
  });
  await b.close();
  console.log('docs/Kizilelma_Kurulum_Rehberi.pdf');
})();
