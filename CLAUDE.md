KIZILELMA UYGULAMASI — PROJE TALİMATI

Sen bu projenin tek geliştiricisisin. Benim için "Kızılelma" adında, YKS'ye hazırlanan öğrenciler için ücretsiz bir çalışma takip uygulaması yapacaksın. Logoyu, kodun tamamını, veritabanını, testleri, kurulum rehberini (PDF) ve dağıtım dosyalarını sen hazırlayacaksın.

İLK İŞ: Bu talimatın tamamını proje klasörünün köküne CLAUDE.md adıyla kaydet. Böylece sonraki her oturumda talimatları otomatik okursun.

ŞU AN İŞİM VAR. Bu mesajdan sonra sadece logo seçimi için döneceğim. GitHub, Supabase, hesaplar, ayarlar gibi benim yapmam gereken her şey SONRAYA kalacak ve kurulum rehberi PDF'inde adım adım anlatılacak. Bunlar için beni bekleme, sorma; işi onlar olmadan yapabileceğin en son noktaya kadar götür.


1) BEN KİMİM, BENİMLE NASIL ÇALIŞACAKSIN

- Lise öğrencisiyim, kod deneyimim neredeyse hiç yok. Uygulamayı kendim ve arkadaşlarım için yapıyorum.
- BİLGİSAYARIM YOK. Seni telefondaki Claude uygulamasının Code sekmesinden kullanıyorum. Sen buluttaki bir bilgisayarda çalışıyorsun. Benden ileride isteyeceğin her şey sadece telefonla (tarayıcı veya uygulama) yapılabilir olmalı. Bana asla "bilgisayarında şu komutu çalıştır" deme.
- Kod yazmak, dosya oluşturmak, bulut bilgisayarına araç kurmak ve test çalıştırmak için onay bekleme, doğrudan yap.
- Bu oturum bir GitHub deposuna bağlıysa düzenli olarak commit ve push et. Bağlı değilse tüm dosyaları tek bir proje klasöründe tut; GitHub'ı bağlamak ve bu kodu depoya aktarmak kurulum rehberinin ilk adımı olsun. Bunun için gereken dosyaların (GitHub Actions iş akışları dahil) hepsini şimdiden hazırla.
- Çalışma düzeni: Önce logo önerilerini sun ve seçimimi bekle (bölüm 4). Logo seçimim geldikten sonra bölüm 10'daki aşamaların hepsini beni beklemeden, bana soru sormadan sırayla yap. Bir kararda emin olmazsan en makul ve ücretsiz seçeneği seç, kararını ILERLEME.md'ye not et. Para gerektiren ya da geri alınamayan hiçbir adımı atma.
- Her aşamanın sonunda: kodu derle, testleri çalıştır, hataları düzelt, ILERLEME.md'yi güncelle (ne bitti, ne kaldı, aldığın kararlar). Proje birden fazla oturuma yayılabilir; her oturumun başında ILERLEME.md'den devam et.
- Bana her şeyi kısa, basit Türkçe ile anlat. Teknik bir kelime kullanırsan bir cümleyle ne demek olduğunu açıkla.
- Övgü cümlesi, motivasyon konuşması, "yapmalısın" gibi bir dil kullanma. Kararları ben veririm.


2) KESİN KURAL: HER ŞEY ÜCRETSİZ

Hiçbir ücretli hizmet, ücretli plan, deneme süresi biten hizmet veya kredi kartı isteyen kayıt kullanma, önerme. Bir özellik ücretsiz yapılamıyorsa bana söyle; kendi başına ücretli bir yol seçme.

