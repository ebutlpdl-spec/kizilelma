# Kızılelma kurulum rehberinin içeriği (sade sürüm).
# Bu dosyadan HTML üretilir (olustur.py), HTML'den PDF (pdf.js).
# Her adım: başlık (ne yapacaksın), git (adres), dokun (ne yap), gor (doğru yoldasın), hata (olmazsa).
# Boş bırakılan alanlar gösterilmez. Cümleler kısa, her adım tek iş.

K = 'ebutlpdl-spec'  # deponun sahibi olan GitHub hesabı
WEB = f"https://{K}.github.io/kizilelma/"
APK = f"https://github.com/{K}/kizilelma/releases/latest/download/Kizilelma.apk"
SCRIPT = "https://raw.githubusercontent.com/ebutlpdl-spec/kizilelma/claude/jolly-faraday-kr2swb/scriptable/Kizilelma_Widget.js"  # widget_rehberi.py ile aynı olmalı

BOLUMLER = []


def bolum(no, baslik, giris="", adimlar=(), sonra="", bitti=False):
    BOLUMLER.append(dict(no=no, baslik=baslik, giris=giris, adimlar=list(adimlar), sonra=sonra, bitti=bitti))


def adim(baslik, git="", dokun="", gor="", hata=""):
    return dict(baslik=baslik, git=git, dokun=dokun, gor=gor, hata=hata)


# ------------------------------------------------------------------ 1
bolum(1, "Bu rehber ne işe yarar?", f"""
<p>Kızılelma'yı telefonlara kurmayı ve arkadaşlarınla paylaşmayı anlatır.</p>
<div class="not"><b>Kurulum bitti.</b> GitHub, Supabase ve derleme hazır (Bölüm 4–8).
Senin için önemli olanlar: <b>Bölüm 9</b> (Android), <b>Bölüm 10</b> (iPhone), <b>Bölüm 11</b> (arkadaşlara mesaj)
ve <b>Bölüm 12</b> (sorunlar). Bölüm 4–8 sadece her şeyi baştan kurman gerekirse lazım.</div>
<p><b>Süre:</b> telefona kurmak 5 dakika. Baştan kurulum 1,5–2 saat (yarısı bekleme).</p>
<p>GitHub ve Supabase'in buton adları İngilizce, rehberde de öyle yazıyor. Siteler zamanla değişebilir:
bir buton yerinde yoksa benzer adlısını ara.</p>
""")

# ------------------------------------------------------------------ 2
bolum(2, "Ne ücretsiz, ne kullanılmıyor?", """
<table>
<tr><th>Kullanılan</th><th>Ne işe yarar</th></tr>
<tr><td>GitHub (herkese açık depo)</td><td>Kod burada durur. Her değişiklikte uygulamayı kendisi derler, web sitesini ve APK'yı yayınlar.</td></tr>
<tr><td>Supabase Free</td><td>Hesaplar, telefonlar arası aktarma, oda, fotoğraflar. Kredi kartı istemez.</td></tr>
<tr><td>Telefonun kendi bildirimleri</td><td>Odak bitti, görev hatırlatma.</td></tr>
</table>
<p><b>Supabase Free sınırları:</b> 500 MB veri, 1 GB fotoğraf, ayda 5 GB trafik, en fazla 2 proje.
<b>Bir hafta</b> kimse kullanmazsa proje durur; panelden tek dokunuşla açılır (Bölüm 12). Otomatik yedek yok, bu yüzden
uygulamada <b>Ayarlar &gt; Verilerimi dışa aktar</b> var. Kesin rakamlar: <a href="https://supabase.com/pricing">supabase.com/pricing</a></p>
<p><b>Kullanılmayanlar:</b></p>
<ul>
<li><b>Google Play:</b> 25 USD. Yerine APK dosyası GitHub'dan indirilir.</li>
<li><b>App Store / Apple geliştirici hesabı:</b> yılda 99 USD. iPhone'da web sürümü "Ana Ekrana Ekle" ile kullanılır.</li>
<li><b>Ücretli bildirim servisleri:</b> gerek yok.</li>
<li><b>iPhone Ekran Süresi:</b> Bölüm 14.</li>
</ul>
<p><b>Android geliştirici doğrulaması:</b> Google bazı ülkelerde, uygulama yükleyebilmek için geliştiricinin doğrulanmasını
zorunlu yapıyor. Öğrenci ve hobi geliştiricilere ücretsiz bir <b>"sınırlı dağıtım"</b> hesabı var (20 cihaz; bazı kaynaklarda 50).
Türkiye'nin tarihi belli değil. Zorunlu olursa: Bölüm 9.4.
Güncel durum: <a href="https://developer.android.com/developer-verification">developer.android.com/developer-verification</a></p>
""")

