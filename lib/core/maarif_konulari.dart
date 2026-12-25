/// Maarif Modeli konu listeleri.
///
/// Kaynak: MEB öğretim programlarının "içerik çerçevesi" bölümleri
/// (tymm.meb.gov.tr). 9 ve 10. sınıf TYT'ye, 11 ve 12. sınıf AYT'ye yazıldı.
/// ÖSYM 2028 kapsamını açıklayınca kontrol edilecek. Türkçe ve Edebiyat
/// programı temalarla ilerlediği için oradaki gruplama bize ait.
library;

/// Bir ünite (ya da tema) ve içindeki konular. [altlar] boşsa ünitenin kendisi
/// tek konudur. Aynı derste iki konu aynı adı taşımamalı: durum ve tekrar
/// kayıtları alan, ders ve konu adıyla tutulur.
class Unite {
  const Unite(this.ad, [this.altlar = const [], this.eskiAdlar = const []]);
  final String ad;
  final List<String> altlar;

  /// Bu ünitenin önceki listelerdeki adları (eski işaretler kaybolmasın).
  final List<String> eskiAdlar;

  /// İşaretlenebilen en küçük konular.
  List<String> get yapraklar => altlar.isEmpty ? [ad] : altlar;
}

const maarifTyt = <String, List<Unite>>{
  'Türkçe': [
    Unite('Anlam Bilgisi', [
      'Sözcükte Anlam',
      'Cümlede Anlam',
      'Paragraf',
      'Anlatım Biçimleri ve Düşünceyi Geliştirme Yolları',
    ]),
    Unite('Ses, Yazım ve Noktalama', [
      'Ses Bilgisi',
      'Yazım Kuralları',
      'Noktalama İşaretleri',
    ]),
    Unite('Sözcük Yapısı ve Türleri', [
      'Sözcükte Yapı ve Ekler',
      'İsimler',
      'Sıfatlar',
      'İsim ve Sıfat Tamlamaları',
      'Zamirler',
      'Zarflar',
      'Edat, Bağlaç, Ünlem',
    ]),
    Unite('Fiiller', [
      'Fiiller ve Kip',
      'Ek Fiil',
      'Fiilimsiler',
      'Fiilde Çatı',
    ]),
    Unite('Cümle Bilgisi', [
      'Cümlenin Ögeleri',
      'Cümle Türleri',
      'Anlatım Bozuklukları',
    ]),
  ],
  'Matematik': [
    Unite('Sayılar ve Sayı Kümeleri', [
      'Sayı Kümeleri ve İşlem Özellikleri',
      'Gerçek Sayı Aralıkları ve Küme İşlemleri',
      'Asal Çarpanlar ve Bölenler',
      'EBOB ve EKOK',
      'Bölünebilme',
    ]),
    Unite('Üslü ve Köklü İfadeler', [
      'Üslü Gösterimler ve İşlemler',
      'Köklü Gösterimler ve İşlemler',
      'Cebirsel İfadeler ve Özdeşlikler',
    ]),
    Unite(
      'Denklemler ve Eşitsizlikler',
      [
        'Doğrusal Denklem ve Eşitsizlikler',
        'Doğrusal Fonksiyonlarla Problemler',
        'Mutlak Değerli Denklem ve Eşitsizlikler',
        'Karesel Denklem ve Eşitsizlikler',
        'Karekök ve Rasyonel İfadeli Denklemler',
      ],
      ['Oran, Orantı ve Problemler'],
    ),
    Unite('Fonksiyonlar', [
      'Fonksiyon Olma Şartları',
      'Doğrusal Fonksiyonlar',
      'Mutlak Değer Fonksiyonu',
      'Karesel Fonksiyon (Parabol)',
      'Karekök Fonksiyonu',
      'Rasyonel Fonksiyon',
      'Ters Fonksiyon',
    ]),
    Unite('Algoritma ve Bilişim', [
      'Algoritma Temelli Problemler',
      'Mantık Bağlaçları ve Niceleyiciler',
      'Cebirsel İşlemlerin Algoritması',
    ]),
    Unite('Sayma (Permütasyon ve Kombinasyon)', [
      'Toplama ve Çarpma Yoluyla Sayma',
      'Permütasyon',
      'Kombinasyon',
    ]),
    Unite('Veriden Olasılığa', [
      'Deneysel ve Teorik Olasılık',
      'Koşullu Olasılık',
      'Bayes Teoremi',
    ]),
    Unite('İstatistiksel Araştırma Süreci', [
      'Tek Nicel Değişkenli Veriler',
      'İki Kategorik Değişkenli Veriler',
      'Hazır Veri Dağılımlarını Yorumlama',
    ]),
  ],
  'Geometri': [
    Unite('Geometrik Şekiller ve Üçgenler', [
      'Üçgende Açı Özellikleri',
      'Üçgende Açı ve Kenar İlişkisi',
      'Üçgenin Yardımcı Elemanları (Açıortay, Kenarortay, Yükseklik)',
      'Üçgenin Alanı',
    ]),
    Unite('Eşlik ve Benzerlik', [
      'Geometrik Dönüşümler',
      'Eşlik ve Benzerlik Koşulları',
      'Tales Teoremi',
      'Öklid Teoremi',
      'Pisagor Teoremi',
      'Eşlik ve Benzerlik Problemleri',
    ]),
    Unite('Trigonometriye Giriş', [
      'Dik Üçgende Trigonometrik Oranlar',
      'Trigonometrik Özdeşlikler',
      'Sinüs Teoremi',
      'Kosinüs Teoremi',
    ]),
    Unite('Analitik İnceleme (Nokta ve Doğru)', [
      'Noktanın Analitik İncelenmesi',
      'Doğrunun Analitik İncelenmesi',
    ]),
  ],
  'Fizik': [
    Unite('Fizik Bilimi ve Kariyer Keşfi', [
      'Fizik Bilimi',
      'Fizik Biliminin Alt Dalları',
      'Fizik Bilimine Yön Verenler',
      'Fizikle İlgili Kariyerler',
    ]),
    Unite('Kuvvet ve Hareket', [
      'Temel ve Türetilmiş Nicelikler',
      'Skaler ve Vektörel Nicelikler',
      'Vektörler',
      'Doğadaki Temel Kuvvetler',
      'Hareketin Temel Kavramları ve Türleri',
      'Sabit Hızlı Hareket',
      'Bir Boyutta Sabit İvmeli Hareket',
    ]),
    Unite('Akışkanlar', [
      'Basınç',
      'Sıvılarda Basınç',
      'Açık Hava Basıncı',
      'Kaldırma Kuvveti',
      'Bernoulli İlkesi',
    ]),
    Unite('Enerji', [
      'İç Enerji, Isı ve Sıcaklık',
      'Öz Isı ve Isı Sığası',
      'Hâl Değişimi',
      'Isıl Denge',
      'Isı Aktarım Yolları',
      'Isı İletim Hızı',
      'İş, Enerji ve Güç',
      'Enerji Biçimleri',
      'Mekanik Enerji',
      'Enerji Kaynakları',
    ]),
    Unite('Elektrik', [
      'Basit Elektrik Devreleri',
      'Elektrik Akımı',
      'Ohm Yasası',
      'Dirençlerin Bağlanması',
      'Üreteçlerin Bağlanması',
      'Elektrik Güvenliği ve Topraklama',
    ]),
    Unite('Dalgalar', [
      'Periyodik Hareketler',
      'Dalgaların Temel Kavramları',
      'Dalgaların Sınıflandırılması',
      'Dalgaların Yayılma Sürati',
      'Su Dalgalarında Yansıma ve Kırılma',
      'Rezonans ve Deprem',
    ]),
  ],
  'Kimya': [
    Unite('Kimyanın Günlük Yaşamdaki Yeri ve Güvenlik', [
      'Günlük Hayatta Kimya',
      'Kimyasal Maddelerin Kullanımı ve Güvenlik',
      'Kimyanın Alt Disiplinleri ve Kariyer',
    ]),
    Unite('Atom Modelleri ve Elektron Dizilimi', [
      'Bohr Atom Teorisi',
      'Modern Atom Teorisi ve Atomun Yapısı',
      'Atom Orbitalleri',
      'Elektron Dizilimi',
    ]),
    Unite('Periyodik Özellikler', [
      'Periyodik Tabloda Yer Bulma',
      'Atom Yarıçapı',
      'İyonlaşma Enerjisi',
      'Elektronegatiflik',
    ]),
    Unite('Kimyasal Bağlar ve Lewis Yapıları', [
      'Metalik Bağ',
      'İyonik Bağ',
      'Kovalent Bağ',
      'Lewis Nokta Yapısı',
      'Molekül Polarlığı ve Apolarlığı',
    ]),
    Unite('Bileşiklerin Adlandırılması'),
    Unite('Moleküller Arası Etkileşimler ve Maddenin Hâlleri', [
      'Moleküller Arası Etkileşimler',
      'Katılar ve Özellikleri',
      'Kaynama Sıcaklığı ve Buhar Basıncı',
      'Viskozite',
      'Adezyon, Kohezyon ve Yüzey Gerilimi',
    ]),
    Unite('Kimyasal Tepkimeler ve Türleri', [
      'Kimyasal Değişimin Göstergeleri',
      'Kimyasal Tepkimelerin Oluşumu',
      'Kimyasal Tepkime Türleri',
    ]),
    Unite('Mol ve Stokiyometri', [
      'Mol Kavramı',
      'Tepkime Denklemlerini Denkleştirme',
      'Kimyasal (Stokiyometrik) Hesaplamalar',
    ]),
    Unite('Gazlar ve İdeal Gaz Denklemi', [
      'Gazların Özellikleri ve Kinetik Teori',
      'Gaz Yasaları',
      'İdeal Gaz Yasası',
      'Graham Difüzyon ve Efüzyon Yasası',
    ]),
    Unite('Çözeltiler', [
      'Çözünme Süreci',
      'Çözünürlük ve Etki Eden Faktörler',
      'Çözeltilerin Sınıflandırılması',
      'Derişim Birimleri (Molarite ve ppm)',
      'Koligatif Özellikler',
    ]),
    Unite('Sürdürülebilirlik (Nanoparçacıklar, Atık, Atmosfer)', [
      'Metal Nanoparçacıklar ve Çevresel Etkileri',
      'Yeşil Kimyanın Atık Önleme İlkesi',
      'Makro ve Mikro Ölçekli Deneyler',
      'Atmosferdeki Tepkimeler ve Küresel Sorunlar',
    ]),
  ],
  'Biyoloji': [
    Unite('Bilimin Doğası ve Canlıların Ortak Özellikleri', [
      'Biyolojinin Önemi ve Dönüm Noktaları',
      'Bilimsel Araştırma Süreçleri ve Bilim Etiği',
      'Canlıların Ortak Özellikleri',
    ]),
    Unite('Canlıların Temel Bileşenleri', [
      'İnorganik Moleküller (Su, Mineraller)',
      'Karbohidratlar',
      'Lipitler',
      'Proteinler',
      'Enzimler',
      'Nükleik Asitler (DNA ve RNA)',
      'Vitaminler',
    ]),
    Unite('Hücre ve Organeller', [
      'Prokaryot ve Ökaryot Hücre',
      'Hücre Zarı ve Sitoplazma',
      'Organeller ve Çekirdek',
    ]),
    Unite('Hücre Zarından Madde Geçişi', [
      'Basit ve Kolaylaştırılmış Difüzyon',
      'Ozmoz',
      'Aktif Taşıma',
      'Endositoz ve Ekzositoz',
    ]),
    Unite('Sınıflandırma ve Biyoçeşitlilik', [
      'Sınıflandırma Yaklaşımları ve İkili Adlandırma',
      'Bakteriler ve Arkeler',
      'Protistler',
      'Bitkiler',
      'Mantarlar',
      'Hayvanlar',
      'Biyoçeşitlilik',
    ]),
    Unite('Enerji: Fotosentez ve Solunum', [
      'ATP ve Enerji Aktarımı',
      'Fotosentez',
      'Kemosentez',
      'Hücresel Solunum',
      'Fermantasyon',
    ]),
    Unite('Sindirim', [
      'Hücre İçi ve Hücre Dışı Sindirim',
      'Canlılarda Sindirim Yapıları',
      'İnsanda Sindirim ve Emilim',
    ]),
    Unite('Ekoloji', [
      'Ekosistemin Bileşenleri',
      'Tür İçi ve Türler Arası Etkileşimler',
      'Süksesyon',
      'Popülasyon Dinamikleri',
      'Ekosistemde Madde ve Enerji Akışı',
      'Madde Döngüleri',
      'Ekolojik Sürdürülebilirlik',
    ]),
  ],
  'Tarih': [
    Unite('Geçmişin İnşa Sürecinde Tarih', [
      'Tarih Öğrenmenin Faydaları',
      'Tarihin Doğası',
      'Tarihsel Bilginin Üretim Süreci',
      'Tarih Araştırmalarında Dijitalleşme',
    ]),
    Unite('Eski Çağ Medeniyetleri', [
      'Tarım Devrimi, Yerleşme ve Ekonomi',
      "Eski Çağ'da Yönetim ve Ordu",
      "Eski Çağ'da Hukuk",
      "Eski Çağ'da İnanç, Bilim ve Sanat",
      'Türklerde Konargöçer Yaşam',
    ]),
    Unite('Orta Çağ Medeniyetleri', [
      "Orta Çağ'da Kitlesel Göçler",
      "Orta Çağ'da Yönetim ve Ordu",
      "Orta Çağ'da Ticaret Yolları",
      "Orta Çağ'da Bilim, Kültür ve Sanat",
    ]),
    Unite("Türkistan'dan Türkiye'ye (1040-1299)", [
      "Türkistan'dan Türkiye'ye Askerî Mücadeleler",
      'Türk Devlet ve Ordu Teşkilatındaki Değişim',
      'Türklerin Sosyal Yaşamı ve Ekonomisi',
      'Türk-İslam Medeniyetinde Bilim, Kültür ve Sanat',
    ]),
    Unite(
      'Beylikten Devlete Osmanlı (1299-1453)',
      [
        "Osmanlı'nın Kuruluşuna Dair Görüşler",
        "Anadolu ve Rumeli'deki Mücadeleler",
        "Osmanlı'da Ordu, Hukuk ve Toprak Sistemi",
        "Osmanlı'nın Fetih ve İskân Politikaları",
        "Osmanlı'da İlim ve İrfan Geleneği",
      ],
      ['Beylikten Devlete Osmanlı'],
    ),
    Unite(
      'Cihan Devleti Osmanlı (1453-1683)',
      [
        '1453-1683 Siyasi ve Askerî Mücadeleler',
        'Osmanlı Yönetim ve Ordu Yapısındaki Değişim',
        "Avrupa'nın Sömürgeci Politikaları",
        "Osmanlı'daki Önemli İsyanlar",
        '1453-1683 Bilim, Kültür, Eğitim ve Sanat',
      ],
      ['Dünya Gücü Osmanlı'],
    ),
  ],
  'Coğrafya': [
    Unite(
      'Coğrafyanın Doğası',
      [
        'Coğrafyanın Konusu ve Bölümleri',
        'Coğrafya Öğrenmenin Önemi',
        'Coğrafya Biliminin Gelişimi',
        'Coğrafi Bakış',
      ],
      ['Doğa ve İnsan'],
    ),
    Unite(
      'Mekânsal Bilgi Teknolojileri',
      [
        'Haritalar',
        "Türkiye'nin Coğrafi Konumu",
        'Mekânsal Bilgi Teknolojilerinin Bileşenleri',
        'CBS ve Uzaktan Algılama',
        'Verilerin Haritalara Aktarılması',
      ],
      ['Harita Bilgisi'],
    ),
    Unite('Doğal Sistemler: Hava ve İklim', [
      'Hava Olayları',
      'İklim Sisteminin Bileşenleri',
      'İklim Türleri',
      'İklim Sistemindeki Değişiklikler',
    ]),
    Unite(
      'Doğal Sistemler: Yeryüzü Şekilleri',
      [
        'Tektonik Süreçler',
        'Aşınma ve Çözünme Süreçleri',
        'Aşınım ve Birikim Şekilleri',
        'Yeryüzü Şekilleri ve Beşerî Faaliyetler',
      ],
      ['Yerin Şekillenmesi'],
    ),
    Unite(
      'Beşerî Sistemler: Nüfus',
      [
        'Nüfusun Tarihsel Değişimi ve Geleceği',
        'Nüfusun Dağılışı ve Hareketleri',
        'Demografik Dönüşüm ve Nüfus Piramitleri',
        'Nüfus Politikaları',
      ],
      ['Nüfus'],
    ),
    Unite(
      'Beşerî Sistemler: Yerleşme',
      ['Yerleşmelerin Kuruluşu ve Gelişimi', 'Yerleşmelerin Fonksiyonları'],
      ['Yerleşme'],
    ),
    Unite(
      'Ekonomik Faaliyetler ve Etkileri',
      [
        'Ekonomik Faaliyetleri Etkileyen Faktörler',
        'Ekonomik Faaliyetlerin Özellikleri',
        'Ekonomik Sektörler ve Gelişmişlik',
        'Türkiye Ekonomisinin Sektörel Dağılımı',
      ],
      ['Ekonomik Faaliyetler'],
    ),
    Unite(
      'Afetler ve Sürdürülebilir Çevre',
      [
        'Tehlike, Risk ve Afet',
        'Afet Türleri',
        'Bütüncül Afet Yönetimi',
        'Afetlerle Mücadele Örnekleri',
        'Afetlere Dirençli Yaşam Alanları',
        'Afetlerden Korunma ve Afet Bilinci',
      ],
      ['Doğal Afetler'],
    ),
    Unite(
      'Bölgeler, Ülkeler ve Küresel Bağlantılar',
      ['Bölge ve Bölge Sınırı', 'Türk Kültürünün Mekânsal Özellikleri'],
      ['Bölgeler'],
    ),
  ],
  'Felsefe': [
    Unite('Felsefenin Doğası', [
      'Felsefenin Anlamı',
      'Felsefi Düşüncenin Özellikleri',
      'Felsefi Düşüncenin Gelişimi',
      'Felsefi Sorunun Özellikleri',
      'Felsefenin Diğer Alanlarla İlişkisi',
      'Felsefenin Bireysel ve Toplumsal İşlevi',
    ]),
    Unite('Felsefe, Mantık ve Argümantasyon', [
      'Düşünme ve Dil İlişkisi',
      'Mantık ve Argümantasyon Kavramları',
      'Argümantasyonun Yapısı',
    ]),
    Unite('Varlık Felsefesi', [
      'Varlık Felsefesinin Konusu ve Kavramları',
      'Varlığın Var Olup Olmadığı',
      'Varlığın Ne Olduğu',
    ]),
    Unite('Bilgi Felsefesi', [
      'Bilgi Felsefesinin Konusu ve Kavramları',
      'Bilginin İmkânı',
      'Bilginin Kaynağı',
      'Bilginin Doğruluk Ölçütleri',
    ]),
    Unite('Ahlak Felsefesi', [
      'Ahlak Felsefesinin Konusu ve Kavramları',
      'Evrensel Ahlak Yasasının İmkânı',
      'Özgürlük ve Sorumluluk İlişkisi',
    ]),
    Unite('Estetik ve Sanat Felsefesi', [
      'Sanat Felsefesinin Konusu ve Kavramları',
      'Sanatın Ne Olduğu',
      'Güzellik ve Ortak Estetik Yargılar',
    ]),
    Unite('Siyaset Felsefesi', [
      'Siyaset Felsefesinin Konusu ve Kavramları',
      'Devletin Kökeni',
      'İktidarın Kaynağı ve Meşruiyeti',
      'İdeal Düzen ve Ütopyalar',
    ]),
    Unite('Din Felsefesi', [
      'Din Felsefesinin Konusu ve Kavramları',
      "Tanrı'nın Varlığına İlişkin Görüş ve Argümanlar",
      'Evrenin Sonluluğu ve Sonsuzluğu',
      'Ruhun Ölümsüzlüğü',
    ]),
    Unite('Bilim Felsefesi', [
      'Bilim Felsefesinin Konusu ve Kavramları',
      'Bilimin Ne Olduğu',
      'Bilimi Oluşturan Unsurlar',
    ]),
  ],
  'Din Kültürü': [
    Unite(
      'Allah-İnsan İlişkisi',
      [
        'İnsan ve İnsanın Yaratılışı',
        'Doğruyu Arayan Bir Varlık Olarak İnsan',
        'İbadet ve Dua Eden Bir Varlık Olarak İnsan',
      ],
      ['Allah İnsan İlişkisi'],
    ),
    Unite("İslam'da İnanç Esasları", [
      'İman ve İmanın Mahiyeti',
      "İslam'da İman Esasları",
      'İmanın Bireye ve Topluma Kazandırdıkları',
    ]),
    Unite(
      "İslam'da İbadetler",
      [
        "İslam'da İbadetin Kapsamı",
        "İslam'da Temel İbadetler",
        'İnsan ve İbadet',
      ],
      ['İslam ve İbadet'],
    ),
    Unite("İslam'da Ahlak İlkeleri", [
      "İslam'da Ahlakın Mahiyeti",
      'Ahlakın Temel Unsurları',
      'Ahlaki Tutum ve Davranışlar',
    ]),
    Unite(
      "Kur'an'a Göre Hz. Muhammed",
      [
        "Hz. Muhammed'in Beşerî ve Peygamberlik Yönü",
        "Hz. Muhammed'in Örnekliği",
        'Kültürümüzde Hz. Muhammed ve Ehlibeyt Sevgisi',
      ],
      ['Hz. Muhammed'],
    ),
    Unite(
      "İslam'da Varlık ve Bilgi",
      ["İslam'da Bilgi ve Kaynakları", 'Allah-Âlem İlişkisi'],
      ['Bilgi ve İnanç'],
    ),
    Unite("Allah'ı Tanımak", [
      "Allah'ın Varlığının Delilleri",
      "Allah'ın İsim ve Sıfatları",
    ]),
    Unite("İslam'ın Evrensel Mesajları", [
      "İslam'ın Tevhit İlkesi",
      "İslam'da Adalet ve Eşitlik",
      'İslam ve Barış',
    ]),
    Unite('Din, Çevre ve Teknoloji', [
      'İnsan, Çevre ve Ahlak',
      'Teknoloji ve Ahlak',
      'Çevre ve Teknoloji',
    ]),
    Unite(
      'İtikadi-Siyasi ve Fıkhi Yorumlar',
      [
        'Dinî Yorum Farklılıklarının Sebepleri',
        'İtikadi-Siyasi Yorumlar',
        'Fıkhi Yorumlar',
      ],
      ['İslam Düşüncesinde Yorumlar'],
    ),
  ],
};

