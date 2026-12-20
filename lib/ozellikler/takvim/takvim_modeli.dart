import 'package:material_ui/material_ui.dart';

import '../../core/bicim.dart';
import '../../core/zaman.dart';

/// Takvimin hesap kısmı: renkler, tekrar kuralları, çakışan görevlerin
/// yerleşimi. Ekrandan bağımsız olduğu için testle denetlenir.

/// Görev renkleri. Görevde sırası saklanır; bu yüzden yeni renk hep sona
/// eklenir. Bir derse bağlı rengin adı dersin adıdır. Hepsi beyaz yazıyla
/// en az 4,5:1 kontrast verir.
const gorevRenkleri = <(String, Color)>[
  ('Türkçe · Edebiyat', Color(0xFFC92A2A)),
  ('Turuncu', Color(0xFFC2410C)),
  ('Hardal', Color(0xFF9A5B00)),
  ('Zeytin', Color(0xFF5C7A1F)),
  ('Biyoloji', Color(0xFF237032)),
  ('Kimya', Color(0xFF0B7285)),
  ('Geometri', Color(0xFF1864AB)),
  ('Matematik', Color(0xFF3B5BDB)),
  ('Fizik', Color(0xFF7048E8)),
  ('Pembe', Color(0xFFC2255C)),
  ('Kahve', Color(0xFF8D5524)),
  ('Gri', Color(0xFF5B6070)),
  ('Bordo', Color(0xFF8A1C2E)),
  ('Fuşya', Color(0xFFA3238F)),
  ('Üzüm', Color(0xFF6B2C91)),
  ('Lacivert', Color(0xFF243B8A)),
  ('Turkuaz', Color(0xFF0E7C66)),
  ('Orman', Color(0xFF2F5233)),
  ('Antrasit', Color(0xFF2E3440)),
];

/// Ders seçilince kendiliğinden kullanılan renk (gorevRenkleri sırası).
/// Sosyal dersler (Tarih, Coğrafya, Felsefe, Din Kültürü) kendi rengini
/// almaz; onlarda varsayılan renk kullanılır.
const _dersRenkSirasi = {
  'Türkçe': 0,
  'Edebiyat': 0,
  'Matematik': 7,
  'Geometri': 6,
  'Fizik': 8,
  'Kimya': 5,
  'Biyoloji': 4,
};

/// Dersi olmayan ya da kendi rengi olmayan görevin rengi (gri).
const varsayilanRenk = 11;

/// Renk seçicide sıra: önce derslerin renkleri, sonra diğerleri.
const dersRenkleri = [7, 6, 8, 5, 4, 0];
const digerRenkler = [12, 1, 2, 3, 16, 17, 15, 14, 13, 9, 10, 18, 11];

/// Dersin kendi rengi var mı? (Sosyal derslerde ve derssiz görevde yok.)
bool dersRengiVar(String? ders) => _dersRenkSirasi.containsKey(ders);

/// Görevin renk sırası: elle seçilen, yoksa dersin rengi, yoksa gri.
int renkSirasi({int? renk, String? ders}) {
  if (renk != null && renk >= 0 && renk < gorevRenkleri.length) return renk;
  return _dersRenkSirasi[ders] ?? varsayilanRenk;
}

Color gorevRengi({int? renk, String? ders}) =>
    gorevRenkleri[renkSirasi(renk: renk, ders: ders)].$2;

/// Dakikayı en yakın adıma yuvarlar (varsayılan 15 dk), 0..24 saat içinde.
int yuvarla(num dakika, {int adim = 15, int enCok = 24 * 60}) {
  final y = (dakika / adim).round() * adim;
  return y.clamp(0, enCok);
}

/// Hatırlatma seçenekleri: kaç dakika önce.
const hatirlatmaSecenekleri = [0, 5, 10, 15, 30, 60, 120, 1440];

String hatirlatmaYaz(int dk) {
  if (dk == 0) return 'Tam saatinde';
  if (dk == 1440) return '1 gün önce';
  if (dk % 60 == 0) return '${dk ~/ 60} saat önce';
  return '$dk dakika önce';
}

// ---------------------------------------------------------------- Tekrar

/// Tekrar kuralı. Metin biçimi (veritabanında saklanan):
///   gun          her gün        gun/2  iki günde bir
///   haftaici     hafta içi her gün (Pzt–Cum)
///   hafta:1,3    her hafta Pzt ve Çar (1 = Pazartesi)   hafta:5/2 iki haftada bir
///   ay           her ay aynı gün (o gün olmayan ay atlanır)
class TekrarKurali {
  const TekrarKurali._(this.tur, {this.gunler = const {}, this.aralik = 1});

  const TekrarKurali.hergun({int aralik = 1}) : this._('gun', aralik: aralik);
  const TekrarKurali.haftaici() : this._('haftaici');
  const TekrarKurali.haftalik(Set<int> gunler, {int aralik = 1})
    : this._('hafta', gunler: gunler, aralik: aralik);
  const TekrarKurali.aylik() : this._('ay');

  final String tur;
  final Set<int> gunler;
  final int aralik;

  static TekrarKurali? coz(String? metin) {
    if (metin == null || metin.isEmpty) return null;
    final p = metin.split('/');
    final aralik = p.length > 1 ? (int.tryParse(p[1]) ?? 1).clamp(1, 30) : 1;
    final govde = p[0];
    if (govde == 'gun') return TekrarKurali.hergun(aralik: aralik);
    if (govde == 'haftaici') return const TekrarKurali.haftaici();
    if (govde == 'ay') return const TekrarKurali.aylik();
    if (govde.startsWith('hafta:')) {
      final g = govde
          .substring(6)
          .split(',')
          .map(int.tryParse)
          .whereType<int>()
          .where((x) => x >= 1 && x <= 7)
          .toSet();
      if (g.isEmpty) return null;
      return TekrarKurali.haftalik(g, aralik: aralik);
    }
    return null;
  }

