import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/kurallar/seri.dart';
import '../core/kurallar/uyku.dart';
import '../core/zaman.dart';
import '../servisler/odak_servisi.dart';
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

/// Gün gün ham toplamlar (saniye): (ölçülen, toplam, çıkış).
final _hamSurelerProvider = StreamProvider<Map<String, (int, int, int)>>((ref) {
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
            s.read<String>('gun'): (
              s.read<int?>('olculen') ?? 0,
              s.read<int?>('toplam') ?? 0,
              s.read<int?>('cikis') ?? 0,
            ),
        },
      );
});

/// Gün gün odak süreleri.
/// Sürmekte olan seansın ara kaydı (oda için sunucuya gider) burada düşülür:
/// ekranlar canlı süreyi odak durumundan kendileri ekler.
final gunlukSurelerProvider = Provider<AsyncValue<Map<String, GunSuresi>>>((
  ref,
) {
  final ham = ref.watch(_hamSurelerProvider);
  final ara = ref.watch(odakProvider.select((d) => d.surenAraKayit));
  return ham.whenData(
    (m) => {
      for (final e in m.entries)
        e.key: () {
          var (olculen, toplam, cikis) = e.value;
          if (ara != null && ara.$1 == e.key) {
            olculen -= ara.$2;
            toplam -= ara.$2;
            cikis -= ara.$3;
          }
          return GunSuresi(
            (olculen < 0 ? 0 : olculen) ~/ 60,
            (toplam < 0 ? 0 : toplam) ~/ 60,
            cikis < 0 ? 0 : cikis,
          );
        }(),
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
