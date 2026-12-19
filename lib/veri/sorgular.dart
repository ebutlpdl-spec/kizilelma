import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/kurallar/seri.dart';
import '../core/kurallar/uyku.dart';
import '../core/zaman.dart';
import 'saglayicilar.dart';
import 'veritabani.dart';

/// Bir günün odak süreleri (dakika).
class GunSuresi {
  const GunSuresi(this.olculenDk, this.toplamDk, this.cikis);

  /// Odak modunda ölçülen süre (oda ve seri için).
  final int olculenDk;

  /// Elle eklenenler dahil toplam süre (kişisel istatistik için).
  final int toplamDk;

  /// O gün odaktan çıkış sayısı.
  final int cikis;
}

/// Gün gün odak süreleri.
final gunlukSurelerProvider = StreamProvider<Map<String, GunSuresi>>((ref) {
  final db = ref.watch(veritabaniProvider);
  return db
      .customSelect(
        'SELECT gun, '
        'SUM(CASE WHEN elle = 0 THEN olculen_sn ELSE 0 END) AS olculen, '
        'SUM(olculen_sn) AS toplam, SUM(cikis_sayisi) AS cikis '
        'FROM odak_seanslari WHERE silindi = 0 GROUP BY gun',
        readsFrom: {db.odakSeanslari},
      )
      .watch()
      .map(
        (satirlar) => {
          for (final s in satirlar)
            s.read<String>('gun'): GunSuresi(
              (s.read<int?>('olculen') ?? 0) ~/ 60,
              (s.read<int?>('toplam') ?? 0) ~/ 60,
              s.read<int?>('cikis') ?? 0,
            ),
        },
      );
});

/// Bugünün süreleri.
final bugunSuresiProvider = Provider<GunSuresi>((ref) {
  final bugun = ref.watch(bugunProvider);
  return ref.watch(gunlukSurelerProvider).value?[bugun] ??
      const GunSuresi(0, 0, 0);
});

/// Tamamlanmış uyku kayıtları (yeniden eskiye).
final uykuKayitlariProvider = StreamProvider<List<UykuKaydi>>((ref) {
  final db = ref.watch(veritabaniProvider);
  return (db.select(db.uykuKayitlari)
        ..where((t) => t.silindi.equals(false))
        ..orderBy([(t) => OrderingTerm.desc(t.yatis)]))
      .watch();
});

/// Uyku hedefini tutturan geceler (kalkılan sabahın günü).
final uykuTamamGunlerProvider = Provider<Set<String>>((ref) {
  final a = ref.watch(ayarProvider);
  final kayitlar = ref.watch(uykuKayitlariProvider).value ?? const [];
  return {
    for (final k in kayitlar)
      if (k.kalkis != null &&
          uykuHedefte(
            yatis: k.yatis,
            kalkis: k.kalkis!,
            hedefYatisDk: a.uykuYatisDk,
            hedefKalkisDk: a.uykuKalkisDk,
            toleransDk: a.uykuToleransDk,
          ))
        geceAnahtari(k.kalkis!),
  };
});

/// Çalışma ve uyku serileri, kalan dondurma hakkı.
final serilerProvider = Provider<SeriSonucu>((ref) {
  final bugun = ref.watch(bugunProvider);
  final a = ref.watch(ayarProvider);
  final sureler = ref.watch(gunlukSurelerProvider).value ?? const {};
  final uykular = ref.watch(uykuKayitlariProvider).value ?? const [];
  final minimum = a.gunlukMinimumDk;
  final tamam = {
    for (final e in sureler.entries)
      if (e.value.olculenDk >= minimum && minimum > 0) e.key,
  };
  String? uykuBas;
  for (final k in uykular) {
    if (k.kalkis == null) continue;
    final g = geceAnahtari(k.kalkis!);
    if (uykuBas == null || g.compareTo(uykuBas) < 0) uykuBas = g;
  }
  String? calismaBas = a.baslangicGunu;
  for (final g in sureler.keys) {
    if (calismaBas == null || g.compareTo(calismaBas) < 0) calismaBas = g;
  }
  return serileriHesapla(
    bugun: bugun,
    calismaBaslangici: calismaBas,
    calismaTamamGunler: tamam,
    uykuBaslangici: uykuBas,
    uykuTamamGunler: ref.watch(uykuTamamGunlerProvider),
  );
});

/// Haftanın (Pazartesi'den) ölçülen süresi, dakika.
final haftaOlculenDkProvider = Provider<int>((ref) {
  final bugun = ref.watch(bugunProvider);
  final bas = haftaBasi(bugun);
  final sureler = ref.watch(gunlukSurelerProvider).value ?? const {};
  var t = 0;
  for (var i = 0; i < 7; i++) {
    t += sureler[gunEkle(bas, i)]?.olculenDk ?? 0;
  }
  return t;
});
