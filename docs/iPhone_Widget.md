# iPhone'da YKS sayacı widget'ı (ücretsiz)

Kızılelma'nın iPhone sürümü bir web uygulaması (Safari > Paylaş > "Ana Ekrana Ekle"). Apple, web uygulamalarına widget izni vermiyor. Bu yüzden widget, App Store'daki ücretsiz **Scriptable** uygulamasıyla yapılıyor. Scriptable, küçük kod parçalarıyla (script) widget yapmaya yarayan bir uygulama.

Widget YKS'ye kalan günü, haftayı ve TYT / AYT / YDT tarihlerini gösterir. Sınav tarihleri uygulamanın kendi listesinden okunur: uygulamada tarih güncellenince widget da kendiliğinden güncellenir. İnternet yokken son okunan tarihlerle çalışır.

Widget, uygulamadaki kişisel bilgileri (odak süresi, seri) göstermez; sadece tarihten hesaplanan sayacı gösterir.

Süre: yaklaşık 3 dakika. Bilgisayar gerekmez.

## Adımlar

1. **Scriptable'ı indir.** App Store'da "Scriptable" diye ara (geliştirici: Simon B. Støvring, simgesi siyah zemin üzerinde beyaz kod işareti). "Al" ve ardından "Yükle"ye dokun. Ücretsizdir.
2. **Kodu kopyala.** Safari'de şu adresi aç:
   https://raw.githubusercontent.com/ebutlpdl-spec/kizilelma/main/scriptable/Kizilelma_Widget.js
   Sayfada düz yazı halinde kod görürsün. Bir kelimenin üzerine basılı tut, çıkan menüde **"Tümünü Seç"**, sonra **"Kopyala"**ya dokun.
3. **Scriptable'a yapıştır.** Scriptable'ı aç, sağ üstteki **"+"** işaretine dokun. Boş sayfaya bir kez dokun, **"Yapıştır"** de.
4. **Adını ver.** En üstteki "Untitled Script" yazısına dokun, adı **Kizilelma** yap. Sol üstteki **"Done"** (Bitti) ile çık.
   Denemek istersen listede script'e dokun: ekranda sayaç önizlemesi açılır. Bunu görüyorsan doğru yoldasın.
5. **Widget'ı ana ekrana ekle.** Ana ekranda boş bir yere basılı tut. Sol üstteki **"Düzenle"** > **"Widget Ekle"**ye dokun. Listeden **Scriptable**'ı seç, boyutu (küçük, orta ya da büyük) seç, **"Widget Ekle"**ye dokun.
6. **Widget'a script'i bağla.** Eklenen boş widget'a basılı tut > **"Widget'ı Düzenle"**. **Script** satırına dokun ve **Kizilelma**'yı seç. Dışarı dokun. Sayaç birkaç saniye içinde görünür.

Menü adları iOS sürümüne göre biraz farklı olabilir.

### Kilit ekranı (isteğe bağlı)
Kilit ekranına basılı tut > **"Özelleştir"** > **"Kilitli Ekran"**. Saatin altındaki widget alanına dokun, **Scriptable**'ı seç ve ekle. Eklediğin widget'a dokunup Script olarak **Kizilelma**'yı seç. Saatin üstündeki satıra da ("YKS'ye 182 gün") eklenebilir.

## Sorunlar
- **Widget "Select script in widget configurator" yazıyor:** 6. adım yapılmamış. Widget'a basılı tut > "Widget'ı Düzenle" > Script: Kizilelma.
- **Hata yazısı çıkıyor:** Kod eksik kopyalanmış olabilir. Scriptable'da script'i aç, her şeyi silip 2. ve 3. adımı tekrarla. İlk satır `// Kızılelma — YKS sayacı` ile başlamalı, son satır `Script.complete();` olmalı.
- **Sayı gece değişmedi:** iPhone widget'ları kendi zamanlamasıyla yeniler; birkaç dakika gecikebilir. Scriptable'ı bir kez açmak yenilemeyi hızlandırır.
- **Widget'a dokununca Kızılelma değil Scriptable açılıyor:** Bu normal. Apple, widget'tan ana ekrandaki web uygulamasını açmaya izin vermiyor.

