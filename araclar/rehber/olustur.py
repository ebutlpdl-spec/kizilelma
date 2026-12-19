#!/usr/bin/env python3
"""Kurulum rehberinin HTML'ini üretir. PDF için: node araclar/rehber/pdf.js

Kullanım (proje kökünden): python3 araclar/rehber/olustur.py
Çıktı: build/rehber/rehber.html
"""
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
from icerik import BOLUMLER  # noqa: E402

KOK = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
CIKTI = os.path.join(KOK, "build", "rehber")
os.makedirs(CIKTI, exist_ok=True)

YAZI = os.path.join(KOK, "assets", "fonts")
LOGO = open(os.path.join(KOK, "assets", "logo", "ikon.svg"), encoding="utf-8").read()

CSS = f"""
@font-face {{ font-family: Inter; src: url('file://{YAZI}/Inter-Regular.ttf'); font-weight: 400; }}
@font-face {{ font-family: Inter; src: url('file://{YAZI}/Inter-Medium.ttf'); font-weight: 500; }}
@font-face {{ font-family: Inter; src: url('file://{YAZI}/Inter-SemiBold.ttf'); font-weight: 600; }}
@font-face {{ font-family: Inter; src: url('file://{YAZI}/Inter-Bold.ttf'); font-weight: 700; }}
@font-face {{ font-family: SG; src: url('file://{YAZI}/SpaceGrotesk-Medium.ttf'); font-weight: 500; }}
@font-face {{ font-family: SG; src: url('file://{YAZI}/SpaceGrotesk-Bold.ttf'); font-weight: 700; }}
@page {{ size: A4; margin: 16mm 15mm 18mm 15mm; }}
* {{ box-sizing: border-box; }}
html {{ -webkit-print-color-adjust: exact; print-color-adjust: exact; }}
body {{ font-family: Inter, sans-serif; color: #14161F; font-size: 11pt; line-height: 1.5; margin: 0; }}
h1, h2, h3 {{ font-family: SG, Inter, sans-serif; line-height: 1.25; }}
h2 {{ font-size: 17pt; margin: 0 0 8pt; padding-top: 2pt; border-bottom: 2px solid #E5383B; padding-bottom: 4pt; }}
.bolum {{ margin-top: 18pt; }}
h2 {{ break-after: avoid; }}
.icindekiler + .bolum {{ break-before: page; margin-top: 0; }}
a {{ color: #2B44B0; text-decoration: none; word-break: break-word; }}
code {{ font-family: Inter, sans-serif; font-weight: 600; background: #EEF0F6; border-radius: 4px;
       padding: 0 3px; word-break: break-all; font-size: 9.5pt; }}
.yer {{ background: #FFE3E3; color: #A61E1E; font-weight: 700; border-radius: 3px; padding: 0 3px; }}
code .yer {{ padding: 0; border-radius: 0; }}
p {{ margin: 0 0 7pt; }}
ul, ol {{ margin: 0 0 8pt; padding-left: 18pt; }}
li {{ margin-bottom: 3pt; }}
table {{ width: 100%; border-collapse: collapse; margin: 4pt 0 10pt; font-size: 9.5pt; }}
th, td {{ border: 1px solid #E6E8EF; padding: 5pt 6pt; vertical-align: top; text-align: left; }}
th {{ background: #F4F5F9; font-weight: 600; }}
tr {{ break-inside: avoid; }}
dl {{ margin: 0; }}
dt {{ font-weight: 700; margin-top: 6pt; }}
dd {{ margin: 0 0 0 12pt; }}
.not {{ background: #EDF2FF; border-left: 4px solid #3B5BDB; padding: 8pt 10pt; border-radius: 6px; margin: 8pt 0; }}
.mesaj {{ background: #F4F5F9; border: 1px solid #E6E8EF; border-radius: 10px; padding: 10pt 12pt; margin: 6pt 0 10pt;
          word-break: break-word; }}
.adres-satir {{ background: #F4F5F9; border-radius: 8px; padding: 6pt 10pt; }}
.adim {{ border: 1px solid #E6E8EF; border-radius: 12px; padding: 9pt 11pt 6pt; margin: 0 0 9pt; break-inside: avoid; }}
.adim h3 {{ font-size: 12pt; margin: 0 0 5pt; color: #14161F; }}
.alan {{ display: flex; gap: 8pt; margin-bottom: 4pt; }}
.etiket {{ flex: 0 0 70pt; font-weight: 600; color: #5B6070; font-size: 9pt; padding-top: 1pt; }}
.deger {{ flex: 1; min-width: 0; }}
.gor .etiket {{ color: #2B8A3E; }}
.hata .etiket {{ color: #C2410C; }}
.kapak {{ height: 245mm; display: flex; flex-direction: column; justify-content: center; align-items: center; text-align: center; }}
.kapak svg {{ width: 46mm; height: 46mm; }}
.kapak h1 {{ font-size: 32pt; margin: 14pt 0 2pt; }}
.kapak .slogan {{ color: #5B6070; font-size: 13pt; margin-bottom: 26pt; }}
.kapak .alt {{ font-size: 15pt; font-family: SG, Inter; font-weight: 700; }}
.kapak .tarih {{ color: #5B6070; margin-top: 6pt; }}
.icindekiler {{ break-before: page; }}
.icindekiler ol {{ font-size: 11pt; }}
.sira li {{ margin-bottom: 2pt; }}
.uyari {{ background: #FFF4E6; border-left: 4px solid #E8590C; padding: 8pt 10pt; border-radius: 6px; margin: 8pt 0; }}
.bitti {{ display: inline-block; font-family: Inter; font-size: 9pt; font-weight: 600; color: #2B8A3E; background: #EBFBEE;
          border-radius: 10px; padding: 1pt 7pt; margin-left: 6pt; vertical-align: middle; }}
.icindekiler li .bitti {{ font-size: 8pt; }}
"""