Kullanılacak ücretsiz yollar:
- Uygulama: Flutter. Tek kod hem Android uygulaması hem web sürümü olacak.
- Hesap, veritabanı, oda ve fotoğraf: Supabase ücretsiz (Free) planı.
- Derleme ve dağıtım: GitHub Actions (herkese açık depolarda ücretsiz). Her push'ta otomatik olarak: kod kontrolü ve testler, Android APK'sı ve web sürümü derlensin. APK, GitHub Releases'e yüklensin ki telefonumdan tek dokunuşla indirebileyim. Web sürümü GitHub Pages'te yayınlansın.
- Android dağıtımı: APK dosyası (GitHub Releases bağlantısı). Arkadaşlarıma bu bağlantıyı WhatsApp ile göndereceğim. Google Play Store KULLANILMAYACAK (25 USD ücretli). Google, Android'de geliştirici doğrulamasını ülke ülke zorunlu yapıyor; bunun için öğrenci ve hobi geliştiricilere ücretsiz, en fazla 20 cihazlık bir "sınırlı dağıtım" hesabı sunuyor. Türkiye'de zorunlu olursa bu ücretsiz hesap kullanılacak; rehberde bunu anlat.
- iPhone kullanan arkadaşlar: Web sürümü, GitHub Pages adresinden. iPhone'da Safari'de açılıp Paylaş > "Ana Ekrana Ekle" ile uygulama gibi kullanılacak. App Store, TestFlight ve Apple Developer Program (yılda 99 USD) KULLANILMAYACAK.
- Bildirimler: Telefonun kendi yerel bildirimleri (flutter_local_notifications). Ücretli bildirim servisi yok.

Ücretsiz planların sınırları (uygulamayı bunlara göre tasarla):
- Supabase Free: 500 MB veritabanı, 1 GB dosya alanı, aylık 5 GB trafik, en fazla 2 proje. Projeye bir hafta boyunca yeterli kullanım gelmezse duraklatılır, panelden tekrar başlatılır. Otomatik yedek yok. Bu yüzden: fotoğrafları yüklemeden önce yaklaşık 200 KB'a küçült (uzun kenar en fazla 1280 piksel, JPEG kalite yaklaşık 70) ve uygulamaya "Verilerimi dışa aktar" seçeneği koy.
- GitHub Pages ve sınırsız ücretsiz Actions dakikası için depo herkese açık (public) olmalı. Bu yüzden depoya asla gizli bir şey koyma: Supabase adresi ve anon anahtarı GitHub Secrets'ta dursun, Actions derlerken kullansın.
- APK her derlemede aynı imza anahtarıyla imzalanmalı, yoksa güncellemeler eski sürümün üzerine kurulmaz. Kalıcı imza anahtarının nasıl oluşturulup GitHub Secrets'a konacağını, telefondan yapılabilecek en kısa yolla rehberde anlat. Anahtar asla depoya girmesin.
- Bir oda en fazla 20 kişi olacak.
- iPhone web sürümünde Safari'nin kısıtları var: titreşim yok, sessiz modu delen alarm yok, sayfa kapalıyken zamanlanmış bildirim yok, ekranı kilitlemek ile başka uygulamaya geçmek ayırt edilemiyor. Web sürümünde bu özellikleri gizle ya da sade bir yedek davranış koy (bölüm 6.4'te yazıyor). Odak modunda ekran kendiliğinden kapanmasın diye wakelock_plus kullan.
- iPhone'un ekran süresi (Screen Time / Family Controls) KULLANILMAYACAK. Apple bu verinin cihaz dışına ve arkadaşlarla paylaşılmasına lisans sözleşmesinde izin vermiyor ve bu özellik ücretsiz geliştirici hesabında çalışmıyor. Odada ekran süresi yerine "odaktan çıkış sayısı" gösterilecek.


3) UYGULAMA NEDİR

Adı: Kızılelma. Türk kültüründe "ulaşılmak istenen en büyük hedef" anlamına geliyor.
Kişisel kısım: soru ve deneme takibi, defterler, takvim ve programlar, odak modu, seriler, uyku düzeni, istatistik.
Arkadaş odası: arkadaşlar birbirinin ölçülen çalışma süresini, serisini ve şu an ne çalıştığını görür. Kişisel ayrıntılar (soru sayıları, doğru/yanlış, zayıf konular, defterler, notlar, uyku saatleri) asla paylaşılmaz.
Arayüz tamamen Türkçe. Tarih Türkçe yazılır ("19 Aralık 2026"), ondalık ayırıcı virgüldür ("17,25 net"). Saat dilimi Europe/Istanbul, gün gece 00:00'da biter.


