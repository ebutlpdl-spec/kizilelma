# Kızılelma kurulum rehberinin içeriği.
# Bu dosyadan HTML üretilir (olustur.py), HTML'den PDF (pdf.js).
# Her adım: (başlık, ne yapacaksın, adres, tıkla, görmen gereken, hata olursa)
# Boş bırakılan alanlar gösterilmez.

K = 'ebutlpdl-spec'  # deponun sahibi olan GitHub hesabı

BOLUMLER = []


def bolum(no, baslik, giris="", adimlar=(), sonra=""):
    BOLUMLER.append(dict(no=no, baslik=baslik, giris=giris, adimlar=list(adimlar), sonra=sonra))


def adim(baslik, ne="", adres="", dokun="", gor="", hata=""):
    return dict(baslik=baslik, ne=ne, adres=adres, dokun=dokun, gor=gor, hata=hata)


# ------------------------------------------------------------------ 1
bolum(1, "Bu rehber ne işe yarar?", f"""
<p>Kızılelma'nın kodu hazır. Bu rehber, kodu internete koyup uygulamayı senin ve arkadaşlarının
telefonunda çalışır hâle getirmek için yapman gereken her şeyi sırayla anlatır. Adımlar bilgisayarda
bir tarayıcıyla (Chrome, Edge, Firefox ya da Safari) yapılır; bir şey kurman gerekmez. Telefon sadece
uygulamayı kurup denemek için lazım (Bölüm 9–10).</p>
<p><b>Toplam süre:</b> yaklaşık 1,5–2 saat. Bunun yarısı bekleme (GitHub'ın uygulamayı derlemesi
15–20 dakika sürer). İstersen bölümler arasında ara verebilirsin; yaptıkların kaybolmaz.</p>
<p><b>Sıra:</b></p>
<ol class="sira">
<li>GitHub: hesap, depo, kodun depoya aktarılması (Bölüm 4)</li>
<li>Supabase: hesap, proje, veritabanı kurulumu (Bölüm 5)</li>
<li>GitHub'a gizli değerleri ekleme (Bölüm 6)</li>
<li>Web sitesini açma ve ilk derleme (Bölüm 7–8)</li>
<li>Telefonlara kurma (Bölüm 9–10) ve arkadaşlara gönderme (Bölüm 11)</li>
</ol>
<div class="not"><b>Nereden başlamalı:</b> Bölüm 4 (GitHub) bitti: depo açıldı, kod gönderildi ve depo herkese açık.
<b>Bölüm 5'ten başla</b> ve sırayla ilerle. Rehberdeki bağlantılar senin deponu
(<code>github.com/ebutlpdl-spec/kizilelma</code>) gösterir; GitHub'da <b>ebutlpdl-spec</b> hesabıyla giriş yapmış ol.
Butonların adları İngilizce geçer, çünkü GitHub ve Supabase'in
arayüzü İngilizce. Sitelerin görünüşü zamanla değişebilir; bir buton tarif edildiği yerde değilse
benzer adlı olanı ara ya da Bölüm 12'ye bak.</div>
""")

# ------------------------------------------------------------------ 2
bolum(2, "Neler ücretsiz, neler kullanılmıyor ve neden?", """
<table>
<tr><th>Ne</th><th>Ne için</th><th>Ücret</th></tr>
<tr><td>GitHub (herkese açık depo)</td><td>Kodun durduğu yer; her değişiklikte otomatik test ve derleme
(GitHub Actions), web sürümü (GitHub Pages), APK dosyası (GitHub Releases)</td><td>Ücretsiz. Depo herkese açık
olduğu için Actions dakikaları sınırsız.</td></tr>
<tr><td>Supabase Free planı</td><td>Hesaplar, cihazlar arası senkron, oda, fotoğraflar</td><td>Ücretsiz, kredi kartı
istemez.</td></tr>
<tr><td>Telefonun kendi bildirimleri</td><td>Odak bitti, görev hatırlatıcısı</td><td>Ücretsiz, dış servis yok.</td></tr>
</table>
<p><b>Supabase Free planının sınırları</b> (Aralık 2026 itibarıyla; kesin rakamlar için
<a href="https://supabase.com/pricing">supabase.com/pricing</a>):</p>
<ul>
<li>500 MB veritabanı, 1 GB dosya (fotoğraf) alanı, aylık 5 GB trafik, en fazla 2 aktif proje.</li>
<li>Projeye <b>bir hafta</b> hiç kullanım gelmezse proje <b>duraklatılır</b>. Panelden tek tıkla tekrar
başlatılır (Bölüm 12). Bu sırada uygulama telefonda çalışmaya devam eder, sadece senkron ve oda bekler.</li>
<li>Otomatik yedek yok. Bu yüzden uygulamada <b>Ayarlar &gt; Verilerimi dışa aktar</b> var.</li>
<li>Uygulama fotoğrafları yüklemeden önce küçültür (yaklaşık 200 KB), yani 1 GB yaklaşık 5.000 fotoğraf eder.</li>
</ul>
<p><b>Kullanılmayanlar:</b></p>
<ul>
<li><b>Google Play Store:</b> geliştirici hesabı 25 USD. Onun yerine APK dosyası GitHub'dan indirilir.</li>
<li><b>App Store, TestFlight, Apple Developer Program:</b> yılda 99 USD. iPhone kullananlar web sürümünü
Safari'den "Ana Ekrana Ekle" ile uygulama gibi kullanır.</li>
<li><b>Ücretli bildirim servisleri:</b> gerek yok, telefonun kendi bildirimleri kullanılıyor.</li>
<li><b>iPhone Ekran Süresi:</b> kullanılmıyor, nedeni Bölüm 14'te.</li>
</ul>
<p><b>Android'de geliştirici doğrulaması:</b> Google, Android'de uygulama yükleyebilmek için geliştiricinin kimliğinin
doğrulanmasını ülke ülke zorunlu yapıyor. Öğrenciler ve hobi geliştiricileri için ücretsiz, kimlik istemeyen,
az sayıda cihaza dağıtım yapılabilen bir <b>"sınırlı dağıtım" (limited distribution)</b> hesabı var. Google'ın
duyurularında 20 cihaz yazıyor; bazı kaynaklar sınırın 50'ye çıktığını söylüyor. Aralık 2026 itibarıyla
zorunluluk Brezilya, Endonezya, Singapur ve Tayland'da başladı; diğer ülkeler için 2027 deniyor. Türkiye'nin
tarihini kesin bilmiyorum. Güncel durum: <a href="https://developer.android.com/developer-verification">developer.android.com/developer-verification</a>.
Türkiye'de zorunlu olursa ne yapılacağı Bölüm 9.5'te.</p>
""")