ALANLAR = [("git", "Git", ""), ("dokun", "Ne yap", ""),
           ("gor", "Doğru yoldasın", "gor"), ("hata", "Olmazsa", "hata")]


def adim_html(a):
    satirlar = []
    for anahtar, etiket, sinif in ALANLAR:
        deger = a.get(anahtar)
        if not deger:
            continue
        if anahtar == "git" and deger.startswith("http"):
            # İçinde KULLANICIADI yeri olan adresler bağlantı yapılamaz, yazı olarak gösterilir.
            deger = f'<code>{deger}</code>' if "<" in deger else f'<a href="{deger}">{deger}</a>'
        satirlar.append(f'<div class="alan {sinif}"><div class="etiket">{etiket}</div><div class="deger">{deger}</div></div>')
    return f'<div class="adim"><h3>{a["baslik"]}</h3>{"".join(satirlar)}</div>'


ROZET = '<span class="bitti">Tamamlandı</span>'
govde = [f"""
<section class="kapak">
{LOGO}
<h1>Kızılelma</h1>
<div class="slogan">Her gün biraz daha ileri</div>
<div class="alt">Kurulum Rehberi</div>
<div class="tarih">Kısa ve adım adım · 19 Aralık 2026</div>
</section>
<section class="icindekiler"><h2>İçindekiler</h2><ol>
{"".join(f"<li>{b['baslik']}{ROZET if b['bitti'] else ''}</li>" for b in BOLUMLER)}
</ol></section>
"""]
for i, b in enumerate(BOLUMLER):
    govde.append(f'<section class="bolum"><h2>{b["no"]}. {b["baslik"]}{ROZET if b["bitti"] else ""}</h2>{b["giris"]}'
                 f'{"".join(adim_html(a) for a in b["adimlar"])}{b["sonra"]}</section>')

html = f"""<!DOCTYPE html><html lang="tr"><head><meta charset="utf-8">
<title>Kızılelma Kurulum Rehberi</title><style>{CSS}</style></head><body>{"".join(govde)}</body></html>"""
with open(os.path.join(CIKTI, "rehber.html"), "w", encoding="utf-8") as f:
    f.write(html)
print(os.path.join(CIKTI, "rehber.html"))