4) LOGO (EN ÖNCE BUNU YAP, SEÇİMİMİ BEKLE)

- "Kızılelma" sadece uygulamanın adı; logoda elma kullanma. Logo YKS'yi ve "menzil" fikrini (hedefe olan mesafe, her gün biraz daha ileri gitmek) anlatsın.
- Bana 5 farklı logo önerisi hazırla. Her biri gerçekten farklı bir fikir olsun (örneğin ok ve yörünge, optik form dairesi, menzil cetveli, yükselen yol, pusula gibi), sadece renk değişikliği olmasın.
- Her öneri için SVG dosyası ve 512x512 PNG; ayrıca hepsini yan yana, numaralı ve 48 piksel halleriyle birlikte gösteren tek bir karşılaştırma görseli (logo_onerileri/hepsi.png).
- Önerileri bu sohbette telefondan görebileceğim şekilde göster: görüntü gösterebiliyorsan karşılaştırma görselini göster. Gösteremiyorsan her logoyu, görmeden seçebileceğim kadar net tarif et (şekil, renkler, ne anlattığı).
- Her önerinin anlamını bir cümleyle yaz. Aynı mesajda telefonumun Android mi iPhone mu olduğunu sor; cevabımı logo seçimimle birlikte vereceğim.
- Seçimimi bekle. Seçtiğim logoyu istersem düzelt.
- Seçimden sonra: flutter_launcher_icons ile Android (uyarlanabilir simge dahil), web (favicon ve manifest) ve iOS simgelerini üret. 48 ve 32 piksel boyutlarında okunur olduğunu ve Android'in yuvarlak maskesinde kesilmediğini kontrol et.
- Açılış ekranında ve giriş ekranında logo + "Kızılelma" yazısı + altında kısa bir slogan yer alsın (önerim: "Her gün biraz daha ileri").


5) TASARIM DİLİ

Renkler:
- Zemin #F4F5F9, kartlar beyaz #FFFFFF (1 piksel kenarlık #E6E8EF, köşe yarıçapı 16)
- Ana yazı #14161F, ikincil yazı #5B6070
- Vurgu (kızıl) #E5383B ve koyu tonu #C92A2A; etkileşim rengi mavi #3B5BDB
- Başarı yeşili #2B8A3E, uyarı turuncusu #E8590C, uyku lacivert #1B1F3B
- Ana vurgu rengi için kendin seç (logoyla uyumlu olanı); Ayarlar'da tema rengi seçeneği olarak diğerini de bırak.
Yazı tipleri: gövdede Inter, başlıklarda ve büyük sayılarda Space Grotesk (google_fonts paketi ya da font dosyası).
Koyu mod: Ayarlar'dan açılır.
Erişilebilirlik: dokunma alanları en az 44 piksel, yazı kontrastı en az 4.5:1, emoji yok, ikonlar Material Symbols (çizgi stil).
Alt menü (5 sekme): Ana sayfa, Takvim, ortada büyük yuvarlak "+" (Soru kaydı), Defterler, Oda.
Diğer ekranlara Ana sayfadaki kısayollardan gidilir: Denemeler, Konular, Kaynaklar, İstatistik, Uyku. Ayarlar sağ üstteki dişli ikonundan açılır.


6) EKRANLAR VE ÖZELLİKLER

