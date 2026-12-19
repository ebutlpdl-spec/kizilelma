#!/usr/bin/env python3
"""Kişisel widget (hedef ve görevler) rehberinin HTML'ini üretir.

Kullanım (proje kökünden):
  python3 araclar/rehber/kisisel_widget_rehberi.py
  node araclar/rehber/pdf.js build/rehber/kisisel.html docs/Kizilelma_iPhone_Kisisel_Widget.pdf "Kızılelma iPhone Kişisel Widget"
"""
import os

KOK = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
CIKTI = os.path.join(KOK, "build", "rehber")
os.makedirs(CIKTI, exist_ok=True)
YAZI = os.path.join(KOK, "assets", "fonts")
LOGO = open(os.path.join(KOK, "assets", "logo", "ikon.svg"), encoding="utf-8").read()


TABAN = "https://raw.githubusercontent.com/ebutlpdl-spec/kizilelma/claude/jolly-faraday-kr2swb/scriptable/"
HEDEF = TABAN + "Kizilelma_Hedef.js"
GOREV = TABAN + "Kizilelma_Gorevler.js"

ADIMLAR = [
    ("Scriptable'ı indir",
     "App Store'da <b>Scriptable</b> diye ara ve indir. Ücretsiz. (YKS sayacı widget'ı için indirdiysen bu adımı atla.)",
     "Simgesi siyah, üzerinde beyaz kod işareti var."),
    ("Kızılelma'dan widget kodunu al",
     "Kızılelma'yı aç &gt; sağ üstte <b>dişli</b> (Ayarlar) &gt; aşağı kaydır &gt; <b>iPhone widget'ı</b> &gt; "
     "<b>Widget kodu oluştur ve kopyala</b>.",
     "\"Widget kodu kopyalandı\" yazısı. Kod panoda kalır; başka bir şey kopyalama."),
    ("Hedef widget'ının kodunu Scriptable'a yapıştır",
     f"<b>Safari</b>'de aç:<br><a class=\"link\" href=\"{HEDEF}\">{HEDEF}</a><br>"
     "Yazıya basılı tut &gt; <b>Tümünü Seç</b> &gt; <b>Kopyala</b>. Scriptable'ı aç &gt; <b>+</b> &gt; boş sayfaya dokun &gt; <b>Yapıştır</b>. "
     "Üstteki adı <b>Kizilelma Hedef</b> yap &gt; <b>Done</b>.",
     "Listede \"Kizilelma Hedef\" adında bir script."),
    ("Görevler widget'ının kodunu yapıştır",
     f"Aynısını bu adresle yap:<br><a class=\"link\" href=\"{GOREV}\">{GOREV}</a><br>Adı <b>Kizilelma Gorevler</b> olsun.",
     "Listede iki Kızılelma script'i."),
    ("Widget'ı ana ekrana ekle",
     "Ana ekranda boş yere basılı tut &gt; <b>Düzenle</b> &gt; <b>Widget Ekle</b> &gt; <b>Scriptable</b> &gt; boyut seç. "
     "Hedef için küçük ya da orta, görevler için orta ya da büyük uygun.",
     "Ana ekranda boş bir Scriptable kutusu."),
    ("Script'i ve widget kodunu bağla",
     "Kutuya basılı tut &gt; <b>Widget'ı Düzenle</b>. <b>Script</b> satırından <b>Kizilelma Hedef</b> (ya da Gorevler) seç. "
     "<b>Parameter</b> kutusuna dokun &gt; <b>Yapıştır</b> (2. adımdaki kod). Dışarı dokun.",
     "Lacivert kutuda halka ve seri. Veri birkaç saniyede gelir."),
]

SORUNLAR = [
    ("\"Widget kodu yok\" yazıyor", "6. adımda Parameter kutusuna kodu yapıştır. Bir kez yapıştırınca telefon hatırlar."),
    ("\"Widget kodu geçersiz\" yazıyor", "Kod yenilenmiş ya da iptal edilmiş. Kızılelma'da yeni kod oluştur, Parameter'a yapıştır."),
    ("Her şey 0 görünüyor", "Kızılelma'yı bir kez aç ve birkaç saniye bekle. Widget, uygulamanın sunucuya gönderdiği son bilgiyi gösterir."),
    ("Yeni kayıt hemen görünmüyor", "iPhone widget'ları kendi zamanlamasıyla yenilenir (15-60 dakika). Scriptable'ı açmak yenilemeyi hızlandırır."),
    ("Kodu birine gönderdim", "Kızılelma &gt; Ayarlar &gt; iPhone widget'ı &gt; <b>Widget kodunu iptal et</b>, sonra yenisini oluştur."),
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

html = f"""<!DOCTYPE html><html lang="tr"><head><meta charset="utf-8"><title>Kızılelma iPhone Kişisel Widget</title>
<style>{CSS}</style></head><body>
<div class="ust">{LOGO}<div><h1>Kişisel Widget: Hedef ve Görevler</h1></div></div>
<p class="alt">Günlük hedef halkası, seri ve bugünün görevleri iPhone ana ekranında ve kilit ekranında. Ücretsiz. Kızılelma hesabı gerekir; web uygulamasında giriş yapmış olmalısın. Menü adları iOS sürümüne göre biraz farklı olabilir.</p>
<h2>Adımlar</h2>
{adimlar}
<p><b>Kilit ekranına eklemek için:</b> kilit ekranına basılı tut &gt; <b>Özelleştir</b> &gt; <b>Kilitli Ekran</b> &gt; saatin altındaki alana dokun &gt; <b>Scriptable</b>. Eklenen kutuya dokunup Script ve Parameter'ı aynı şekilde ayarla.</p>
<div class="not"><b>Neler görünür:</b> sadece bugünkü süre, günlük hedef, seri, dondurma hakkı ve bugünün görevleri. Soru sayıları, notlar, uyku saatleri hiç okunmaz. Görevleri widget'tan işaretleyemezsin (iPhone buna izin vermiyor). <b>Kodu kimseyle paylaşma.</b></div>
<h2>Olmazsa</h2>
<ul class="sorun">{sorunlar}</ul>
</body></html>"""
yol = os.path.join(CIKTI, "kisisel.html")
with open(yol, "w", encoding="utf-8") as f:
    f.write(html)
print(yol)
