// Defter ekranları için örnek soru fotoğrafları üretir (kendi yazdığımız sorular).
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
const sorular = [
  ['7.', 'f(x) = x³ − 3x² + 5 fonksiyonunun yerel minimum değeri kaçtır?', ['A) −1', 'B) 0', 'C) 1', 'D) 3', 'E) 5'], 'f′(x) = 3x² − 6x = 0<br>x = 0, x = 2<br>f(2) = 8 − 12 + 5 = 1'],
  ['12.', 'Bir araç 20 m/s hızla giderken 4 m/s² ile yavaşlıyor. Kaç metre sonra durur?', ['A) 25', 'B) 40', 'C) 50', 'D) 80', 'E) 100'], 'v² = 2·a·x<br>400 = 8x<br>x = 50 m'],
  ['3.', 'a + b = 12 ve a·b = 32 olduğuna göre a² + b² kaçtır?', ['A) 64', 'B) 72', 'C) 80', 'D) 96', 'E) 112'], '(a+b)² − 2ab<br>= 144 − 64 = 80'],
];
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 640, height: 480 } });
  const cikti = [];
  for (const [no, s, sik, el] of sorular) {
    await p.setContent(`<body style="margin:0;background:#f3efe6;font-family:Georgia,serif;color:#222"><div style="padding:34px 38px;transform:rotate(-1.1deg)"><div style="font-size:25px;line-height:1.45"><b>${no}</b> ${s}</div><div style="display:flex;gap:24px;margin-top:20px;font-size:21px">${sik.map((x) => `<span>${x}</span>`).join('')}</div><div style="font-family:cursive;font-style:italic;color:#1d4fc4;font-size:27px;margin:34px 0 0 50px;line-height:1.5;transform:rotate(-2deg)">${el}</div></div></body>`);
    cikti.push((await p.screenshot({ type: 'jpeg', quality: 60 })).toString('base64'));
  }
  await b.close();
  fs.writeFileSync(path.join(__dirname, 'ornek_foto.dart'),
    '// foto_uret.js üretir; elle değiştirme.\nconst ornekFotolar = <String>[\n' + cikti.map((c) => `  '${c}',\n`).join('') + '];\n');
})();