  String get metin {
    final a = aralik > 1 ? '/$aralik' : '';
    return switch (tur) {
      'gun' => 'gun$a',
      'haftaici' => 'haftaici',
      'ay' => 'ay',
      _ => 'hafta:${(gunler.toList()..sort()).join(',')}$a',
    };
  }

  /// Kullanıcıya gösterilen yazı.
  String yazi(String baslangic) {
    switch (tur) {
      case 'gun':
        return aralik == 1 ? 'Her gün' : '$aralik günde bir';
      case 'haftaici':
        return 'Hafta içi her gün';
      case 'ay':
        return 'Her ay ${gunTarihi(baslangic).day}. gün';
      default:
        final adlar = (gunler.toList()..sort()).map(
          (g) => gunler.length > 2 ? kisaGunler[g - 1] : _uzunGunler[g - 1],
        );
        final bas = aralik == 1 ? 'Her hafta' : '$aralik haftada bir';
        return '$bas: ${adlar.join(', ')}';
    }
  }

  /// [baslangic] gününü de sayarak kuralın düştüğü günler, en çok [enCok].
  List<String> gunleri(String baslangic, String bitis, {int enCok = 366}) {
    final sonuc = <String>[];
    final ilkHafta = haftaBasi(baslangic);
    final ilkGun = gunTarihi(baslangic).day;
    for (
      var g = baslangic;
      g.compareTo(bitis) <= 0 && sonuc.length < enCok;
      g = gunEkle(g, 1)
    ) {
      final uygun = switch (tur) {
        'gun' => gunFarki(baslangic, g) % aralik == 0,
        'haftaici' => haftaGunu(g) <= 5,
        'ay' => gunTarihi(g).day == ilkGun,
        _ =>
          gunler.contains(haftaGunu(g)) &&
              (gunFarki(ilkHafta, haftaBasi(g)) ~/ 7) % aralik == 0,
      };
      if (uygun) sonuc.add(g);
    }
    return sonuc;
  }
}

const _uzunGunler = [
  'Pazartesi',
  'Salı',
  'Çarşamba',
  'Perşembe',
  'Cuma',
  'Cumartesi',
  'Pazar',
];

/// Tekrarın varsayılan bitişi: başlangıçtan 3 ay sonra. En uzun 1 yıl.
String varsayilanBitis(String baslangic) => gunEkle(baslangic, 91);
String enGecBitis(String baslangic) => gunEkle(baslangic, 365);

// ------------------------------------------------------------- Yerleşim

/// Saat ızgarasındaki bir görev bloğu (dakika olarak).
class Blok {
  const Blok(this.id, this.bas, this.son);
  final String id;
  final int bas;
  final int son;
}

/// Blokun yerleşimi: kaçıncı sütun, kümede toplam kaç sütun.
class Yerlesim {
  const Yerlesim(this.sutun, this.sutunSayisi);
  final int sutun;
  final int sutunSayisi;

  @override
  bool operator ==(Object other) =>
      other is Yerlesim &&
      other.sutun == sutun &&
      other.sutunSayisi == sutunSayisi;
  @override
  int get hashCode => Object.hash(sutun, sutunSayisi);
  @override
  String toString() => 'Yerlesim($sutun/$sutunSayisi)';
}

/// Çakışan blokları yan yana dizer (Google Takvim gibi). Birbirine değen
/// bloklar bir küme oluşturur; küme içinde her blok, boş olan ilk sütuna
/// yerleşir ve kümenin tüm blokları aynı sütun sayısını paylaşır.
Map<String, Yerlesim> bloklariYerlestir(List<Blok> bloklar) {
  final sirali = [...bloklar]
    ..sort((a, b) {
      final c = a.bas.compareTo(b.bas);
      return c != 0 ? c : b.son.compareTo(a.son);
    });
  final sonuc = <String, Yerlesim>{};
  var kume = <(Blok, int)>[];
  var sutunSonlari = <int>[];
  var kumeSonu = -1;

  void kapat() {
    for (final (b, s) in kume) {
      sonuc[b.id] = Yerlesim(s, sutunSonlari.length);
    }
    kume = [];
    sutunSonlari = [];
    kumeSonu = -1;
  }

  for (final b in sirali) {
    if (kume.isNotEmpty && b.bas >= kumeSonu) kapat();
    var s = sutunSonlari.indexWhere((son) => son <= b.bas);
    if (s == -1) {
      s = sutunSonlari.length;
      sutunSonlari.add(b.son);
    } else {
      sutunSonlari[s] = b.son;
    }
    kume.add((b, s));
    if (b.son > kumeSonu) kumeSonu = b.son;
  }
  kapat();
  return sonuc;
}

/// Görevin ekranda kapladığı süre: süresi yoksa 30 dk, gün sonunu aşmaz.
int gorunenSon(int bas, int? sure) =>
    (bas + ((sure == null || sure <= 0) ? 30 : sure)).clamp(bas + 15, 24 * 60);

/// "16:00 – 17:00"
String saatAraligi(int bas, int? sure) => sure == null || sure <= 0
    ? dakikaSaatYaz(bas)
    : '${dakikaSaatYaz(bas)} – ${dakikaSaatYaz((bas + sure).clamp(0, 24 * 60))}';