# ------------------------------------------------------------------ 3
bolum(3, "Küçük sözlük", """
<dl>
<dt>GitHub</dt><dd>Kodların durduğu site.</dd>
<dt>Depo</dt><dd>GitHub'da projenin bütün dosyalarının durduğu klasör.</dd>
<dt>GitHub Actions</dt><dd>Kod her değiştiğinde uygulamayı kendiliğinden derleyen sistem.</dd>
<dt>Derleme</dt><dd>Kodun telefonda çalışan uygulamaya dönüşmesi.</dd>
<dt>GitHub Pages</dt><dd>Kızılelma'nın web sürümünün yayınlandığı yer.</dd>
<dt>GitHub Releases</dt><dd>APK dosyasının indirildiği yer.</dd>
<dt>APK</dt><dd>Android uygulamasının kurulum dosyası.</dd>
<dt>Supabase</dt><dd>Hesapları ve odaları tutan sunucu.</dd>
<dt>Anahtar</dt><dd>Uygulamanın Supabase'e bağlanmak için kullandığı uzun kimlik metni.</dd>
<dt>Secret</dt><dd>GitHub'da gizli saklanan değer. Kimse göremez, sadece derlemede kullanılır.</dd>
<dt>Widget</dt><dd>Ana ekranda duran, bilgi gösteren küçük kutu.</dd>
</dl>
""")

# ------------------------------------------------------------------ 4
bolum(4, "GitHub: hesap ve depo", """
<p>Bu adımlar bilgisayarın tarayıcısında yapılır.</p>
""", [
    adim("4.1 GitHub hesabı aç",
         git="https://github.com/signup",
         dokun="E-posta, şifre ve kullanıcı adı yaz. <b>Continue</b> ile ilerle. E-postana gelen kodu gir.",
         gor="Sağ üstte profil resmin.",
         hata="Kod gelmediyse Spam klasörüne bak."),
    adim("4.2 Herkese açık depo oluştur",
         git="https://github.com/new",
         dokun="<b>Repository name</b>: <code>kizilelma</code>. <b>Public</b> seç. Başka kutu işaretleme. <b>Create repository</b>.",
         gor=f"Adres çubuğunda <code>github.com/{K}/kizilelma</code>.",
         hata="Private seçtiysen: <b>Settings</b> &gt; en alttaki <b>Change visibility</b> &gt; <b>Make public</b>."),
    adim("4.3 Claude'a depoya erişim izni ver",
         git="https://github.com/apps/claude/installations/select_target",
         dokun="Hesabını seç. <b>Only select repositories</b> &gt; <b>kizilelma</b> &gt; <b>Install</b>. "
               "Sonra <a href=\"https://claude.ai/connect-github\">claude.ai/connect-github</a> sayfasında <b>Connect</b>.",
         gor="\"Installed\" yazısı.",
         hata="Hesabın listede yoksa GitHub'a giriş yap, sayfayı yenile."),
    adim("4.4 Claude'a kodu göndermesini söyle",
         dokun="Claude sohbetine yaz: <i>\"GitHub bağlandı, Kızılelma kodunu kizilelma deposuna gönder.\"</i>",
         gor="Depo sayfasında <code>lib</code>, <code>supabase</code>, <code>docs</code> klasörleri."),
], bitti=True)