# ------------------------------------------------------------------ 3
bolum(3, "Küçük sözlük", """
<dl>
<dt>GitHub</dt><dd>Kodların saklandığı ve paylaşıldığı site.</dd>
<dt>Depo (repository)</dt><dd>GitHub'da bir projenin bütün dosyalarının durduğu klasör.</dd>
<dt>Herkese açık (public)</dt><dd>Deponun içeriğini herkes görebilir. Gizli bilgiler depoya konmaz, "Secrets"a konur.</dd>
<dt>Push (göndermek)</dt><dd>Kodun son hâlini GitHub'daki depoya yüklemek.</dd>
<dt>GitHub Actions</dt><dd>Depoya her kod gönderildiğinde GitHub'ın kendi bilgisayarlarında testleri çalıştırıp uygulamayı derleyen otomatik sistem.</dd>
<dt>Derleme (build)</dt><dd>Kodun telefonda çalışan bir uygulamaya dönüştürülmesi.</dd>
<dt>GitHub Pages</dt><dd>Depodan ücretsiz web sitesi yayınlayan GitHub özelliği. Kızılelma'nın web sürümü burada durur.</dd>
<dt>GitHub Releases</dt><dd>Depodaki sürümlerin indirilebilir dosyalarının (APK) durduğu yer.</dd>
<dt>APK</dt><dd>Android uygulamasının kurulum dosyası.</dd>
<dt>Supabase</dt><dd>Hesapları, veritabanını ve fotoğrafları tutan çevrim içi servis (sunucu).</dd>
<dt>Veritabanı</dt><dd>Kayıtların düzenli tablolar hâlinde saklandığı yer.</dd>
<dt>SQL</dt><dd>Veritabanına ne yapacağını anlatan komut dili. Kızılelma'nın bütün tabloları <code>supabase/schema.sql</code> dosyasında.</dd>
<dt>Anahtar (key)</dt><dd>Uygulamanın Supabase'e bağlanmak için kullandığı uzun bir kimlik metni.</dd>
<dt>Secret (gizli değer)</dt><dd>GitHub'da depoya yazılmadan saklanan değer. Sadece derleme sırasında kullanılır, kimse göremez.</dd>
<dt>İmza parolası</dt><dd>APK'yı imzalamak için kullanılan uzun parola. Her sürüm aynı imzayla imzalanmazsa güncellemeler eskisinin üzerine kurulmaz.</dd>
<dt>Senkron</dt><dd>Telefondaki kayıtların sunucuya, sunucudakilerin telefona aktarılması.</dd>
</dl>
""")

# ------------------------------------------------------------------ 4
bolum(4, "GitHub: hesap, depo ve kodu depoya aktarma", f"""
<p>Bu bölüm kodu senin GitHub depona aktarır. <b>Durum (19 Aralık 2026): bu bölüm tamamlandı.</b> Depo açıldı, kod
gönderildi ve depo herkese açık (public). Adımlar, ileride her şeyi baştan kurman gerekirse diye burada duruyor;
<b>şimdi doğrudan Bölüm 5'e geç.</b></p>
""", [
    adim("4.1 GitHub hesabı aç (hesabın varsa bu adımı geç)",
         ne="Ücretsiz GitHub hesabı aç.",
         adres="https://github.com/signup",
         dokun="E-postanı, bir şifre ve bir kullanıcı adı yaz. <b>Continue</b> butonlarıyla ilerle, bulmacayı çöz, e-postana gelen kodu gir.",
         gor="GitHub ana sayfası açılır, sağ üstte profil resmin görünür.",
         hata="Kullanıcı adı alınmışsa başka bir ad dene. Kod gelmediyse e-postanın Spam klasörüne bak."),
    adim("4.2 Herkese açık depo oluştur",
         ne="Kızılelma için yeni, boş bir depo aç.",
         adres="https://github.com/new",
         dokun="<b>Repository name</b> kutusuna <code>kizilelma</code> yaz. <b>Public</b> seçili olsun. "
               "<b>Add a README file</b> ve diğer kutuları işaretleme (depo boş kalmalı). En alttaki "
               "<b>Create repository</b> butonuna tıkla.",
         gor=f"Adres çubuğunda <code>github.com/{K}/kizilelma</code> yazar; sayfada \"Quick setup\" ya da boş depo talimatları görünür.",
         hata="\"Private\" seçtiysen: deponun <b>Settings</b> sekmesi &gt; en alttaki <b>Danger Zone</b> &gt; <b>Change visibility</b> &gt; <b>Make public</b>."),
    adim("4.3 Claude GitHub uygulamasını depoya kur",
         ne="Claude'un depona kod gönderebilmesi için izin ver.",
         adres="https://github.com/apps/claude/installations/select_target",
         dokun="Kendi hesabını seç. <b>Only select repositories</b> seç, listeden <b>kizilelma</b>'yı işaretle. "
               "<b>Install</b> (ya da daha önce kurduysan <b>Save</b>) butonuna tıkla.",
         gor="\"Installed\" ya da Claude sayfasına yönlendirme görürsün.",
         hata="Hesabın listede yoksa önce GitHub'a giriş yaptığından emin ol, sayfayı yenile."),
    adim("4.4 Claude uygulamasında GitHub'ı bağla",
         ne="Claude hesabınla GitHub hesabını birbirine bağla.",
         adres="https://claude.ai/connect-github",
         dokun="Açılan sayfada <b>Connect</b> / <b>Authorize</b> butonuna tıkla, GitHub'da izin ver.",
         gor="Claude ayarlarında GitHub \"bağlı\" görünür.",
         hata="Adres açılmazsa Claude uygulamasında <b>Ayarlar &gt; Connectors (Bağlayıcılar) &gt; GitHub</b> yolunu dene "
              "(menü adları değişmiş olabilir: <a href=\"https://claude.ai/customize/connectors\">claude.ai/customize/connectors</a>)."),
    adim("4.5 Claude'a kodu göndermesini söyle",
         ne="Kızılelma'yı yaptığın Claude sohbetine (Code sekmesi) dön ve kodu depoya göndermesini iste.",
         dokun="Sohbete şunu yaz: <i>\"GitHub bağlandı, kizilelma deposu hazır. Kızılelma kodunu oraya gönder.\"</i>",
         gor=f"Birkaç dakika sonra <code>github.com/{K}/kizilelma</code> sayfasında <code>lib</code>, <code>supabase</code>, "
             "<code>docs</code> gibi klasörler ve en altta README metni görünür. <b>Actions</b> sekmesinde ilk derleme başlamış olur "
             "(henüz ayar yapılmadığı için bir kısmı kırmızı olabilir; Bölüm 8'de düzelecek).",
         hata="Claude \"kod bulunamadı\" derse: sohbette sana gönderilen <b>Kizilelma_yedek.bundle</b> dosyası kodun tam yedeğidir. "
              "Yeni bir Claude Code oturumu aç (kizilelma deposunu seçerek), dosyayı ekle ve "
              "<i>\"Bu yedek dosyasındaki Kızılelma kodunu bu depoya gönder.\"</i> yaz. "
              "Erişim hatası verirse 4.3 ve 4.4'ü tekrar kontrol et."),
])

