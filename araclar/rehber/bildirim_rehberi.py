#!/usr/bin/env python3
"""iPhone bildirim kurulum rehberinin HTML'ini üretir.

Kullanım (proje kökünden):
  python3 araclar/rehber/bildirim_rehberi.py
  node araclar/rehber/pdf.js build/rehber/bildirim.html docs/Kizilelma_Bildirim_Kurulumu.pdf "Kızılelma Bildirim Kurulumu"
"""
import os

KOK = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
CIKTI = os.path.join(KOK, "build", "rehber")
os.makedirs(CIKTI, exist_ok=True)
YAZI = os.path.join(KOK, "assets", "fonts")
LOGO = open(os.path.join(KOK, "assets", "logo", "ikon.svg"), encoding="utf-8").read()


SITE = "https://ebutlpdl-spec.github.io/kizilelma/"
FONKSIYON = "https://raw.githubusercontent.com/ebutlpdl-spec/kizilelma/main/supabase/functions/push-gonder/index.ts"
SEMA = "https://raw.githubusercontent.com/ebutlpdl-spec/kizilelma/main/supabase/schema.sql"
CRON = """create extension if not exists pg_cron;
create extension if not exists pg_net with schema extensions;
select cron.schedule('push-gonder', '* * * * *', $$
  select net.http_post(
    url := 'https://PROJE_KODU.supabase.co/functions/v1/push-gonder',
    headers := jsonb_build_object('Authorization', 'Bearer ANON_ANAHTAR', 'Content-Type', 'application/json'),
    body := '{}'::jsonb
  );
$$);"""

ADIMLAR = [
    ("Anahtar çiftini üret",
     f"Safari'de aç: <a class=\"link\" href=\"{SITE}vapid.html\">{SITE}vapid.html</a><br>"
     "<b>Anahtar üret</b>'e dokun. İki kutu dolar: <b>herkese açık</b> ve <b>gizli</b> anahtar. Bu sayfayı kapatma; 2. ve 4. adımda ikisini de kopyalayacaksın.",
     "İki uzun yazı. Sayfayı kapatırsan yeniden üret; eskisi çalışmaz."),
    ("Herkese açık anahtarı GitHub'a ekle",
     "GitHub'da depoyu aç &gt; <b>Settings</b> &gt; <b>Secrets and variables</b> &gt; <b>Actions</b> &gt; <b>New repository secret</b>. "
     "Name: <b>VAPID_PUBLIC_KEY</b>. Secret: 1. adımdaki herkese açık anahtarı yapıştır &gt; <b>Add secret</b>.",
     "Listede VAPID_PUBLIC_KEY görünür."),
    ("Supabase'de şemayı yenile",
     f"<a class=\"link\" href=\"{SEMA}\">{SEMA}</a> adresini aç, tüm yazıyı kopyala. Supabase &gt; <b>SQL Editor</b> &gt; yapıştır &gt; <b>Run</b>. Verilerin silinmez.",
     "\"Success\" yazısı."),
    ("Fonksiyonu Supabase'e ekle",
     f"Kodu kopyala: <a class=\"link\" href=\"{FONKSIYON}\">{FONKSIYON}</a><br>"
     "Supabase &gt; <b>Edge Functions</b> &gt; <b>Deploy a new function</b> &gt; <b>Via Editor</b>. Adı <b>push-gonder</b> yap (tam böyle). Kutudaki örnek kodu sil, kopyaladığını yapıştır &gt; <b>Deploy function</b>.",
     "Listede push-gonder, durumu Active."),
    ("Gizli değerleri ekle",
     "Supabase &gt; <b>Edge Functions</b> &gt; <b>Secrets</b> (ya da Project Settings &gt; Edge Functions). <b>Add new secret</b> ile üç tane ekle:<br>"
     "<b>VAPID_PUBLIC_KEY</b>: herkese açık anahtar<br><b>VAPID_PRIVATE_KEY</b>: gizli anahtar (1. adım)<br>"
     f"<b>VAPID_KONU</b>: {SITE}",
     "Üç satır. Gizli anahtarı başka yere yazma."),
    ("Dakikalık zamanlayıcıyı kur",
     "Supabase &gt; <b>Project Settings</b> &gt; <b>API</b> sayfasından <b>Project URL</b>'deki proje kodunu (https://<b>xxxx</b>.supabase.co) ve <b>anon public</b> anahtarı bul. "
     "SQL Editor'a aşağıdaki kodu yapıştır, <b>PROJE_KODU</b> ve <b>ANON_ANAHTAR</b> yerlerini kendi değerlerinle değiştir &gt; <b>Run</b>."
     f"<pre>{CRON.replace('<', '&lt;').replace('>', '&gt;')}</pre>",
     "\"Success\". Her dakika fonksiyon çağrılır."),
    ("Uygulamayı yeniden derle",
     "GitHub &gt; <b>Actions</b> &gt; son çalışmaya dokun &gt; <b>Re-run all jobs</b>. Yeşil olunca web sayfasını yenile, iPhone'da ana ekrandaki uygulamayı kapatıp aç.",
     "Ayarlar'da <b>Bildirimler</b> bölümü."),
    ("iPhone'da bildirimi aç (her kişi kendi telefonunda)",
     "Kızılelma'yı <b>ana ekrandaki simgeden</b> aç (Safari'den değil) &gt; Ayarlar &gt; <b>Bildirimler</b> &gt; <b>Kapalıyken de bildirim al</b> &gt; <b>İzin ver</b>. "
     "Hesaba giriş yapmış olmalı. iPhone iOS 16.4 ya da daha yeni olmalı.",
     "Anahtar açık, \"Açık\" yazısı."),
    ("Dene",
     "Takvimde 3 dakika sonrasına saatli bir görev ekle, hatırlatıcıyı \"0 dk önce\" yap. Uygulamayı kapat, telefonu kilitle.",
     "Birkaç dakika içinde bildirim gelir. Bir dakikaya kadar gecikebilir."),
]

