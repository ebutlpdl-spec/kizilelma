# Kızılelma — İlerleme

Her oturumun başında bu dosyadan devam edilir.

## Durum özeti
- Logo: **2 — Optik form** seçildi (19 Aralık 2026). Kaynak dosyalar `assets/logo/`, öneriler `logo_onerileri/`.
- Kullanıcının telefonu: **iPhone** (web sürümünü kullanacak). Android'li arkadaşlar APK kullanacak.
- Depo: `ebutlpdl-spec/kizilelma` (19 Aralık 2026'da kod `main` dalına gönderildi). `dil-hanem` deposuna dokunulmadı.
  Depo şu an **özel (private)**: GitHub Pages ve herkese açık APK bağlantısı için herkese açık (public) yapılması gerekiyor (rehber 4.2).

## Aşamalar
- [x] Aşama 1 — Proje iskeleti
- [x] Aşama 2 — Çekirdek
- [x] Aşama 3 — Takip araçları
- [x] Aşama 4 — Hesap ve senkronizasyon
- [x] Aşama 5 — Oda
- [x] Aşama 6 — Kurulum rehberi PDF

## Aşama 1 — bitenler
- Flutter 3.50.3 projesi (`com.kizilelma.kizilelma`), tema (açık/koyu, kızıl/mavi vurgu), Inter + Space Grotesk yazı tipleri (dosya olarak gömülü).
- Uygulama simgeleri flutter_launcher_icons ile: Android uyarlanabilir + tek renk (Android 13), iOS, web (favicon, manifest, maskable). 48/32 px ve yuvarlak maske kontrol edildi.
- Açılış ekranı (logo + Kızılelma + "Her gün biraz daha ileri"), web yüklenirken de aynı açılış.
- Alt menü (Ana sayfa, Takvim, ortada "+", Defterler, Oda), go_router + StatefulShellRoute (sekmeler baştan kurulmaz).
- YKS sayacı (`lib/core/yks_sayaci.dart`, tarihler tek listede).
- GitHub Actions: `.github/workflows/derle.yml` (test → web/Pages, APK/Releases).
- Testler: `test/kurallar_test.dart` (iş kuralları), `test/ekran_test.dart` (ekran testi).

## Aşama 2 — bitenler
- Yerel veritabanı (Drift, `lib/veri/veritabani.dart`): tüm tablolar; her satırda `kirli`/`silindi`/`guncellendi` (senkron için).
- Soru kaydı: TYT/AYT, ders çipleri, konu/kaynak seçici, D/Y/B, anlık net, süre, hata sebepleri; son ders/konu/kaynak hatırlanır; "Kaydet ve yanlışları deftere ekle".
- Odak modu: zaman damgasıyla süre, duraklat/devam/bitir, mola, bitişte bildirim + titreşim (Android kesin alarm), web'de ses + ekranda uyarı, odaktan çıkış kuralı (ekran kilidi sayılmaz), elle süre ekleme, ekran açık kalır (wakelock).
- Ana sayfa: günlük minimum halkası, çalışma ve uyku serisi, dondurma hakları, bugünün görevleri.
- Takvim: gün/hafta/ay görünümü, durum noktaları, görev formu (saat, süre, hatırlatıcı, alarm), otomatik aktarma (açılışta, uygulamaya dönünce, gün değişince).
- Programlarım: günlük şablon (seçilen günler), haftalık program, aylık hedef (odak saati, soru sayısı) ve ilerlemesi.
- Testler: `test/veri_test.dart` (aktarma ve şablon veritabanında).

## Aşama 3 — bitenler
- Defterler: Yanlışlar, İyi sorular, Notlar, Önemli bilgiler; arama; yanlışlarda kaynağa göre filtre; iyi sorularda Öğretici/Zorlayıcı filtresi ve tarih/zorluk sıralaması.
- Defter kaydı: fotoğraf (kamera/galeri, uzun kenar 1280 px, JPEG kalite 70, 250 KB üstündeyse kalite düşürülür), ders, konu, kaynak, kaynaktaki yer, not, hata türü; "Kaydet ve yenisini ekle".
- Aralıklı tekrar ekranı (1 → 7 → 30 gün): soru tek tek gösterilir, "Doğru çözdüm" / "Yine yanlış".
- Kaynaklar: kitap listesi, ilerleme, yanlış sayısı; kitap ayrıntısında hata türü ve konu dağılımı, defterdeki yanlışlar.
- Denemeler: genel/branş, TYT/AYT, net gelişim grafiği, son deneme dökümü, çözüm sırası + bölüm süreleri, kombinasyon karşılaştırması ("En iyi"), branşta strateji karşılaştırması.
- Konu takibi: 4 durum, ders ilerleme çubuğu ve "11 / 32 konu tamam", duruma göre filtre.
- Uyku: Yatıyorum/Kalktım, hedef saatler ve tolerans, Android sabah alarmı, haftalık çubuk grafik, geceyi elle ekleme.
- İstatistik: aylık ısı haritası (5 ton), son 7 gün raporu, Android'de kendi ekran süresi.
- Ayarlar: tüm ayarlar, oda gizliliği, karanlık mod, tema rengi, "Verilerimi dışa aktar" (JSON, isteğe bağlı fotoğraflarla).
- Testler: `test/deneme_test.dart`, `test/rapor_test.dart`, `test/disa_aktar_test.dart`, `test/ekranlar_test.dart` (17 ekran örnek veriyle, 360 px genişlikte taşma kontrolü).

## Aşama 4 — bitenler
- `supabase/schema.sql`: profiller, ayarlar, durum, odak_seanslari, kayitlar (tüm kişisel tablolar için tek genel tablo), odalar, oda_uyeleri, ortak_seanslar; hepsinde RLS; kayıt olunca profil/ayar/durum satırı tetikleyiciyle oluşur; oda fonksiyonları (oda_kur, odaya_katil, odadan_ayril, odalarim, oda_tablosu, ortak_seans_baslat); hesabimi_sil; özel "fotograflar" depolama alanı (herkes sadece kendi klasörü). Dosya iki kez çalıştırılsa da bozulmaz.
- Şema testi: `supabase/test/` (taklit auth/storage + 60'a yakın kontrol). İki sahte kullanıcı: biri diğerinin kayıtlarını göremez, üye olmayan oda tablosunu okuyamaz, elle süre de odada sayılır, eski düzenleme yenisinin üzerine yazamaz. GitHub Actions'ta da çalışır.
- Senkron (`lib/veri/senkron.dart`): kirli kayıtlar gönderilir, sunucudaki yeniler alınır; çakışmada son düzenlenen kazanır; silme diğer cihaza geçer; fotoğraflar ayrı yüklenir, gerektiğinde indirilir. Tetikleyici: açılışta, uygulamaya dönünce, değişiklikten 8 sn sonra, açıkken 3 dakikada bir.
- Odada görünen anlık durum (`lib/veri/durum_yayini.dart`): şu an çalışılan ders, seans saatleri, çıkış sayısı, seriler, son deneme neti. Hangisinin görüneceğine sunucu, kişinin gizlilik ayarına göre karar verir.
- Hesap ekranı: giriş, kayıt (ad + e-posta + en az 8 karakter şifre), şifremi unuttum (web), şifre değiştirme, ad değiştirme, senkron durumu ve "Şimdi senkronize et", çıkış (cihazdaki veriler kalsın/silinsin), hesabımı sil. Sunucu yoksa "Hesap henüz bağlı değil" yazar; uygulamanın geri kalanı yerel çalışır.
- Testler: `test/senkron_test.dart` (sahte sunucuyla iki telefon arası aktarma, çakışma, silme, yeni telefonun ayarları ezmemesi, hesap birleştirme), giriş formu ekran testi.

## Aşama 5 — bitenler
- Oda ekranı: oda kurma (6 karakterlik kod; karışan 0/O, 1/I harfleri yok), koda katılma (en fazla 20 kişi), birden çok oda arasında geçiş, kodu kopyalama/paylaşma, odadan ayrılma.
- Oda tablosu sadece sunucudaki `oda_tablosu()` fonksiyonundan: haftalık ölçülen süreye göre sıralama (eşitlerde aynı sıra), bugünkü süre, çalışma ve uyku serisi, hedef durumu; kişi izin verdiyse "Fizik çalışıyor · 18 dk" (yeşil nokta), odaktan çıkış sayısı, son deneme neti. Altta gizlilik notu.
- Birlikte seans: başlatan süre ve isteğe bağlı ders seçer; diğerleri "Katıl"a dokununca odak seansı ortak bitiş saatine göre başlar.
- Canlı dinleme (Supabase Realtime) sadece oda sekmesi açıkken ve uygulama öndeyken; ayrıca açıkken dakikada bir yenileme.
- Giriş yoksa "Odaya katılmak için giriş yap", sunucu yoksa "Oda henüz bağlı değil".
- Testler: `test/oda_test.dart` (sıralama, kod düzeltme, kalan süre, ekran: tablo, katılma, sekme değişince dinlemenin kapanması, oda kurma).

## Aşama 6 — bitenler
- `docs/Kizilelma_Kurulum_Rehberi.pdf` (19 Aralık 2026'da kullanıcı isteğiyle sadeleştirildi: 11 sayfa, kısa cümleler, adım başına "Git / Ne yap / Doğru yoldasın / Olmazsa"; bitmiş kurulum bölümleri "Tamamlandı" etiketli ve kısaltılmış; iPhone widget'ı 10.3'te; Inter gömülü). Kaynak `araclar/rehber/icerik.py`; HTML'i `olustur.py`, PDF'i `pdf.js` (Chromium) üretir. Sayfalar görüntüye çevrilip kontrol edildi.
- README.md.
- APK derlemesinde imza sertifikasının SHA-256 parmak izi Actions özetine yazılıyor (Android geliştirici doğrulaması gerekirse).

## Sıradaki iş (kullanıcıda)
- Kurulum tamam (depo herkese açık, Supabase, Secrets, Pages, APK). Yeni sürümleri telefonda denemek: web kendiliğinden güncellenir, Android'de APK yeniden indirilir.

## Kontrol edilecek
- 2028 YKS tarihi (`lib/core/yks_sayaci.dart`): şu an tahmini (17-18 Haziran 2028). ÖSYM açıklayınca düzeltilecek.
- Maarif konu listeleri (`lib/core/maarif_konulari.dart`): MEB programlarının "içerik çerçevesi" bölümlerinden (tymm.meb.gov.tr) alındı. 9-10. sınıf TYT'ye, 11-12. sınıf AYT'ye yazıldı; bu ayrım bizim kararımız. **Kontrol edilecek:** ÖSYM 2028 YKS kapsamını açıklayınca. Türkçe ve Edebiyat programı temalarla ilerliyor, oradaki konu gruplaması bize ait.
- Konu listeleri (`lib/core/dersler.dart`) güncel YKS müfredatına göre benim hazırladığım listeler; ÖSYM'nin resmî konu listesi yok. Özellikle AYT Tarih, Coğrafya, Felsefe Grubu ve Din Kültürü listeleri kontrol edilmeli.
- AYT deneme bölümleri ve soru sayıları (Edebiyat-Sosyal 1: 24+10+6, Sosyal 2: 11+11+12+6, Matematik 40, Fen 14+13+13) 2025 YKS kılavuzuna göre; ÖSYM değiştirirse `lib/core/dersler.dart` güncellenmeli.

## Kararlar
- Saat dilimi: Türkiye 2016'dan beri sabit UTC+3; hesaplar sabit +3 ile yapılıyor (`lib/core/zaman.dart`). Bildirim zamanlaması `timezone` paketiyle Europe/Istanbul.
- Bu Flutter sürümünde Material kütüphanesi `material_ui` paketinde (`package:material_ui/material_ui.dart`).
- Supabase paketi "anon key" yerine "publishable key" adını kullanıyor. GitHub Secret adı yine `SUPABASE_ANON_KEY`; Supabase panelindeki "anon" (eski) ya da "publishable" anahtarın ikisi de çalışır.
- APK imzası: telefondan dosya yüklemek zor olduğu için GitHub Secrets'a sadece uzun bir parola (`IMZA_PAROLASI`) konur. `araclar/imza_anahtari.py` bu paroladan her seferinde aynı RSA anahtarını üretir (test edildi: iki çalıştırmada aynı sertifika parmak izi). Parola kaybolursa yeni anahtarla imzalanan APK eskisinin üzerine kurulmaz.
- Web derlemesi `--no-web-resources-cdn --web-content-hash`: CanvasKit dış sunucudan değil uygulamanın içinden yüklenir.
- Web'de yerel veritabanı: Drift (sqlite3.wasm + drift_worker.js `web/` klasöründe). GitHub Pages'te IndexedDB kullanılır.
- Web'de zamanlanmış bildirim yok: sayfa açıkken zamanlayıcı + ses + ekranda uyarı.
- 60 saniyeden kısa odak seansları kaydedilmez (yanlışlıkla başlatılanlar için).
- Seri dondurma hakları çalışma ve uyku serisi için ortak havuz (ayda 3). Önce çalışma serisine kullanılır. Seri 0 iken hak harcanmaz.
- Şablon uygulanırken tarih aralığı seçilir (varsayılan: bugünden haftanın sonuna).
- Haftalık rapor "son 7 gün"e göre (bugün dahil) ve önceki 7 günle karşılaştırılır; hafta ortasında da adil olsun diye takvim haftası kullanılmadı.
- En zayıf konu: son 7 günde en az 10 soru çözülen konular arasında doğru oranı en düşük olan.
- Isı haritası tonları günlük minimuma göre: 0, yarısından az, minimuma kadar, 1,5 katına kadar, üstü. Elle eklenen süre de sayılır (kişisel istatistik).
- Kaynak yanlış dökümü soru kayıtlarından hesaplanır; o kaynaktan hiç soru kaydı yoksa defterdeki yanlışlardan.
- Tahmini puan kartı konmadı: ÖSYM'nin puan hesabındaki standart sapma ve ortalamalar sınavdan sonra belli oluyor, kesin katsayı yok.
- Sunucuda kişisel veriler tek bir `kayitlar` tablosunda (tablo adı + id + JSON). Yeni bir alan eklemek sunucu şemasını değiştirmeyi gerektirmez. Odada kullanılan veriler (odak seansları, ayarlar, durum) ayrı tablolarda.
- Kayıt olurken e-posta onayı: rehberde Supabase'de "Confirm email" kapatılacak (ücretsiz plandaki e-posta gönderim sınırı çok düşük). Açık kalırsa uygulama "onay bağlantısına dokun" der, yine çalışır.
- Şifre sıfırlama sadece web sürümünden (bağlantı web adresine döner). Android'de bu yol anlatılıyor; uygulamaya derin bağlantı eklenmedi.
- Yeni bir telefon hesaba ilk bağlandığında hesaptaki ayarlar geçerli olur (yeni telefonun varsayılanları ezmesin); başlangıç günü ikisinin erkeni.
- Bir telefonda başka hesabın verileri varken giriş yapılırsa kişiye sorulur: cihazdakileri sil ya da bu hesaba ekle.
- "Hesabımı sil": önce fotoğraflar uygulamadan silinir, sonra `hesabimi_sil()` (Supabase depolama dosyalarını SQL ile silmeye izin vermiyor).
- Gerçek Supabase ile henüz denenmedi (hesap yok). Senkron sahte sunucuyla, şema taklit PostgreSQL ile test edildi. İlk gerçek kurulumda kontrol edilecek: kayıt/giriş, `hesabimi_sil`, fotoğraf yükleme.
- Kişi en fazla 10 odada olabilir (sunucuda sınır), oda en fazla 20 kişi.
- Birlikte seansa katılan kişinin dersi boş başlar (odada "Çalışıyor · N dk" görünür); başlatanın dersi zorla verilmez.
- Odada "şu an çalışıyor" bilgisi seans bitişinden sonra en fazla 10 dakika görünebilir (bitiş, odaktan çıkışlarla ileri kayabildiği için sunucu bu payı bırakıyor). Uygulama seans bitince durumu hemen temizler.
- Oda sekmesinin üzerine başka bir sayfa (örn. Odak) açıldığında canlı dinleme kapanmaz; sadece başka sekmeye geçince ya da uygulama arka plana gidince kapanır.
- Rehberde yaş şartları: GitHub 13+ (resmî şartlar); Supabase için kesin yaş bulunamadı (rehberde "emin değilim" yazıyor); Claude bireysel şartlarda 18+; Google hesabı Türkiye'de genelde 13+. Hepsi resmî bağlantılarla, "kontrol et" notuyla.
- Android geliştirici doğrulaması: Aralık 2026'da zorunluluk Brezilya, Endonezya, Singapur, Tayland'da; Türkiye tarihi belli değil. Sınırlı dağıtım hesabının cihaz sınırı resmî sayfada 20, bazı kaynaklarda 50.
- 19 Aralık 2026: kullanıcı kurulumu bilgisayardan yapacağını söyledi (talimattaki "bilgisayarım yok" kuralının yerine). Rehberdeki kurulum adımları masaüstü tarayıcıya göre yazıldı (tıkla, Ctrl+A/C/V); telefona kurma bölümleri (9–11) telefona göre kaldı. Bölüm 16 (kodu bilgisayarda çalıştırma) genişletildi.
- Claude depo ayarlarını değiştiremiyor (görünürlük, Pages, Secrets); bu adımlar kullanıcıda.
- Dışa aktarma sadece yedek alır; geri yükleme hesap/senkron üzerinden yapılır (dosyadan geri yükleme yok).
- 19 Aralık 2026: compileSdk 37 yapıldı (flutter_local_notifications ve androidx.core 1.19 istiyor); targetSdk Flutter'ın varsayılanında kaldı. İlk APK (v1.0.9) Releases'te, web sürümü Pages'te yayında.
- 19 Aralık 2026: Maarif seçeneği Ayarlar > Müfredat'ta. Seçilince konu listeleri Maarif'e göre, YKS sayacı 2028'e sayar; soru ve defter kayıtlarına `mufredat` yazılır (veritabanı sürüm 2, eski kayıtlarda boş = klasik). Maarif'te olmayan konular (AYT İntegral, Çemberin Analitiği) seçicide üstü çizili "Maarif'te yok" diye görünür, seçilemez. Hiçbir kayıt silinmez.
- 19 Aralık 2026: web sürümü WebAssembly ile derleniyor (desteklemeyen tarayıcı otomatik eski yönteme döner). Sayfaya "cross-origin isolation" başlığı eklenmedi: Drift'in verileri başka depolama türüne taşıması ve mevcut kayıtların görünmemesi riski var.
- 19 Aralık 2026: önceki mesajda "açılışta 3 MB Google sunucusundan iniyor" dendi; bu sadece bulut bilgisayarındaki yerel derlemede doğruydu. Yayındaki sürüm zaten dosyaları GitHub Pages'ten alıyordu. Yavaşlığın asıl sebepleri: 700 ms yapay bekleme, önbellek olmaması, eski çizim motoru.
- 19 Aralık 2026 — Google Takvim benzeri takvim (Google hesabı bağlantısı yok, her şey uygulamanın içinde):
  - Görünümler: Plan, Gün, 3 gün, Hafta, Ay (son seçilen bu cihazda hatırlanır). Sağa-sola kaydırınca gün/hafta/ay değişir; dikey kaydırma saatler arasında. Kırmızı çizgi şimdiki saat. Başlıktaki ay adına dokununca küçük ay takvimi; "Bugün" düğmesi; başlıkta arama.
  - Boş saate dokununca 1 saatlik taslak ve alttan kısa panel (başlık, ders çipleri, "10 dakika önce hatırlat", Diğer seçenekler, Kaydet). Boş yere basılı tutup sürükleyince istenen aralık oluşur (15 dk adım).
  - Göreve basılı tutup sürükleyince taşınır (haftada günler arasında da); seçili görevin üst/alt noktalarından süre değişir. Taşıma sadece o görevi değiştirir (tekrarlayan seride sormaz); "Geri al" çıkar.
  - Çakışan görevler yan yana dizilir. İki parmakla saat yüksekliği büyür/küçülür (bu cihazda hatırlanır).
  - Görev: başlangıç–bitiş, tüm gün, tekrar (her gün, hafta içi, her hafta, her ay, özel: N günde/haftada bir ve gün seçimi), tekrar bitişi, kaç dakika önce hatırlatma, alarm (Android), renk (12 renk ya da ders rengi), not. Ayrıntı kartında tamamlandı, düzenle, kopyala, sil.
  - Tekrarlayan görevler tek tek görev olarak oluşturulur (varsayılan 3 ay, en çok 1 yıl). Böylece aktarma, tamamlandı ve senkron eskisi gibi çalışır. Düzenleme ve silmede "Sadece bu / Bu ve sonrakiler / Tümü" sorulur; tamamlanmış görevler korunur.
  - Bildirimler en çok 21 gün ilerisi için kurulur (Android'de bekleyen alarm sayısı sınırlı); uygulama her açıldığında yenilenir.
  - Veritabanı sürüm 3: görevlere renk, not, hatırlatma dakikası, tekrar, tekrar bitişi, seri kimliği eklendi. Eski kayıtlar korunur.
  - Erişilebilirlik: ekran okuyucu açıkken ızgaraya dokunma konum taşımadığı için kapalı; görev "Görev ekle" düğmesiyle eklenir, bloklar etiketli düğme. 15 dakikalık bloklar 44 piksel dokunma alanından küçük (takvimin doğası); ayrıntıya Plan görünümünden de ulaşılır.
  - Ölçüm (bulut bilgisayarındaki Chromium, WebAssembly derlemesi): takvimde dikey kaydırma ve sayfa kaydırmada kare aralığı 16,7 ms (saniyede 60 kare). Gerçek telefonda ölçülmedi.
- 19 Aralık 2026 — kullanıcı istekleri:
  - 2028 YKS: ÖSYM 2028 takvimini henüz açıklamadı. `yksTarihleri` listesine 17-18 Haziran 2028 (Haziran'ın üçüncü hafta sonu) `tahmini: true` ile eklendi; kartta "tahmini" ve "ÖSYM henüz açıklamadı" yazar. ÖSYM açıklayınca bu satır düzeltilip `tahmini` kaldırılacak. Klasik öğrenci de 2027 sınavından sonra bu tahmini tarihe sayar.
  - Web'de (iPhone) odak süresi, uygulama kapalıyken ya da ekran kilitliyken de işler; çıkış yazılmaz. CLAUDE.md'deki "web'de sayfa görünmezken süre sayılmaz" kuralı kullanıcının isteğiyle değişti. Android'de kural aynı: kilit serbest, başka uygulamaya geçmek çıkış.
  - Oda süresi: süren seans 2 dakikada bir (ve duraklatınca, arka plana geçince) aynı kimlikle ara kaydedilir; oda tablosu seans bitmeden güncellenir. Şema değişmedi. Yerel istatistik ara kaydı düşer, canlı süreyi kendisi ekler (iki kez sayılmaz).
  - Takvim "İşaretleme yok" (etkinlik: uyku, okul): onay kutusu yok, üstü çizilmez, gün durumuna (yeşil/turuncu nokta) girmez, ertesi güne aktarılmaz, Ana sayfadaki görev listesinde çıkmaz. Veritabanı sürüm 4 (`gorevler.etkinlik`).
  - Takvim kopyala-yapıştır: ayrıntıdaki "Kopyala" görevi panoya alır; Gün/3 gün/Hafta'da boş saate (15 dakikaya yuvarlanır), Ay'da bir güne dokununca kopyası oraya yapışır. Birden çok yere yapıştırılabilir; "Geri al" son kopyayı siler, "Bitti" panoyu boşaltır. Kopya tekrarsız ve tamamlanmamış olur.
- 19 Aralık 2026 — Android widget ve canlı sayaç (kullanıcı isteği):
  - Odak/mola sürerken kalıcı bildirimde geri sayım (flutter_local_notifications, chronometer). Sayaç telefonda işler, uygulama kapalıyken de akar; duraklatınca durur; süre dolunca kendiliğinden kalkar. Android 16'da "canlı güncelleme" olarak istenir (POST_PROMOTED_NOTIFICATIONS).
  - Ana ekran widget'ı (`OdakWidget.kt`, `res/layout/widget_odak.xml`): odakta/molada geri sayım; boştayken bugünkü çalışma süresi, hedef yüzdesi, seri, YKS'ye kalan gün. Veriyi uygulama platform kanalıyla yazar (`widgetGuncelle`); widget uygulama kapalıyken de bu veriyle çizilir, gün değişince bugünkü süreyi 0 gösterir, odak bitince alarmla yenilenir, ayrıca 30 dakikada bir.
  - iPhone'da widget yok: gerçek iOS uygulaması gerekir (Apple Developer Program yılda 99 USD, Mac gerekir). Kullanılmıyor.
- 19 Aralık 2026 — iPhone widget'ı (kullanıcı isteği):
  - Web uygulaması (PWA) iOS'ta widget veremiyor. Ücretsiz yol: App Store'daki Scriptable uygulaması. Script: `scriptable/Kizilelma_Widget.js` (küçük, orta, büyük ve kilit ekranı boyutları). Sınav tarihlerini `main` dalındaki `lib/core/yks_sayaci.dart`'tan okur (tek kaynak), internet yoksa son okunanı ya da kendi yedek listesini kullanır. Kurulum: `docs/iPhone_Widget.md`. Taklit bir Scriptable ortamıyla birkaç tarihte denendi (bugün, TYT günü, AYT günü, 2028'e geçiş, internetsiz, liste bitti).
  - Sadece YKS sayacını gösterir; odak süresi ve seri için Supabase girişini widget'a taşımak gerekir (yapılmadı).
  - Kullanıcının kendisi için ayrıca Claude uygulamasının widget'ı yapıldı (`widget_yks/`, iOS 26.4 ve Claude hesabı gerekir; arkadaşlar için Scriptable yolu).
  - Android kodu bulut bilgisayarında derlenemiyor (Android SDK yok); APK derlemesi GitHub Actions'ta doğrulanır. Gerçek telefonda denenmedi.
  - İlk derleme `strings.xml`'deki kaçışsız kesme işareti ("YKS'ye") yüzünden düştü; `\'` ile düzeltildi.
- 19 Aralık 2026 — silme ve elle süre (kullanıcı isteği):
  - Elle eklenen süre artık günlük hedefe, seriye, widget'a ve oda süresine sayılır. CLAUDE.md'deki "elle eklenen süre oda sıralamasına GİRMEZ" kuralı kullanıcının isteğiyle değişti. Sunucuda `oda_tablosu` artık `elle` filtresi kullanmıyor: kullanıcı `schema.sql`'i SQL Editor'da bir kez yeniden çalıştırmalı (dosya baştan sona tekrar çalıştırılabilir, testte iki kez çalıştırılıyor).
  - Silme: Denemeler listesinde her satırda sil düğmesi; Odak ekranında "Son seanslar" (son 7 gün, ölçülen ve elle) her satırda sil; Soru kaydında son 7 günün kayıtları sil düğmesiyle. Silme yumuşak silmedir (`silindi`), senkronla sunucuya da gider; silinen seans oda süresinden düşer. Uyku, defter, kaynak ve görevlerde silme zaten vardı.
  - Oda süresi gecikmesi için: senkron önce odak seanslarını gönderir; bir tablo hata verse de diğerleri gönderilir (hata yine bildirilir); gönderme hata verse de sunucudan alma yapılır. Seans kaydedilince, elle süre eklenince ve seans silinince senkron hemen istenir (8 sn bekleme yok). Oda sekmesi açılınca senkron istenir ve her başarılı senkrondan sonra oda tablosu yenilenir. Senkron hata verirse Oda ekranında sebebiyle birlikte turuncu uyarı çıkar.
  - Kullanıcının "1 dk'lık seans odaya gitmedi" sorununun kesin sebebi bulunamadı (sunucu fonksiyonu testte doğru topluyor); olası sebepler senkron gecikmesi ya da senkron hatası. Uyarı kutusu çıkarsa sebebi oradan okunacak.
- 20 Aralık 2026 — sunucu izin hatası: Odada "permission denied for table ayarlar" (42501) uyarısı çıktı. Sebep: Supabase projesi tablolara `authenticated` rolü için yetki vermemişti; şema bu yetkiyi Supabase'in varsayılanına bırakıyordu. Bu yüzden kayıtlar ve seanslar sunucuya hiç gitmemişti (odada herkes 0 dk). `schema.sql` artık yetkileri açıkça veriyor (kişisel tablolarda select/insert/update/delete, oda tablolarında sadece select). Test taklidi (`taklit.sql`) artık varsayılan yetki vermiyor; yetki eksik olursa şema testi düşer. Uygulama bu hatayı "Sunucuda tablo izinleri eksik… schema.sql'i yeniden çalıştır" diye gösterir. Kullanıcı şemayı SQL Editor'da yeniden çalıştırmalı; telefonlardaki gönderilmemiş kayıtlar silinmedi, sonraki senkronda gider.
- 20 Aralık 2026 — iPhone'da koyu modda üst şerit (saat/pil) açık renk kalıyordu (kullanıcının ekran görüntüsünde şerit tam #F4F5F9). iPhone ana ekran uygulaması bu şeridin rengini sayfa açılırken belirliyor; tema sonradan değişince güncellemiyor (önceki düzeltme sadece `theme-color`'ı canlı değiştiriyordu). Şimdi: açılışta `color-scheme` meta'sı da temaya göre `dark`/`light` yapılıyor; iPhone ana ekran uygulamasında (navigator.standalone) tema değişince sayfa 1,2 sn sonra bir kez yeniden açılıyor (10 sn'de en fazla bir kez, döngü yok). Bulut bilgisayarında taklitle denendi; gerçek iPhone'da denenmedi. Olmazsa sıradaki adım: ana ekrandaki simgeyi silip yeniden eklemek (iOS bazı sürümlerde bunu ekleme anında okuyor olabilir).
- 19 Aralık 2026 — iPhone kişisel widget'ları (kullanıcı isteği: 1. günlük hedef ve seri, 2. bugünün görevleri):
  - Scriptable script'leri: `scriptable/Kizilelma_Hedef.js` (küçük, orta, kilit ekranı yuvarlak/dikdörtgen/satır) ve `scriptable/Kizilelma_Gorevler.js` (küçük, orta, büyük, kilit ekranı). Ortak kısım iki dosyada da aynıdır (arkadaşlar dosyaları ayrı kopyalayacağı için); değişirse ikisini birlikte güncelle.
  - Giriş yapamayan widget için "widget kodu": uygulama (Ayarlar > iPhone widget'ı) `widget_kodu_yenile()` ile rastgele bir belirteç alır, `{sunucu adresi, anon anahtar, belirteç}` bilgisini base64url yapıp panoya kopyalar. Sunucuda belirtecin sadece SHA-256 özeti durur (`widget_kodlari`; tabloya kimse doğrudan erişemez). Kod yenilenince eskisi, iptalde hiçbiri çalışmaz.
  - `widget_ozeti(kod)` (anon da çağırabilir, kod gerekir) sadece bugünkü süre (ölçülen ve elle eklenen), günlük hedef, çalışma serisi, kalan dondurma hakkı ve bugünün görevlerini (etkinlik ve silinenler hariç; başlık, ders, saat, süre, yapıldı, dünden aktarıldı) döndürür. Soru sayıları, notlar, uyku saatleri, denemeler dönmez. Oda tablosu `kalan_hak` döndürmez.
  - Şema: `durum.kalan_hak` eklendi (uygulama `odaDurumuProvider` ile gönderir). `supabase/schema.sql` Supabase'de yeniden çalıştırılmalı (tekrar çalıştırılabilir). Şema testleri (`supabase/test/calistir.sh`) geçti: başka kullanıcının verisi sızmaz, yanlış/boş kod reddedilir, kod yenilenince eskisi iptal olur, anon kod üretemez.
  - Script'ler taklit Scriptable ortamında tüm boyutlarda ve durumlarda (normal, internetsiz, kod yok, geçersiz kod, eski önbellek) denendi. Gerçek iPhone'da denenmedi.
  - Flutter: `flutter analyze` temiz, `flutter test` 118 test geçti (bu bulut bilgisayarında Flutter kuruldu).
  - Sınırlar: veri, uygulamanın sunucuya son gönderdiği kadar günceldir (web uygulaması sadece açıkken gönderir); iPhone widget'ları 15-60 dakikada bir yenilenir; widget'tan görev işaretlenemez.
  - Rehber: `docs/Kizilelma_iPhone_Kisisel_Widget.pdf` (araclar/rehber/kisisel_widget_rehberi.py ile üretilir), `docs/iPhone_Widget.md`.

- 20 Aralık 2026: Yeni telefonda senkron "Runtime type check failed" verdi. Sebep: veritabanı sürüm 4'te görevlere eklenen
  "etkinlik" alanı, eski sürümün sunucuya gönderdiği görevlerde yok; yeni cihaz bu görevleri okurken hata verdi ve
  seanslara hiç sıra gelmedi. Düzeltme: inen kayıtta eksik alanlar yereldeki kayıttan ya da sütunun varsayılanından
  doldurulur; seanslar önce alınır; okunamayan tek kayıt diğerlerini engellemez (imleç ilerlemez, sonra yeniden denenir).
  Hesap ekranında "gönderilmeyi bekleyen kayıt" sayısı gösteriliyor.
  Kural: yeni zorunlu sütun eklenirse varsayılan değeri olmalı (withDefault), yoksa eski kayıtlar okunamaz.

- 20 Aralık 2026: Defterlerde iç içe klasörler (veritabanı sürüm 5: `klasorler` tablosu, `defter_kayitlari.klasor_id`).
  Her defterin kendi klasörleri var; sınırsız derinlik. Klasör aç/yeniden adlandır/taşı/sil (silinince içindekiler bir
  üst klasöre geçer, kayıt silinmez). Kayıt ekranında "Klasör" alanı; listede basılı tutup çoklu seçim ve "Taşı".
  Arama bütün defterde yapılır ve sonuçta klasör yolu görünür; kaynak/etiket filtresi açık klasör ve altlarında çalışır.
  İki cihazda çakışan değişikliklerde (silinmiş üst klasör, birbirinin içine taşınan klasörler) klasör ana sayfada
  gösterilir; hiçbir şey kaybolmaz (`klasor_agaci.dart`, testleri `test/klasor_test.dart`).
  Sunucu: `kayitlar.tablo` kuralı sabit listeden `^[a-z_]{1,40}$` kalıbına geçti; eski kurulumlarda schema.sql bir kez
  yeniden çalıştırılmalı (çalıştırılmazsa klasörler sadece o cihazda kalır, Hesap ekranında açıklayıcı uyarı çıkar).
  Karar: klasör silmek içindekileri silmez (yanlışlıkla veri kaybı olmasın).

- 20 Aralık 2026: Logo değişmiyor; kullanıcı mevcut logoda (ilk setin 2 numarası, optik form) kalmaya karar verdi.
  logo_onerileri/v2, v3, v4 klasörleri sadece arşiv; uygulamada kullanılmıyor.

- 20 Aralık 2026 — iPhone widget'ları: takvim, uyku, YKS sayacı renkleri, tek PDF (kullanıcı isteği):
  - Yeni script'ler: `scriptable/Kizilelma_Takvim.js` (hafta şeridi ve durum noktaları, sıradaki görev, bugün ve yarın; küçük, orta, büyük, kilit ekranı) ve `scriptable/Kizilelma_Uyku.js` (yatış hedefi, seri, son 5 ya da 7 gecenin çubukları; küçük, orta, büyük, kilit ekranı). Hedef ve Görevler script'leriyle aynı ortak koddan üretilir: parçalar `araclar/scriptable/`, üretici `uret.py` (ortak kısmı değiştirince çalıştır).
  - Sunucu: `widget_takvim()` ve `widget_uyku()` eklendi (aynı widget koduyla); `widget_kullanici()` ve `widget_zaman()` yardımcıları dışarıya kapalı. Uyku kaydındaki zaman damgaları milisaniye ya da metin olabilir, ikisi de okunur; saatler İstanbul saatiyle hesaplanır. Şema testleri geçti (takvim ve uyku sayıları, yanlış kod, başka kullanıcının verisi sızmıyor).
  - YKS sayacı (`Kizilelma_Widget.js`): Parameter kutusuna `mavi`, `kizil`, `siyah` yazarak arka plan rengi değişir.
  - Tek rehber: `docs/Kizilelma_iPhone_Widgetlar.pdf` (eski `Kizilelma_iPhone_Kisisel_Widget.pdf` kaldırıldı). Rehberlerdeki bağlantılar `main` dalına çevrildi; bağlantılar `main`'e birleşince açılır.
  - Taklit Scriptable ortamında tüm boyutlarda ve hata durumlarında denendi; gerçek iPhone'da denenmedi.
- 20 Aralık 2026 — iPhone'da uygulama kapalıyken bildirim (Web Push; kullanıcı isteği):
  - Sebep: iPhone'daki web uygulaması sayfa kapalıyken yerel bildirim zamanlayamaz. Çözüm ücretsiz Web Push: telefon bildirim izni verip bir "abonelik" üretir, uygulama gelecekteki bildirimleri Supabase'e yazar, Supabase dakikada bir zamanı gelenleri Apple/Google bildirim sunucusu üzerinden gönderir. Üçüncü taraf hesap gerekmez (OneSignal vb. kullanılmadı).
  - Sunucu: `push_abonelikleri` ve `bildirim_kuyrugu` tabloları (kullanıcı doğrudan erişemez); `push_kaydet`, `push_birak`, `bildirim_planla`, `bildirim_iptal` fonksiyonları (herkes sadece kendi cihazlarına/bildirimine dokunur; en çok 10 cihaz, 300 bekleyen bildirim, 60 gün ufuk). Şema testleri geçti.
  - Gönderen: `supabase/functions/push-gonder/index.ts` (Edge Function, `deno check` temiz). Gizli VAPID anahtarı Supabase Secrets'ta; `SUPABASE_SERVICE_ROLE_KEY` Supabase'in kendi ortamından gelir, depoda yok. Sadece Apple/Google/Mozilla/Microsoft bildirim sunucularına gönderir (adres izin listesi). dakikalık tetik: pg_cron + pg_net (rehberdeki SQL; proje kodu ve anon anahtar Supabase'de kalır, depoda yok).
  - Anahtar üretimi: `web/vapid.html` (tarayıcıda üretir, hiçbir yere göndermez; telefondan kullanılır). Herkese açık anahtar GitHub Secret `VAPID_PUBLIC_KEY` (derlemede `--dart-define`), gizli olan Supabase Secrets.
  - Uygulama: `web/kizilelma_sw.js` push ve tıklama olayları; `lib/servisler/web_push*.dart` (tarayıcı köprüsü, Android/iPhone uygulamasında boş); Ayarlar > Bildirimler anahtarı (`push_karti.dart`, sadece web + hesap varken); `BildirimServisi` web'de zamanlanan bildirimi sunucuya da yazar (`push_baglayici.dart`), sayfa açıkken zamanı gelince sunucudaki kaydı siler (çift bildirim olmasın); çıkış yapınca bu cihazın aboneliği silinir.
  - Rehber: `docs/Kizilelma_Bildirim_Kurulumu.pdf` (9 adım, bir kez yapılır). Arkadaşlar sadece Ayarlar'dan bildirimi açar.
  - Doğrulama: `flutter analyze` temiz, 120 test geçti, web (wasm) derlemesi geçti, anahtar üretici sayfa tarayıcıda denendi, anahtarlar web-push ile geçerli. GERÇEK iPhone'da ve gerçek Supabase'de denenmedi (bu bulut bilgisayarında bildirim servislerine ulaşılamaz).
  - Sınırlar: iOS 16.4+ ve ana ekrana eklenmiş uygulama gerekir; bildirim bir dakikaya kadar geç gelebilir; Focus modu susturabilir; her cihaz izni kendisi verir (iOS buna dokunuşla izin verdirir, atlanamaz).
  - Sadeleştirme (aynı gün, kullanıcı isteği "kurulumu sen yap"): elle anahtar ve zamanlayıcı adımları kaldırıldı. Edge Function bildirim anahtar çiftini ilk çalışmada kendisi üretip `push_anahtarlari` tablosuna yazar (sadece service_role okur; uygulama `push_genel_anahtar()` ile herkese açık olanı alır). Dakikalık zamanlayıcıyı uygulama, ilk "bildirimleri aç"ta `push_hazirla(sunucu adresi, anon anahtar)` ile kurar (sadece *.supabase.co adresi kabul edilir; pg_cron/pg_net yoksa bir şey yapmaz). `web/vapid.html` ve `VAPID_PUBLIC_KEY` GitHub Secret'ı kaldırıldı. Kullanıcıya kalan: schema.sql'i çalıştırmak ve Edge Function'ı panelden eklemek (Supabase hesabına erişim yok). Zamanlayıcı SQL'i taklit cron/net fonksiyonlarıyla denendi; gerçek Supabase'de denenmedi.
  - iPhone izni sadece dokunuşun hemen ardından sorar; bu yüzden izin, sunucu hazırlığından önce istenir.

- 20 Aralık 2026 — Takvim akıcılığı, 3 gün kaydırma, renkler (kullanıcı isteği):
  - Izgara yeniden kuruldu (`saat_izgarasi.dart`): her sayfa öğesi artık bir gün. 3 gün görünümünde kaydırma 1'er gün
    ilerler (hızlı kaydırma 1 gün, yavaş sürükleme bırakıldığı yere en yakın gün); hafta görünümü pazartesi–pazar
    sabit, bütün hafta kayar (`_GunFizigi`). Gün görünümü eskisi gibi.
  - Sürükleme: blok parmağı piksel piksel izler, 15 dakikaya yuvarlanmış saat yazıda görünür; bırakınca 180 ms'de
    yerine oturur. Seçili blokta ve tutamaçlarda sürükleme 6 pikselde başlar (önceden dikey kaydırma 18 pikselde
    öne geçip bloğu değil sayfayı kaydırıyordu). Uzun basma 350 ms. Seçili blok sayfaların üstündeki katmanda
    (`_SecimKatmani`); taşırken sol/sağ kenarda beklenirse sayfa kayar (3 gün ve günde 1 gün, haftada 1 hafta);
    sürüklemenin başladığı sütun sayfa kaysa da kapanmaz (keep-alive), hareket yarıda kesilmez.
  - Görevler hafta başına tek sorguyla okunur (`gununGorevleri`), yan haftalar önceden okunur.
  - Renkler: 7 yeni renk (Bordo, Fuşya, Üzüm, Lacivert, Turkuaz, Orman, Antrasit; hepsi beyaz yazıyla ≥4,5:1).
    Derse bağlı renklerin adı ders adı (Matematik, Geometri, Fizik, Kimya, Biyoloji, Türkçe · Edebiyat). Sosyal
    derslerin (Tarih, Coğrafya, Felsefe, Din Kültürü) kendi rengi yok; onlar ve derssiz görevler gri. Eski renk
    sıraları korunur (kayıtlı görevlerin rengi değişmez, yeni renkler sona eklendi). Seçicide "Ders renkleri" ve
    "Diğer renkler" bölümleri.
  - Karar: derssiz görevin varsayılanı maviden griye geçti; mavi artık "Matematik" adını taşıyor, karışmasın diye.
  - Tarayıcıda dokunmatik taklidiyle denendi: 3 gün/hafta kaydırma, tutamaçla uzatma, gövdeyi günler arası taşıma,
    kenarda sayfa kaydırma; kaydırmada kare süresi 16,7 ms (düşen kare yok).

- 20 Aralık 2026 — Serbest odak (kullanıcı isteği):
  - Odak ekranında "Süreli / Serbest" seçimi (seçim telefonda hatırlanır, sunucuya gitmez). Serbest seans ileri sayar,
    kullanıcı "Bitir" diyene kadar sürer; ölçülen süre günlük hedefe, seriye ve odaya süreli seanslar gibi sayılır.
  - Kararlar: mola yok; bitiş bildirimi yok; unutulursa 12 saatte kendiliğinden kaydedilir (`serbestEnCokSn`).
    Odaktan çıkış kuralı aynen geçerli. Odadaki "şu an çalışıyor" durumu için bitiş 30 dk ileri yazılır, ara
    kayıtlarla yenilenir. Android bildirimi ve widget'ı ileri sayan kronometre gösterir (gerçek cihazda denenmedi).
  - Halka saatte bir dolar; ortada geçen süre (01:05 / 1:02:05) ve başlangıç saati yazar.

- 21 Aralık 2026 — Günlük hedef (kullanıcı isteği, "günlük minimum"un yerine):
  - Ayarlar'daki değer artık "En az günlük hedef": günün hedefi bundan az olamaz. Her günün hedefi ayrı saklanır
    (yeni yerel tablo `gunluk_hedefler`, sürüm 6; id = gün, iki cihaz aynı güne yazarsa tek kayıt). Sunucuda genel
    `kayitlar` tablosuna gider.
  - Günün ilk açılışında (ve uygulama öne gelince gün değiştiyse) alt pencere hedefi sorar: 15 dk adım, en az
    hedef ile 16 saat arası, hızlı seçimler (en az, +1, +2, +3 saat). Başlangıç değeri dünkü hedef.
  - Kararlar: pencere kapatılırsa o gün o cihazda tekrar sorulmaz (`_hedef_soruldu`, sadece cihazda), hedef en az
    hedef kalır. Hesap bağlıysa önce ilk senkron (en çok 6 sn) beklenir ki diğer cihazda yazılan hedef gelsin.
    Ana sayfadaki halkaya dokununca hedef gün içinde değiştirilir. En az hedef yükseltilirse bugünün hedefi de en az
    ona çıkar.
  - Seri, ısı haritası tonları, Android widget'ı ve odadaki "hedefe ulaştı" o günün hedefini kullanır.
  - Sunucu: `gunun_hedefi(kişi, gün)` (dışarıya kapalı) eklendi; `oda_tablosu` ve `widget_ozeti` onu kullanır.
    **schema.sql yeniden çalıştırılmalı**; çalıştırılmazsa odada "hedefe ulaştı" eskisi gibi en az hedefe göre kalır.
  - Testlerde hedef penceresi kapalı (`test/flutter_test_config.dart`), kendi testinde açık.

- 21 Aralık 2026 — Denemeler: "Özel" (kullanıcı isteği; okulda konu bazlı deneme gibi):
  - Denemeler ekranında Genel / Branş / Özel. Özel denemede her satır: ders, konu (listeden ya da elle), soru
    sayısı, doğru, yanlış; boş = soru − doğru − yanlış (kendiliğinden). Doğru + yanlış soruyu geçerse uyarır.
    Süre ve not da girilir. TYT/AYT seçimi ders ve konu listesini belirler; liste ekranında özel denemeler alan
    ayrımı olmadan, ders süzgeciyle gösterilir.
  - Liste: doğru oranı gelişimi (soru sayıları değiştiği için net yerine doğru ÷ soru, eksen %0–100), son özel
    denemenin konu konu dökümü, konulara göre başarı (zayıftan güçlüye), tüm özel denemeler ve silme.
  - Veri: `denemeler.tur = 'ozel'`, satırlar `sonuclar` JSON'unda `konu` ve `soru` alanlarıyla. Yeni sütun
    `denemeler.not_metni` (sürüm 7; bütün deneme türlerinde not alanı). Sunucuda değişiklik gerekmez.
  - Oda "son deneme neti" sadece genel denemelerden gelir (değişmedi).
- 20 Aralık 2026: İstatistik grafikleri (kullanıcı isteği: "daha profesyonel görünsün").
  - Üstte "Son 7 gün / Son 30 gün" seçimi; özet kutuları: toplam (önceki aralığa göre fark), günde ortalama,
    hedef tutan gün sayısı.
  - Grafikler: günlük çalışma (sütun; arkasındaki gri iz o günün hedefi), derslere göre süre (yatay çubuk),
    günlük sorular (doğru/yanlış/boş üst üste, anahtarda toplamlar), yanlış sebepleri, haftalık doğru oranı
    (son 8 hafta, %0–100). Altında eski aylık ısı haritası ve 7 günlük rapor duruyor.
  - Kararlar: uygulamanın ilk kaydından önceki günlerde hedef izi çizilmez ve ortalamaya girmez. Seri renkleri
    renk körlüğü denetiminden geçti (açık: #3B5BDB, #F47230, #00B894; koyu: #748FFC, #E76624, #00A888);
    yazılar seri renginde değil. Tek eksen, grafikte her noktaya sayı yazılmaz (dokununca kutucuk çıkar).
  - Hesaplar `lib/core/kurallar/istatistik.dart` (test: `test/istatistik_test.dart`).
- 21 Aralık 2026: Takvimde çakışan görevler Google Takvim gibi (kullanıcı isteği: "ikiye bölme, içinde göster").
  - Uzun bir görevin süresi içinde sonradan başlayan görev, uzun görevin içinde biraz sağa kaymış olarak üstte
    çizilir; uzun görev tam genişlikte kalır. İç içe görevin içine de görev girebilir.
  - Karar: başlangıçları çok yakın olanlar (üstteki görevin başlık satırı görünmeyecekse) yan yana kalır; eşik
    saat yüksekliğine göre 15–30 dk (varsayılan yakınlaştırmada 15 dk). İç görev zemin renginde ince kenarla
    ayrılır; girinti sütunun %12'si (dar haftada en az 8 piksel); iç görev en az %40 genişlikte kalır.
  - Çok dar bloklarda başlık tek satır (harf harf bölünmez). Hesap: `bloklariYerlestir` (`takvim_modeli.dart`).
- 21 Aralık 2026: Konu tekrarı (kullanıcı taslak görselleri onayladı: "Ekle şimdi").
  - Ana sayfa kısayolları 3x2 oldu; yeni "Tekrar" kısayolu `/konu-tekrari` ekranını açar (Konular gibi TYT/AYT
    ve ders seçimi, her konunun tekrar durumu). Konuya dokununca `/konu-tekrari/:id` tekrar planı açılır.
    Defterlerdeki yanlışların 1-7-30 günlük tekrarı (`/tekrar`) ayrı kaldı.
  - Plan: "konuyu çalıştıktan N gün sonra, şunu yap" adımları (en çok 12, en çok 365 gün). Genel plan sağ
    üstteki ayar düğmesinden (ayar anahtarı `konu_tekrar_plani`, senkron olur); her konunun planı ayrıca
    değiştirilebilir. Başlangıç planı: 1, 3, 7, 15, 30 gün.
  - Görevler: sadece sıradaki tekrarın görevi vardır (gelecek tarihli olabilir, takvimde görünür). Kimlik
    sabit (`kt_<tekrar>_<adım>`), iki telefon aynı görevi yazar. İşaretlenince sıradaki görev o görevin
    gününden sayılarak yazılır; otomatik aktarma geciken görevi bugüne taşıdığı için geç yapılan tekrar
    sonrakileri o kadar ileri kaydırır. İşaret geri alınırsa sonraki görev silinir.
  - Kararlar: tekrar görevini silmek o tekrarı "atlandı" sayar (silindi + yapıldı), sıradaki planlanır; onay
    penceresi "Tekrarı atla" der. Yapılan tekrarlar değiştirilemez, önlerine tekrar konamaz. Tekrar görevleri
    varsayılan olarak saatsiz, 30 dk; saat seçilirse hatırlatıcı açılabilir. Aynı konu iki telefonda ayrı ayrı
    eklenirse kimliği küçük olan kalır. Konular'da bir konu "Çalışıldı" ya da "Tamam" yapılınca, tekrarda
    değilse "tekrara eklensin mi?" sorusu çıkar (kullanıcı bunu açıkça onaylamadı; istemezse kaldırılacak).
  - Sunucuda değişiklik gerekmedi (genel `kayitlar` tablosu). Yerel veritabanı sürüm 8.
  - Kurallar `lib/core/kurallar/konu_tekrari.dart`, işlemler `lib/ozellikler/konu_tekrari/tekrar_islemleri.dart`
    (test: `test/konu_tekrari_test.dart`). Gerçek telefonda denenmedi.

### Bildirim düzeltmeleri (20 Aralık 2026)
- Ayarlar'da iki "Bildirimler" başlığı vardı. Eski "Bildirimlere izin ver" bölümü artık sadece Android uygulamasında görünüyor; web sürümünde tek bölüm "Kapalıyken de bildirim al".
- iPhone arka plandaki sayfanın zamanlayıcılarını dondurur; uygulamaya dönünce geç çalışıp sunucudan zaten gelmiş bildirimi ikinci kez gösteriyordu. Zamanlayıcı 45 saniyeden geç çalışırsa ve bildirim sunucuya da planlanmışsa artık gösterilmiyor (`gecKaldiMi`, test: `test/bildirim_gecikme_test.dart`). Gerçek iPhone'da denenmedi.

### Takvim: gece yarısını geçen görevler (21 Aralık 2026)
- Kullanıcı isteği: görev 00:00'ı geçebilsin, ertesi güne taşsın (Google Takvim gibi). Örnek: Uyku 23:00–07:00.
- Görev en çok 24 saat sürer. Başlangıç kendi gününde kalır; gece yarısından sonraki kısım ertesi günün sütununda 00:00'dan başlayan ikinci parça olarak çizilir (bölünen kenarın köşeleri düz). Hafta görünümünde pazar gecesi pazartesiye de taşar.
- Görev düzenleme: bitiş saati başlangıçtan önce seçilirse ertesi gün sayılır ve "(ertesi gün)" yazar. Ayrıntı, arama, Plan görünümü ve hızlı ekleme panelinde de aynı yazı var.
- Sürükleme: alt noktadan bitiş ertesi güne uzatılabilir. Taşırken başlangıç 23:45'i geçemez. Ertesi gündeki parçadan tutulunca hesap o günün sütununa göre yapılır: yukarı çekilince görev önceki gün başlar, aşağı çekilince o gün 00:00'dan başlar. Seçili bloğun parçaları tek dokunma katmanında; parça sayısı sürüklerken değişse de hareket kopmaz.
- Kopyala-yapıştır: yapıştırılan görevin bitişi gece yarısını geçebilir.
- Ay görünümü: görev iki günde de görünür; ertesi günün durum noktası (yeşil/turuncu) taşan görevi saymaz.
- Ana sayfadaki "Bugünün görevleri" görevin kendi gününe göre kalır (taşan kısım ertesi günün listesine girmez).
- Testler: `test/takvim_test.dart`, `test/takvim_ekran_test.dart` (gün ve hafta görünümü, taşan parçayı sürükleme). Gerçek telefonda denenmedi.

### Odak: kayıtlı seansı düzenleme (23 Aralık 2026)
- Odak ekranındaki "Son seanslar" listesinde (son 7 gün) seansa dokununca düzenleme penceresi açılır. Her seansın dersi değişir; elle eklenen seansta gün ve süre de değişir. Odak modunda ölçülen süre değiştirilemez.
- "Elle süre ekle" penceresine gün seçimi eklendi (bugün ve önceki 6 gün; listede görünen aralıkla aynı).
- Değişen seans hemen sunucuya gönderilir. Şema değişmedi. Test: `test/seans_duzenle_test.dart`.

### Eski görevlerin bildirimleri gelmeye devam ediyordu (24 Aralık 2026)
- Sebep: sunucudaki bekleyen bildirim, ancak onu planlayan açılışta silinebiliyordu (planlanan numaralar bellekteydi). Önceki açılışta ya da başka cihazda planlananlar takvimden silinse de gönderiliyordu. Görev numarası da `hashCode`'dan geliyordu; bu değer platforma göre değişebilir.
- Çözüm: bildirimlerin tek kaynağı takvim (`lib/ozellikler/takvim/gorev_bildirimleri.dart`). Görevler değişince (senkronla gelen değişiklik dahil) telefondaki bildirimler listeyle eşitlenir; ilk başarılı senkrondan sonra sunucudaki liste `bildirim_esitle` ile topluca değiştirilir. Görev işlemleri artık tek tek bildirim kurmaz/iptal etmez.
- Sunucu: yeni fonksiyon `bildirim_esitle(jsonb)`; görev anahtarı `g:<görev kimliği>`. Eski `n1000+` anahtarlarını da temizler, odak/mola/sabah alarmına dokunmaz. `schema.sql` yeniden çalıştırılmalı; çalıştırılana kadar uygulama eski yolla, görev görev siler (`_eskiSunucu`).
- Odak ve mola bitiş bildirimi iptali artık önceki açılışta planlananı da siler; sunucu istekleri sırayla gider.
- Testler: `test/gorev_bildirimleri_test.dart`, `supabase/test/testler.sql`. Gerçek telefonda denenmedi.

### Slogan (25 Aralık 2026)
- Yeni slogan: "Yorulmak serbest, durmak yasak. Gayemiz Kızılelma!" (kullanıcının seçimi). Tek yerde: `lib/core/slogan.dart`.
- Görünen yerler: açılış ve giriş ekranı (logonun altında), web yükleme ekranı, Ana sayfada YKS sayacının altında şerit, odak seansında düğmelerin altında, Ayarlar'ın en altı, README.
- Odak ekranındaki web uyarısı güncellendi: bildirim (Web Push) açıksa uyarı çıkmıyor; kapalıysa nasıl açılacağı yazıyor ve "Ayarlar'a git" düğmesi var. "Bitiş bildirimi gelmez" yazısı kaldırıldı.

### Takvimde beyaz ekran / donma (25 Aralık 2026)
- Sebep bulundu ve yerelde yeniden oluşturuldu: görevi sürükleyip ekranın kenarında bekletince takvim yan güne kayarken gün sınırı hesabı (`clamp`) alt sınırı üst sınırdan büyük veriyor, hata atıyordu; ardından her karede yeni hata geliyor ve ekran takılıyordu. Sınırlar küsurata göre yuvarlanacak şekilde düzeltildi (`saat_izgarasi.dart`). Gün, 3 gün ve hafta görünümünde sağ/sol kenara sürükleme denendi, hata yok.
- Güvenlik ağı: `lib/core/hata_yakalayici.dart`. Beklenmeyen hatalar yakalanıyor; 3 saniyede 15'ten fazla hata gelirse (uygulama takıldı) web'de ekranın üstüne "Yeniden yükle" kutusu çıkıyor (`index.html` içindeki `kizilelmaTakildi`). Eski hatayla denendi, kutu çıktı.
- iPhone'da denenmedi; beyaz ekranın başka bir sebebi varsa yeni kutu en azından kapatıp açmadan kurtarır.
- Not: `flutter_local_notifications_web` paketinin kendi service worker dosyası 404 veriyor; uygulamayı etkilemiyor, kontrol edilecek.

## Tanıtım PDF'i (25 Aralık 2026)
- `docs/Kizilelma_Tum_Ozellikler.pdf`: 20 sayfa, bütün özellikler. Ekranlar uygulamanın gerçek görüntüleri, içindeki veriler örnek; son sayfa (widget ve bildirim) çizim.
- Yenilemek için `araclar/tanitim/`: `main_tanitim.dart` uygulamayı örnek verilerle açar (yayınlanan uygulamaya girmez), `cek.js` ekranları çeker, `pdf.py` PDF'i üretir.

### En az hedef artınca eski günler seriden siliniyordu (25 Aralık 2026)
- Sebep: hedef yazılmamış geçmiş günler hep şu anki "En az günlük hedef" ile sayılıyordu.
- Çözüm: değer değişince eskisi `en_az_hedef_gecmisi` ayarında saklanır (gün → o güne kadar geçerli değer; ayarlarla birlikte senkronlanır). Yeni değer bugünden itibaren geçerli. Seri, ısı haritası ve grafikler aynı kuralı kullanır (`gununEnAzi`).
- Ayarlar'daki "Geçmiş günlerin en az hedefi" satırı aynı gün kullanıcının isteğiyle kaldırıldı: geçmiş günler kapalıdır, elle değiştirilmez. O satırla girilmiş değer saklı kalır. 75 → 90 → 120 gibi art arda değişikliklerde her dönem kendi değeriyle sayılır (testi var).
- Sunucu değişmedi: oda seriyi uygulamadan alır, hedef sadece bugün için hesaplanır.
- Kullanıcı artık APK kullanılmadığını söyledi; herkes web sürümünü kullanıyor.

### iPhone'da kaydırarak geri dönünce geçiş iki kez oynuyordu, APK kapatıldı (25 Aralık 2026)
- Sebep: ana ekran uygulamasında iOS kenardan kaydırmayı tarayıcı geçmişiyle kendisi canlandırıyor, ardından Flutter aynı sayfayı bir kez daha kaydırıyordu.
- Çözüm: `navigator.standalone` iken go_router `routerNeglect` ile geçmişe sayfa eklemez; kaydırmayı Flutter'ın kendi geri hareketi alır. Soru kaydı ekranı iPhone'da kaydırılabilsin diye normal sayfa olarak açılır. Safari sekmesinde ve Android'de geçmiş eskisi gibi çalışır (Android geri tuşu ona bağlı).
- Taklit iPhone ekranında dokunmatik kaydırmayla denendi; gerçek iPhone'da denenmedi.
- `derle.yml` içindeki `android` işi kullanıcının isteğiyle kaldırıldı. Kurulum rehberi PDF'inde APK bölümleri hâlâ duruyor.

- 25 Aralık 2026: Maarif ünitelerinin içine girilebiliyor. Konu seçicide (soru kaydı, defter, özel deneme) üniteye girip tek konu ya da "Tümü" seçilir; Konular ve Konu tekrarı ekranlarında ünite açılıp kapanır. Durumlar artık alt konuda tutulur; üniteye daha önce verilen durum, alt konu işaretlenene kadar geçerli (`konuDurumu`, `Unite.eskiAdlar`). Klasik liste değişmedi.

- 26 Aralık 2026: Takvimde kaydettikten sonra beyaz ekran düzeltildi. Kaydetme
  sürerken ikinci kez dokunulunca ya da pencere elle kapatılınca arkadaki sayfa
  da kapanıyordu. Artık kaydetme sonrası kapatma `kapat(context)`, kaydet
  düğmeleri `TekSefer` ile (`lib/ozellikler/ortak/bilesenler.dart`); async işten
  sonra düz `Navigator.pop` kullanılmaz. Test: `test/takvim_kaydet_test.dart`.

- 26 Aralık 2026: Uzun süre açılmamış cihaz (tablet) diğer cihazdaki "yapıldı"
  ve "silindi" işaretlerini eziyordu; sebep, otomatik aktarmanın senkrondan
  önce çalışıp düzenlenme zamanını "şimdi" yapmasıydı. Kural: uygulamanın kendi
  yazdığı görev değişikliği (aktarma, konu tekrarı) `simdi()` KULLANMAZ, dayandığı
  kaydın birkaç saniye sonrasını alır. Hesap bağlıyken aktarma senkrondan sonra
  yapılır. Eski sürümün bozduğu kayıtlar (veride `aktarmaKurali` yok) sağlam
  cihazdan onarılır. Test: `test/eski_cihaz_test.dart`.

- 26 Aralık 2026: "Kayan görevler" ekranı (`/kayan-gorevler`, Ana sayfadaki
  görev listesinden açılır): önceki günlerden bugüne taşınan görevler ilk
  günlerine göre listelenir; yapılanlar eski gününe konur, istenmeyenler silinir,
  "Geri al" vardır. Hangi görevin yapıldığı/silindiği bilgisi ezildiği için
  seçimi kullanıcı yapar.

- 26 Aralık 2026: Cihazlar arası anlık eşitleme. Değişiklik 1 saniye içinde
  gönderilir; aynı hesabın açık cihazlarına Supabase Realtime yayınıyla
  (`hesap-<kullanıcı>` kanalı) sadece "değişiklik var" haberi gider, onlar
  normal senkronla alır. Yayında kişisel veri yoktur. Bağlantı uygulama
  öndeyken açıktır; kurulamazsa 20 saniyede bir bakılır. Hiçbir şey gitmediyse
  haber verilmez (hatada cihazlar birbirini uyandırmasın). Ayarlar gönderilmeden
  önce diğer cihazdaki yeni ayarlarla birleştirilir. Aynı saniyede yapılan iki
  değişiklik artık kaybolmaz. Şema değişmedi. Gerçek Supabase'de denenmedi.
  Test: `test/canli_senkron_test.dart`.