# ------------------------------------------------------------------ 5
bolum(5, "Supabase: hesap, proje ve veritabanı", """
<p>Supabase panelini bilgisayarın tarayıcısında aç. Kısayollar Windows için yazıldı; Mac'te <b>Ctrl</b> yerine <b>Cmd (⌘)</b> kullan.</p>
""", [
    adim("5.1 Supabase hesabı aç",
         adres="https://supabase.com/dashboard/sign-up",
         dokun="<b>Continue with GitHub</b> en kolayı (GitHub hesabınla girersin). Ya da e-posta ve şifreyle kaydol.",
         gor="\"Create a new organization\" ya da proje listesi sayfası açılır.",
         hata="Kredi kartı isteyen bir sayfa görürsen devam etme: Free planda kart gerekmez, yanlış plana tıklamış olabilirsin."),
    adim("5.2 Organizasyon oluştur (ilk girişte sorulur)",
         dokun="Ad olarak <code>kizilelma</code> yaz. <b>Type</b>: <b>Personal</b>. <b>Plan</b>: <b>Free - $0/month</b>. "
               "<b>Create organization</b>.",
         gor="\"Create a new project\" sayfası açılır."),
    adim("5.3 Proje oluştur",
         dokun="<b>Project name</b>: <code>kizilelma</code>. <b>Database Password</b>: <b>Generate a password</b>'a tıkla "
               "(bu şifreyi bir yere not et, uygulama için gerekmez ama kaybetmemek iyi olur). "
               "<b>Region</b>: Türkiye'ye en yakın Avrupa bölgesi, örneğin <b>Central EU (Frankfurt)</b>. "
               "<b>Create new project</b>.",
         gor="Proje paneli açılır, üstte \"Setting up project\" yazar. 1–2 dakika içinde biter.",
         hata="\"2 proje sınırı\" uyarısı görürsen eski, kullanmadığın bir projeyi silmen ya da duraklatman gerekir."),
    adim("5.4 schema.sql dosyasını kopyala",
         ne="Veritabanının bütün tablolarını kuran dosyanın içeriğini kopyala.",
         adres=f"https://github.com/{K}/kizilelma/blob/main/supabase/schema.sql",
         dokun="Dosya sayfasında kodun üstündeki araç çubuğunda <b>Copy raw file</b> (iki üst üste kâğıt simgesi) butonuna tıkla. "
               "Bu buton görünmüyorsa: <b>Raw</b> butonuna tıkla, açılan düz yazı sayfasında <b>Ctrl+A</b> (tümünü seç), "
               "sonra <b>Ctrl+C</b> (kopyala).",
         gor="\"Copied\" uyarısı ya da seçili (mavi) yazı. Dosya yaklaşık 570 satır; baştan sona seçilmiş olmalı.",
         hata="Kopyalama çalışmazsa Raw sayfasında sağ tıkla &gt; <b>Tümünü seç</b>, sonra tekrar sağ tıkla &gt; <b>Kopyala</b>."),
    adim("5.5 SQL Editor'da çalıştır",
         adres="Supabase panelinde soldaki menüden <b>SQL Editor</b> (menü kapalıysa sol üstteki ☰ simgesi).",
         dokun="<b>+</b> / <b>New query</b> ile boş bir sorgu aç. Yazı alanına tıkla, <b>Ctrl+V</b> ile yapıştır. "
               "Sağ alttaki yeşil <b>Run</b> butonuna tıkla (ya da <b>Ctrl+Enter</b>). \"Potential issue detected\" / \"destructive operation\" uyarısı "
               "çıkarsa <b>Run this query</b> ile onayla (dosya eski kuralları silip yeniden kurduğu için bu uyarı normal).",
         gor="Alttaki sonuç alanında <b>Success. No rows returned</b> yazar. Soldaki <b>Table Editor</b>'de "
             "<code>profiller</code>, <code>kayitlar</code>, <code>odalar</code> gibi tablolar görünür.",
         hata="Kırmızı hata görürsen genellikle dosyanın tamamı kopyalanmamıştır: yazı alanını temizle, 5.4'ü tekrarla. "
              "Dosyayı iki kez çalıştırmak sorun çıkarmaz."),
    adim("5.6 E-posta onayını kapat",
         ne="Arkadaşların kayıt olunca e-posta onayı beklemeden giriş yapabilsin (Free planda Supabase saatte çok az e-posta gönderebiliyor).",
         adres="Soldaki menü &gt; <b>Authentication</b> &gt; <b>Sign In / Providers</b> (bazı sürümlerde <b>Providers</b> &gt; <b>Email</b>).",
         dokun="<b>Confirm email</b> anahtarını kapat. <b>Save</b>.",
         gor="Anahtar gri (kapalı) görünür.",
         hata="Bu ayarın yeri değişmiş olabilir; Authentication altında \"Confirm email\" yazısını ara. Açık kalırsa uygulama yine çalışır, "
              "sadece kayıttan sonra e-postadaki bağlantıya tıklamak gerekir."),
    adim("5.7 Web adresini Supabase'e tanıt",
         ne="\"Şifremi unuttum\" e-postasındaki bağlantı doğru yere dönsün.",
         adres="<b>Authentication</b> &gt; <b>URL Configuration</b>.",
         dokun=f"<b>Site URL</b>: <code>https://{K}.github.io/kizilelma/</code> yaz, <b>Save</b>. Altta <b>Redirect URLs</b> &gt; "
               f"<b>Add URL</b> ile aynı adresi ekle.",
         gor="Adres kaydedilmiş görünür."),
    adim("5.8 Proje adresini ve anahtarı bul",
         ne="Uygulamanın Supabase'e bağlanması için iki değer lazım. Şimdilik bir not uygulamasına kopyala.",
         adres="Proje sayfasının üstündeki <b>Connect</b> butonu; anahtar ayrıca <b>Project Settings</b> (dişli) &gt; <b>API Keys</b>.",
         dokun="1) <b>Adres</b>: <code>https://xxxxxxxx.supabase.co</code> biçiminde. <b>Connect</b> penceresinde "
               "<code>SUPABASE_URL</code> ya da <code>NEXT_PUBLIC_SUPABASE_URL</code> satırında durur. Bulamazsan tarayıcının adres "
               "çubuğuna bak: <code>supabase.com/dashboard/project/<b>abcdefgh...</b></code> kısmındaki harfler projenin kimliği (Project ID); "
               "adres <code>https://</code> + o harfler + <code>.supabase.co</code> olur. Aynı kimlik <b>Project Settings</b> &gt; <b>General</b> sayfasında da yazar. "
               "2) <b>Publishable key</b> (<code>sb_publishable_...</code> ile başlar): <b>Project Settings</b> &gt; <b>API Keys</b>. "
               "Orada yoksa <b>Legacy API keys</b> sekmesindeki <b>anon public</b> anahtarı da olur. Yanındaki kopyala simgesine tıkla.",
         gor="İki uzun metin: biri adres, biri anahtar.",
         hata="<b>service_role</b> ya da <b>secret</b> yazan anahtarı <b>asla</b> kullanma ve kimseyle paylaşma: o anahtar bütün verilere erişir. "
              "Sadece <i>publishable</i> / <i>anon</i> anahtar gerekiyor."),
])

