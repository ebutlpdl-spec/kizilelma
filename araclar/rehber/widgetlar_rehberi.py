#!/usr/bin/env python3
"""Tüm iPhone widget'larının tek rehberinin HTML'ini üretir.

Kullanım (proje kökünden):
  python3 araclar/rehber/widgetlar_rehberi.py
  node araclar/rehber/pdf.js build/rehber/widgetlar.html docs/Kizilelma_iPhone_Widgetlar.pdf "Kızılelma iPhone Widget'ları"
"""
import os

KOK = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
CIKTI = os.path.join(KOK, "build", "rehber")
os.makedirs(CIKTI, exist_ok=True)
YAZI = os.path.join(KOK, "assets", "fonts")
LOGO = open(os.path.join(KOK, "assets", "logo", "ikon.svg"), encoding="utf-8").read()


TABAN = "https://raw.githubusercontent.com/ebutlpdl-spec/kizilelma/main/scriptable/"
# (script adı, dosya, ne gösterir, boyutlar, hesap gerekir mi)
WIDGETLAR = [
    ("Kizilelma YKS", "Kizilelma_Widget.js", "YKS'ye kalan gün, hafta, TYT / AYT tarihleri", "küçük, orta, büyük; kilit ekranı", False),
    ("Kizilelma Hedef", "Kizilelma_Hedef.js", "Günlük hedef halkası, çalışma serisi, dondurma hakkı", "küçük, orta; kilit ekranı", True),
    ("Kizilelma Gorevler", "Kizilelma_Gorevler.js", "Bugünün görevleri, kaçı yapıldı, \"dünden aktarıldı\"", "küçük, orta, büyük; kilit ekranı", True),
    ("Kizilelma Takvim", "Kizilelma_Takvim.js", "Haftanın günleri (yeşil / turuncu nokta), sıradaki görevler, bugün ve yarın", "küçük, orta, büyük; kilit ekranı", True),
    ("Kizilelma Uyku", "Kizilelma_Uyku.js", "Yatış hedefi, uyku serisi, son gecelerin çubukları", "küçük, orta, büyük; kilit ekranı", True),
]

ADIMLAR = [
    ("Scriptable'ı indir",
     "App Store'da <b>Scriptable</b> diye ara ve indir. Ücretsiz.",
     "Simgesi siyah, üzerinde beyaz kod işareti var."),
    ("Widget kodunu al (YKS sayacı için gerekmez)",
     "Kızılelma'yı aç &gt; sağ üstte <b>dişli</b> (Ayarlar) &gt; <b>iPhone widget'ı</b> &gt; <b>Widget kodu oluştur ve kopyala</b>. "
     "Hesaba giriş yapmış olmalısın. Tek kod dört kişisel widget için de geçer.",
     "\"Widget kodu kopyalandı\" yazısı. Kodu kimseyle paylaşma."),
    ("Script'i Scriptable'a ekle",
     "Aşağıdaki tablodan istediğin widget'ın bağlantısını <b>Safari</b>'de aç. Yazıya basılı tut &gt; <b>Tümünü Seç</b> &gt; <b>Kopyala</b>. "
     "Scriptable'ı aç &gt; <b>+</b> &gt; boş sayfaya dokun &gt; <b>Yapıştır</b>. Üstteki adı tablodaki script adı yap &gt; <b>Done</b>. "
     "Her widget için tekrarla.",
     "Scriptable listesinde script'in adı."),
    ("Widget'ı ana ekrana ekle",
     "Ana ekranda boş yere basılı tut &gt; <b>Düzenle</b> &gt; <b>Widget Ekle</b> &gt; <b>Scriptable</b> &gt; boyutu seç &gt; <b>Widget Ekle</b>.",
     "Ana ekranda boş bir Scriptable kutusu."),
    ("Script'i ve kodu bağla",
     "Kutuya basılı tut &gt; <b>Widget'ı Düzenle</b>. <b>Script</b> satırından widget'ın script'ini seç. "
     "<b>Parameter</b> kutusuna widget kodunu yapıştır (2. adım). Dışarı dokun. "
     "YKS sayacında Parameter boş kalabilir; istersen <b>mavi</b>, <b>kizil</b> ya da <b>siyah</b> yazıp rengi değiştir.",
     "Kutuda widget'ın verisi. İlk veri birkaç saniye sürebilir."),
]

