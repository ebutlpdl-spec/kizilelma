#!/usr/bin/env python3
"""iPhone widget'larının resimli kurulum rehberini (PDF) üretir. Telefonda okunacak dikey sayfalar.

Kullanım (proje kökünden): python3 araclar/rehber/widgetlar_rehberi.py
Çıktı: docs/Kizilelma_iPhone_Widgetlar.pdf
"""
import os
import subprocess

BURASI = os.path.dirname(os.path.abspath(__file__))
KOK = os.path.abspath(os.path.join(BURASI, "..", ".."))
CIKTI = os.path.join(KOK, "build", "rehber")
os.makedirs(CIKTI, exist_ok=True)
YAZI = os.path.join(KOK, "assets", "fonts")
G = "file://" + os.path.join(BURASI, "widget_gorselleri")
LOGO = open(os.path.join(KOK, "assets", "logo", "ikon.svg"), encoding="utf-8").read()
LOGO = LOGO[LOGO.index("<svg"):]
TABAN = "https://raw.githubusercontent.com/ebutlpdl-spec/kizilelma/main/scriptable/"

# (görsel, ad, dosya, ne gösterir, hesap gerekir mi)
WIDGETLAR = [
    ("yks", "YKS sayacı", "Kizilelma_Widget.js", "Sınava kalan gün ve hafta.", False),
    ("hedef", "Günlük hedef", "Kizilelma_Hedef.js", "Bugünkü süre, seri, dondurma hakkı.", True),
    ("gorev", "Görevler", "Kizilelma_Gorevler.js", "Bugünün görevleri.", True),
    ("takvim", "Takvim", "Kizilelma_Takvim.js", "Haftanın günleri ve sıradaki görev.", True),
    ("uyku", "Uyku", "Kizilelma_Uyku.js", "Yatış hedefi ve son geceler.", True),
]


def telefon(ic, sinif=""):
    return f'<div class="tel {sinif}"><div class="ekran">{ic}</div></div>'


SCRIPTABLE = '<div class="sc">{ }</div>'
KOD = "".join(f'<i style="width:{w}%"></i>' for w in (92, 70, 84, 40, 88, 62, 78, 50, 90, 66, 74, 58))

R_INDIR = telefon(f'<div class="bas">Ara</div><div class="kutu">Scriptable</div><div class="sat">{SCRIPTABLE}<div><b>Scriptable</b><small>Ücretsiz</small></div><span class="al hedef">AL</span></div>')
R_KOPYA = telefon(f'<div class="kutu orta">raw.githubusercontent.com</div><div class="menu"><span class="hedef">Tümünü Seç</span><span class="hedef">Kopyala</span></div><div class="kod secili">{KOD}</div>')
R_YAPIS = telefon(f'<div class="ustsat"><span class="mavi hedef">Done</span><b class="hedef">Takvim</b><span></span></div><div class="menu"><span class="hedef">Yapıştır</span></div><div class="kod">{KOD}</div>')
R_EKLE = telefon(f'<div class="ustsat"><span class="hap2 hedef">Düzenle</span><span></span></div><div class="menu dik"><span class="hedef">Widget Ekle</span><span>Duvar Kâğıdını Düzenle</span></div><div class="ikonlar">{"<u></u>" * 8}</div><div class="sat beyaz">{SCRIPTABLE}<b>Scriptable</b></div>', "duvar")
R_SEC = telefon('<div class="bas">Scriptable</div><div class="liste"><div class="hedef"><span>Script</span><b>Takvim</b></div><div><span>When Interacting</span><b class="gri">Open App</b></div><div><span>Parameter</span><b class="gri">Text</b></div></div><p class="ipu">Script satırına dokunup eklediğin adı seç.</p>')
R_KOD = f'<div class="gercek"><img src="{G}/ayarlar.png"><div class="cerceve"></div></div>'
R_PARAM = telefon('<div class="bas">Scriptable</div><div class="liste"><div><span>Script</span><b>Takvim</b></div><div><span>When Interacting</span><b class="gri">Open App</b></div><div class="hedef"><span>Parameter</span><b>••••••••</b></div></div><div class="menu"><span class="hedef">Yapıştır</span></div>')
R_KILIT = telefon('<div class="saat"><small>26 Aralık Cumartesi</small>18:41</div><div class="kws"><div class="yuv hedef"><b>175</b>gün</div><div class="dik2 hedef"><b>2027 YKS</b>175 gün kaldı</div></div><div class="ozel">Özelleştir</div>', "gece")