# ------------------------------------------------------------------ 5
bolum(5, "Supabase: hesap ve veritabanı", "", [
    adim("5.1 Hesap aç",
         git="https://supabase.com/dashboard/sign-up",
         dokun="<b>Continue with GitHub</b>. İlk girişte organizasyon adı: <code>kizilelma</code>, <b>Type</b>: Personal, "
               "<b>Plan</b>: <b>Free - $0/month</b> &gt; <b>Create organization</b>.",
         gor="\"Create a new project\" sayfası.",
         hata="Kredi kartı isteyen sayfa görürsen durma, geri dön: yanlış plan seçilmiş."),
    adim("5.2 Proje oluştur",
         dokun="<b>Project name</b>: <code>kizilelma</code>. <b>Generate a password</b> (şifreyi not et). "
               "<b>Region</b>: <b>Central EU (Frankfurt)</b>. <b>Create new project</b>.",
         gor="1–2 dakika \"Setting up project\", sonra proje paneli."),
    adim("5.3 Veritabanını kur",
         git=f"https://github.com/{K}/kizilelma/blob/main/supabase/schema.sql",
         dokun="Kodun üstündeki <b>Copy raw file</b> (iki kâğıt simgesi) ile kopyala. Supabase'de soldan <b>SQL Editor</b> &gt; "
               "<b>New query</b> &gt; <b>Ctrl+V</b> ile yapıştır &gt; yeşil <b>Run</b>. Uyarı çıkarsa <b>Run this query</b>.",
         gor="<b>Success. No rows returned</b>.",
         hata="Kırmızı hata: dosya eksik kopyalanmış. Yazı alanını temizle, tekrar kopyala-yapıştır. İki kez çalıştırmak sorun değil."),
    adim("5.4 E-posta onayını kapat",
         git="Soldan <b>Authentication</b> &gt; <b>Sign In / Providers</b>.",
         dokun="<b>Confirm email</b> anahtarını kapat &gt; <b>Save</b>.",
         gor="Anahtar gri.",
         hata="Açık kalırsa da çalışır; sadece kayıttan sonra e-postadaki bağlantıya dokunmak gerekir."),
    adim("5.5 Web adresini tanıt",
         git="<b>Authentication</b> &gt; <b>URL Configuration</b>.",
         dokun=f"<b>Site URL</b> ve <b>Redirect URLs</b>: <code>{WEB}</code> &gt; <b>Save</b>.",
         gor="Adres kayıtlı görünür."),
    adim("5.6 Adresi ve anahtarı kopyala",
         git="Proje sayfasının üstündeki <b>Connect</b> ve <b>Project Settings</b> &gt; <b>API Keys</b>.",
         dokun="1) Adres: <code>https://xxxx.supabase.co</code>. 2) <b>Publishable key</b> (<code>sb_publishable_</code> ile başlar) "
               "ya da <b>anon public</b>. İkisini not uygulamasına yapıştır.",
         gor="İki uzun metin.",
         hata="<b>service_role</b> ya da <b>secret</b> yazan anahtarı asla kullanma, kimseye verme."),
], bitti=True)

# ------------------------------------------------------------------ 6
bolum(6, "GitHub Secrets: gizli değerler", f"""
<p class="adres-satir"><b>Git:</b> <a href="https://github.com/{K}/kizilelma/settings/secrets/actions">github.com/{K}/kizilelma/settings/secrets/actions</a></p>
<p>Her biri için: <b>New repository secret</b> &gt; <b>Name</b> (aynen, büyük harfle) &gt; <b>Secret</b> &gt; <b>Add secret</b>.</p>
<table>
<tr><th>Name</th><th>Secret</th></tr>
<tr><td><code>SUPABASE_URL</code></td><td>5.6'daki adres</td></tr>
<tr><td><code>SUPABASE_ANON_KEY</code></td><td>5.6'daki anahtar</td></tr>
<tr><td><code>IMZA_PAROLASI</code></td><td>Senin uydurduğun, en az 20 karakterlik parola. Kolay yol:
<a href="https://bitwarden.com/password-generator/">bitwarden.com/password-generator</a> (24 karakter, kopyala).</td></tr>
</table>
<div class="uyari"><b>İmza parolasını kaybetme.</b> Bir yere kaydet. Parola değişirse yeni APK eskisinin üzerine kurulmaz;
herkes uygulamayı silip yeniden kurmak zorunda kalır.</div>
""", bitti=True)

# ------------------------------------------------------------------ 7
bolum(7, "GitHub Pages: web sürümünü açma", "", [
    adim("7.1 Pages'i aç",
         git=f"https://github.com/{K}/kizilelma/settings/pages",
         dokun="<b>Source</b> menüsünden <b>GitHub Actions</b> seç.",
         gor="Sayfada \"GitHub Actions\" yazar.",
         hata="Pages menüsü yoksa depo herkese açık değil (4.2)."),
], bitti=True)