# ------------------------------------------------------------------ 6
bolum(6, "GitHub Secrets: gizli değerleri ekleme", f"""
<p>Bu üç değer depoya yazılmaz; GitHub'da gizli olarak saklanır ve sadece derleme sırasında kullanılır.
Hepsi aynı sayfadan eklenir:</p>
<p class="adres-satir"><b>Adres:</b> <code>https://github.com/{K}/kizilelma/settings/secrets/actions</code><br>
(ya da depo &gt; <b>Settings</b> &gt; soldaki menüde <b>Secrets and variables</b> &gt; <b>Actions</b>)</p>
<p>Her biri için: <b>New repository secret</b> &gt; <b>Name</b> kutusuna adı <b>büyük harflerle, aynen</b> yaz &gt;
<b>Secret</b> kutusuna değeri yapıştır &gt; <b>Add secret</b>.</p>
""", [
    adim("6.1 SUPABASE_URL",
         dokun="Name: <code>SUPABASE_URL</code> — Secret: 5.8'deki adres (<code>https://...supabase.co</code>).",
         gor="Listede <code>SUPABASE_URL</code> görünür (değeri gizlidir, bu normal)."),
    adim("6.2 SUPABASE_ANON_KEY",
         dokun="Name: <code>SUPABASE_ANON_KEY</code> — Secret: 5.8'deki publishable / anon anahtar.",
         gor="Listede <code>SUPABASE_ANON_KEY</code> görünür.",
         hata="Adı tam olarak böyle olmalı (publishable anahtarı koysan da ad SUPABASE_ANON_KEY kalır)."),
    adim("6.3 IMZA_PAROLASI (APK imza parolası)",
         ne="APK'yı her seferinde aynı imzayla imzalamak için en az 20 karakterlik bir parola lazım. "
            "Bu parolayı <b>sen uydurursun</b>; hiçbir siteye kaydolmazsın, parolayı sadece aşağıdaki <b>Secret</b> kutusuna yazarsın. "
            "GitHub bu paroladan her derlemede aynı imza anahtarını üretir; dosya yüklemen gerekmez.",
         adres="https://bitwarden.com/password-generator/",
         dokun="1) Parolayı üret: yukarıdaki ücretsiz sayfada (hesap gerekmez) <b>Password</b> seçili olsun, uzunluğu 24 yap ve "
               "kopyala simgesine tıkla. Ya da aklına gelen 6 rastgele kelimeyi aralarına tire koyarak yaz "
               "(örnek biçim: <code>kelime-kelime-kelime-kelime-kelime-kelime</code>; bu örneği kullanma). "
               "2) Parolayı önce güvenli bir yere kaydet (not uygulaması, parola yöneticisi ya da kâğıt). "
               "3) Secrets sayfasında <b>New repository secret</b>: Name: <code>IMZA_PAROLASI</code> — Secret: bu parola &gt; <b>Add secret</b>.",
         gor="Listede üç değer: <code>IMZA_PAROLASI</code>, <code>SUPABASE_ANON_KEY</code>, <code>SUPABASE_URL</code>.",
         hata="<b>Parolayı kaybetme.</b> Güvenli bir yere (parola yöneticisi, kâğıt) kaydet. Parola değişirse yeni APK eski "
              "sürümün üzerine kurulmaz; herkes uygulamayı silip yeniden kurmak zorunda kalır ve telefondaki (senkronlanmamış) kayıtlar gider."),
])