ADIMLAR = [
    ("Scriptable'ı indir", "App Store'da <b>Scriptable</b> diye ara, <b>Al</b>'a dokun. Ücretsiz.", "Simgesi koyu renk, üstünde kod işareti var.", R_INDIR),
    ("Kodu kopyala", "1. sayfadan istediğin widget'ın <b>Kodu aç</b> düğmesine dokun. Açılan yazıda bir kelimeye basılı tut. <b>Tümünü Seç</b>, sonra <b>Kopyala</b>.", "Sayfa düz yazı halinde kod gösterir.", R_KOPYA),
    ("Scriptable'a yapıştır", "Scriptable'ı aç, sağ üstteki <b>+</b>'ya dokun. Boş sayfaya dokunup <b>Yapıştır</b> de. En üstteki ada dokun, widget'ın adını yaz (örneğin <b>Takvim</b>). <b>Done</b>'a dokun.", "Listede yazdığın ad görünür.", R_YAPIS),
    ("Ana ekrana ekle", "Ana ekranda boş yere basılı tut. <b>Düzenle</b> &gt; <b>Widget Ekle</b> &gt; <b>Scriptable</b>. Boyutu seç, <b>Widget Ekle</b>'ye dokun.", "Ana ekranda bir Scriptable kutusu çıkar.", R_EKLE),
    ("Kutuya widget'ı seç", "Kutuya basılı tut, <b>Widget'ı Düzenle</b>'ye dokun. <b>Script</b> satırından 3. adımda yazdığın adı seç. Boş yere dokun.", "YKS sayacı burada biter, günü gösterir. Diğerleri \"Widget kodu yok\" yazar. 6. adıma geç.", R_SEC),
    ("Kızılelma'dan widget kodunu al", "Kızılelma'yı aç, hesabına giriş yap. Sağ üstteki dişli &gt; <b>iPhone widget'ı</b> &gt; <b>Widget kodu oluştur ve kopyala</b>.", "\"Widget kodu kopyalandı\" yazısı çıkar.", R_KOD),
    ("Kodu kutuya yapıştır", "Kutuya basılı tut, <b>Widget'ı Düzenle</b>'ye dokun. <b>Parameter</b> kutusuna dokun, <b>Yapıştır</b> de. Boş yere dokun.", "Birkaç saniye sonra kendi verilerin görünür.", R_PARAM),
]

SORUNLAR = [
    ("Widget kodu yok", "6. ve 7. adımı yap."),
    ("Widget kodu geçersiz", "Yeni kod oluşturulunca eskisi çalışmaz. Son aldığın kodu Parameter kutusuna yapıştır."),
    ("Veri alınamadı", "İnterneti kontrol et. Sürüyorsa Kızılelma'nın sunucu dosyası (schema.sql) güncel olmayabilir. Bunu uygulamayı kuran kişi düzeltir."),
    ("Kırmızı hata yazısı ya da boş kutu", "Kod eksik kopyalanmış. Scriptable'da o yazıyı silip 2. ve 3. adımı tekrarla."),
    ("Bilgiler eski", "Önce Kızılelma'yı aç. Widget'ın ne zaman yenileneceğine iPhone karar verir, genelde 15-60 dakika sürer."),
    ("Kodu başkası gördü", "Kızılelma &gt; Ayarlar &gt; iPhone widget'ı &gt; <b>Widget kodunu iptal et</b>. Sonra yenisini oluştur."),
]


def adim(i):
    b, n, g, r = ADIMLAR[i]
    return (f'<div class="adim"><div class="yazi"><div class="no">{i + 1}</div><h2>{b}</h2><p>{n}</p>'
            f'<div class="dogru"><b>Doğru yoldasın:</b> {g}</div></div>{r}</div>')


kartlar = "".join(
    f'<div class="kart"><img class="g-{g}" src="{G}/w_{g}.png"><div><h3>{ad}</h3><p>{ne}</p>'
    f'<small>{"Kızılelma hesabı gerekir" if h else "Hesap gerekmez"}</small></div><a href="{TABAN}{d}">Kodu aç</a></div>'
    for g, ad, d, ne, h in WIDGETLAR)
sorunlar = "".join(f"<li><b>{s}</b>{c}</li>" for s, c in SORUNLAR)

