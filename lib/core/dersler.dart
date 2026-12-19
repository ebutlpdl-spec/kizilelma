/// Dersler, konu listeleri ve deneme yapısı.
/// NOT: Konu listeleri güncel YKS müfredatına göre hazırlandı; ILERLEME.md'de
/// "kontrol edilecek" olarak işaretli. Değiştirmek için sadece bu dosya yeter.
library;

const alanlar = ['TYT', 'AYT'];

const _tytKonular = <String, List<String>>{
  'Türkçe': [
    'Sözcükte Anlam',
    'Cümlede Anlam',
    'Paragraf',
    'Ses Bilgisi',
    'Yazım Kuralları',
    'Noktalama İşaretleri',
    'Sözcükte Yapı ve Ekler',
    'İsimler',
    'Sıfatlar',
    'Zamirler',
    'Zarflar',
    'Edat, Bağlaç, Ünlem',
    'Fiiller ve Kip',
    'Ek Fiil',
    'Fiilimsiler',
    'Fiilde Çatı',
    'Cümlenin Ögeleri',
    'Cümle Türleri',
    'Anlatım Bozuklukları',
  ],
  'Matematik': [
    'Temel Kavramlar',
    'Sayı Basamakları',
    'Bölme ve Bölünebilme',
    'EBOB - EKOK',
    'Rasyonel Sayılar',
    'Basit Eşitsizlikler',
    'Mutlak Değer',
    'Üslü Sayılar',
    'Köklü Sayılar',
    'Çarpanlara Ayırma',
    'Oran - Orantı',
    'Denklem Çözme',
    'Sayı Problemleri',
    'Kesir Problemleri',
    'Yaş Problemleri',
    'İşçi Problemleri',
    'Hareket Problemleri',
    'Yüzde, Kâr - Zarar Problemleri',
    'Karışım Problemleri',
    'Grafik Problemleri',
    'Rutin Olmayan Problemler',
    'Kümeler',
    'Mantık',
    'Fonksiyonlar',
    'Polinomlar',
    'İkinci Dereceden Denklemler',
    'Permütasyon',
    'Kombinasyon',
    'Olasılık',
    'Veri ve İstatistik',
  ],
  'Geometri': [
    'Doğruda ve Üçgende Açılar',
    'Dik Üçgen',
    'İkizkenar ve Eşkenar Üçgen',
    'Üçgende Alan',
    'Açıortay',
    'Kenarortay',
    'Üçgende Benzerlik',
    'Açı - Kenar Bağıntıları',
    'Çokgenler',
    'Dörtgenler',
    'Yamuk',
    'Paralelkenar',
    'Eşkenar Dörtgen',
    'Dikdörtgen',
    'Kare',
    'Deltoid',
    'Çemberde Açı',
    'Çemberde Uzunluk',
    'Dairede Alan',
    'Noktanın Analitiği',
    'Doğrunun Analitiği',
    'Katı Cisimler',
  ],
  'Fizik': [
    'Fizik Bilimine Giriş',
    'Madde ve Özellikleri',
    'Hareket ve Kuvvet',
    'İş, Güç ve Enerji',
    'Isı, Sıcaklık ve Genleşme',
    'Elektrostatik',
    'Elektrik Akımı ve Devreler',
    'Manyetizma',
    'Basınç',
    'Kaldırma Kuvveti',
    'Dalgalar',
    'Optik',
  ],
  'Kimya': [
    'Kimya Bilimi',
    'Atom ve Periyodik Sistem',
    'Kimyasal Türler Arası Etkileşimler',
    'Maddenin Halleri',
    'Doğa ve Kimya',
    'Kimyanın Temel Kanunları',
    'Mol ve Kimyasal Hesaplamalar',
    'Karışımlar',
    'Asitler, Bazlar ve Tuzlar',
    'Kimya Her Yerde',
  ],
  'Biyoloji': [
    'Canlıların Ortak Özellikleri',
    'Canlıların Temel Bileşenleri',
    'Hücre ve Organeller',
    'Madde Geçişleri',
    'Canlıların Sınıflandırılması',
    'Mitoz ve Eşeysiz Üreme',
    'Mayoz ve Eşeyli Üreme',
    'Kalıtım',
    'Ekosistem Ekolojisi',
    'Güncel Çevre Sorunları',
  ],
  'Tarih': [
    'Tarih ve Zaman',
    'İnsanlığın İlk Dönemleri',
    'Orta Çağda Dünya',
    'İlk ve Orta Çağlarda Türk Dünyası',
    'İslam Medeniyetinin Doğuşu',
    'İlk Türk İslam Devletleri',
    'Selçuklu Türkiyesi',
    'Beylikten Devlete Osmanlı',
    'Dünya Gücü Osmanlı',
    'Arayış Yılları (17. Yüzyıl)',
    '18. Yüzyılda Değişim ve Diplomasi',
    'En Uzun Yüzyıl (19. Yüzyıl)',
    '20. Yüzyıl Başlarında Osmanlı',
    'Milli Mücadele',
    'Atatürkçülük ve Türk İnkılabı',
  ],
  'Coğrafya': [
    'Doğa ve İnsan',
    'Dünyanın Şekli ve Hareketleri',
    'Coğrafi Konum',
    'Harita Bilgisi',
    'Atmosfer ve Sıcaklık',
    'Basınç ve Rüzgârlar',
    'Nem ve Yağış',
    'İklim Tipleri',
    'Yerin Şekillenmesi',
    'Su, Toprak ve Bitki',
    'Nüfus',
    'Göç',
    'Yerleşme',
    'Türkiye\'nin Yer Şekilleri',
    'Ekonomik Faaliyetler',
    'Bölgeler',
    'Uluslararası Ulaşım Hatları',
    'Çevre ve Toplum',
    'Doğal Afetler',
  ],
  'Felsefe': [
    'Felsefeyi Tanıma',
    'Felsefe ile Düşünme',
    'Varlık Felsefesi',
    'Bilgi Felsefesi',
    'Bilim Felsefesi',
    'Ahlak Felsefesi',
    'Din Felsefesi',
    'Siyaset Felsefesi',
    'Sanat Felsefesi',
  ],
  'Din Kültürü': [
    'Bilgi ve İnanç',
    'Din ve İslam',
    'İslam ve İbadet',
    'Gençlik ve Değerler',
    'Gönül Coğrafyamız',
    'Allah İnsan İlişkisi',
    'Hz. Muhammed',
    'Vahiy ve Akıl',
    'İslam Düşüncesinde Yorumlar',
  ],
};