# ------------------------------------------------------------------ 7
bolum(7, "GitHub Pages'i açma (web sürümü)", "", [
    adim("7.1 Pages kaynağını GitHub Actions yap",
         adres=f"https://github.com/{K}/kizilelma/settings/pages",
         dokun="<b>Build and deployment</b> altında <b>Source</b> menüsünden <b>GitHub Actions</b> seç.",
         gor="Seçim kaydedilir; sayfa \"GitHub Actions\" yazar. Web adresi ilk derlemeden sonra burada görünecek.",
         hata="Pages menüsü yoksa depo herkese açık değildir (4.2'deki hata çözümüne bak)."),
])

# ------------------------------------------------------------------ 8
bolum(8, "GitHub Actions'ın çalıştığını kontrol etme", f"""
<p>Ayarlar bittiğine göre derlemeyi baştan başlat. Bundan sonra Claude depoya her kod gönderdiğinde
bu derleme kendiliğinden çalışır.</p>
""", [
    adim("8.1 Derlemeyi başlat",
         adres=f"https://github.com/{K}/kizilelma/actions",
         dokun="Soldaki listeden <b>Derle ve yayınla</b>'yı seç. Sağdaki <b>Run workflow</b> &gt; "
               "<b>Run workflow</b> (dal: main).",
         gor="Listenin en üstünde sarı dönen bir daire ile yeni bir çalışma belirir."),
    adim("8.2 Bitmesini bekle (15–20 dakika)",
         dokun="Çalışmaya tıkla. Üç iş var: <b>Kontrol ve testler</b>, <b>Web sürümü (GitHub Pages)</b>, <b>Android APK (GitHub Releases)</b>.",
         gor="Üçünün yanında yeşil ✓ işareti. Bunu görüyorsan doğru yoldasın.",
         hata="Kırmızı ✗ olursa işin adına tıkla, kırmızı adımı aç. En sık nedenler Bölüm 12'de. Çözemezsen Claude'a "
              "\"Actions derlemesi başarısız, şu adımda hata var: ...\" diye yaz (hata satırlarını kopyalayabilirsin)."),
    adim("8.3 Web sürümünü aç",
         adres=f"https://{K}.github.io/kizilelma/",
         gor="Kızılelma açılış ekranı (logo, \"Her gün biraz daha ileri\"), sonra Ana sayfa.",
         hata="404 görürsen birkaç dakika bekle, sayfayı yenile. Hâlâ yoksa 7.1'i kontrol et."),
])

# ------------------------------------------------------------------ 9
bolum(9, "APK'yı indirip Android telefona kurma", f"""
<p>Her zaman en son sürümü indiren kalıcı bağlantı:</p>
<p class="adres-satir"><code>https://github.com/{K}/kizilelma/releases/latest/download/Kizilelma.apk</code></p>
""", [
    adim("9.1 APK'yı indir",
         ne="Android telefonda Chrome ile yukarıdaki bağlantıyı aç.",
         dokun="İndirme uyarısı çıkarsa <b>Yine de indir</b> / <b>İndir</b>.",
         gor="Bildirimlerde \"Kizilelma.apk indirildi\".",
         hata="\"Not Found\" görürsen APK henüz Releases'e konmamıştır: 6.3 (IMZA_PAROLASI) ve 8.2'yi kontrol et."),
    adim("9.2 Bilinmeyen kaynaklardan yüklemeye izin ver",
         dokun="İndirilen dosyaya dokun. \"Güvenliğiniz için telefonunuzun bu kaynaktan bilinmeyen uygulamaları yüklemesine izin "
               "verilmiyor\" uyarısı çıkarsa <b>Ayarlar</b>'a dokun, <b>Bu kaynağa izin ver</b> anahtarını aç, geri dön.",
         gor="\"Bu uygulamayı yüklemek istiyor musunuz?\" sorusu.",
         hata="Menü adları markaya göre değişir (Samsung, Xiaomi...). Ayarlar'da \"bilinmeyen uygulamaları yükle\" diye ara."),
    adim("9.3 Kur ve izinleri ver",
         dokun="<b>Yükle</b>. Google Play Protect \"tanınmayan uygulama\" uyarısı verirse <b>Diğer ayrıntılar</b> &gt; "
               "<b>Yine de yükle</b>. Uygulamayı açınca bildirim iznine <b>İzin ver</b>; odak sırasında tam saatinde uyarı için "
               "\"Alarmlar ve hatırlatıcılar\" iznini de aç.",
         gor="Ana ekranda Kızılelma simgesi; açılınca logo ve \"Her gün biraz daha ileri\".",
         hata="\"Uygulama yüklenmedi\" çıkarsa Bölüm 12'ye bak."),
    adim("9.4 Ana ekrana widget ekle (isteğe bağlı)",
         ne="Widget, ana ekranda duran küçük kutu. Odak sürerken geri sayımı, boştayken bugünkü çalışma süresini, "
            "günlük hedefi, seriyi ve YKS'ye kalan günü gösterir. Uygulama kapalıyken de işler. Odak sırasında "
            "bildirimde de canlı geri sayım görünür.",
         dokun="Ana ekranda boş bir yere basılı tut &gt; <b>Widget'lar</b> &gt; listeden <b>Kızılelma</b> &gt; "
               "<b>Kızılelma odak</b> kutusunu basılı tutup ana ekrana sürükle. Kutuya dokununca uygulama açılır.",
         gor="Lacivert bir kutuda \"Kızılelma · bugün\" ve bugünkü süre.",
         hata="Menü adları telefon markasına göre değişir (\"Araçlar\", \"Widget'lar\" gibi). Kutu boş kalırsa "
              "uygulamayı bir kez aç; veriyi uygulama yazar."),
    adim("9.5 Google geliştirici doğrulaması Türkiye'de zorunlu olursa",
         ne="Zorunluluk başlayınca doğrulanmamış geliştiricinin uygulamaları kurulmayabilir. O zaman ücretsiz "
            "<b>sınırlı dağıtım (limited distribution)</b> hesabı açılır.",
         adres="https://developer.android.com/developer-verification",
         dokun="Android Developer Console'da ücretsiz sınırlı dağıtım hesabını seç (Play Console'un 25 USD'lik hesabını değil). "
               "Paket adı: <code>com.kizilelma.kizilelma</code>. İmza sertifikasının SHA-256 parmak izi gerekirse: "
               "Actions &gt; son çalışma &gt; <b>Android APK</b> işinin özet sayfasında "
               "\"İmza sertifikası SHA-256 parmak izi\" satırında yazar. Arkadaşlarının cihazlarını hesaba ekle.",
         hata="Bu sürecin ayrıntıları kesinleşmedi; adımlar değişebilir. Cihaz sınırı Google'ın sayfasında 20, bazı kaynaklarda 50. "
              "Zamanı gelince Claude'dan güncel adımları birlikte kontrol etmesini isteyebilirsin."),
])