SAYFALAR = [
    f'<div class="ust">{LOGO}<div><h1>iPhone widget kurulumu</h1><p>7 kısa adım. Ücretsiz, bilgisayar gerekmez.</p></div></div>'
    f'<h2 class="ara">Hangisini istiyorsun?</h2>{kartlar}'
    '<p class="dip">YKS sayacı için ilk 5 adım yeter. Birden fazla widget istersen her biri için 2-5. adımları tekrarla. 6. ve 7. adım bir kez yapılır, telefon kodu hatırlar.</p>',
    adim(0) + adim(1),
    adim(2) + adim(3),
    adim(4) + adim(5),
    adim(6) + f'<div class="adim"><div class="yazi"><div class="no k">+</div><h2>Kilit ekranı (isteğe bağlı)</h2><p>Kilit ekranına basılı tut. <b>Özelleştir</b> &gt; <b>Kilitli Ekran</b>. Saatin altındaki alana dokun, <b>Scriptable</b>\'ı seç. Eklenen kutuya dokunup <b>Script</b> satırından widget\'ı seç.</p><div class="dogru"><b>Doğru yoldasın:</b> Saatin altında widget görünür.</div></div>{R_KILIT}</div>',
    f'<h1>Olmazsa</h1><ul class="sorun">{sorunlar}</ul><div class="not"><h3>Bilmen gerekenler</h3><p>Widget kodunu kimseyle paylaşma. Kodla sadece süre, hedef, seri, görevler ve uyku saatleri okunur. Soru sayıların, defterlerin ve denemelerin okunmaz.</p><p>Widget\'tan görev işaretlenemez. Dokununca Kızılelma değil Scriptable açılır.</p><p>Bu rehberdeki telefon resimleri çizimdir, 6. adımdaki uygulamadan alındı. Widget\'lardaki veriler örnektir. Menü adları iPhone sürümüne göre biraz değişebilir.</p></div>',
]

fontlar = "".join(
    f"@font-face{{font-family:{f};font-weight:{w};src:url('file://{YAZI}/{d}.ttf')}}"
    for f, w, d in [("Inter", 400, "Inter-Regular"), ("Inter", 600, "Inter-SemiBold"), ("Inter", 700, "Inter-Bold"), ("SG", 700, "SpaceGrotesk-Bold")])