const _aytKonular = <String, List<String>>{
  'Matematik': [
    'Fonksiyonlar',
    'Polinomlar',
    'İkinci Dereceden Denklemler',
    'Eşitsizlikler',
    'Parabol',
    'Permütasyon, Kombinasyon, Binom',
    'Olasılık',
    'Trigonometri',
    'Logaritma',
    'Diziler',
    'Limit ve Süreklilik',
    'Türev',
    'İntegral',
  ],
  'Geometri': [
    'Üçgenler',
    'Çokgenler ve Dörtgenler',
    'Çember ve Daire',
    'Noktanın ve Doğrunun Analitiği',
    'Dönüşüm Geometrisi',
    'Çemberin Analitiği',
    'Katı Cisimler',
  ],
  'Fizik': [
    'Vektörler',
    'Bağıl Hareket',
    'Newton\'un Hareket Yasaları',
    'Bir Boyutta Sabit İvmeli Hareket',
    'İki Boyutta Hareket (Atışlar)',
    'Enerji ve Hareket',
    'İtme ve Momentum',
    'Tork ve Denge',
    'Kütle Merkezi',
    'Basit Makineler',
    'Elektriksel Kuvvet ve Alan',
    'Elektriksel Potansiyel',
    'Düzgün Elektrik Alan ve Sığa',
    'Manyetizma ve Elektromanyetik İndükleme',
    'Alternatif Akım ve Transformatörler',
    'Çembersel Hareket',
    'Basit Harmonik Hareket',
    'Dalga Mekaniği',
    'Atom Fiziği ve Radyoaktivite',
    'Modern Fizik',
    'Modern Fiziğin Teknolojideki Uygulamaları',
  ],
  'Kimya': [
    'Modern Atom Teorisi',
    'Gazlar',
    'Sıvı Çözeltiler ve Çözünürlük',
    'Kimyasal Tepkimelerde Enerji',
    'Kimyasal Tepkimelerde Hız',
    'Kimyasal Tepkimelerde Denge',
    'Asit - Baz Dengesi',
    'Çözünürlük Dengesi',
    'Kimya ve Elektrik',
    'Karbon Kimyasına Giriş',
    'Organik Bileşikler',
    'Enerji Kaynakları ve Bilimsel Gelişmeler',
  ],
  'Biyoloji': [
    'Sinir Sistemi',
    'Endokrin Sistem',
    'Duyu Organları',
    'Destek ve Hareket Sistemi',
    'Sindirim Sistemi',
    'Dolaşım ve Bağışıklık Sistemi',
    'Solunum Sistemi',
    'Boşaltım Sistemi',
    'Üreme Sistemi ve Embriyonik Gelişim',
    'Komünite ve Popülasyon Ekolojisi',
    'Nükleik Asitler ve Genetik Şifre',
    'Protein Sentezi',
    'Canlılık ve Enerji',
    'Fotosentez ve Kemosentez',
    'Hücresel Solunum',
    'Bitki Biyolojisi',
    'Canlılar ve Çevre',
  ],
  'Edebiyat': [
    'Anlam Bilgisi',
    'Şiir Bilgisi',
    'Edebi Sanatlar',
    'Metin Türleri',
    'İslamiyet Öncesi Türk Edebiyatı',
    'Geçiş Dönemi Türk Edebiyatı',
    'Halk Edebiyatı',
    'Divan Edebiyatı',
    'Tanzimat Edebiyatı',
    'Servet-i Fünun ve Fecr-i Ati',
    'Milli Edebiyat',
    'Cumhuriyet Dönemi Türk Edebiyatı',
    'Edebi Akımlar',
    'Dünya Edebiyatı',
  ],
  'Tarih': [
    'Tarih Bilimi ve İlk Çağ',
    'Türk-İslam Devletleri',
    'Osmanlı Kuruluş ve Yükselme',
    'Osmanlı Duraklama ve Gerileme',
    'Osmanlı Dağılma Dönemi',
    'Milli Mücadele',
    'Atatürk İlke ve İnkılapları',
    'İki Savaş Arası Dönem',
    'II. Dünya Savaşı',
    'Soğuk Savaş Dönemi',
    'Yumuşama Dönemi ve Sonrası',
    'Küreselleşen Dünya',
    'Türk Kültür ve Medeniyet Tarihi',
  ],
  'Coğrafya': [
    'Ekosistemler',
    'Nüfus Politikaları',
    'Türkiye\'de Nüfus ve Yerleşme',
    'Ekonomik Faaliyetler ve Doğal Kaynaklar',
    'Türkiye Ekonomisi',
    'Türkiye\'de Tarım, Hayvancılık ve Ormancılık',
    'Türkiye\'de Madenler ve Enerji',
    'Türkiye\'de Sanayi',
    'Ulaşım ve Ticaret',
    'Turizm',
    'Bölgesel Kalkınma Projeleri',
    'Küresel ve Bölgesel Örgütler',
    'Kültür Bölgeleri',
    'Çevre Sorunları',
    'Doğal Afetler',
  ],
  'Felsefe Grubu': [
    'Klasik Mantık',
    'Sembolik Mantık',
    'Psikoloji Bilimini Tanıma',
    'Psikolojinin Temel Süreçleri',
    'Öğrenme, Bellek, Düşünme',
    'Ruh Sağlığının Temelleri',
    'Sosyolojiye Giriş',
    'Birey ve Toplum',
    'Toplumsal Yapı ve Değişme',
    'Toplumsal Kurumlar',
    'MÖ 6. Yüzyıl - MS 2. Yüzyıl Felsefesi',
    'MS 2. - 15. Yüzyıl Felsefesi',
    '15. - 17. Yüzyıl Felsefesi',
    '18. - 19. Yüzyıl Felsefesi',
    '20. Yüzyıl Felsefesi',
  ],
  'Din Kültürü': [
    'Dünya ve Ahiret',
    'Kur\'an\'a Göre Hz. Muhammed',
    'Kur\'an\'da Bazı Kavramlar',
    'İnançla İlgili Meseleler',
    'Yahudilik ve Hristiyanlık',
    'İslam ve Bilim',
    'Anadolu\'da İslam',
    'İslam Düşüncesinde Tasavvufi Yorumlar',
    'Güncel Dini Meseleler',
    'Hint ve Çin Dinleri',
  ],
};