# ------------------------------------------------------------------ 10
bolum(10, "iPhone'da web sürümünü açıp ana ekrana ekleme", "", [
    adim("10.1 Safari'de aç",
         adres=f"https://{K}.github.io/kizilelma/",
         ne="<b>Safari</b> ile aç (Chrome ya da başka tarayıcıyla \"Ana Ekrana Ekle\" farklı çalışabilir).",
         gor="Kızılelma açılır."),
    adim("10.2 Ana Ekrana Ekle",
         dokun="Alttaki <b>Paylaş</b> simgesine (yukarı ok çıkan kare) dokun, listeyi aşağı kaydır, <b>Ana Ekrana Ekle</b> &gt; <b>Ekle</b>.",
         gor="Ana ekranda Kızılelma simgesi. Ona dokununca adres çubuğu olmadan, uygulama gibi açılır.",
         hata="\"Ana Ekrana Ekle\" yoksa Paylaş menüsünün en altındaki <b>Eylemleri Düzenle</b>'den ekle."),
    adim("10.3 iPhone'da bilmen gerekenler",
         ne="Safari'nin kısıtları yüzünden iPhone'da: titreşim yok; sessiz modu delen alarm yok; uygulama kapalıyken "
            "zamanlanmış bildirim yok (odak bitişi uygulama açıkken sesle ve ekranda gösterilir); ekranı kilitlemek ile "
            "başka uygulamaya geçmek ayırt edilemediği için uygulama kapalıyken de odak süresi işlemeye devam eder ve \"odaktan çıkış\" yazılmaz. "
            "Odak sırasında ekran kendiliğinden kapanmaz.",
         hata="Safari'nin \"Geçmişi ve Web Sitesi Verilerini Sil\" işlemi telefondaki kayıtları da siler. Hesapla giriş "
              "yaptıysan kayıtlar sunucudan geri gelir; yapmadıysan gider. Bu yüzden hesap açmak ve arada "
              "<b>Ayarlar &gt; Verilerimi dışa aktar</b> ile yedek almak iyi olur."),
])

# ------------------------------------------------------------------ 11
bolum(11, "Arkadaşlara gönderilecek mesaj", f"""
<p>Aşağıdaki mesajı kopyalayıp WhatsApp'tan gönderebilirsin:</p>
<div class="mesaj">
Kızılelma: YKS için ücretsiz çalışma takip uygulaması.<br><br>
Android: bu bağlantıdan indir, dosyaya dokun, "bilinmeyen kaynaklara izin ver"i açıp yükle:<br>
https://github.com/{K}/kizilelma/releases/latest/download/Kizilelma.apk<br><br>
iPhone: Safari'de aç, Paylaş &gt; Ana Ekrana Ekle:<br>
https://{K}.github.io/kizilelma/<br><br>
Odaya katılmak için: uygulamada Ayarlar &gt; Hesap'tan kayıt ol, sonra Oda &gt; Koda katıl, kod: ______<br>
Odada sadece çalışma süren, serilerin ve şu an çalışıp çalışmadığın görünür. Soru sayıların ve netlerin gizli.
</div>
<p>Oda kodunu uygulamada <b>Oda</b> sekmesinden görürsün (yanındaki paylaş simgesi kodu doğrudan gönderir).
Bir oda en fazla 20 kişi.</p>
""")