CSS = fontlar + """
@page{size:900px 1240px;margin:0}*{box-sizing:border-box;margin:0;padding:0}
body{font-family:Inter;color:#14161F;-webkit-print-color-adjust:exact}
section{width:900px;height:1240px;background:#F4F5F9;padding:52px 48px 0;position:relative;overflow:hidden;break-after:page}section:last-child{break-after:auto}
h1{font:700 46px/1.12 SG}h2{font:700 33px/1.18 SG}h3{font:700 25px/1.2 SG}
.ust{display:flex;gap:24px;align-items:center}.ust svg{width:96px;height:96px;border-radius:22px}.ust p{font-size:23px;color:#5B6070;margin-top:6px}.ara{margin:32px 0 16px}
.kart{display:flex;align-items:center;gap:22px;background:#fff;border:1px solid #E6E8EF;border-radius:20px;padding:15px 20px;margin-bottom:13px;height:148px}
.kart img{width:252px;border-radius:14px}.kart img.g-yks{width:116px;margin:0 68px}.kart>div{flex:1}.kart p{font-size:19px;line-height:1.35;color:#5B6070;margin:4px 0}.kart small{font-size:16px;color:#5B6070}
.kart a{background:#3B5BDB;color:#fff;text-decoration:none;font-weight:700;font-size:20px;padding:16px 18px;border-radius:14px;white-space:nowrap}
.dip{font-size:20px;line-height:1.45;color:#5B6070;margin-top:20px}
.adim{display:flex;gap:30px;align-items:center;background:#fff;border:1px solid #E6E8EF;border-radius:26px;padding:28px 30px;margin-bottom:26px;height:542px}.yazi{flex:1}
.no{width:54px;height:54px;border-radius:50%;background:#C92A2A;color:#fff;font:700 28px/54px SG;text-align:center;margin-bottom:14px}.no.k{background:#1B1F3B}
.yazi p{font-size:23px;line-height:1.48;margin-top:12px}.dogru{font-size:19px;line-height:1.4;background:#EBF7EE;color:#22692F;border-radius:14px;padding:13px 16px;margin-top:18px}
.tel{width:268px;height:470px;background:#101218;border-radius:42px;padding:9px;flex:none}.ekran{height:100%;border-radius:34px;background:#F2F2F7;padding:34px 15px 0;overflow:hidden;font-size:15px}
.duvar .ekran{background:linear-gradient(150deg,#8FA6D8,#C7B4DF 55%,#F0C6BF)}.gece .ekran{background:linear-gradient(160deg,#12162E,#26305E 60%,#5A3B6B);color:#fff}
.hedef{outline:3px solid #E5383B;outline-offset:3px;border-radius:9px}
.bas{font:700 23px SG;margin-bottom:14px}.kutu{background:#E1E2E9;border-radius:11px;padding:10px 12px;font-size:14px;margin-bottom:18px}.orta{text-align:center;font-size:12px}
.sat{display:flex;gap:10px;align-items:center}.sat small{display:block;color:#5B6070;font-size:12px}.sat>div:nth-child(2){flex:1}.sat.beyaz{background:#fff;border-radius:16px;padding:10px;margin-top:24px}
.sc{width:46px;height:46px;border-radius:12px;background:#22242C;color:#fff;font:700 17px/46px SG;text-align:center;flex:none;white-space:pre}
.al{background:#3B5BDB;color:#fff;font-weight:700;font-size:13px;padding:6px 13px;border-radius:99px!important}
.menu{display:flex;gap:12px;background:#22242C;color:#fff;border-radius:12px;padding:12px 13px;font-size:13px;font-weight:600;justify-content:center;margin:4px 0 16px}.menu .hedef{outline-offset:4px}
.menu.dik{flex-direction:column;background:#fff;color:#14161F;margin-right:26px;gap:13px}
.kod i{display:block;height:9px;border-radius:5px;background:#C5C8D6;margin-bottom:12px}.kod.secili i{background:#9DB2F5}
.ustsat{display:flex;justify-content:space-between;align-items:center;margin:2px 4px 18px}.mavi{color:#3B5BDB;font-weight:600}.hap2{background:#ffffffcc;padding:6px 13px;font-weight:600;border-radius:99px!important}
.ikonlar{display:grid;grid-template-columns:repeat(4,1fr);gap:13px;margin-top:22px}.ikonlar u{height:46px;border-radius:12px;background:#ffffff80}
.liste{background:#fff;border-radius:14px;margin-bottom:20px}.liste>div{padding:14px 12px;border-bottom:1px solid #E6E8EF;display:flex;justify-content:space-between;font-size:13.5px}.gri{color:#6B7080;font-weight:400}.ipu{font-size:14px!important;color:#5B6070}
.gercek{width:340px;flex:none;position:relative;border-radius:22px;overflow:hidden;border:1px solid #D5D8E3}.gercek img{display:block;width:100%}.cerceve{position:absolute;border:4px solid #E5383B;border-radius:14px;left:8px;right:8px;top:TOP;height:HGT}
.saat{font:700 62px/1 SG;text-align:center;margin-top:16px}.saat small{display:block;font:600 14px Inter;margin-bottom:7px}
.kws{display:flex;gap:16px;margin-top:22px;justify-content:center}.yuv,.dik2{background:#ffffff2e;font-size:12px}.yuv{width:66px;height:66px;border-radius:50%!important;text-align:center;padding-top:13px}.yuv b{display:block;font:700 19px SG}.dik2{padding:13px 12px;border-radius:14px!important}.dik2 b{display:block;font-size:14px;margin-bottom:4px}
.ozel{margin:176px auto 0;width:112px;text-align:center;background:#ffffff33;border-radius:99px;padding:9px;font-weight:600;font-size:14px}
.sorun{list-style:none;margin-top:24px}.sorun li{background:#fff;border:1px solid #E6E8EF;border-radius:18px;padding:17px 22px;margin-bottom:12px;font-size:20px;line-height:1.42;color:#4A4F5E}.sorun li>b:first-child{display:block;color:#14161F;font-size:22px;margin-bottom:3px}
.not{background:#EDF0FC;border-radius:20px;padding:22px 24px;margin-top:22px}.not p{font-size:19px;line-height:1.45;margin-top:9px}
footer{position:absolute;left:48px;right:48px;bottom:22px;display:flex;justify-content:space-between;font-size:16px;color:#5B6070}
""".replace("TOP", "208px").replace("HGT", "92px")
n = len(SAYFALAR)
govde = "".join(f"<section>{s}<footer><span>Kızılelma · iPhone widget kurulumu</span><span>{i} / {n}</span></footer></section>" for i, s in enumerate(SAYFALAR, 1))
html = os.path.join(CIKTI, "widgetlar.html")
pdf = os.path.join(KOK, "docs", "Kizilelma_iPhone_Widgetlar.pdf")
with open(html, "w", encoding="utf-8") as f:
    f.write(f'<!DOCTYPE html><html lang="tr"><head><meta charset="utf-8"><title>Kızılelma iPhone widget kurulumu</title><style>{CSS}</style></head><body>{govde}</body></html>')
JS = """const{chromium}=require('playwright');(async()=>{const b=await chromium.launch();const p=await b.newPage();
await p.goto('file://'+process.argv[1]);await p.evaluate(()=>document.fonts.ready);
await p.pdf({path:process.argv[2],preferCSSPageSize:true,printBackground:true});await b.close()})()"""
subprocess.run(["node", "-e", JS, html, pdf], check=True)
print(pdf)