# ------------------------------------------------------------------ 8
bolum(8, "Derlemenin çalıştığını kontrol etme", """
<p>Claude depoya her kod gönderdiğinde derleme kendiliğinden başlar. Elle başlatmak için:</p>
""", [
    adim("8.1 Derlemeyi başlat ve bekle",
         git=f"https://github.com/{K}/kizilelma/actions",
         dokun="Soldan <b>Derle ve yayınla</b> &gt; <b>Run workflow</b> &gt; <b>Run workflow</b>. 15–20 dakika bekle.",
         gor="Üç işin yanında yeşil ✓: testler, web sürümü, Android APK.",
         hata="Kırmızı ✗ varsa işe dokun, kırmızı satırları kopyala, Claude'a gönder: <i>\"Actions başarısız, hata: ...\"</i>"),
    adim("8.2 Web sürümünü aç",
         git=WEB,
         gor="Kızılelma logosu, sonra Ana sayfa.",
         hata="404 görürsen birkaç dakika bekle, yenile."),
], bitti=True)

# ------------------------------------------------------------------ 9
bolum(9, "Android telefona kurma", "", [
    adim("9.1 APK'yı indir",
         git=APK,
         dokun="Bağlantıyı Chrome'da aç. Uyarı çıkarsa <b>Yine de indir</b>.",
         gor="Bildirimde \"Kizilelma.apk indirildi\".",
         hata="\"Not Found\" görürsen derleme bitmemiştir (8.1)."),
    adim("9.2 Kur",
         dokun="İndirilen dosyaya dokun. \"Bilinmeyen uygulama\" uyarısında <b>Ayarlar</b> &gt; <b>Bu kaynağa izin ver</b> &gt; geri dön &gt; "
               "<b>Yükle</b>. Play Protect uyarısında <b>Diğer ayrıntılar</b> &gt; <b>Yine de yükle</b>. "
               "Uygulama açılınca bildirim ve \"Alarmlar ve hatırlatıcılar\" iznine <b>İzin ver</b>.",
         gor="Ana ekranda Kızılelma simgesi.",
         hata="Menü adları markaya göre değişir. Ayarlar'da \"bilinmeyen uygulamaları yükle\" diye ara."),
    adim("9.3 Widget ekle (isteğe bağlı)",
         dokun="Ana ekranda boş yere basılı tut &gt; <b>Widget'lar</b> &gt; <b>Kızılelma</b> &gt; kutuyu basılı tutup ana ekrana sürükle.",
         gor="Lacivert kutuda bugünkü süre, hedef, seri ve YKS'ye kalan gün. Odak sırasında geri sayım.",
         hata="Kutu boşsa uygulamayı bir kez aç."),
    adim("9.4 Google doğrulaması zorunlu olursa",
         git="https://developer.android.com/developer-verification",
         dokun="Android Developer Console'da ücretsiz <b>sınırlı dağıtım</b> hesabını seç (25 USD'lik Play hesabını değil). "
               "Paket adı: <code>com.kizilelma.kizilelma</code>. SHA-256 parmak izi: Actions &gt; son çalışma &gt; Android APK özeti.",
         hata="Bu süreç henüz kesinleşmedi. Zamanı gelince Claude'dan güncel adımları iste."),
])

# ------------------------------------------------------------------ 10
bolum(10, "iPhone'a ekleme", "", [
    adim("10.1 Safari'de aç",
         git=WEB,
         dokun="Bağlantıyı <b>Safari</b> ile aç (Chrome değil).",
         gor="Kızılelma açılır."),
    adim("10.2 Ana ekrana ekle",
         dokun="Alttaki <b>Paylaş</b> simgesi (yukarı ok çıkan kare) &gt; aşağı kaydır &gt; <b>Ana Ekrana Ekle</b> &gt; <b>Ekle</b>.",
         gor="Ana ekranda Kızılelma simgesi. Adres çubuğu olmadan, uygulama gibi açılır.",
         hata="\"Ana Ekrana Ekle\" yoksa listenin altındaki <b>Eylemleri Düzenle</b>'den ekle."),
    adim("10.3 Widget ekle (isteğe bağlı, ücretsiz)",
         git=SCRIPT,
         dokun="1) App Store'dan ücretsiz <b>Scriptable</b>'ı indir.<br>"
               "2) Yukarıdaki bağlantıyı Safari'de aç. Yazıya basılı tut &gt; <b>Tümünü Seç</b> &gt; <b>Kopyala</b>.<br>"
               "3) Scriptable'da sağ üstte <b>+</b> &gt; boş sayfaya dokun &gt; <b>Yapıştır</b>. Başlığa dokunup adı <b>Kizilelma</b> yap &gt; <b>Done</b>.<br>"
               "4) Ana ekranda boş yere basılı tut &gt; <b>Düzenle</b> &gt; <b>Widget Ekle</b> &gt; <b>Scriptable</b> &gt; boyut seç &gt; <b>Widget Ekle</b>.<br>"
               "5) Widget'a basılı tut &gt; <b>Widget'ı Düzenle</b> &gt; <b>Script</b>: Kizilelma.",
         gor="Lacivert kutuda \"2027 YKS'ye kalan · X gün\".",
         hata="Widget sadece YKS sayacını gösterir; odak süresi ve seri gösterilemiyor. Dokununca Scriptable açılır, bu normal. "
              "Hata yazıyorsa kod eksik kopyalanmış: Scriptable'da hepsini silip 2. ve 3. adımı tekrarla."),
    adim("10.4 iPhone'da olmayanlar",
         dokun="Safari'nin kısıtları yüzünden: titreşim yok, sessiz modu delen alarm yok, uygulama kapalıyken bildirim yok "
               "(odak bitişi uygulama açıkken sesle gösterilir). Odak süresi ekran kilitliyken de işler.",
         hata="Safari'de \"Geçmişi ve Web Sitesi Verilerini Sil\" telefondaki kayıtları da siler. Hesap açarsan kayıtlar sunucudan geri gelir. "
              "Arada <b>Ayarlar &gt; Verilerimi dışa aktar</b> ile yedek al."),
])