SORUNLAR = [
    ("\"Widget kodu yok\" yazıyor", "5. adımda Parameter kutusuna kodu yapıştır. Bir kez yapıştırınca telefon hatırlar."),
    ("\"Widget kodu geçersiz\" yazıyor", "Kod yenilenmiş ya da iptal edilmiş. Kızılelma'da yeni kod oluştur, Parameter'a yapıştır."),
    ("Veriler 0 ya da boş", "Kızılelma'yı bir kez aç, birkaç saniye bekle. Widget, uygulamanın sunucuya gönderdiği son bilgiyi gösterir."),
    ("Yeni kayıt hemen görünmüyor", "iPhone widget'ları 15-60 dakikada bir yenilenir. Scriptable'ı açmak yenilemeyi hızlandırır."),
    ("Hata yazısı ya da boş kutu", "Kod eksik kopyalanmış olabilir. Script'i silip 3. adımı tekrarla."),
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
.link {{ font-size: 8pt; word-break: break-all; }}
.kucuk {{ color: #5B6070; font-size: 8.5pt; }}
table {{ width: 100%; border-collapse: collapse; font-size: 9.5pt; }}
th, td {{ border: 1px solid #E6E8EF; padding: 5pt 7pt; text-align: left; vertical-align: top; }}
th {{ background: #F4F5F9; }}
.sorun {{ margin: 0; padding-left: 16pt; }}
.sorun li {{ margin-bottom: 3pt; }}
"""

satirlar = "".join(
    f"<tr><td><b>{ad}</b>{'' if kod else '<br><span class=\"kucuk\">hesap gerekmez</span>'}</td><td>{ne}<br><span class=\"kucuk\">{boy}</span></td>"
    f"<td><a class=\"link\" href=\"{TABAN}{dosya}\">{TABAN}{dosya}</a></td></tr>"
    for ad, dosya, ne, boy, kod in WIDGETLAR)
adimlar = "".join(
    f'<div class="adim"><div class="no">{i}</div><div><h3>{b}</h3><p>{n}</p>'
    f'<p class="dogru">Doğru yoldasın: {g}</p></div></div>'
    for i, (b, n, g) in enumerate(ADIMLAR, 1))
sorunlar = "".join(f"<li><b>{s}:</b> {c}</li>" for s, c in SORUNLAR)

html = f"""<!DOCTYPE html><html lang="tr"><head><meta charset="utf-8"><title>Kızılelma iPhone Widget'ları</title>
<style>{CSS}</style></head><body>
<div class="ust">{LOGO}<div><h1>Widget'lar</h1></div></div>
<p class="alt">Ana ekranda ve kilit ekranında YKS sayacı, günlük hedef, görevler, takvim ve uyku. Hepsi ücretsiz. Menü adları iOS sürümüne göre biraz farklı olabilir.</p>
<h2>Adımlar</h2>
{adimlar}
<h2>Widget'lar ve bağlantıları</h2>
<table><tr><th>Script adı</th><th>Ne gösterir</th><th>Bağlantı (Safari'de aç)</th></tr>{satirlar}</table>
<p><b>Kilit ekranına eklemek için:</b> kilit ekranına basılı tut &gt; <b>Özelleştir</b> &gt; <b>Kilitli Ekran</b> &gt; saatin altındaki alana dokun &gt; <b>Scriptable</b>. Eklenen kutuya dokunup Script ve Parameter'ı aynı şekilde ayarla.</p>
<div class="not"><b>Neler görünür:</b> bugünkü süre, günlük hedef, seri, dondurma hakkı, görevler (başlık, ders, saat, süre) ve uyku saatlerin. Soru sayıları, notlar, defterler ve denemeler hiç okunmaz. Uyku saatlerin sadece senin widget'ında görünür, odada asla. Görevleri widget'tan işaretleyemezsin (iPhone buna izin vermiyor). <b>Kodu kimseyle paylaşma.</b></div>
<h2>Olmazsa</h2>
<ul class="sorun">{sorunlar}</ul>
</body></html>"""
yol = os.path.join(CIKTI, "widgetlar.html")
with open(yol, "w", encoding="utf-8") as f:
    f.write(html)
print(yol)