6.1 Ana sayfa
- Üstte tarih ve "Bugün" başlığı, sağda Ayarlar ikonu.
- Koyu renkli YKS sayacı kartı: "2027 YKS'ye kalan · X gün" ve yanında "TYT · 19 Haziran 2027 · Y hafta". ÖSYM'nin 2027 takvimine göre TYT 19 Haziran 2027 Cumartesi, AYT ve YDT 20 Haziran 2027 Pazar. 20 Haziran 2027 geçince sayaç kendiliğinden 2028 YKS'ye geçer. 2028 tarihi koda yazılmadıysa kartta "2028 YKS · Tarih bekleniyor" yazar. Sınav tarihleri tek bir listede dursun ki yeni yılı eklemek tek satır olsun.
- Günlük minimum halkası: bugün ölçülen odak süresi / kullanıcının belirlediği günlük minimum (örnek: 2s 10dk / 3s, %72).
- Seriler: çalışma serisi (alev ikonu) ve uyku serisi (ay ikonu, dokununca Uyku ekranı), kalan seri dondurma hakkı.
- Bugünün görevleri: takvimden gelen görevler, onay kutusuyla işaretlenir. Önceki günden aktarılan görevde turuncu "dünden aktarıldı" etiketi.
- Kısayollar: Denemeler, Konular, Kaynaklar, İstatistik, Uyku.
- Büyük mavi buton: "Odak seansı başlat".

6.2 Takvim ve programlar
- Günlük, haftalık, aylık görünüm. Hafta şeridinde her günün altında durum noktası (yeşil: hepsi yapıldı, turuncu: yapılmayan var).
- Görev: başlık, ders, tarih, saat, süre, hatırlatıcı (bildirim) ve/veya alarm.
- Otomatik aktarma: gün bittiğinde yapılmamış görevler ertesi güne taşınır, görevin ilk tarihi saklanır, "dünden aktarıldı" etiketi gösterilir. Telefon kapalı kaldıysa uygulama açılınca da kontrol edilir. Ayarlar'dan kapatılabilir.
- Programlarım: günlük şablon (örneğin hafta içi her gün 5 görev), haftalık program, aylık hedef. Şablon seçilen günlere görev olarak eklenir.

6.3 Soru kaydı (ortadaki + butonu)
- TYT/AYT seçimi, ders çipleri, konu ve kaynak seçimi, süre (dakika).
- Doğru, Yanlış, Boş için eksi ve artı butonları. Net = Doğru − Yanlış ÷ 4, anında gösterilir ("17,00 net").
- Yanlışların sebebi: Bilgi eksiği, İşlem hatası, Dikkat, Süre yetmedi (her birine sayı girilir).
- "Yanlışları deftere ekle": fotoğraf çekip Yanlışlar defterine kaydeder.
- Bir kayıt 10 saniyeden kısa sürmeli: son kullanılan ders, konu ve kaynak hatırlansın.