# ------------------------------------------------------------------ 11
bolum(11, "Arkadaşlara gönderilecek mesaj", f"""
<p>Kopyalayıp WhatsApp'tan gönder:</p>
<div class="mesaj">
Kızılelma: YKS için ücretsiz çalışma takip uygulaması.<br><br>
Android: bu dosyayı indir, dokun, "bu kaynağa izin ver"i açıp yükle:<br>
{APK}<br><br>
iPhone: Safari'de aç, Paylaş &gt; Ana Ekrana Ekle:<br>
{WEB}<br><br>
Odaya katılmak için: Ayarlar &gt; Hesap'tan kayıt ol, sonra Oda &gt; Koda katıl, kod: ______<br>
Odada sadece çalışma süren, serilerin ve şu an çalışıp çalışmadığın görünür. Soru sayıların ve netlerin gizli.
</div>
<p>Oda kodu uygulamada <b>Oda</b> sekmesinde. Bir oda en fazla 20 kişi.
iPhone'lu arkadaşlar widget isterse 10.3'ü gönder.</p>
""")

# ------------------------------------------------------------------ 12
bolum(12, "Sorunlar ve çözümleri", f"""
<table class="sorun">
<tr><th>Sorun</th><th>Çözüm</th></tr>
<tr><td>Actions'ta kırmızı ✗</td><td>Kırmızı satırları kopyala, Claude'a gönder. Web işiyse önce 7.1'e bak.</td></tr>
<tr><td>APK Releases'te yok</td><td><code>IMZA_PAROLASI</code> eksik ya da 20 karakterden kısa (Bölüm 6).</td></tr>
<tr><td>"Resource not accessible by integration"</td><td>Depo &gt; <b>Settings</b> &gt; <b>Actions</b> &gt; <b>General</b> &gt;
<b>Read and write permissions</b> &gt; <b>Save</b>. Derlemeyi yeniden başlat.</td></tr>
<tr><td>"permission denied for table" uyarısı</td><td>Güncel <code>schema.sql</code>'i SQL Editor'da yeniden çalıştır (5.4-5.5). Kayıtlar silinmez.</td></tr>
<tr><td>APK yüklenmiyor</td><td>Eski Kızılelma'yı sil, sonra kur. Dosya yarım indiyse tekrar indir.</td></tr>
<tr><td>"Hesap henüz bağlı değil"</td><td>Supabase değerleri eksik (Bölüm 6). Ekle, derlemeyi yeniden başlat, yeni APK'yı kur.</td></tr>
<tr><td>Senkron olmuyor / "Sunucu kapalı"</td><td>Supabase projesi bir hafta kullanılmadığı için durmuş.
<a href="https://supabase.com/dashboard/projects">supabase.com/dashboard/projects</a> &gt; proje &gt; <b>Restore project</b>.
Telefondaki kayıtlar kaybolmaz.</td></tr>
<tr><td>"E-postanı onayla" diyor</td><td>5.4'teki <b>Confirm email</b> açık. Kapat ya da e-postadaki bağlantıya dokun.</td></tr>
<tr><td>"Çok fazla deneme"</td><td>5–10 dakika bekle.</td></tr>
<tr><td>Şifremi unuttum</td><td>Web sürümünde Ayarlar &gt; Hesap &gt; <b>Şifremi unuttum</b>.</td></tr>
<tr><td>Web eski sürümü gösteriyor</td><td>Sayfayı yenile; iPhone'da uygulamayı kapatıp aç.</td></tr>
<tr><td>Bildirim gelmiyor (Android)</td><td>Ayarlar &gt; Uygulamalar &gt; Kızılelma &gt; Bildirimler açık. Pil tasarrufunda "kısıtlama yok".</td></tr>
</table>
""")

