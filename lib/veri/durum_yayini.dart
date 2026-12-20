import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/kurallar/deneme.dart';
import '../ozellikler/denemeler/deneme_islemleri.dart';
import '../servisler/odak_servisi.dart';
import 'saglayicilar.dart';
import 'sorgular.dart';

/// Odada görünen anlık durum (sunucudaki "durum" satırı).
/// Sadece şunlar gider: şu an çalışılan ders ve seans saatleri, bugünkü
/// odaktan çıkış sayısı, seriler, son genel deneme neti. Odada hangisinin
/// görüneceğine kişinin gizlilik ayarlarına göre SUNUCU karar verir.
/// Soru sayıları, doğru/yanlış, notlar, uyku saatleri buraya hiç girmez.
final odaDurumuProvider = Provider<Map<String, Object?>>((ref) {
  final odak = ref.watch(odakProvider);
  final seri = ref.watch(serilerProvider);
  final bugun = ref.watch(bugunProvider);
  final bugunSure = ref.watch(bugunSuresiProvider);
  final denemeler = ref.watch(denemelerProvider).value ?? const [];
  final simdi = DateTime.now();
  final h = odak.hesap;
  final aktif =
      h != null && odak.asama(simdi) == OdakAsamasi.odak && !h.duraklatilmis;
  final genel = denemeler.where((d) => d.tur == 'genel').toList()
    ..sort((a, b) => a.gun.compareTo(b.gun));
  final aktifCikis = h != null && odak.asama(simdi) == OdakAsamasi.odak
      ? h.cikisSayisi
      : 0;
  return {
    'su_an_ders': aktif ? (odak.ders ?? '-') : null,
    'seans_baslangic': aktif ? h.baslangic.toUtc().toIso8601String() : null,
    'seans_bitis': aktif
        ? (h.serbest ? simdi.add(const Duration(minutes: 30)) : h.bitis())
              .toUtc()
              .toIso8601String()
        : null,
    'ortak_seans_id': aktif ? odak.ortakSeansId : null,
    'cikis_sayisi_bugun': bugunSure.cikis + aktifCikis,
    'cikis_gunu': bugun,
    'calisma_serisi': seri.calisma,
    'uyku_serisi': seri.uyku,
    // iPhone widget'ı için; odaya hiç gitmez (oda_tablosu bunu döndürmez).
    'kalan_hak': seri.kalanHak.clamp(0, 10),
    'son_deneme_net': genel.isEmpty
        ? null
        : double.parse(
            toplamNet(sonuclariCoz(genel.last.sonuclar)).toStringAsFixed(2),
          ),
  };
});