/// Müfredat: Klasik (2018 programı, 2027 YKS'ye kadar) ya da Türkiye Yüzyılı
/// Maarif Modeli (2028 YKS ve sonrası).
enum Mufredat {
  klasik('klasik', 'Klasik'),
  maarif('maarif', 'Maarif');

  const Mufredat(this.kod, this.ad);
  final String kod;
  final String ad;

  /// Kayıtlarda saklanan kod; boş ya da bilinmeyen değer Klasik sayılır.
  static Mufredat koddan(String? k) => k == 'maarif' ? maarif : klasik;
}

// Maarif Modeli konu listeleri.
//
// KAYNAK VE DURUM: MEB'in Türkiye Yüzyılı Maarif Modeli ortaöğretim öğretim
// programlarındaki tema ve ünitelere göre hazırlandı (9-10. sınıf → TYT,
// 11-12. sınıf → AYT). ÖSYM 2028 YKS'nin konu kapsamını henüz açıklamadı;
// açıklayınca bu listeler güncellenecek. ILERLEME.md'de "kontrol edilecek".
// Burada olmayan dersler (Türkçe, Tarih, Coğrafya, Edebiyat, Din Kültürü,
// AYT Felsefe Grubu) için Maarif'te de klasik liste gösterilir.
const _maarifTyt = <String, List<String>>{
  'Matematik': [
    'Sayılar ve Sayı Kümeleri',
    'Üslü ve Köklü İfadeler',
    'Oran, Orantı ve Problemler',
    'Denklemler ve Eşitsizlikler',
    'Fonksiyonlar',
    'Algoritma ve Bilişim',
    'Sayma (Permütasyon ve Kombinasyon)',
    'Veriden Olasılığa',
    'İstatistiksel Araştırma Süreci',
  ],
  'Geometri': [
    'Geometrik Şekiller ve Üçgenler',
    'Eşlik ve Benzerlik',
    'Trigonometriye Giriş',
    'Analitik İnceleme (Nokta ve Doğru)',
  ],
  'Fizik': [
    'Fizik Bilimi ve Kariyer Keşfi',
    'Kuvvet ve Hareket',
    'Akışkanlar',
    'Enerji',
    'Elektrik',
    'Dalgalar',
  ],
  'Kimya': [
    'Kimyanın Günlük Yaşamdaki Yeri ve Güvenlik',
    'Atom Modelleri ve Elektron Dizilimi',
    'Periyodik Özellikler',
    'Kimyasal Bağlar ve Lewis Yapıları',
    'Bileşiklerin Adlandırılması',
    'Kimyasal Tepkimeler ve Türleri',
    'Mol ve Stokiyometri',
    'Gazlar ve İdeal Gaz Denklemi',
    'Sürdürülebilirlik (Nanoparçacıklar, Atık, Atmosfer)',
  ],
  'Biyoloji': [
    'Bilimin Doğası ve Canlıların Ortak Özellikleri',
    'Sınıflandırma ve Biyoçeşitlilik',
    'Hücre ve Organeller',
    'Hücre Zarından Madde Geçişi',
    'Enerji: Fotosentez ve Solunum',
    'Ekoloji',
  ],
  'Felsefe': [
    'Felsefenin Doğası',
    'Felsefe, Mantık ve Argümantasyon',
    'Varlık Felsefesi',
    'Bilgi Felsefesi',
    'Ahlak Felsefesi',
    'Estetik ve Sanat Felsefesi',
    'Siyaset Felsefesi',
    'Din Felsefesi',
    'Bilim Felsefesi',
  ],
};