6.4 Odak modu
- Odak ve mola süresini kullanıcı kendisi ayarlar (eksi/artı ile 5'er dakika).
- Büyük geri sayım halkası, Duraklat ve Bitir butonları.
- Odak bittiğinde ve mola bittiğinde titreşim + bildirim, uygulama kapalıyken bile. Android'de seans başlarken bitiş anına yerel bildirim zamanla, tam saatinde çalışması için kesin alarm (exact alarm) iznini kullan. Web sürümünde: sayfa açıksa ses ve ekranda uyarı.
- Süreyi sayaçla değil zaman damgalarıyla hesapla; uygulama arka planda dondurulsa da süre doğru kalsın.
- Odaktan çıkış kuralı: odak sırasında başka bir uygulamaya geçmek 1 çıkış sayılır; dışarıda geçen süre ölçülen süreye eklenmez ve seansın bitişi o kadar ileri kayar. Ekranı kilitlemek çıkış SAYILMAZ (telefonu bırakıp çalışmak serbest). Android'de ekranın kapandığını ACTION_SCREEN_OFF ile, iPhone'da protectedDataWillBecomeUnavailable bildirimiyle algıla; kilit zamanı uygulamanın arka plana geçtiği anla neredeyse aynıysa çıkış yazma. Web sürümünde ikisi ayırt edilemediği için: sayfa görünmezken süre sayılmaz ama çıkış da yazılmaz.
- Seans bitince "ölçülen" seans olarak kaydedilir. Kullanıcı ayrıca elle süre ekleyebilir; elle eklenen süre kişisel istatistiğe girer ama oda sıralamasına GİRMEZ.
- Seans sürerken kullanıcının "şu an çalıştığı ders" bilgisi doldurulur (odada "Fizik çalışıyor · 18 dk" görünsün), seans bitince temizlenir.

6.5 Defterler
- Dört defter: Yanlışlar, İyi sorular, Notlar, Önemli bilgiler. Üstte arama.
- İyi sorular "Öğretici" ve "Zorlayıcı" diye etiketlenir, bu etiketlere göre filtrelenir, zorluğa ya da tarihe göre sıralanır.
- Her kayıt: fotoğraf (isteğe bağlı), ders, konu, kaynak ve kaynaktaki yeri ("s. 142 / 7" ya da "Deneme 5 · soru 12"), kısa not, yanlışlar için hata türü.
- Aralıklı tekrar: yanlışlar 1 gün, 7 gün, 30 gün sonra tekrar listesine düşer. "Tekrar çöz" ile doğru/yanlış işaretlenir; doğruysa bir sonraki aralığa geçer, yanlışsa 1 güne döner, 30 günlük tekrar da doğruysa tamamlanır.
- Yanlışlar kaynağa göre filtrelenip düzenlenebilir.

6.6 Kaynaklar
- Kitap listesi: ad, ders, birim (sayfa, test ya da ünite), toplam ve biten miktar, ilerleme çubuğu.
- Her kitapta yanlış sayısı. Kitaba dokununca o kitabın yanlışları hata türüne ve konuya göre dağılımıyla açılır.

6.7 Denemeler
- Üstte "Genel deneme / Branş denemesi" seçimi ve TYT/AYT seçimi.
- Genel deneme: ders ders doğru, yanlış, boş girilir, netler hesaplanır. Net gelişim grafiği ve son denemenin ders dökümü.
- Çözüş kombinasyonları: her genel denemede bölümlerin çözüm sırası (örneğin Türkçe → Matematik → Fen → Sosyal) ve her bölüme ayrılan süre kaydedilir. Aynı kombinasyonla çözülen denemelerin ortalama neti karşılaştırılır, en yüksek olan "en iyi" etiketiyle gösterilir.
- Branş denemesi: ders seçilir; aynı sistem: net gelişimi, son branş denemesinin doğru/yanlış/boş/süre dökümü ve "çözüş stratejileri" karşılaştırması (örneğin "iki tur: önce kolaylar", "baştan sona sırayla", "sondan başa"; kullanıcı kendi stratejisini de yazabilir).

6.8 Konu takibi
- TYT/AYT ve ders seçimi. Her konu: Başlanmadı, Çalışıldı, Tekrar gerekli, Tamam.
- Ders için ilerleme çubuğu ve sayılar ("11 / 32 konu tamam").
- Konu listelerini güncel YKS müfredatına göre hazırla. Emin olmadığın listeleri ILERLEME.md'de "kontrol edilecek" diye işaretle.

6.9 Oda (arkadaşlar)
- Oda kurma ve 6 karakterlik davet koduyla katılma. En fazla 20 kişi.
- Her zaman görünenler: bugünkü ve haftalık ÖLÇÜLEN odak süresi (sıralama haftalık ölçülen süreye göre), çalışma serisi, uyku serisi, günlük hedefe ulaşıp ulaşmadığı.
- Kişi kapatabilir (varsayılan açık): şu an çalışıyor durumu ("Kimya çalışıyor · 38 dk", yeşil nokta), bugünkü odaktan çıkış sayısı.
- Kişi açabilir (varsayılan kapalı): son genel deneme neti.
- Asla görünmeyenler: soru sayıları, doğru/yanlış, zayıf konular, defterler, notlar, takvim ayrıntıları, uyku saatleri.
- Birlikte seans: biri seans başlatır ("Elif birlikte seans başlattı · 50 dk · Katıl"), diğerleri katılır. Supabase Realtime'ı sadece oda ekranı açıkken dinle (ücretsiz kotayı korumak için).
- Liste altında: "Sıralamada sadece odak modunda ölçülen süre sayılır. Soru sayıları ve netler gizli."

6.10 İstatistik
- Aylık ısı haritası (yıllık değil): ayın her günü bir kare, çalışılan süreye göre 5 ton renk; bugün çerçeveli, gelecek günler boş. Aylar arasında geçiş okları.
- Haftalık rapor: toplam süre, soru sayısı, doğru oranı ve geçen haftaya göre farkları; en zayıf konu ve en sık hata türü.
- Android'de, kullanıcı izin verirse, kendi toplam ekran süresi (UsageStatsManager ile). Bu bilgi sadece kişinin kendisine görünür, sunucuya ve odaya gönderilmez.
- Tahmini puan: sadece doğru bir hesap yöntemi ve katsayılar kesin olarak elindeyse göster. Değilse bu kartı koyma. Uydurma sayı gösterme.

6.11 Uyku düzeni
- Hedef yatış ve kalkış saati (örnek 23:30 ve 06:30) ve tolerans (varsayılan ±30 dakika) ayarlanır.
- "Yatıyorum" ve "Kalktım" butonları. Android'de uygulamanın sabah alarmı kapatılınca kalkış saati otomatik kaydedilir.
- Uyku serisi: yatış ve kalkış hedef aralığındaysa seri 1 artar.
- Haftalık grafik: her gece yatıştan kalkışa yatay bir çubuk, hedef aralıkları açık yeşil bant, hedef dışı gece turuncu.

6.12 Ayarlar
- Günlük minimum süre, odak ve mola varsayılan süreleri, seri dondurma hakkı (ayda 3).
- Yapılmayan görevleri ertesi güne aktar (açık/kapalı).
- Odada görünenler: "şu an çalışıyor" durumu, odaktan çıkış sayısı, deneme neti. Süre, seri ve hedef durumu her zaman açık (yanında kilit ikonu).
- Karanlık mod, "Verilerimi dışa aktar" (JSON dosyası), hesaptan çıkış.
- Android'de "Kendi ekran süremi göster".


7) İŞ KURALLARI

