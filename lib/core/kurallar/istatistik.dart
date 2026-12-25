/// İstatistik grafikleri için hesaplar (veritabanından bağımsız, test edilir).
library;

import '../zaman.dart';
import 'gunluk_hedef.dart';
import 'rapor.dart';

/// Son [n] gün (bugün dahil), eskiden yeniye.
List<String> sonGunler(String bugun, int n) => [
  for (var i = n - 1; i >= 0; i--) gunEkle(bugun, -i),
];

/// Bir günün çalışma süresi ve o günün hedefi (dakika).
class GunlukCalisma {
  const GunlukCalisma(this.gun, this.dk, this.hedefDk);
  final String gun;
  final int dk;
  final int hedefDk;
  bool get tamam => hedefDk > 0 && dk >= hedefDk;
}

/// Aralıktaki her günün çalışması ve hedefi. [baslangic]'tan (uygulamanın
/// ilk kullanıldığı gün) önceki günlerin hedefi yok sayılır (0).
List<GunlukCalisma> gunlukCalisma({
  required List<String> gunler,
  required Map<String, int> sureler,
  required Map<String, int> hedefler,
  required int enAzDk,
  Map<String, int> enAzGecmisi = const {},
  String? baslangic,
}) => [
  for (final g in gunler)
    GunlukCalisma(
      g,
      sureler[g] ?? 0,
      baslangic == null || g.compareTo(baslangic) >= 0
          ? gununHedefi(g, hedefler, enAzDk, enAzGecmisi)
          : 0,
    ),
];

/// Kaydı olan en eski gün (çalışma ya da hedef); hiç kayıt yoksa null.
String? ilkKayitGunu(Iterable<String> a, Iterable<String> b) {
  String? ilk;
  for (final g in [...a, ...b]) {
    if (ilk == null || g.compareTo(ilk) < 0) ilk = g;
  }
  return ilk;
}

/// Aralığın özeti: toplam, günlük ortalama, hedefin tutturulduğu gün sayısı.
class AralikOzeti {
  const AralikOzeti(this.toplamDk, this.gunSayisi, this.tamamGun);
  factory AralikOzeti.hesapla(List<GunlukCalisma> l) => AralikOzeti(
    l.fold(0, (t, g) => t + g.dk),
    l.where((g) => g.hedefDk > 0).length,
    l.where((g) => g.tamam).length,
  );
  final int toplamDk;

  /// Hedefi olan gün sayısı (uygulamanın kullanıldığı günler).
  final int gunSayisi;
  final int tamamGun;

  /// Günlük ortalama (kullanılan günlerde, çalışılmayanlar dahil).
  int get ortalamaDk => gunSayisi == 0 ? 0 : (toplamDk / gunSayisi).round();
}

/// Bir günün soru toplamı.
class GunlukSoru {
  const GunlukSoru(this.gun, this.d, this.y, this.b);
  final String gun;
  final int d;
  final int y;
  final int b;
  int get toplam => d + y + b;
}

/// Aralıktaki her günün doğru, yanlış, boş toplamı.
List<GunlukSoru> gunlukSorular(List<SoruOzeti> l, List<String> gunler) {
  final d = <String, int>{}, y = <String, int>{}, b = <String, int>{};
  final kume = gunler.toSet();
  for (final s in l) {
    if (!kume.contains(s.gun)) continue;
    d[s.gun] = (d[s.gun] ?? 0) + s.dogru;
    y[s.gun] = (y[s.gun] ?? 0) + s.yanlis;
    b[s.gun] = (b[s.gun] ?? 0) + s.bos;
  }
  return [
    for (final g in gunler) GunlukSoru(g, d[g] ?? 0, y[g] ?? 0, b[g] ?? 0),
  ];
}

/// Aralıktaki yanlış sebepleri, çoktan aza (sıfır olanlar yok).
List<(String, int)> hataDagilimi(List<SoruOzeti> l, List<String> gunler) {
  final kume = gunler.toSet();
  final t = <String, int>{};
  for (final s in l) {
    if (!kume.contains(s.gun)) continue;
    for (final e in s.hatalar.entries) {
      if (e.value > 0) t[e.key] = (t[e.key] ?? 0) + e.value;
    }
  }
  return [for (final e in t.entries) (e.key, e.value)]
    ..sort((a, b) => b.$2.compareTo(a.$2));
}

/// Son [haftaSayisi] haftanın (pazartesi başlangıçlı) doğru oranı, yüzde.
/// Soru çözülmeyen haftalar atlanır. (hafta başı, yüzde)
List<(String, double)> haftalikDogruOrani(
  List<SoruOzeti> l,
  String bugun, {
  int haftaSayisi = 8,
}) {
  final buHafta = haftaBasi(bugun);
  final ilk = gunEkle(buHafta, -7 * (haftaSayisi - 1));
  final d = <String, int>{}, t = <String, int>{};
  for (final s in l) {
    if (s.gun.compareTo(ilk) < 0 || s.gun.compareTo(bugun) > 0) continue;
    final h = haftaBasi(s.gun);
    d[h] = (d[h] ?? 0) + s.dogru;
    t[h] = (t[h] ?? 0) + s.toplam;
  }
  return [
    for (var i = 0; i < haftaSayisi; i++)
      if ((t[gunEkle(ilk, 7 * i)] ?? 0) > 0)
        (
          gunEkle(ilk, 7 * i),
          d[gunEkle(ilk, 7 * i)]! / t[gunEkle(ilk, 7 * i)]! * 100,
        ),
  ];
}

/// Ders → saniye eşlemesini dakika olarak, çoktan aza sıralar. Dersi
/// seçilmemiş seanslar "Ders seçilmedi" adıyla en sona gelir.
List<(String, int)> dersSureleri(Map<String?, int> saniyeler) {
  final l = [
    for (final e in saniyeler.entries)
      if (e.key != null && e.key!.isNotEmpty && e.value >= 60)
        (e.key!, e.value ~/ 60),
  ]..sort((a, b) => b.$2.compareTo(a.$2));
  final dersiz = (saniyeler[null] ?? 0) + (saniyeler[''] ?? 0);
  if (dersiz >= 60) l.add((dersizDers, dersiz ~/ 60));
  return l;
}

/// Dersi seçilmemiş seansların adı.
const dersizDers = 'Ders seçilmedi';