# ------------------------------------------------------------------ 12
bolum(12, "Sık karşılaşılan sorunlar ve çözümleri", f"""
<table class="sorun">
<tr><th>Sorun</th><th>Çözüm</th></tr>
<tr><td>Actions'ta <b>Kontrol ve testler</b> kırmızı</td><td>Kodda bir hata var. Hatanın olduğu adımı açıp son satırları
Claude'a gönder: "Actions testleri başarısız, hata: ..." Claude düzeltip tekrar gönderir.</td></tr>
<tr><td>Actions'ta <b>Web sürümü</b> kırmızı, "Pages" / "deploy" hatası</td><td>7.1'i kontrol et (Source: GitHub Actions).
Sonra 8.1 ile yeniden çalıştır.</td></tr>
<tr><td>APK Releases'te yok, Android işi sarı uyarı veriyor</td><td><code>IMZA_PAROLASI</code> eklenmemiş ya da 20 karakterden kısa (6.3).</td></tr>
<tr><td>Android işi "Resource not accessible by integration" hatası</td><td>Depo &gt; <b>Settings</b> &gt; <b>Actions</b> &gt; <b>General</b> &gt;
<b>Workflow permissions</b>: <b>Read and write permissions</b> seç, <b>Save</b>, yeniden çalıştır.</td></tr>
<tr><td>APK yüklenmiyor: "Uygulama yüklenmedi" / "paket geçersiz"</td><td>Telefonda eski bir Kızılelma farklı imzayla kuruluysa
(örneğin imza parolası değişti) önce eskisini sil, sonra kur. Dosya yarım indiyse tekrar indir. Telefon Android 7'den eskiyse uygulama çalışmayabilir.</td></tr>
<tr><td>Oda ya da Hesap ekranında "permission denied for table" ya da "Sunucuda tablo izinleri eksik" uyarısı</td><td>Supabase tablolara
uygulamanın erişim iznini vermemiş. 5.4 ve 5.5'i tekrarla: güncel <code>schema.sql</code>'i SQL Editor'da yeniden çalıştır (kayıtları silmez).
Telefondaki kayıtlar kaybolmaz, uygulama açılınca sunucuya gider.</td></tr>
<tr><td>Uygulamada Hesap: "Hesap henüz bağlı değil"</td><td>APK ya da web sürümü Supabase değerleri eklenmeden derlenmiş. 6.1 ve 6.2'yi
kontrol et, 8.1 ile yeniden derle, yeni APK'yı kur / web sayfasını yenile.</td></tr>
<tr><td>"Sunucu şu an kapalı görünüyor" ya da senkron olmuyor</td><td>Supabase projesi bir hafta kullanılmadığı için <b>duraklatılmış</b> olabilir.
<a href="https://supabase.com/dashboard/projects">supabase.com/dashboard/projects</a> &gt; projen &gt; <b>Restore project</b> /
<b>Resume</b>. Birkaç dakika sonra her şey kaldığı yerden devam eder; telefondaki kayıtlar kaybolmaz.</td></tr>
<tr><td>Kayıt olunca "e-postanı onayla" diyor</td><td>5.6'daki <b>Confirm email</b> açık kalmış. Kapat ya da e-postadaki bağlantıya tıkla.</td></tr>
<tr><td>"Çok fazla deneme oldu"</td><td>Supabase kısa sürede çok giriş/kayıt denemesini sınırlar. 5–10 dakika bekle.</td></tr>
<tr><td>Şifremi unuttum</td><td>Web sürümünde Ayarlar &gt; Hesap &gt; <b>Şifremi unuttum</b>. E-postadaki bağlantı web sürümünü açar;
sonra Ayarlar &gt; Hesap &gt; <b>Şifreyi değiştir</b>. 5.7 yapılmış olmalı.</td></tr>
<tr><td>Web sayfası eski sürümü gösteriyor</td><td>Sayfayı yenile; iPhone'da ana ekrandaki uygulamayı kapatıp aç.</td></tr>
<tr><td>SQL Editor'da hata</td><td>Dosyanın tamamı kopyalanmamıştır (5.4). Yazı alanını temizleyip yeniden yapıştır.</td></tr>
<tr><td>Bildirimler gelmiyor (Android)</td><td>Telefon Ayarları &gt; Uygulamalar &gt; Kızılelma &gt; Bildirimler: açık. Pil tasarrufu ayarlarında
Kızılelma'yı "kısıtlama yok" yap.</td></tr>
</table>
""")

# ------------------------------------------------------------------ 13
bolum(13, "Ücretsiz kalmak için kurallar", """
<ul>
<li>Supabase'te hiçbir zaman <b>Upgrade</b>, <b>Pro</b> ya da kredi kartı isteyen bir butona tıklama. Free plan sınırına
gelinirse Supabase önce uyarı gönderir; ücret kesmez (kart tanımlı değilse kesemez).</li>
<li>Supabase'te <b>Compute</b>, <b>Add-ons</b>, <b>Point in Time Recovery</b>, <b>Custom domain</b> gibi ek özellikleri açma.</li>
<li>GitHub deposunu <b>Public</b> tut. Private yaparsan Pages kapanır ve Actions dakikaları sınırlanır.</li>
<li>GitHub'da <b>Copilot</b>, <b>Codespaces</b> ya da ücretli plan denemesi başlatma.</li>
<li>Uygulamayı Google Play'e ya da App Store'a koymaya çalışma (ikisi de ücretli).</li>
<li>Bir odada 20'den fazla kişi olamaz; çok kalabalık bir grup için birden fazla oda kurun.</li>
<li>Haftada en az bir kez uygulamayı açmak Supabase projesinin duraklatılmasını önler.</li>
<li>Arada bir <b>Ayarlar &gt; Verilerimi dışa aktar</b> ile yedek al (Free planda otomatik yedek yok).</li>
</ul>
""")

# ------------------------------------------------------------------ 14
bolum(14, "iPhone'da ekran süresi neden yok?", """
<p>Apple'ın Ekran Süresi verisi (Screen Time / Family Controls) uygulamalara çok sınırlı verilir:</p>
<ul>
<li>Apple'ın lisans kuralları bu verinin telefondan dışarı çıkarılmasına ve başkalarıyla paylaşılmasına izin vermiyor.
Yani odada göstermek kurallara aykırı olurdu.</li>
<li>Bu özellik ücretli Apple geliştirici hesabı ve App Store dağıtımı gerektiriyor; web sürümünde hiç yok.</li>
</ul>
<p><b>Yerine yapılan:</b> Odada <b>odaktan çıkış sayısı</b> gösterilir. Odak sırasında başka bir uygulamaya geçmek bir çıkış
sayılır; dışarıda geçen süre çalışma süresine eklenmez. Ekranı kilitlemek çıkış sayılmaz. Android'de ise kişi isterse
kendi toplam ekran süresini <b>İstatistik</b> ekranında görür; bu bilgi sunucuya ve odaya gönderilmez.</p>
""")