const _maarifAyt = <String, List<String>>{
  'Matematik': [
    'Trigonometri',
    'Üstel ve Logaritmik Fonksiyonlar',
    'İki Değişkenli İstatistik ve Korelasyon',
    'Diziler',
    'Polinom ve Rasyonel Fonksiyonlar',
    'Limit ve Süreklilik',
    'Türev',
    'Türevin Uygulamaları',
    'Hazır Veriler Üzerinde Çalışma',
  ],
  'Geometri': [
    'Dörtgenler ve Çokgenler',
    'Çember ve Daire',
    'Geometrik Cisimler',
  ],
  'Fizik': [
    'Kuvvet ve Hareket (11. sınıf)',
    'Elektrik ve Manyetizma',
    'Optik',
    'Tork, Denge, İtme ve Momentum',
    'Enerji (12. sınıf)',
    'Dalgalar: Girişim ve Kırınım',
    'Madde ve Doğası (Modern Fizik)',
  ],
  'Kimya': [
    'Tepkimelerde Enerji ve Entalpi',
    'Tepkime Hızı',
    'Kimyasal Denge',
    'Asit-Baz Dengesi',
    'Çözünürlük Dengesi',
    'Redoks ve Elektrokimya',
    'Organik Kimya',
    'Sürdürülebilirlik ve Yeşil Kimya',
  ],
  'Biyoloji': [
    'Tepki: Sinir Sistemi ve Duyu Organları',
    'Tepki: Endokrin Sistem',
    'Homeostazi: Dolaşım, Solunum, Boşaltım, Sindirim',
    'Bağışıklık Sistemi',
    'Üreme: Hücre Bölünmeleri ve Üreme Sistemi',
    'Gen: Kalıtım',
    'Gen: DNA, Protein Sentezi ve Biyoteknoloji',
  ],
};

