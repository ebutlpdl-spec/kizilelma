import '../zaman.dart';

/// Çalışma ve uyku serisi hesabı (CLAUDE.md bölüm 7).
///
/// - Çalışma serisi: o günkü çalışma süresi (odak + elle eklenen) >= günlük
///   minimum ise +1.
/// - Uyku serisi: yatış ve kalkış hedef ± tolerans içindeyse +1.
/// - Tutturulamayan günde dondurma hakkı varsa otomatik kullanılır, seri
///   bozulmaz. Ayda 3 hak (iki seri ortak kullanır), her ayın 1'inde yenilenir.
/// - Seri zaten 0 ise hak harcanmaz.
/// - Bugün henüz bitmediği için bugün tutturulmadıysa seri bozulmaz.
class SeriSonucu {
  const SeriSonucu({
    required this.calisma,
    required this.uyku,
    required this.kalanHak,
    required this.dondurulanGunler,
    required this.bugunCalismaTamam,
    required this.bugunUykuTamam,
  });

  final int calisma;
  final int uyku;

  /// Bu ay kalan dondurma hakkı.
  final int kalanHak;

  /// Dondurma hakkı kullanılan günler.
  final Set<String> dondurulanGunler;
  final bool bugunCalismaTamam;
  final bool bugunUykuTamam;
}

SeriSonucu serileriHesapla({
  required String bugun,
  required String? calismaBaslangici,
  required Set<String> calismaTamamGunler,
  required String? uykuBaslangici,
  required Set<String> uykuTamamGunler,
  int aylikHak = 3,
}) {
  var calisma = 0;
  var uyku = 0;
  var hak = aylikHak;
  String? ay;
  final dondurulan = <String>{};

  // Başlangıç: iki serinin en erken günü.
  final basla = [calismaBaslangici, uykuBaslangici]
      .whereType<String>()
      .fold<String?>(null, (a, b) => a == null || b.compareTo(a) < 0 ? b : a);

  if (basla != null) {
    for (var gun = basla; gun.compareTo(bugun) < 0; gun = gunEkle(gun, 1)) {
      final buAy = ayAnahtari(gun);
      if (buAy != ay) {
        ay = buAy;
        hak = aylikHak;
      }
      // Önce çalışma serisi
      if (calismaBaslangici != null && gun.compareTo(calismaBaslangici) >= 0) {
        if (calismaTamamGunler.contains(gun)) {
          calisma++;
        } else if (calisma > 0 && hak > 0) {
          hak--;
          dondurulan.add(gun);
        } else {
          calisma = 0;
        }
      }
      // Sonra uyku serisi
      if (uykuBaslangici != null && gun.compareTo(uykuBaslangici) >= 0) {
        if (uykuTamamGunler.contains(gun)) {
          uyku++;
        } else if (uyku > 0 && hak > 0) {
          hak--;
          dondurulan.add(gun);
        } else {
          uyku = 0;
        }
      }
    }
  }
  if (ay != ayAnahtari(bugun)) hak = aylikHak;

  final bugunCalisma = calismaTamamGunler.contains(bugun);
  final bugunUyku = uykuTamamGunler.contains(bugun);
  return SeriSonucu(
    calisma: calisma + (bugunCalisma ? 1 : 0),
    uyku: uyku + (bugunUyku ? 1 : 0),
    kalanHak: hak,
    dondurulanGunler: dondurulan,
    bugunCalismaTamam: bugunCalisma,
    bugunUykuTamam: bugunUyku,
  );
}