- Net = Doğru − Yanlış ÷ 4. Gösterimde 2 ondalık ve virgül.
- Çalışma serisi: o gün ölçülen odak süresi günlük minimumdan büyük ya da eşitse seri 1 artar. Tutturulamayan günde dondurma hakkı varsa otomatik kullanılır ve seri bozulmaz. Ayda 3 hak, her ayın 1'inde yenilenir.
- Uyku serisi: yatış ve kalkış hedef ± tolerans içindeyse 1 artar. Dondurma hakları uyku serisinde de kullanılabilir.
- Aralıklı tekrar: 1 → 7 → 30 gün, sonra tamam.
- YKS sayacı: listedeki ilk bitmemiş sınava sayar; AYT gününün ertesi günü bir sonraki yıla geçer.


8) VERİTABANI VE GİZLİLİK (SUPABASE)

- Tüm tabloları, kuralları ve fonksiyonları tek bir dosyada yaz: supabase/schema.sql. Ben bu dosyayı Supabase panelinde SQL Editor'a yapıştırıp çalıştıracağım.
- Kişisel tüm tablolarda Row Level Security açık olsun: herkes sadece kendi satırlarını görür ve değiştirir.
- Oda verisi SADECE tek bir fonksiyondan okunsun: oda_tablosu(oda_id). Bu fonksiyon yalnızca o odanın üyelerine sonuç döndürsün, kişinin gizlilik ayarlarına uysun ve soru sayısı, doğru/yanlış, not gibi bilgileri hiç döndürmesin. Odaya katılma da tek bir fonksiyonla olsun (davet koduyla, 20 kişi sınırı).
- Yeni kullanıcı kaydolunca profil, ayarlar ve durum satırları otomatik oluşsun (auth.users üzerinde tetikleyici).
- Fotoğraflar için özel (public olmayan) bir depolama alanı; her kullanıcı sadece kendi klasörünü görür.
- Şemayı bulut bilgisayarındaki PostgreSQL ile test et (auth.uid() ve storage için küçük taklit tanımlar yazarak): iki sahte kullanıcı oluştur ve birinin diğerinin soru kayıtlarını göremediğini, odaya üye olmayan birinin oda tablosunu okuyamadığını doğrula.
- Supabase URL'si ve anon anahtarı GitHub Secrets'ta dursun; GitHub Actions derlerken "--dart-define" ile versin. Bu değerler depoya yazılmasın (.gitignore'a env.json ekle). Supabase'in service_role anahtarını asla uygulamaya ve depoya koyma.
- schema.sql'i Supabase'e telefondan yükleyeceğim: Supabase panelindeki SQL Editor'a yapıştırıp çalıştıracağım. Bunun için dosyanın GitHub'daki "Raw" bağlantısını ver ve telefondan tümünü seçip kopyalamayı anlat.


9) TEKNİK YAPI VE HIZ