SORUNLAR = [
    ("Ayarlar'da Bildirimler bölümü yok", "Hesaba giriş yapılmamış, ya da uygulama Safari'den açılmış (ana ekran simgesinden aç), ya da iOS 16.4'ten eski."),
    ("\"Bu sürümde bildirim anahtarı yok\"", "2. adım yapılmamış ya da 7. adım (yeniden derleme) yapılmamış."),
    ("İzin penceresi çıkmıyor / reddedildi", "iPhone Ayarlar &gt; Bildirimler &gt; Kızılelma'dan izin ver, sonra anahtarı yeniden aç."),
    ("Bildirim gelmiyor", "Supabase &gt; Edge Functions &gt; push-gonder &gt; <b>Logs</b> sayfasına bak. \"VAPID ... eksik\" yazıyorsa 5. adımı kontrol et. Hiç çağrı yoksa 6. adımdaki PROJE_KODU ve ANON_ANAHTAR yanlış olabilir. Odaklanma (Focus) modu bildirimi susturmuş olabilir."),
    ("Çıkış yapınca bildirim gelmeye devam ediyor", "Kızılelma'dan Ayarlar &gt; Hesap &gt; çıkış yap. Çıkış, bu telefonun aboneliğini siler."),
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
.kucuk {{ color: #5B6070; font-size: 8.5pt; }}
table {{ width: 100%; border-collapse: collapse; font-size: 9.5pt; }}
th, td {{ border: 1px solid #E6E8EF; padding: 5pt 7pt; text-align: left; vertical-align: top; }}
th {{ background: #F4F5F9; }}
.sorun {{ margin: 0; padding-left: 16pt; }}
.sorun li {{ margin-bottom: 3pt; }}
pre {{ background: #14161F; color: #F4F5F9; padding: 8pt 10pt; border-radius: 8px; font-size: 8.5pt; line-height: 1.35; white-space: pre-wrap; word-break: break-all; margin: 4pt 0; }}
"""

adimlar = "".join(
    f'<div class="adim"><div class="no">{i}</div><div><h3>{b}</h3><p>{n}</p>'
    f'<p class="dogru">Doğru yoldasın: {g}</p></div></div>'
    for i, (b, n, g) in enumerate(ADIMLAR, 1))
sorunlar = "".join(f"<li><b>{s}:</b> {c}</li>" for s, c in SORUNLAR)

html = f"""<!DOCTYPE html><html lang="tr"><head><meta charset="utf-8"><title>Kızılelma Bildirim Kurulumu</title>
<style>{CSS}</style></head><body>
<div class="ust">{LOGO}<div><h1>Bildirim Kurulumu</h1></div></div>
<p class="alt">iPhone'da uygulama kapalıyken de odak bitişi ve görev hatırlatıcıları gelsin. Ücretsiz. Bu kurulumu <b>bir kez, sen</b> yaparsın. Arkadaşların sadece Ayarlar'dan bildirimi açar. Menü adları sitenin güncel haline göre biraz farklı olabilir.</p>
<div class="not"><b>Nasıl çalışıyor:</b> Telefon bildirim izni verir. Uygulama, bildirimin saatini Supabase'e yazar. Supabase her dakika zamanı gelenleri Apple'ın bildirim servisi üzerinden telefona gönderir. Android uygulamasında bu gerekmez; orada bildirimler telefonun kendisinde kurulur.</div>
<h2>Adımlar</h2>
{adimlar}
<h2>Olmazsa</h2>
<ul class="sorun">{sorunlar}</ul>
</body></html>"""
yol = os.path.join(CIKTI, "bildirim.html")
with open(yol, "w", encoding="utf-8") as f:
    f.write(html)
print(yol)
