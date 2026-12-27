import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/kurallar/gunluk_hedef.dart';
import '../core/kurallar/seri.dart';
import '../core/kurallar/uyku.dart';
import '../core/zaman.dart';
import '../servisler/odak_servisi.dart';
import 'saglayicilar.dart';
import 'veritabani.dart';

/// Bir günün odak süreleri (dakika).
class GunSuresi {
  const GunSuresi(this.toplamDk, this.elleDk, this.cikis);

  /// O günün toplam çalışma süresi: odak modunda ölçülen + elle eklenen.
  /// Günlük hedef, seri ve oda bununla hesaplanır.
  final int toplamDk;

  /// Toplamın elle eklenen kısmı (istatistikte ayrıca gösterilir).
  final int elleDk;

  /// O gün odaktan çıkış sayısı.
  final int cikis;
}

/// Gün gün ham toplamlar (saniye): (toplam, elle eklenen, çıkış).
final _hamSurelerProvider = StreamProvider<Map<String, (int, int, int)>>((ref) {
  final db = ref.watch(veritabaniProvider);
  return db
      .customSelect(
        'SELECT gun, '
        'SUM(olculen_sn) AS toplam, '
        'SUM(CASE WHEN elle = 1 THEN olculen_sn ELSE 0 END) AS elle, '
        'SUM(cikis_sayisi) AS cikis '
        'FROM odak_seanslari WHERE silindi = 0 GROUP BY gun',
        readsFrom: {db.odakSeanslari},
      )
      .watch()
      .map(
        (satirlar) => {
          for (final s in satirlar)
            s.read<String>('gun'): (
              s.read<int?>('toplam') ?? 0,
              s.read<int?>('elle') ?? 0,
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
          var (toplam, elle, cikis) = e.value;
          if (ara != null && ara.$1 == e.key) {
            toplam -= ara.$2;
            cikis -= ara.$3;
          }
          return GunSuresi(
            (toplam < 0 ? 0 : toplam) ~/ 60,
            elle ~/ 60,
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

/// İki gün arasındaki (ikisi de dahil) çalışma süresi, derse göre (saniye).
/// Dersi seçilmemiş seanslar null anahtarında.
final dersSureleriProvider =
    StreamProvider.family<Map<String?, int>, (String, String)>((ref, aralik) {
      final db = ref.watch(veritabaniProvider);
      return db
          .customSelect(
            'SELECT ders, SUM(olculen_sn) AS sn FROM odak_seanslari '
            'WHERE silindi = 0 AND gun BETWEEN ? AND ? GROUP BY ders',
            variables: [
              Variable.withString(aralik.$1),
              Variable.withString(aralik.$2),
            ],
            readsFrom: {db.odakSeanslari},
          )
          .watch()
          .map(
            (l) => {
              for (final r in l)
                r.read<String?>('ders'): r.read<int?>('sn') ?? 0,
            },
          );
    });

/// Günlerin çalışma hedefleri (gün → dakika). Silinenler hariç.
final gunlukHedeflerProvider = StreamProvider<Map<String, int>>((ref) {
  final db = ref.watch(veritabaniProvider);
  return (db.select(db.gunlukHedefler)..where((t) => t.silindi.equals(false)))
      .watch()
      .map((l) => {for (final h in l) h.gun: h.hedefDk});
});

/// Bugünün hedefi (dakika): yazılmamışsa Ayarlar'daki en az hedef.
final bugunHedefProvider = Provider<int>((ref) {
  return gununHedefi(
    ref.watch(bugunProvider),
    ref.watch(gunlukHedeflerProvider).value ?? const {},
    ref.watch(ayarProvider).gunlukMinimumDk,
  );
});

/// Çalışma ve uyku serileri, kalan dondurma hakkı.
final serilerProvider = Provider<SeriSonucu>((ref) {
  final bugun = ref.watch(bugunProvider);
  final a = ref.watch(ayarProvider);
  final sureler = ref.watch(gunlukSurelerProvider).value ?? const {};
  final uykular = ref.watch(uykuKayitlariProvider).value ?? const [];
  final tamam = hedefTamamGunler(
    {for (final e in sureler.entries) e.key: e.value.toplamDk},
    ref.watch(gunlukHedeflerProvider).value ?? const {},
    a.gunlukMinimumDk,
    a.enAzHedefGecmisi,
  );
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
    secim: a.dondurma,
  );
});

/// Haftanın (Pazartesi'den) toplam çalışma süresi, dakika.
final haftaDkProvider = Provider<int>((ref) {
  final bugun = ref.watch(bugunProvider);
  final bas = haftaBasi(bugun);
  final sureler = ref.watch(gunlukSurelerProvider).value ?? const {};
  var t = 0;
  for (var i = 0; i < 7; i++) {
    t += sureler[gunEkle(bas, i)]?.toplamDk ?? 0;
  }
  return t;
});
