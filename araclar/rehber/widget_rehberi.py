#!/usr/bin/env python3
"""Arkadaşlara gönderilecek kısa iPhone widget rehberinin HTML'ini üretir.

Kullanım (proje kökünden):
  python3 araclar/rehber/widget_rehberi.py
  node araclar/rehber/pdf.js build/rehber/widget.html docs/Kizilelma_iPhone_Widget.pdf "Kızılelma iPhone Widget"
"""
import os

KOK = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
CIKTI = os.path.join(KOK, "build", "rehber")
os.makedirs(CIKTI, exist_ok=True)
YAZI = os.path.join(KOK, "assets", "fonts")
LOGO = open(os.path.join(KOK, "assets", "logo", "ikon.svg"), encoding="utf-8").read()

# Widget kodunun adresi (düz yazı). Tek yerde: değişirse burayı ve icerik.py'deki SCRIPT'i güncelle.
SCRIPT = "https://raw.githubusercontent.com/ebutlpdl-spec/kizilelma/claude/jolly-faraday-kr2swb/scriptable/Kizilelma_Widget.js"

ADIMLAR = [
    ("Scriptable'ı indir",
     "App Store'da <b>Scriptable</b> diye ara ve indir. Ücretsiz.",
     "Simgesi siyah, üzerinde beyaz kod işareti var."),
    ("Kodu kopyala",
     f"Bu bağlantıyı <b>Safari</b>'de aç:<br><a class=\"link\" href=\"{SCRIPT}\">{SCRIPT}</a><br>"
     "Yazının üzerine basılı tut &gt; <b>Tümünü Seç</b> &gt; <b>Kopyala</b>.",
     "Sayfada düz yazı halinde kod görürsün."),
    ("Scriptable'a yapıştır",
     "Scriptable'ı aç. Sağ üstteki <b>+</b>'ya dokun. Boş sayfaya bir kez dokun &gt; <b>Yapıştır</b>.<br>"
     "En üstteki <b>Untitled Script</b> yazısına dokun, adı <b>Kizilelma</b> yap. Sol üstte <b>Done</b>.",
     "Listede \"Kizilelma\" adında bir script."),
    ("Widget'ı ana ekrana ekle",
     "Ana ekranda boş bir yere basılı tut. Sol üstte <b>Düzenle</b> &gt; <b>Widget Ekle</b>. "
     "Listeden <b>Scriptable</b>'ı seç, boyutu seç &gt; <b>Widget Ekle</b>.",
     "Ana ekranda boş bir Scriptable kutusu."),
    ("Widget'a kodu bağla",
     "Kutuya basılı tut &gt; <b>Widget'ı Düzenle</b> &gt; <b>Script</b> satırına dokun &gt; <b>Kizilelma</b>. Dışarı dokun.",
     "Lacivert kutuda \"2027 YKS'ye kalan · ... gün\"."),
]

SORUNLAR = [
    ("Kutuda \"Select script in widget configurator\" yazıyor", "5. adımı yap."),
    ("Kutuda hata yazıyor", "Kod eksik kopyalanmış. Scriptable'da script'i aç, hepsini sil, 2. ve 3. adımı tekrarla."),
    ("Kutuya dokununca Scriptable açılıyor", "Normal. Apple, widget'tan web uygulamasını açmaya izin vermiyor."),
]

CSS = f"""
@font-face {{ font-family: Inter; src: url('file://{YAZI}/Inter-Regular.ttf'); font-weight: 400; }}
@font-face {{ font-family: Inter; src: url('file://{YAZI}/Inter-SemiBold.ttf'); font-weight: 600; }}
@font-face {{ font-family: Inter; src: url('file://{YAZI}/Inter-Bold.ttf'); font-weight: 700; }}
@font-face {{ font-family: SG; src: url('file://{YAZI}/SpaceGrotesk-Bold.ttf'); font-weight: 700; }}
* {{ box-sizing: border-box; }}
html {{ -webkit-print-color-adjust: exact; print-color-adjust: exact; }}
body {{ font-family: Inter, sans-serif; color: #14161F; font-size: 10.5pt; line-height: 1.38; margin: 0; }}
h1, h2 {{ font-family: SG, Inter, sans-serif; line-height: 1.2; }}
.ust {{ display: flex; align-items: center; gap: 12pt; margin-bottom: 6pt; }}
.ust svg {{ width: 32pt; height: 32pt; flex: none; }}
h1 {{ font-size: 21pt; margin: 0; }}
.alt {{ color: #5B6070; margin: 0 0 10pt; }}
h2 {{ font-size: 14pt; margin: 10pt 0 5pt; border-bottom: 2px solid #E5383B; padding-bottom: 3pt; }}
.not {{ background: #EDF2FF; border-left: 4px solid #3B5BDB; padding: 7pt 10pt; border-radius: 6px; margin: 6pt 0; }}
.adim {{ display: flex; gap: 10pt; border: 1px solid #E6E8EF; border-radius: 12px; padding: 7pt 10pt; margin: 0 0 5pt; break-inside: avoid; }}
.no {{ flex: none; width: 24pt; height: 24pt; border-radius: 12pt; background: #E5383B; color: #fff; font-weight: 700;
       display: flex; align-items: center; justify-content: center; font-family: SG, Inter; }}
.adim h3 {{ font-family: SG, Inter; font-size: 12.5pt; margin: 1pt 0 2pt; }}
.adim p {{ margin: 0 0 3pt; }}
.dogru {{ color: #2B8A3E; font-size: 10.5pt; }}
a {{ color: #2B44B0; text-decoration: none; }}
.link {{ font-size: 9pt; word-break: break-all; }}
table {{ width: 100%; border-collapse: collapse; font-size: 10.5pt; }}
th, td {{ border: 1px solid #E6E8EF; padding: 5pt 7pt; text-align: left; vertical-align: top; }}
th {{ background: #F4F5F9; }}
.sorun {{ margin: 0; padding-left: 16pt; }}
.sorun li {{ margin-bottom: 3pt; }}
"""

adimlar = "".join(
    f'<div class="adim"><div class="no">{i}</div><div><h3>{b}</h3><p>{n}</p>'
    f'<p class="dogru">Doğru yoldasın: {g}</p></div></div>'
    for i, (b, n, g) in enumerate(ADIMLAR, 1))
sorunlar = "".join(f"<li><b>{s}:</b> {c}</li>" for s, c in SORUNLAR)

html = f"""<!DOCTYPE html><html lang="tr"><head><meta charset="utf-8"><title>Kızılelma iPhone Widget</title>
<style>{CSS}</style></head><body>
<div class="ust">{LOGO}<div><h1>Kızılelma YKS Sayacı Widget'ı</h1></div></div>
<p class="alt">iPhone ana ekranında YKS'ye kalan gün, hafta ve sınav tarihleri. Ücretsiz, 3 dakika. Tarih değişirse kendiliğinden güncellenir. Menü adları iOS sürümüne göre biraz farklı olabilir.</p>
<h2>Adımlar</h2>
{adimlar}
<p><b>Kilit ekranına da eklemek istersen:</b> kilit ekranına basılı tut &gt; <b>Özelleştir</b> &gt; <b>Kilitli Ekran</b> &gt;
saatin altındaki alana dokun &gt; <b>Scriptable</b>. Eklenen kutuya dokun &gt; Script: <b>Kizilelma</b>.</p>
<h2>Olmazsa</h2>
<ul class="sorun">{sorunlar}</ul>
</body></html>"""
yol = os.path.join(CIKTI, "widget.html")
with open(yol, "w", encoding="utf-8") as f:
    f.write(html)
print(yol)
