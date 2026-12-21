import 'dart:math' as math;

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

/// Blokun yerleşimi: gün sütununun yatay payı [sol, sag) (0–1), çizim sırası
/// [katman] (büyük olan üstte) ve başka bir görevin içinde olup olmadığı.
class Yerlesim {
  const Yerlesim(this.sol, this.sag, {this.katman = 0, this.ic = false});
  final double sol;
  final double sag;
  final int katman;
  final bool ic;

  double get genislik => sag - sol;

  @override
  bool operator ==(Object other) =>
      other is Yerlesim &&
      (other.sol - sol).abs() < 1e-9 &&
      (other.sag - sag).abs() < 1e-9 &&
      other.katman == katman &&
      other.ic == ic;
  @override
  int get hashCode =>
      Object.hash((sol * 1e6).round(), (sag * 1e6).round(), katman, ic);
  @override
  String toString() =>
      'Yerlesim(${sol.toStringAsFixed(3)}–${sag.toStringAsFixed(3)}, '
      'katman $katman${ic ? ', iç' : ''})';
}

/// İç içe görevin en az genişliği (gün sütununun payı).
const _enAzIcGenislik = 0.4;

/// Yerleşmiş bir blok.
class _Yer {
  _Yer(this.b, this.sol, this.sag, this.derinlik);
  final Blok b;
  final double sol;
  final double sag;
  final int derinlik;
}

/// Çakışan blokları Google Takvim gibi yerleştirir:
/// - Başlangıçları birbirine [esikDk]'dan yakın olan çakışan görevler yan yana
///   durur (üsttekinin başlığı kapanmasın diye).
/// - Daha önce başlamış bir görevin süresi içinde başlayan görev, o görevin
///   içinde, [girinti] kadar sağa kaymış olarak üstte çizilir; uzun görev tam
///   genişlikte kalır. İç içe görevin içine de aynı kuralla görev girebilir.
Map<String, Yerlesim> bloklariYerlestir(
  List<Blok> bloklar, {
  int esikDk = 15,
  double girinti = 0.12,
}) {
  final sirali = [...bloklar]
    ..sort((a, b) {
      var c = a.bas.compareTo(b.bas);
      if (c != 0) return c;
      c = b.son.compareTo(a.son);
      return c != 0 ? c : a.id.compareTo(b.id);
    });
  final sonuc = <String, Yerlesim>{};
  final yerlesen = <_Yer>[];
  var katman = 0;
  var i = 0;
  while (i < sirali.length) {
    // Yan yana duracak grup: art arda, birbirine yakın başlayan ve gruptan
    // biriyle çakışan bloklar.
    final grup = [sirali[i]];
    var j = i + 1;
    while (j < sirali.length) {
      final b = sirali[j];
      if (b.bas - grup.last.bas >= esikDk) break;
      if (!grup.any((g) => g.son > b.bas)) break;
      grup.add(b);
      j++;
    }
    i = j;

    // Grubun içine gireceği görev: ilk bloğun başladığı anda süren görevler
    // arasından en içteki (sonra en uzun süren, sonra en geç başlayan).
    final ilk = grup.first;
    _Yer? ana;
    for (final p in yerlesen) {
      if (p.b.son <= ilk.bas) continue;
      if (ana == null) {
        ana = p;
        continue;
      }
      final a = ana;
      final kapsar = p.b.son >= ilk.son;
      final aKapsar = a.b.son >= ilk.son;
      if (p.derinlik != a.derinlik) {
        if (p.derinlik > a.derinlik) ana = p;
      } else if (kapsar != aKapsar) {
        if (kapsar) ana = p;
      } else if (p.b.bas != a.b.bas) {
        if (p.b.bas > a.b.bas) ana = p;
      } else if (p.sol > a.sol) {
        ana = p;
      }
    }
    var sol = 0.0, sag = 1.0, derinlik = 0;
    if (ana != null) {
      sag = ana.sag;
      sol = ana.sol + girinti;
      // Çok iç içe girince görev daralıp okunmaz olmasın.
      if (sag - sol < _enAzIcGenislik) {
        sol = (sag - _enAzIcGenislik).clamp(ana.sol, sag);
      }
      derinlik = ana.derinlik + 1;
    }

    // Grup içinde sütunlar: boşalan sütun yeniden kullanılır.
    final sutunSonlari = <int>[];
    final sutunu = <int>[];
    for (final b in grup) {
      var s = sutunSonlari.indexWhere((son) => son <= b.bas);
      if (s == -1) {
        s = sutunSonlari.length;
        sutunSonlari.add(b.son);
      } else {
        sutunSonlari[s] = b.son;
      }
      sutunu.add(s);
    }
    final w = (sag - sol) / sutunSonlari.length;
    for (final (k, b) in grup.indexed) {
      final bSol = sol + sutunu[k] * w;
      final y = _Yer(b, bSol, bSol + w, derinlik);
      yerlesen.add(y);
      sonuc[b.id] = Yerlesim(
        bSol,
        bSol + w,
        katman: katman++,
        ic: derinlik > 0,
      );
    }
  }
  return sonuc;
}

/// Yan yana durma eşiği: üstteki görevin başlık satırı (yaklaşık 14 piksel)
/// görünecek kadar fark varsa iç içe çizilir. Saat yüksekliğine göre
/// 15–30 dakika.
int icIceEsigi(double saatYuksekligi) {
  final dk = 14 / saatYuksekligi * 60;
  return ((dk / 5).ceil() * 5).clamp(15, 30);
}

/// Görevin ekranda kapladığı süre: süresi yoksa 30 dk, gün sonunu aşmaz.
int gorunenSon(int bas, int? sure) =>
    bas + ((sure == null || sure <= 0) ? 30 : sure).clamp(15, enCokSureDk);

/// Bir görev en çok 24 saat sürer. Gece yarısını geçen görev ertesi günün
/// başında devam eder (Google Takvim gibi).
const enCokSureDk = 24 * 60;

/// Görev gece yarısını geçip ertesi güne taşıyor mu.
bool geceyiGecer(int bas, int? sure) => gorunenSon(bas, sure) > 24 * 60;

/// Bir günün ızgarasındaki parçalar: (gün farkı, başlangıç, bitiş). Gece
/// yarısını geçen görevin ikinci parçası ertesi gün 00:00'da başlar.
List<(int, int, int)> gunParcalari(int bas, int son) => [
  (0, bas, math.min(son, 24 * 60)),
  if (son > 24 * 60) (1, 0, son - 24 * 60),
];

/// "16:00 – 17:00". [uzun] ise ertesi güne taşan görevde
/// "23:00 – 07:00 (ertesi gün)".
String saatAraligi(int bas, int? sure, {bool uzun = false}) {
  if (sure == null || sure <= 0) return dakikaSaatYaz(bas);
  final son = bas + sure;
  final metin = '${dakikaSaatYaz(bas)} – ${dakikaSaatYaz(son)}';
  return uzun && son > 24 * 60 ? '$metin (ertesi gün)' : metin;
}