# ------------------------------------------------------------------ 15
bolum(15, "Hesaplar için yaş şartları", """
<p>Aşağıdakiler Aralık 2026'da bulabildiğim bilgiler. Kurallar değişebilir; kesin bilgi her servisin kendi sayfasında.
Yaş şartını karşılamıyorsan hesabı bir velinin açması ya da velinin iznini alman gerekebilir.</p>
<table>
<tr><th>Hesap</th><th>Yaş şartı</th><th>Resmî sayfa</th></tr>
<tr><td>GitHub</td><td>En az 13 yaş. Bazı ülkelerde daha yüksek olabilir.</td>
<td><a href="https://docs.github.com/en/site-policy/github-terms/github-terms-of-service">GitHub Terms of Service</a></td></tr>
<tr><td>Supabase</td><td><b>Emin değilim.</b> Kullanım şartlarında kesin bir yaş bulamadım; sözleşme niteliğinde olduğu için reşit olma şartı
olabilir. Hesap açmadan önce kontrol et.</td>
<td><a href="https://supabase.com/terms">supabase.com/terms</a></td></tr>
<tr><td>Google hesabı (Android sınırlı dağıtım hesabı için)</td><td>Türkiye'de Google hesabı için genelde en az 13 yaş; geliştirici
hesabı için ayrıca şart olabilir. Kontrol et.</td>
<td><a href="https://support.google.com/accounts/answer/1350409">Google hesabı yaş şartları</a></td></tr>
<tr><td>Claude (Anthropic)</td><td>Bireysel kullanım şartlarında en az 18 yaş yazıyor. Kontrol et.</td>
<td><a href="https://www.anthropic.com/legal/consumer-terms">anthropic.com/legal/consumer-terms</a></td></tr>
<tr><td>Kızılelma'yı kullanan arkadaşların</td><td>Uygulamada hesap açmak isteğe bağlı; hesap olmadan da telefonda tam çalışır.
Hesap Supabase üzerinden açıldığı için Supabase'in şartları geçerli.</td><td></td></tr>
</table>
""")

# ------------------------------------------------------------------ 16
bolum(16, "Kodu kendi bilgisayarında çalıştırma", f"""
<p>Kurulum (Bölüm 4–8) için bunların hiçbiri gerekmez; derlemeyi GitHub Actions yapar. Bu bölüm, kodu kendi bilgisayarında
çalıştırıp denemek ya da değiştirmek istersen. Hepsi ücretsiz.</p>
<ol>
<li><b>Kur:</b> <a href="https://git-scm.com/downloads">Git</a>, <a href="https://docs.flutter.dev/get-started/install">Flutter</a>
(sürüm 3.50.3; sayfadaki işletim sistemine göre adımları izle), <a href="https://www.google.com/chrome/">Chrome</a> ve
kod düzenlemek için <a href="https://code.visualstudio.com/">VS Code</a> (Flutter eklentisiyle). Android telefona doğrudan kurmak
ya da APK derlemek istersen <a href="https://developer.android.com/studio">Android Studio</a> da gerekir.</li>
<li><b>Kontrol:</b> bir terminal aç (Windows: PowerShell, Mac: Terminal) ve <code>flutter doctor</code> yaz. Chrome satırı yeşil olmalı.</li>
<li><b>Kodu indir:</b> <code>git clone https://github.com/{K}/kizilelma.git</code> sonra <code>cd kizilelma</code>.
Depo özelse Git, GitHub'a giriş yapmanı ister (tarayıcı penceresi açılır).</li>
<li><b>Paketler:</b> <code>flutter pub get</code></li>
<li><b>Supabase değerleri:</b> proje klasöründe <code>env.json</code> adında bir dosya oluştur (bu dosya .gitignore'da, depoya girmez):<br>
<code>{{"SUPABASE_URL": "https://...supabase.co", "SUPABASE_ANON_KEY": "sb_publishable_..."}}</code><br>
Bu dosya olmadan da uygulama çalışır; sadece hesap ve oda kapalı olur.</li>
<li><b>Web'de çalıştır:</b> <code>flutter run -d chrome --dart-define-from-file=env.json</code></li>
<li><b>Android telefonda çalıştır:</b> telefonda Ayarlar &gt; Telefon hakkında &gt; Yapım numarasına 7 kez dokun (geliştirici seçenekleri açılır),
Geliştirici seçenekleri &gt; USB hata ayıklama'yı aç, telefonu kabloyla bağla, <code>flutter run --dart-define-from-file=env.json</code>.</li>
<li><b>Testler:</b> <code>flutter test</code> · kod kontrolü: <code>flutter analyze</code>. Veritabanı şemasını değiştirirsen
<code>bash supabase/test/calistir.sh</code> ile test et (PostgreSQL ve bash gerekir; Windows'ta WSL ile).</li>
<li><b>Değişikliği yayınlamak:</b> <code>git add -A</code>, <code>git commit -m "ne değişti"</code>, <code>git push</code>. GitHub Actions
testleri çalıştırıp yeni APK'yı ve web sürümünü kendiliğinden yayınlar (Bölüm 8).</li>
<li><b>Rehberi yeniden üretmek:</b> <code>python3 araclar/rehber/olustur.py</code> ve <code>node araclar/rehber/pdf.js</code>
(Python, Node.js ve <code>npm install playwright</code> gerekir).</li>
</ol>
<p>Proje yapısı ve alınan kararlar: depodaki <code>README.md</code> ve <code>ILERLEME.md</code>.</p>
""")