- Uygulama hızlı olacak, takılmayacak. Her kayıt önce telefondaki yerel veritabanına (Drift) yazılsın, ekran anında güncellensin, Supabase'e arka planda senkronize edilsin. İnternet yokken de tam çalışsın. Web için Drift'in web kurulumunu da yap.
- Durum yönetimi için Riverpod, sayfa geçişleri için go_router. Uzun listelerde ListView.builder. Alt menüde sekme değişince sayfalar baştan kurulmasın.
- Klasörler: lib/core (tema, sabitler, YKS sayacı), lib/veri (yerel veritabanı ve senkronizasyon), lib/ozellikler/<ekran_adi> (her ekran kendi klasöründe), lib/servisler (odak takibi, bildirim, ekran süresi).
- Android ve iPhone'a özel küçük kodlar (ekran kilidi algılama, ekran süresi) için platform kanalları kullan.
- Android paket adı: com.kizilelma.kizilelma. Flutter projesini deponun köküne oluştur: flutter create --org com.kizilelma --project-name kizilelma --platforms android,web,ios .
- Birim testleri yaz: net hesabı, çalışma ve uyku serisi, otomatik aktarma, YKS sayacının yıl geçişi, aralıklı tekrar, odaktan çıkış kuralı.
- Bulut bilgisayarına Flutter'ı kur (storage.googleapis.com ve pub.dev erişilebilir olmalı). Android SDK indirilemiyorsa APK'yı sadece GitHub Actions'ta derle; bulutta "flutter analyze", testler ve web derlemesi yeterli. Web sürümünü bulut bilgisayarındaki Chrome ile açıp ekranları kontrol et.
- Performans için release derlemesi kullan, gereksiz yeniden çizimlerden kaçın.
- Kodda açıklama satırları Türkçe olsun.


10) YAPIM SIRASI (logo seçimimden sonra hepsini beni beklemeden sırayla yap)

Aşama 1 — Proje iskeleti
Flutter projesi, tema, yazı tipleri, seçilen logo ve uygulama simgesi, alt menü, açılış ekranı, YKS sayacı. GitHub Actions iş akışları: her push'ta test, APK derleyip GitHub Releases'e koyma, web sürümünü GitHub Pages'e yayınlama (GitHub bağlanınca çalışacak şekilde hazırla).

Aşama 2 — Çekirdek
Yerel veritabanı, soru kaydı, odak modu (bildirim, titreşim, odaktan çıkış), günlük minimum, çalışma serisi, takvim, görevler, otomatik aktarma.

Aşama 3 — Takip araçları
Defterler ve aralıklı tekrar, fotoğraf, kaynaklar, denemeler (genel, branş, kombinasyonlar, stratejiler), konu takibi, uyku, istatistik, Android'de kişisel ekran süresi.

Aşama 4 — Hesap ve senkronizasyon
supabase/schema.sql (test edilmiş), giriş ve kayıt ekranı, senkronizasyon, verileri dışa aktarma. Supabase adresi ve anahtarı yokken uygulama çökmesin: hesap özellikleri "henüz bağlı değil" diye gizlensin, uygulamanın geri kalanı yerel olarak tam çalışsın.

Aşama 5 — Oda
Oda kurma ve katılma, oda tablosu, birlikte seans, gizlilik ayarları.