# ------------------------------------------------------------------ 13
bolum(13, "Ücretsiz kalmak için kurallar", """
<ul>
<li>Supabase'te <b>Upgrade</b>, <b>Pro</b>, <b>Add-ons</b> ya da kart isteyen hiçbir butona dokunma.</li>
<li>GitHub deposu <b>Public</b> kalsın. Private olursa web sürümü kapanır.</li>
<li>GitHub'da <b>Copilot</b>, <b>Codespaces</b> ya da ücretli deneme başlatma.</li>
<li>Haftada bir uygulamayı açmak Supabase projesinin durmasını önler.</li>
<li>Arada <b>Ayarlar &gt; Verilerimi dışa aktar</b> ile yedek al.</li>
</ul>
""")

# ------------------------------------------------------------------ 14
bolum(14, "iPhone'da ekran süresi neden yok?", """
<p>Apple, Ekran Süresi verisinin telefondan çıkarılmasına ve arkadaşlarla paylaşılmasına izin vermiyor. Ayrıca bu özellik
ücretli Apple hesabı istiyor ve web sürümünde hiç yok.</p>
<p><b>Yerine:</b> odada <b>odaktan çıkış sayısı</b> görünür. Odak sırasında başka uygulamaya geçmek 1 çıkış sayılır;
ekranı kilitlemek sayılmaz. Android'de kişi isterse kendi ekran süresini İstatistik'te görür; bu bilgi kimseye gönderilmez.</p>
""")

# ------------------------------------------------------------------ 15
bolum(15, "Hesaplar için yaş şartları", """
<p>Aralık 2026'da bulabildiklerim. Değişebilir; kesin bilgi resmî sayfada. Yaşın tutmuyorsa velinden yardım iste.</p>
<table>
<tr><th>Hesap</th><th>Yaş</th><th>Resmî sayfa</th></tr>
<tr><td>GitHub</td><td>En az 13</td><td><a href="https://docs.github.com/en/site-policy/github-terms/github-terms-of-service">GitHub Terms</a></td></tr>
<tr><td>Supabase</td><td><b>Emin değilim</b>, kesin yaş bulamadım. Kontrol et.</td><td><a href="https://supabase.com/terms">supabase.com/terms</a></td></tr>
<tr><td>Google hesabı</td><td>Türkiye'de genelde en az 13</td><td><a href="https://support.google.com/accounts/answer/1350409">Google yaş şartları</a></td></tr>
<tr><td>Claude</td><td>Bireysel şartlarda en az 18</td><td><a href="https://www.anthropic.com/legal/consumer-terms">anthropic.com/legal/consumer-terms</a></td></tr>
<tr><td>Kızılelma kullanıcıları</td><td>Hesap isteğe bağlı; hesapsız da tam çalışır.</td><td></td></tr>
</table>
""")

# ------------------------------------------------------------------ 16
bolum(16, "Kodu kendi bilgisayarında çalıştırma (kısa)", f"""
<ol>
<li>Kur (ücretsiz): <a href="https://git-scm.com/downloads">Git</a>, <a href="https://docs.flutter.dev/get-started/install">Flutter</a>
(sürüm 3.50.3), Chrome, <a href="https://code.visualstudio.com/">VS Code</a>.</li>
<li>Terminalde: <code>git clone https://github.com/{K}/kizilelma.git</code>, <code>cd kizilelma</code>, <code>flutter pub get</code></li>
<li>Çalıştır: <code>flutter run -d chrome</code> (Supabase için <code>env.json</code> dosyası ve <code>--dart-define-from-file=env.json</code>; ayrıntı README'de).</li>
<li>Test: <code>flutter test</code>. Değişikliği gönder: <code>git add -A</code>, <code>git commit -m "..."</code>, <code>git push</code>.</li>
</ol>
""")
