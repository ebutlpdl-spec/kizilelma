# Gerçek ekran görüntülerinden tanıtım PDF'i üretir.
# python3 pdf.py <görüntü klasörü> <çalışma klasörü> <çıktı.pdf>
import sys, os, html, subprocess
from PIL import Image
ss, cal, cikti = sys.argv[1:4]
kok = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
S = [
 ('Ana sayfa', 'Günün özeti tek ekranda.', [('ana','Bugün','Sayaç, günlük hedef, seriler ve bugünün görevleri.'),('gunluk_hedef','Günlük hedef','Her gün ilk açılışta o günün hedefini seçersin.'),('ana_alt','Kısayollar','Tüm bölümlere ve odak seansına buradan gidilir.')]),
 ('Odak modu', 'Çalışma süreni uygulama ölçer.', [('odak_hazir','Hazırlık','Süreyi, molayı ve dersi seçip başlatırsın.'),('odak_suren','Süreli odak','Uygulama kapansa da süre doğru işler.'),('odak_mola','Mola','Odak bitince seans kaydedilir, mola başlar.')]),
 ('Serbest odak ve soru kaydı', 'Süre koymadan çalış, çözdüğünü hızlıca yaz.', [('odak_serbest_hazir','Serbest seçimi','Süre belirlemeden başlatırsın.'),('odak_serbest','İleri sayan sayaç','Sen bitirene kadar sayar.'),('soru','Soru kaydı','Doğru, yanlış, boş girilir; net hemen çıkar.')]),
 ('Takvim', 'Aynı takvim, beş farklı görünüm.', [('takvim_gun','Gün','Saat saat plan. Görev sürüklenerek taşınır.'),('takvim_3gun','3 gün','Bugün ve sonraki iki gün yan yana.'),('takvim_hafta','Hafta','Yedi gün bir arada, dersler renk renk.')]),
 ('Takvim · 2', 'Ayın tamamı, liste ve görev ayrıntısı.', [('takvim_ay','Ay','Yeşil nokta: hepsi yapıldı. Turuncu: kalan var.'),('takvim_plan','Plan','Sıradaki görevler liste halinde.'),('gorev_detay','Görev ayrıntısı','Hatırlatıcı, not ve tamamlama düğmesi.')]),
 ('Görev ve programlar', 'Bir kez kur, haftalarca kullan.', [('gorev_ekle','Görev ekle','Ders, saat, süre, tekrar ve hatırlatıcı.'),('programlar','Programlarım','Aylık hedef ve hazır şablonlar.'),('program_ekle','Yeni program','Günleri seç, görevleri ekle, uygula.')]),
 ('Defterler', 'Yanlışların ve iyi soruların fotoğrafıyla.', [('defter_yanlislar','Yanlışlar','Kaynağa göre süzülür, klasörlere ayrılır.'),('defter_iyi','İyi sorular','Öğretici ve zorlayıcı diye etiketlenir.'),('defter_kayit','Kayıt','Fotoğraf, konu, kaynaktaki yeri ve hata türü.')]),
 ('Defterler · 2', 'Notlar ve zamanı gelince yeniden çözme.', [('tekrar','Tekrar çöz','Yanlışlar 1, 7 ve 30 gün sonra geri gelir.'),('defter_notlar','Notlar','Kısa ders notların, ders ders.'),('defter_onemli','Önemli bilgiler','Formüller ve akılda kalması gerekenler.')]),
 ('Konu tekrarı', 'Çalıştığın konu unutulmadan önüne gelir.', [('konu_tekrari','Konu listesi','Her konuyu tek dokunuşla tekrara eklersin.'),('konu_plani','Konunun planı','Yapılanlar yeşil, sıradaki turuncu.'),('tekrar_araliklari','Tekrar aralıkları','Kaç gün sonra ne yapılacağını sen belirlersin.')]),
 ('Konular ve kaynaklar', 'Neyi bitirdin, ne kaldı.', [('konular','Konu takibi','Başlanmadı, çalışıldı, tekrar gerekli, tamam.'),('kaynaklar','Kaynaklar','Her kitabın ilerlemesi ve yanlış sayısı.'),('kaynak_detay','Kitap ayrıntısı','Yanlışlar hata türüne ve konuya göre.')]),
 ('Denemeler', 'Net gelişimin ve ders dökümün.', [('deneme_genel','Genel deneme','Netlerin zamanla nasıl değiştiği.'),('deneme_genel_alt','Çözüş sırası','Hangi sırayla daha çok net yaptığın.'),('deneme_ekle','Deneme ekle','Ders ders D, Y, B; net kendiliğinden hesaplanır.')]),
 ('Denemeler · 2', 'Branş ve okul denemeleri ayrı tutulur.', [('deneme_brans','Branş denemesi','Tek dersin net gelişimi.'),('deneme_brans_alt','Çözüş stratejileri','En yüksek ortalama "en iyi" olarak görünür.'),('deneme_ozel','Özel deneme','Soru sayısını senin girdiğin konu denemeleri.')]),
 ('İstatistik', 'Çalışmanın sayılarla özeti.', [('ist_1','Günlük çalışma','Her günün süresi ve hedefi.'),('ist_2','Dersler ve sorular','Süre derslere, sorular sonuca göre.'),('ist_3','Yanlış sebepleri','En sık hangi hatayı yaptığın.')]),
 ('İstatistik ve uyku', 'Ayın haritası ve uyku düzeni.', [('ist_4','Aylık görünüm','Renk koyulaştıkça çalışma artar.'),('uyku','Uyku','Yatış ve kalkış, hedef aralığına göre.'),('uyku_alt','Uyku hedefleri','Saatleri ve toleransı sen ayarlarsın.')]),
 ('Oda', 'Arkadaşlarla birlikte çalışma.', [('oda','Oda','Davet koduyla girilir, en fazla 20 kişi.'),('oda_alt','Sıralama','Süre ve seriler görünür. Soru sayıları gizlidir.'),('oda_seans','Birlikte seans','Aynı anda başlayıp aynı anda bitirirsiniz.')]),
 ('Ayarlar', 'Süreler, gizlilik ve bildirimler.', [('ayar_1','Çalışma ayarları','Hedef, odak, mola ve müfredat.'),('ayar_2','Odada görünenler','Neyin paylaşılacağını sen seçersin.'),('ayar_3','Görünüm ve bildirim','Tema ve kapalıyken gelen bildirimler.')]),
 ('Koyu mod', 'Ayarlar\'dan açılır.', [('koyu_ana','Ana sayfa','Gece göz yormayan renkler.'),('koyu_takvim','Takvim','Görev renkleri koyu zeminde.'),('koyu_istatistik','İstatistik','Grafikler de koyu temaya uyar.')]),
 ('Hesap ve tema', 'Kayıtların diğer cihazlarına da gelir.', [('hesap','Giriş','Hesap, eşitleme ve oda için gerekir.'),('mavi_ana','Mavi tema','Vurgu rengi kızıl ya da mavi olabilir.'),('ayar_5','Hesap ve veriler','Verilerini dosya olarak dışa aktarabilirsin.')]),
]
os.makedirs(cal, exist_ok=True)
def telefon(ad, baslik, alt):
    im = Image.open(f'{ss}/{ad}.png').convert('RGB')
    im.save(f'{cal}/{ad}.jpg', quality=84)
    r, g, b = im.getpixel((6, 4))
    ar, ag, ab = im.getpixel((6, im.height - 4))
    alt_yazi = '#fff' if .3*ar + .59*ag + .11*ab < 90 else '#14161F'
    yazi = '#fff' if .3*r + .59*g + .11*b < 90 else '#14161F'
    return f'''<div class="t"><div class="hap">{html.escape(baslik)}</div><div class="cer"><div class="ek" style="background:rgb({r},{g},{b})">
<div class="ust" style="color:{yazi}"><b>18:41</b><i></i><svg width="58" height="13" viewBox="0 0 58 13" fill="{yazi}"><rect x="0" y="8" width="3" height="5" rx="1"/><rect x="5" y="5.5" width="3" height="7.5" rx="1"/><rect x="10" y="3" width="3" height="10" rx="1"/><rect x="15" y="0" width="3" height="13" rx="1"/><rect x="30.5" y="1" width="23" height="11" rx="3.4" fill="none" stroke="{yazi}" stroke-opacity=".5"/><rect x="32.2" y="2.7" width="17" height="7.6" rx="2"/><rect x="55" y="4.5" width="1.8" height="4" rx=".9" fill-opacity=".5"/></svg></div>
<img src="{ad}.jpg"><div class="cub" style="background:rgb({ar},{ag},{ab})"><i style="background:{alt_yazi}"></i></div></div></div><p>{html.escape(alt)}</p></div>'''
n = len(S) + 2
sayfalar = ''.join(f'<section><h1>{html.escape(b)}</h1><h2>{html.escape(a)}</h2><div class="uc">{"".join(telefon(*t) for t in l)}</div><footer><span>Kızılelma</span><span>Görüntüler uygulamadan. İçindeki kayıtlar ve isimler örnektir.</span><span>{i} / {n}</span></footer></section>' for i, (b, a, l) in enumerate(S, 2))
KIRP = {'hedef':('1_gunluk_hedef',(484,310,1212,650)),'gorev':('2_gorevler',(104,354,832,694)),'takvim':('3_takvim',(484,354,1212,694)),'uyku':('6_uyku',(484,312,1212,652)),'yks':('8_yks_sayaci',(104,310,444,650))}
for ad, (d, k) in KIRP.items(): Image.open(f'{kok}/widget_onerileri/{d}.png').convert('RGB').crop(k).save(f'{cal}/w_{ad}.png')
wd = lambda ad, b, g: f'<div><div class="hap">{b}</div><img src="w_{ad}.png" style="width:{g}px;margin:0 auto"></div>'
sayfalar += f'''<section><h1>iPhone widget'ları ve bildirimler</h1><h2>Ana ekranda ve kilit ekranında, uygulamayı açmadan.</h2><div class="w">{wd('hedef','Günlük hedef',440)}{wd('gorev','Bugünün görevleri',440)}{wd('takvim','Takvim',440)}{wd('uyku','Uyku',440)}{wd('yks','YKS sayacı',205)}<div><div class="hap">Bildirimler</div><div class="bil"><b>Odak bitti</b>Seans bitince mola zamanını haber verir.</div><div class="bil"><b>Görev hatırlatıcısı</b>Görev saatinden önce, uygulama kapalıyken de gelir.</div></div></div><footer><span>Kızılelma</span><span>Bu sayfa çizimdir. Widget'lar ücretsiz Scriptable uygulamasıyla eklenir. Veriler örnektir.</span><span>{n} / {n}</span></footer></section>'''
logo = open(f'{kok}/assets/logo/seffaf.svg', encoding='utf-8').read()
logo = logo[logo.index('<svg'):]
ic = ''.join(f'<li><b>{i}</b>{html.escape(b)}</li>' for i, b in enumerate([x[0] for x in S] + ["iPhone widget'ları ve bildirimler"], 2))
fnt = ''.join(f"@font-face{{font-family:{f};font-weight:{w};src:url(file://{kok}/assets/fonts/{d}.ttf)}}" for f, w, d in [('Inter',400,'Inter-Regular'),('Inter',500,'Inter-Medium'),('Inter',700,'Inter-Bold'),('SG',700,'SpaceGrotesk-Bold')])
open(f'{cal}/s.html', 'w', encoding='utf-8').write(f'''<!DOCTYPE html><html lang="tr"><meta charset="utf-8"><title>Kızılelma · Tüm özellikler</title><style>{fnt}
@page{{size:1240px 1040px;margin:0}}*{{box-sizing:border-box;margin:0;padding:0}}body{{font-family:Inter;color:#14161F;-webkit-print-color-adjust:exact}}
section{{width:1240px;height:1040px;background:#E9EBF1;padding:40px 60px 0;position:relative;overflow:hidden;break-after:page}}section:last-child{{break-after:auto}}
h1{{font:700 42px/1.15 SG}}h2{{font:400 19px/1.4 Inter;color:#5B6070;margin-top:5px}}
.uc{{display:flex;justify-content:space-between;margin-top:20px;padding:0 14px}}.t{{width:340px;text-align:center}}
.hap{{display:inline-block;background:#C92A2A;color:#fff;font:700 16px/1 Inter;padding:9px 18px;border-radius:99px;margin-bottom:13px}}
.cer{{background:#101218;border-radius:52px;padding:10px;width:340px;box-shadow:0 0 0 1.5px #3a3d47}}.ek{{border-radius:42px;overflow:hidden}}
.ust{{height:42px;display:flex;align-items:center;justify-content:space-between;padding:4px 24px 0 34px;font-size:14px;position:relative}}.ust i{{position:absolute;left:50%;top:9px;width:92px;height:26px;margin-left:-46px;background:#000;border-radius:99px}}
.ek img{{display:block;width:320px;height:645px}}.cub{{height:20px;position:relative}}.cub i{{position:absolute;left:50%;bottom:7px;width:112px;height:4px;margin-left:-56px;border-radius:9px}}
.w{{display:grid;grid-template-columns:1fr 1fr;gap:20px 0;margin-top:20px;justify-items:center;text-align:center}}.w .hap{{margin-bottom:10px}}.w img{{display:block;border-radius:26px}}.w .bil{{width:440px;text-align:left;background:#fff;border-radius:22px;padding:15px 18px;margin-bottom:12px;font-size:16px;line-height:1.4;color:#4A4F5E}}.w .bil b{{color:#14161F;display:block}}
.t p{{font-size:16px;line-height:1.4;color:#4A4F5E;margin-top:13px;padding:0 12px}}
footer{{position:absolute;left:60px;right:60px;bottom:17px;display:flex;justify-content:space-between;font-size:12.5px;color:#5B6070}}
.k{{background:#1B1F3B;color:#fff;padding:0 90px;display:flex;align-items:center;gap:80px}}.k svg{{width:130px;height:130px;background:#fff;border-radius:30px;padding:14px}}.k h1{{font-size:78px;margin-top:26px}}.k h2{{color:#C9CDDD;font-size:23px}}.k h3{{font:700 23px Inter;margin-top:4px}}.k .not{{color:#C9CDDD;font-size:15px;line-height:1.5;margin-top:44px;max-width:430px}}
.k ul{{list-style:none;flex:1}}.k li{{font-size:19px;padding:8.5px 0;border-bottom:1px solid #353a5c;display:flex}}.k li b{{width:46px;color:#FF8A8C;font-family:SG}}
</style><body><section class="k"><div>{logo}<h1>Kızılelma</h1><h2>Yorulmak serbest, durmak yasak.</h2><h3>Gayemiz Kızılelma!</h3><p class="not">YKS çalışma takip uygulamasının bütün özellikleri. Ekranlar uygulamanın kendisinden alındı (son sayfa çizimdir). İçindeki kayıtlar ve isimler örnektir.</p></div><ul>{ic}</ul></section>{sayfalar}</body></html>''')
js = "const{chromium}=require('playwright');(async()=>{const b=await chromium.launch();const p=await b.newPage();await p.goto('file://'+process.argv[1]);await p.evaluate(()=>document.fonts.ready);await p.pdf({path:process.argv[2],preferCSSPageSize:true,printBackground:true});await b.close()})()"
subprocess.run(['node', '-e', js, os.path.abspath(f'{cal}/s.html'), os.path.abspath(cikti)], check=True)
print(cikti, os.path.getsize(cikti)//1024, 'KB')