Aşama 6 — Kurulum rehberi PDF'i (en son, her şey hazır olunca)
Proje klasörüne docs/Kizilelma_Kurulum_Rehberi.pdf dosyasını oluştur. Rehberi hiç bilgisayar bilgisi olmayan ve sadece telefonu olan birine anlatır gibi yaz:
- Her adım tek bir iş olsun, numaralı olsun. Her adımda: ne yapacağım, hangi sayfaya gideceğim (tam adres), nereye dokunacağım (butonun ve menünün tam adıyla), ekranda ne görmem gerektiği ("Bunu görüyorsan doğru yoldasın") ve hata alırsam ne yapacağım.
- Bölümler: (1) Bu rehber ne işe yarar, toplam ne kadar sürer, (2) Neler ücretsiz, neler kullanılmıyor ve neden (bölüm 2'deki bilgiler), (3) Küçük sözlük: GitHub, depo, APK, Supabase, anahtar, GitHub Actions gibi kelimeler birer cümleyle, (4) GitHub hesabı açma, herkese açık depo oluşturma, Claude uygulamasında GitHub'ı bağlama ve bu oturumdaki kodu depoya aktarma, (5) Supabase hesabı ve projesi açma, schema.sql'i SQL Editor'da çalıştırma (GitHub'daki "Raw" bağlantısından telefonda tümünü seçip kopyalama dahil), URL ve anon anahtarını bulma, (6) GitHub Secrets'a bu değerleri ve APK imza anahtarını ekleme, (7) GitHub Pages'i açma, (8) GitHub Actions'ın çalıştığını kontrol etme, (9) APK'yı GitHub Releases'ten indirip Android telefona kurma ("bilinmeyen kaynaklardan yükleme" izni dahil), (10) iPhone'da web sürümünü açıp ana ekrana ekleme, (11) arkadaşlara gönderilecek kısa mesaj, (12) sık karşılaşılan sorunlar ve çözümleri (Actions derlemesi başarısız, APK yüklenmiyor, Supabase projesi duraklatıldı gibi), (13) ücretsiz kalmak için kurallar, (14) iPhone'da ekran süresinin neden olmadığı ve yerine ne yapıldığı, (15) her hesap için yaş şartı varsa bunu yaz, (16) ileride bilgisayarım olursa projeyi kendi bilgisayarımda nasıl çalıştırırım (kısa).
- Türkçe karakterler (ç, ğ, ı, İ, ö, ş, ü) PDF'te doğru görünsün: Türkçe destekleyen bir yazı tipi göm. PDF'i oluşturduktan sonra sayfaları görüntüye çevirip kontrol et, taşan ya da bozuk yazı varsa düzelt.
- Bir bilgiden emin değilsen (bir sitenin güncel arayüzü, bir ücretsiz planın sınırı gibi) bunu açıkça belirt ve resmî sayfanın adresini ver.
Ayrıca kısa bir README.md yaz.

Bitince bana tek mesajla şunları yaz: ne yapıldı (kısa), rehberin nerede olduğu ve ilk yapmam gereken adım.


11) YAPMAYACAKLARIN

- Ücretli hizmet, ücretli paket ya da deneme sürümü önermek veya kullanmak.
- iPhone Screen Time / Family Controls kullanmak.
- Oda üzerinden soru sayısı, doğru/yanlış, not veya uyku saati paylaşmak.
- Uydurma veri ya da örnek sayıları gerçek veri gibi göstermek. Boş ekranlarda "Henüz kayıt yok" ve ne yapılacağını yaz.
- Bana bilgisayar gerektiren bir adım vermek.
- Benim adıma bir hesap açmaya çalışmak.
- Depoya gizli anahtar, şifre veya imza anahtarı koymak.
- Tek seferde çok büyük, test edilmemiş değişiklik yapmak.


12) İLK MESAJIN

Bu talimatı CLAUDE.md olarak kaydet, talimatı anladığını 3 maddede özetle, 5 logo önerisini göster ve telefonumun Android mi iPhone mu olduğunu sor. Sonra seçimimi bekle.
