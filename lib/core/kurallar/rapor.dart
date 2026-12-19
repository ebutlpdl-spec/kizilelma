import '../zaman.dart';

/// Haftalık rapor için bir soru kaydının özeti (veritabanından bağımsız).
class SoruOzeti {
  const SoruOzeti({
    required this.gun,
    required this.ders,
    this.konu,
    required this.dogru,
    required this.yanlis,
    required this.bos,
    this.hatalar = const {},
  });
  final String gun;
  final String ders;
  final String? konu;
  final int dogru;
  final int yanlis;
  final int bos;

  /// Hata türü → sayı
  final Map<String, int> hatalar;
  int get toplam => dogru + yanlis + bos;
}

class DonemOzeti {
  const DonemOzeti(this.sureDk, this.soru, this.dogru);
  final int sureDk;
  final int soru;
  final int dogru;

  /// Doğru oranı (0..1); soru yoksa null.
  double? get dogruOrani => soru == 0 ? null : dogru / soru;
}

class HaftalikRapor {
  const HaftalikRapor({
    required this.bu,
    required this.onceki,
    this.enZayifKonu,
    this.enZayifOran,
    this.enSikHata,
    this.enSikHataSayisi = 0,
  });
  final DonemOzeti bu;
  final DonemOzeti onceki;

  /// "Matematik · Problemler"; yeterli veri yoksa null.
  final String? enZayifKonu;
  final double? enZayifOran;
  final String? enSikHata;
  final int enSikHataSayisi;
}

/// En zayıf konu için en az bu kadar soru çözülmüş olmalı.
const enZayifKonuEnAzSoru = 10;

/// Son 7 gün (bugün dahil) ile önceki 7 günü karşılaştırır.
/// [sureler]: gün → toplam çalışma dakikası.
HaftalikRapor haftalikRapor({
  required String bugun,
  required Map<String, int> sureler,
  required List<SoruOzeti> sorular,
}) {
  final buBas = gunEkle(bugun, -6);
  final oncekiBas = gunEkle(bugun, -13);
  bool bu(String g) => g.compareTo(buBas) >= 0 && g.compareTo(bugun) <= 0;
  bool onceki(String g) =>
      g.compareTo(oncekiBas) >= 0 && g.compareTo(buBas) < 0;

  DonemOzeti ozet(bool Function(String) icinde) {
    var sure = 0, soru = 0, dogru = 0;
    sureler.forEach((g, dk) {
      if (icinde(g)) sure += dk;
    });
    for (final s in sorular.where((s) => icinde(s.gun))) {
      soru += s.toplam;
      dogru += s.dogru;
    }
    return DonemOzeti(sure, soru, dogru);
  }

  final konuToplam = <String, int>{};
  final konuDogru = <String, int>{};
  final hata = <String, int>{};
  for (final s in sorular.where((s) => bu(s.gun))) {
    if (s.konu != null && s.konu!.isNotEmpty) {
      final k = '${s.ders} · ${s.konu}';
      konuToplam[k] = (konuToplam[k] ?? 0) + s.toplam;
      konuDogru[k] = (konuDogru[k] ?? 0) + s.dogru;
    }
    s.hatalar.forEach((h, n) {
      if (n > 0) hata[h] = (hata[h] ?? 0) + n;
    });
  }
  String? zayif;
  double? zayifOran;
  for (final k in konuToplam.keys) {
    final t = konuToplam[k]!;
    if (t < enZayifKonuEnAzSoru) continue;
    final o = konuDogru[k]! / t;
    if (zayifOran == null || o < zayifOran) {
      zayif = k;
      zayifOran = o;
    }
  }
  String? sik;
  var sikSayi = 0;
  hata.forEach((h, n) {
    if (n > sikSayi) {
      sik = h;
      sikSayi = n;
    }
  });
  return HaftalikRapor(
    bu: ozet(bu),
    onceki: ozet(onceki),
    enZayifKonu: zayif,
    enZayifOran: zayifOran,
    enSikHata: sik,
    enSikHataSayisi: sikSayi,
  );
}

/// Isı haritası tonu (0..4): çalışılan süreye göre, günlük minimuma oranla.
/// 0: hiç, 1: minimumun yarısından az, 2: minimuma kadar, 3: 1,5 katına kadar, 4: üstü.
int isiTonu(int dk, int minimumDk) {
  if (dk <= 0) return 0;
  final m = minimumDk <= 0 ? 60 : minimumDk;
  if (dk < m / 2) return 1;
  if (dk < m) return 2;
  if (dk < m * 1.5) return 3;
  return 4;
}