const maarifAyt = <String, List<Unite>>{
  'Matematik': [
    Unite('Trigonometri', [
      'Trigonometrik Fonksiyonlar ve Özellikleri',
      'Trigonometrik Denklemler ve Problemler',
    ]),
    Unite('Üstel ve Logaritmik Fonksiyonlar', [
      'Üstel Fonksiyonlar',
      'Üstel Fonksiyonların Tersi',
      'Logaritmik Fonksiyonlar',
      'Üstel ve Logaritmik Denklem ve Eşitsizlikler',
    ]),
    Unite('Fonksiyonlarda İşlemler', [
      'Fonksiyonların Bileşkesi',
      'Fonksiyonlarda Dört İşlem',
    ]),
    Unite('İki Değişkenli İstatistik ve Korelasyon', [
      'İki Nicel Değişkenli Veriler',
      'Korelasyon Katsayısı ve Yorumu',
    ]),
    Unite('Diziler', [
      'Gerçek Sayı Dizileri',
      'Aritmetik Diziler',
      'Geometrik Diziler',
    ]),
    Unite('Polinom ve Rasyonel Fonksiyonlar', [
      'Polinom Fonksiyonlar ve Özellikleri',
      'Polinom ve Rasyonel Denklemler',
      'Polinom ve Rasyonel Eşitsizlikler',
    ]),
    Unite('Limit ve Süreklilik', [
      'Grafikten Limit',
      'Cebirsel Limit',
      'Limitte Belirsizlik Durumları',
      'Süreklilik',
    ]),
    Unite('Türev', [
      'Türev Kavramı',
      'Türevin Olmadığı Noktalar',
      'Fonksiyonel İşlemlerin Türevi',
    ]),
    Unite('Türevin Uygulamaları', [
      'Türevin Geometrik Yorumu',
      'Türev Uygulama Problemleri',
    ]),
    Unite('Hazır Veriler Üzerinde Çalışma'),
  ],
  'Geometri': [
    Unite('Dörtgenler ve Çokgenler', [
      'Dörtgenlerin Özellikleri',
      'Özel Dörtgenler ve İlişkileri',
      'Çokgenlerin Sınıflandırılması',
      'Dışbükey Çokgenler',
      'Çokgen Problemleri',
    ]),
    Unite('Çember ve Daire', [
      'Çemberin Elemanları',
      'Çemberde Açı',
      'Çemberde Kiriş ve Teğet',
      'Çember ve Daire Problemleri',
    ]),
    Unite('Geometrik Cisimler', [
      'Dik Prizma ve Silindir',
      'Dik Piramit',
      'Koni',
      'Küre',
      'Geometrik Cisim Problemleri',
    ]),
  ],
  'Fizik': [
    Unite('Kuvvet ve Hareket (11. sınıf)', [
      'Serbest Düşme',
      'İki Boyutta Sabit İvmeli Hareket (Atışlar)',
      'Newton Hareket Yasaları',
      'Sürtünme Kuvveti',
      'Limit Hız',
      'Çembersel Hareket',
    ]),
    Unite('Elektrik ve Manyetizma', [
      'Elektriksel Kuvvet ve Elektriksel Alan',
      'Manyetik Alan ve Manyetik Kuvvet',
      'İndüksiyon Akımı',
      'Transformatörler',
    ]),
    Unite('Optik', [
      'Işık Şiddeti, Işık Akısı ve Aydınlanma',
      'Düzlem Aynalar',
      'Küresel Aynalar',
      'Kırılma',
      'Görünür Derinlik',
      'Fiber Optik',
      'Prizmalar',
      'Mercekler',
    ]),
    Unite('Tork, Denge, İtme ve Momentum', [
      'Tork',
      'Denge',
      'İtme (İmpuls) ve Momentum',
      'Momentumun Korunumu',
      'Eylemsizlik Momenti',
      'Açısal Momentum',
    ]),
    Unite('Enerji (12. sınıf)', [
      'Yay Sabiti',
      'Esneklik Potansiyel Enerjisi',
      'Sürtünme Kuvvetinin Yaptığı İş',
      'Enerjinin Korunumu',
      'Verim',
    ]),
    Unite('Dalgalar: Girişim ve Kırınım', [
      'Su Dalgalarında Kırınım',
      'Işıkta Kırınım',
      'Su Dalgalarında Girişim',
      'Işıkta Girişim',
      'Elektromanyetik Dalgalar',
      'Işık Renkleri',
      'Dalgaların Kullanıldığı Cihazlar',
    ]),
    Unite('Madde ve Doğası (Modern Fizik)', [
      'Siyah Cisim Işıması',
      'Fotoelektrik Etki',
      'Yarı İletkenlik',
      'Süper İletkenlik',
      'Standart Model',
      'Modern Atom Teorisi',
      'Nükleer Enerji',
    ]),
  ],
  'Kimya': [
    Unite('Tepkimelerde Enerji ve Entalpi', [
      'Tepkimelerde Enerji Değişimi',
      'Maddelerin Enerji Kaynağı Olması',
      'Bağ Enerjileriyle Entalpi Hesabı',
      'Oluşum Entalpileriyle Entalpi Hesabı',
    ]),
    Unite('Tepkime Hızı', [
      'Tepkimelerin Gerçekleşme Şartları',
      'Ortalama Tepkime Hızı',
      'Tepkime Hızına Etki Eden Faktörler',
      'Hız Denklemi',
    ]),
    Unite('Kimyasal Denge', [
      'Fiziksel ve Kimyasal Değişimlerde Denge',
      'Denge Sabiti ve Tepkime Oranı',
      'Dengeyi Etkileyen Faktörler',
    ]),
    Unite('Asit-Baz Dengesi', [
      'Suyun Otoiyonizasyonu',
      'Asit-Baz Teorileri',
      'Asit ve Bazların Kuvveti',
      'pH Hesaplamaları',
      'Nötralleşme ve Titrasyon',
    ]),
    Unite('Çözünürlük Dengesi', [
      'Molar Çözünürlük',
      'Çözünürlük Çarpımı (Kçç)',
      'Tuzların Çözünürlüğüne Etki Eden Faktörler',
    ]),
    Unite('Redoks ve Elektrokimya', [
      'Redoks Tepkimeleri ve Yarı Tepkimeler',
      'Metalik Aktiflik',
      'Galvanik Hücreler',
      'Standart Hücre Potansiyeli',
      'Elektrolitik Hücreler',
      'Madde-Elektrik İlişkisi ve Kaplama',
      'Korozyon',
    ]),
    Unite('Organik Kimyaya Giriş', [
      'Sigma ve Pi Bağları',
      'Hibritleşme',
      'Molekül Geometrisi (VSEPR)',
    ]),
    Unite(
      'Organik Bileşikler',
      [
        'Organik Bileşiklerin Yapı Formülleri',
        'Alifatik ve Aromatik Hidrokarbonlar',
        'Hidrokarbonların Adlandırılması',
        'İzomerlik',
        'Hidrokarbonların Özellikleri',
        'Fonksiyonel Gruplar ve Adlandırma',
        'Karbon Temelli Enerji Kaynakları',
      ],
      ['Organik Kimya'],
    ),
    Unite('Sürdürülebilirlik ve Yeşil Kimya', [
      'Yeşil Hidrojen Enerjisi',
      'Nanoteknolojik Ürünler',
      'Mikroplastik ve Nanoplastikler',
      'Güneş Pilleri ve Biyobozunur Polimerler',
    ]),
  ],
  'Biyoloji': [
    Unite('Tepki: Bitkilerde Tepki', [
      'Bitkilerde Hormonlar',
      'Tropizma ve Nasti',
    ]),
    Unite('Tepki: Sinir Sistemi ve Duyu Organları', [
      'Uyartıların Alınması ve Reseptörler',
      'Nöron, Sinyal İletimi ve Sinaps',
      'Duyu Organları',
      'Hayvanlarda Sinir Sistemi Farklılıkları',
      'İnsan Sinir Sistemi',
      'Refleksler',
    ]),
    Unite('Tepki: Destek ve Hareket', [
      'Kemik, Eklem ve Kaslar',
      'Kasların Kasılma Mekanizması',
    ]),
    Unite('Bağışıklık Sistemi', [
      'Doğal Bağışıklık',
      'Kazanılmış Bağışıklık',
      'Alerji',
    ]),
    Unite(
      'Homeostazi',
      [
        'Homeostatik Süreçler ve Geri Bildirim',
        'Sinir Sistemi ve Homeostazi',
        'Endokrin Sistem',
        'Dolaşım Sistemi',
        'Solunum Sistemi',
        'Boşaltım Sistemi',
        'Homeostazi Bozulunca Görülen Hastalıklar',
      ],
      ['Homeostazi: Dolaşım, Solunum, Boşaltım, Sindirim'],
    ),
    Unite('Üreme: Hücre Bölünmeleri ve Üreme Sistemi', [
      'Kromozom Yapısı ve Hücre Döngüsü',
      'Mitoz',
      'Mayoz',
      'Kromozomlarda Ayrılmama',
      'Eşeysiz Üreme',
      'Eşeyli Üreme',
      'İnsanda Üreme ve Gelişme',
      'Bitkilerde Eşeyli Üreme ve Gelişme',
    ]),
    Unite('Gen: Kalıtım', [
      'Monohibrit ve Dihibrit Çaprazlama',
      'Eş Baskınlık ve Çok Alellilik',
      'Eşeye Bağlı Kalıtım',
      'Soyağacı Analizi',
      'Genetik Testler ve Danışmanlık',
    ]),
    Unite('Gen: DNA, Protein Sentezi ve Biyoteknoloji', [
      "DNA ve RNA'nın Yapısı",
      'DNA Replikasyonu',
      'Transkripsiyon ve Translasyon',
      'Genetik Yapıdaki Değişiklikler',
      'Biyoteknoloji Uygulamaları',
      'Biyoteknoloji ve Etik',
    ]),
  ],
  'Edebiyat': [
    Unite('Anlam Bilgisi', [
      'Açık ve Örtük İleti',
      'Tema, Konu ve Ana Düşünce',
      'Anlatım Biçimleri',
      'Düşünceyi Geliştirme Yolları',
      'Anlatım Özellikleri ve Üslup',
    ]),
    Unite('Şiir Bilgisi', [
      'Ahenk Unsurları (Ölçü, Kafiye, Redif)',
      'İmge ve Sembol',
      'Edebi Sanatlar',
    ]),
    Unite('Anlatmaya Bağlı Metinler', [
      'Olay Örgüsü, Kişi, Zaman ve Mekân',
      'Anlatıcı ve Bakış Açısı',
      'Anlatım Teknikleri',
      'Masal ve Fabl',
      'Hikâye',
      'Küçürek Hikâye',
      'Roman',
    ]),
    Unite('Tiyatro', [
      'Geleneksel Türk Tiyatrosu ve Karagöz',
      'Modern Türk Tiyatrosu',
    ]),
    Unite(
      'Öğretici Metinler',
      [
        'Deneme',
        'Eleştiri',
        'Makale',
        'Anı',
        'Gezi Yazısı',
        'Günlük ve Blog',
        'Mektup, Dilekçe ve E-posta',
        'Biyografi ve Tezkire',
        'Mülakat ve Röportaj',
      ],
      ['Metin Türleri'],
    ),
    Unite(
      'İlk Dönem Türk Edebiyatı',
      ['Koşuk', 'Destan', 'Orhun Abideleri', "Dîvânu Lugâti't-Türk"],
      ['İslamiyet Öncesi Türk Edebiyatı'],
    ),
    Unite('Halk Edebiyatı', [
      'Türkü, Koşma ve Ninni',
      'Halk Hikâyesi',
      'Dede Korkut Hikâyeleri',
    ]),
    Unite('Divan Edebiyatı', ['Gazel', 'Mesnevi']),
    Unite('Yenileşme Dönemi Türk Edebiyatı', [
      'Tanzimat Edebiyatı',
      'Servetifünun Edebiyatı',
      'Fecriati Edebiyatı',
    ]),
    Unite('Cumhuriyet Dönemi Türk Edebiyatı', [
      'Saf Şiir',
      'Cumhuriyet Dönemi Şiiri',
      'Cumhuriyet Dönemi Hikâye ve Romanı',
      'Türk Dünyası Edebiyatı',
    ]),
  ],
  'Tarih': [
    Unite('Değişen Dünyada Osmanlı (1683-1789)', [
      '1683-1789 Siyasi ve Askerî Mücadeleler',
      'Lale Devri',
      '1755 Lizbon ve 1766 İstanbul Depremleri',
      'Sanayi Devrimi',
    ]),
    Unite('Dönüşüm Sürecinde Osmanlı (1789-1908)', [
      "Fransız İhtilali'nin Etkileri",
      '1789-1908 Siyasi, Askerî ve İdari Gelişmeler',
      '1789-1908 Bilim, Sanat ve Teknoloji',
      "Osmanlı'da Sanayileşme Çabaları",
    ]),
    Unite('Savaşlar Sarmalında Osmanlı (1908-1918)', [
      '1908-1918 Siyasi ve Askerî Gelişmeler',
      'Kitlesel Göç ve Salgınlar',
      "Osmanlı'nın İnsanlık Tarihine Katkıları",
    ]),
    Unite(
      'Modern Türk Devletinin Doğuşu',
      [
        "Mustafa Kemal Paşa'nın Kişiliği",
        "Millî Mücadele'nin Hazırlık Süreci",
        'Millî Mücadele Muharebeleri ve Diplomasi',
        'Atatürk Dönemi İç Siyaset',
        'Atatürk Dönemi Dış Siyaset',
      ],
      ['Milli Mücadele'],
    ),
    Unite(
      'Türk İnkılabı ve Atatürkçülük',
      [
        'Siyasi Alanda İnkılaplar',
        'Toplum, Hukuk ve Sağlık Alanında İnkılaplar',
        'Ekonomi Alanında İnkılaplar',
        'Eğitim, Bilim ve Kültür Alanında İnkılaplar',
        'Atatürk İlkeleri',
      ],
      ['Atatürk İlke ve İnkılapları'],
    ),
    Unite("II. Dünya Savaşı'ndan Küreselleşmeye Türkiye", [
      "II. Dünya Savaşı'nın Neden ve Sonuçları",
      "II. Dünya Savaşı'nda Türkiye",
      "Soğuk Savaş'tan İtibaren Türk Dış Politikası",
      "Soğuk Savaş'tan İtibaren Demokratikleşme",
      "Soğuk Savaş'tan İtibaren Toplum ve Ekonomi",
      "Soğuk Savaş'tan İtibaren Bilim, Kültür ve Spor",
    ]),
  ],
  'Coğrafya': [
    Unite('Coğrafya Bilimi ve Bilgi Teknolojileri', [
      'Mekânsal Sorunlar ve Coğrafya Bilimi',
      'Geleceğin Dünyasında Coğrafya',
      'Web Tabanlı CBS Uygulamaları',
      'Tematik Haritalar',
    ]),
    Unite('Doğal Sistemler: Su, Toprak ve Bitki', [
      'Su Kaynakları',
      "Türkiye'deki Su Kaynakları",
      'Toprak Oluşumu',
      "Türkiye'de Toprakların Kullanımı",
      'Bitki Türlerinin Çeşitliliği ve Dağılışı',
    ]),
    Unite('Beşerî Sistemler: Yerleşme ve Kültür', [
      'Yerleşmelerin Mekânsal Organizasyonu',
      'Yerleşmelerin Etki Alanları',
      'Kültür ve Mekân Etkileşimi',
      'Kültürel Peyzaj ve Sürdürülebilirlik',
    ]),
    Unite('Ekonomi: Tarım, Maden, Enerji ve Sanayi', [
      'Tarımsal Faaliyetler ve Gıda Güvencesi',
      'Tarımda Sürdürülebilirlik',
      'Stratejik ve Kritik Madenler',
      'Enerji Kaynakları',
      'Sanayileşmenin Mekânsal Etkileri',
    ]),
    Unite(
      'Ekonomi: Ulaşım, Ticaret ve Turizm',
      ['Ulaşım Sistemleri', 'Küresel Ticaret', 'Turizm Faaliyetleri'],
      ['Ulaşım ve Ticaret'],
    ),
    Unite(
      'Afetler ve Sürdürülebilir Çevre',
      [
        'Gezegen Sınırı',
        'Küresel İklim Değişikliği',
        "Türkiye'de Suyun Sürdürülebilir Kullanımı",
        "Türkiye'de Toprağın Sürdürülebilir Kullanımı",
        "Türkiye'de Bitki Türlerinin Değişimi",
        'Çevre Politikaları ve Çözümler',
        'Çevre Örgütleri ve Anlaşmaları',
        'Ortak Doğal ve Kültürel Miras',
      ],
      ['Çevre Sorunları'],
    ),
    Unite(
      'Bölgeler, Ülkeler ve Küresel Bağlantılar',
      [
        "Türkiye'nin Kültürel Hinterlandı",
        'Örnek Ülkelerde Tarım ve Sanayi',
        'Örnek Ülkelerde Maden ve Enerji',
        'Örnek Ülkelerde Ulaşım, Ticaret ve Turizm',
        'Uluslararası Birliktelik ve Anlaşmazlıklar',
      ],
      ['Küresel ve Bölgesel Örgütler'],
    ),
  ],
  'Felsefe Grubu': [
    Unite('Felsefe: Çevre Sorunları', [
      'Çevre ve İnsan İlişkisi',
      'Çevre Etiği',
    ]),
    Unite('Felsefe: Teknoloji ve Hayat', [
      'Teknoloji ve İnsan Hayatı',
      'Teknoloji ve Ontolojik Problemler',
      'Teknoloji ve Aksiyolojik Problemler',
    ]),
    Unite('Felsefe: Akıl ve İnanç', [
      'Akıl-İnanç Soruları ve Problemleri',
      'Akıl-İnanç Görüş ve Argümanları',
    ]),
    Unite('Felsefe: Edebiyat ve Felsefe', [
      'Edebiyat ve Felsefe İlişkisi',
      'Edebî Unsurlara Felsefi Bakış',
    ]),
    Unite('Felsefe: Hayatın Anlamı', [
      'Mutluluk ve Hayat İlişkisi',
      'Varoluş ve Kendi Olma',
      'Hayatın Anlamına Yönelik Görüşler',
    ]),
    Unite('Felsefe: Hukuk ve Felsefe', [
      'Hukuk ve İnsan',
      'Hukukun Gereği ve Kaynağı',
      'Ahlak-Hukuk İlişkisi',
    ]),
    Unite('Mantık: Mantığın Doğası', [
      'Bilim Olarak Mantık',
      'Mantığın Tarihsel Gelişimi',
      'Mantığın Temel Kavramları',
    ]),
    Unite(
      'Mantık: Aristotelesçi Mantık',
      ['Kavram ve Terim', 'Önerme', 'Çıkarım'],
      ['Klasik Mantık'],
    ),
    Unite(
      'Mantık: Sembolik Mantık',
      [
        'Sembolik Mantığın Özellikleri ve Önemi',
        'Eklemler Mantığı',
        'Niceleme (Yüklemler) Mantığı',
      ],
      ['Sembolik Mantık'],
    ),
    Unite('Mantık: Mantık Çeşitleri ve Uygulamaları', [
      'Mantığın Uygulamalı Alanları',
      'Mantık Çeşitleri',
      'Mantığın Günlük Hayattaki Yeri',
    ]),
    Unite(
      'Psikoloji: Psikoloji ile Tanışma',
      [
        'Psikolojinin Konusu ve Amaçları',
        'Psikolojinin Alt Dalları',
        'Psikolojinin Yöntem ve Teknikleri',
      ],
      ['Psikoloji Bilimini Tanıma'],
    ),
    Unite('Psikoloji: Gelişimi Anlamak', [
      'Gelişim Dönemleri',
      'Gelişim Görevleri',
      'İnsan Zekâsı ve Yapay Zekâ',
      'Kişilik ve Benlik',
    ]),
    Unite(
      'Psikoloji: Nasıl Öğreniriz?',
      [
        'Öğrenmeyi Etkileyen Etmenler',
        'Öğrenme Türleri',
        'İnsan Öğrenmesi ve Makine Öğrenmesi',
      ],
      ['Öğrenme, Bellek, Düşünme'],
    ),
    Unite(
      'Psikoloji: Bireysel ve Sosyal Uyum',
      [
        'Uyum Sorunları',
        'Uyum Sağlamaya Yönelik Yaklaşımlar',
        'Tutum ve Sosyal Davranışlar',
      ],
      ['Ruh Sağlığının Temelleri'],
    ),
    Unite(
      'Sosyoloji: Sosyolojinin Doğuşu',
      [
        'Sosyolojinin Ortaya Çıkışı',
        'Sosyolojik Düşünme Biçimi',
        'Sosyolojinin Yöntemleri',
      ],
      ['Sosyolojiye Giriş'],
    ),
    Unite("Sosyoloji: Türkiye'de Modernleşme", [
      "Osmanlı'dan Cumhuriyet'e Modernleşme",
      "Türkiye'de Sosyolojinin Gelişimi",
      "Türkiye'de Sosyoloji-Edebiyat İlişkisi",
    ]),
    Unite(
      'Sosyoloji: Kültür ve Toplumsal Yapı',
      ['Kültür', 'Toplumsal Yapı', 'Toplumsal Tabakalaşma ve Hareketlilik'],
      ['Toplumsal Yapı ve Değişme'],
    ),
    Unite(
      'Sosyoloji: Toplumsal Kurumlar',
      [
        'Aile',
        'Eğitim',
        'Din',
        'Ekonomi',
        'Siyaset',
        'Toplumsal Kurumların İlişkileri',
      ],
      ['Toplumsal Kurumlar'],
    ),
    Unite('Sosyoloji: Güncel Meseleler', [
      'İslam Karşıtlığı',
      'Küreselleşmenin Toplumsal Etkileri',
      'Yapay Zekâ Kaynaklı Toplumsal Sorunlar',
      'Bilim ve Toplum İlişkisi',
    ]),
  ],
  'Din Kültürü': [
    Unite('Kader, İrade ve Sorumluluk', [
      'İnsan ve Kader',
      'Akıl, İrade ve Sorumluluk',
    ]),
    Unite(
      'Din, Felsefe, Bilim ve Sanat',
      ['Din Kavramı', 'Din, Felsefe ve Bilim İlişkisi', 'Din ve Sanat'],
      ['İslam ve Bilim'],
    ),
    Unite('İslam Medeniyeti ve Gönül Coğrafyamız', [
      'Medeniyetin Oluşumu',
      'İslam Medeniyetinin İzleri',
      'İslam Medeniyetinin Bugünü ve Geleceği',
    ]),
    Unite('İnançla İlgili Meseleler', [
      'İnançla İlgili Felsefi Yaklaşımlar',
      'Kötülük Problemi',
      'Yeni Dinî Hareketler ve Din İstismarı',
    ]),
    Unite('Yahudilik ve Hristiyanlık', ['Yahudilik', 'Hristiyanlık']),
    Unite("Kur'an-ı Kerim", [
      "Kur'an-ı Kerim'in Tarihi",
      "Kur'an'ın Ana Konuları ve Özellikleri",
      "Kur'an'ın Anlaşılmasında Temel İlkeler",
      "Kur'an-ı Kerim ve Kültürümüz",
    ]),
    Unite('Din ve Aile', [
      "İslam'da Aile",
      'Aile İçi İletişim',
      'Aile ve Ahlaki Değerler',
    ]),
    Unite(
      'Güncel Dinî Meseleler',
      [
        'Dinî Meselelerin Çözüm Yöntemleri',
        'Gıda Maddeleriyle İlgili Meseleler',
        'Bağımlılıkla İlgili Meseleler',
        'Günlük Hayatla İlgili Meseleler',
      ],
      ['Güncel Dini Meseleler'],
    ),
    Unite(
      'Tasavvufi Yorumlar',
      [
        'Tasavvufi Düşüncenin Oluşumu',
        'Tasavvufi Düşüncenin Ahlaki Boyutu',
        'Kültürümüzde Etkin Tasavvufi Yorumlar',
        'Alevilik-Bektaşilikte Temel Kavramlar ve Cem Erkânı',
      ],
      ['İslam Düşüncesinde Tasavvufi Yorumlar'],
    ),
    Unite('Hint ve Çin Dinleri', [
      'Hinduizm',
      'Budizm',
      'Sihizm',
      'Konfüçyanizm',
      'Taoizm',
    ]),
  ],
};