## Kişisel widget'lar: hedef, görevler, takvim, uyku

Dört ek widget var. Hepsi Kızılelma hesabı ister (hesap sunucuya bağlıysa Ayarlar'da görünür) ve aynı widget kodunu kullanır.

- `scriptable/Kizilelma_Hedef.js`: bugünkü süre (ölçülen ve elle eklenen) / günlük hedef halkası, çalışma serisi, kalan dondurma hakkı.
- `scriptable/Kizilelma_Gorevler.js`: bugünün görevleri, kaçı yapıldı, "dünden aktarıldı" etiketi.
- `scriptable/Kizilelma_Takvim.js`: haftanın günleri (yeşil nokta: hepsi yapıldı, turuncu: yapılmayan var), sıradaki görev, bugün ve yarının görevleri.
- `scriptable/Kizilelma_Uyku.js`: yatış hedefi, uyku serisi, son gecelerin yatış-kalkış çubukları (yeşil: hedefte, turuncu: hedef dışı).

Hepsinin kilit ekranı sürümü (yuvarlak, dikdörtgen, satır) var. YKS sayacının arka planı Parameter kutusuna `mavi`, `kizil` ya da `siyah` yazarak değişir. Bu script'ler `araclar/scriptable/` altındaki parçalardan `python3 araclar/scriptable/uret.py` ile üretilir.

Kurulum (kısa): Kızılelma > Ayarlar > **iPhone widget'ı** > **Widget kodu oluştur ve kopyala**. Scriptable'a script'i yapıştır (YKS sayacındaki 2. ve 3. adımın aynısı). Widget'ı ekle > **Widget'ı Düzenle** > Script'i seç > **Parameter** kutusuna kodu yapıştır. Kod bir kez girilince telefon hatırlar. Resimli adımlar: `docs/Kizilelma_iPhone_Widgetlar.pdf`.

Gizlilik:
- Widget kodu hesaba özel rastgele bir anahtardır; sunucuda sadece özeti saklanır. Kod sızarsa Ayarlar'dan "Widget kodunu iptal et" ya da yenisini oluştur.
- Kodla sadece `widget_ozeti()`, `widget_takvim()` ve `widget_uyku()` çağrılabilir. Bunlar süreyi (ölçülen ve elle eklenen), hedefi, seriyi, dondurma hakkını, görevleri (başlık, ders, saat, süre, yapıldı mı) ve uyku saatlerini döndürür. Soru sayıları, doğru/yanlış, defterler, notlar, denemeler dönmez. Uyku saatleri sadece kişinin kendi widget'ına gider, odaya gitmez.
- Veri, uygulamanın sunucuya son gönderdiği kadar günceldir. Web uygulaması sadece açıkken gönderir. iPhone widget'ları 15-60 dakikada bir yenilenir.
- Sunucu tarafı için `supabase/schema.sql` dosyasını Supabase'de yeniden çalıştırmak gerekir (güvenle tekrar çalıştırılabilir).

## Neden başka yol yok?
- Gerçek bir iPhone widget'ı için uygulamanın App Store'da olması (yılda 99 USD) ya da Mac ve Xcode ile telefona yüklenmesi gerekir. AltStore / SideStore gibi yöntemler de en az bir kez bilgisayar ister ve 7 günde bir yenilenmelidir.
- İnternetteki "sertifikalı imzalama" servisleri güvenli değildir, sertifikaları sık sık iptal edilir. Kullanılmıyor.

## Android
Android'de bu gerekmez: Kızılelma APK'sının kendi ana ekran widget'ı var (ana ekrana basılı tut > Widget'lar > Kızılelma).