/// Maarif Modeli'ne göre yapılacak ilk YKS.
const maarifIlkYksYili = 2028;

/// Klasik listede olup Maarif programında yer almayan konular.
const _maarifteOlmayanlar = <String, List<String>>{
  'AYT|Matematik': ['İntegral'],
  'AYT|Geometri': ['Çemberin Analitiği'],
};

/// Alan için dersler (iki müfredatta da aynı).
List<String> dersler(String alan) =>
    (alan == 'AYT' ? _aytKonular : _tytKonular).keys.toList();

/// Ders için konular. Maarif'te ayrı listesi olmayan derste klasik liste döner.
List<String> konular(
  String alan,
  String ders, {
  Mufredat mufredat = Mufredat.klasik,
}) {
  if (mufredat == Mufredat.maarif) {
    final m = (alan == 'AYT' ? _maarifAyt : _maarifTyt)[ders];
    if (m != null) return m;
  }
  return (alan == 'AYT' ? _aytKonular : _tytKonular)[ders] ?? const [];
}

/// Bu dersin Maarif'e göre ayrı bir konu listesi var mı?
bool maarifListesiVar(String alan, String ders) =>
    (alan == 'AYT' ? _maarifAyt : _maarifTyt).containsKey(ders);

/// Maarif programında olmayan (klasikten çıkarılan) konular.
List<String> maarifteOlmayanlar(String alan, String ders) =>
    _maarifteOlmayanlar['$alan|$ders'] ?? const [];

/// Her iki alandaki derslerin birleşimi (defter, kaynak seçimleri için).
List<String> tumDersler() =>
    {..._tytKonular.keys, ..._aytKonular.keys}.toList();

/// Genel denemede bir satır: ders ve soru sayısı.
class DenemeDersi {
  const DenemeDersi(this.ders, this.soru);
  final String ders;
  final int soru;
}

/// Genel denemenin bölümü (çözüm sırası bu bölümlerle kaydedilir).
class DenemeBolumu {
  const DenemeBolumu(this.ad, this.dersler);
  final String ad;
  final List<DenemeDersi> dersler;
  int get soru => dersler.fold(0, (a, d) => a + d.soru);
}

const tytBolumleri = [
  DenemeBolumu('Türkçe', [DenemeDersi('Türkçe', 40)]),
  DenemeBolumu('Sosyal', [
    DenemeDersi('Tarih', 5),
    DenemeDersi('Coğrafya', 5),
    DenemeDersi('Felsefe', 5),
    DenemeDersi('Din Kültürü', 5),
  ]),
  DenemeBolumu('Matematik', [
    DenemeDersi('Matematik', 30),
    DenemeDersi('Geometri', 10),
  ]),
  DenemeBolumu('Fen', [
    DenemeDersi('Fizik', 7),
    DenemeDersi('Kimya', 7),
    DenemeDersi('Biyoloji', 6),
  ]),
];

const aytBolumleri = [
  DenemeBolumu('Edebiyat-Sosyal 1', [
    DenemeDersi('Edebiyat', 24),
    DenemeDersi('Tarih-1', 10),
    DenemeDersi('Coğrafya-1', 6),
  ]),
  DenemeBolumu('Sosyal 2', [
    DenemeDersi('Tarih-2', 11),
    DenemeDersi('Coğrafya-2', 11),
    DenemeDersi('Felsefe Grubu', 12),
    DenemeDersi('Din Kültürü', 6),
  ]),
  DenemeBolumu('Matematik', [
    DenemeDersi('Matematik', 30),
    DenemeDersi('Geometri', 10),
  ]),
  DenemeBolumu('Fen', [
    DenemeDersi('Fizik', 14),
    DenemeDersi('Kimya', 13),
    DenemeDersi('Biyoloji', 13),
  ]),
];

List<DenemeBolumu> denemeBolumleri(String alan) =>
    alan == 'AYT' ? aytBolumleri : tytBolumleri;

/// Branş denemesinde hazır çözüş stratejileri (kullanıcı kendisi de yazabilir).
const hazirStratejiler = [
  'İki tur: önce kolaylar',
  'Baştan sona sırayla',
  'Sondan başa',
];

/// Yanlış sebepleri / hata türleri.
const hataTurleri = ['Bilgi eksiği', 'İşlem hatası', 'Dikkat', 'Süre yetmedi'];
