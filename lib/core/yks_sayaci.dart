import 'zaman.dart';

/// Bir yılın YKS tarihleri. Yeni yıl eklemek için [yksTarihleri] listesine
/// tek satır eklemek yeterli.
class YksSinavi {
  const YksSinavi(this.yil, this.tyt, this.ayt, {this.tahmini = false});
  final int yil;
  final String tyt; // TYT günü (gün anahtarı)
  final String ayt; // AYT ve YDT günü

  /// ÖSYM tarihi henüz açıklamadıysa true; kartta "tahmini" yazar.
  final bool tahmini;
}

/// ÖSYM takvimi.
/// - 2027: TYT 19 Haziran 2027 Cumartesi, AYT/YDT 20 Haziran 2027 Pazar (resmî).
/// - 2028: Maarif müfredatıyla ilk YKS. ÖSYM tarihi henüz açıklamadı
///   (19 Aralık 2026). YKS genelde Haziran'ın üçüncü hafta sonu yapıldığı için
///   17-18 Haziran 2028 tahmini olarak yazıldı. ÖSYM açıklayınca tarihleri
///   düzelt ve `tahmini: true` kısmını sil.
const yksTarihleri = <YksSinavi>[
  YksSinavi(2027, '2027-06-19', '2027-06-20'),
  YksSinavi(2028, '2028-06-17', '2028-06-18', tahmini: true),
];

class YksDurumu {
  const YksDurumu({required this.yil, this.sinav, this.kalanGun});

  /// Sayılan sınav yılı.
  final int yil;

  /// Tarihi biliniyorsa sınav; null ise "Tarih bekleniyor".
  final YksSinavi? sinav;

  /// TYT'ye kalan gün (TYT ile AYT arasında 0).
  final int? kalanGun;

  bool get tarihBelli => sinav != null;
  bool get tahmini => sinav?.tahmini ?? false;
  int get kalanHafta => (kalanGun ?? 0) ~/ 7;
}

/// Listedeki ilk bitmemiş sınava sayar. AYT gününün ertesi günü bir sonraki
/// yıla geçer. Listede sonraki yıl yoksa "tarih bekleniyor" döner.
///
/// [enErkenYil]: Maarif müfredatını seçen biri 2028'den önceki sınavlara
/// girmez; sayaç bu yıldan önceki sınavları atlar.
YksDurumu yksDurumu(
  String bugun, {
  List<YksSinavi> liste = yksTarihleri,
  int enErkenYil = 0,
}) {
  final sirali = [...liste]..sort((a, b) => a.yil.compareTo(b.yil));
  for (final s in sirali) {
    if (s.yil < enErkenYil) continue;
    if (gunFarki(bugun, s.ayt) >= 0) {
      final kalan = gunFarki(bugun, s.tyt);
      return YksDurumu(yil: s.yil, sinav: s, kalanGun: kalan < 0 ? 0 : kalan);
    }
  }
  final sonYil = sirali.isEmpty
      ? int.parse(bugun.substring(0, 4))
      : sirali.last.yil;
  final yil = sonYil + 1 < enErkenYil ? enErkenYil : sonYil + 1;
  return YksDurumu(yil: yil);
}
