import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/dersler.dart';
import '../core/yks_sayaci.dart';
import '../veri/saglayicilar.dart';
import '../veri/sorgular.dart';
import 'odak_servisi.dart';

/// Android ana ekran widget'ının verisi. Widget uygulama kapalıyken de bu
/// veriyle çizilir: geri sayımı telefon kendisi yürütür, gün değişince
/// bugünkü süreyi sıfır gösterir, YKS'ye kalan günü kendisi hesaplar.
final widgetVerisiProvider = Provider<Map<String, Object?>>((ref) {
  final odak = ref.watch(odakProvider);
  final sure = ref.watch(bugunSuresiProvider);
  final ayar = ref.watch(ayarProvider);
  final seri = ref.watch(serilerProvider);
  final bugun = ref.watch(bugunProvider);
  final yks = yksDurumu(
    bugun,
    enErkenYil: ayar.mufredat == Mufredat.maarif ? maarifIlkYksYili : 0,
  );
  final h = odak.hesap;
  final simdi = DateTime.now();
  var durum = 'bos';
  if (h != null) {
    durum = switch (odak.asama(simdi)) {
      OdakAsamasi.odak => h.duraklatilmis ? 'duraklatildi' : 'odak',
      OdakAsamasi.mola => 'mola',
      OdakAsamasi.hazir => 'bos',
    };
  }
  // Seans uygulama kapalıyken biterse bugünkü süre bu olur.
  final bitince = h != null && !odak.kaydedildi ? h.planSn ~/ 60 : 0;
  return {
    'durum': durum,
    'bitisMs': h?.bitis().millisecondsSinceEpoch ?? 0,
    'molaBitisMs': odak.molaBitis?.millisecondsSinceEpoch ?? 0,
    'kalanSn': durum == 'duraklatildi' ? h!.kalanSn(simdi) : 0,
    'ders': odak.ders ?? '',
    'gun': bugun,
    'bugunDk': sure.olculenDk,
    'bitinceDk': sure.olculenDk + bitince,
    'hedefDk': ayar.gunlukMinimumDk,
    'seri': seri.calisma,
    'yksYil': yks.yil,
    'yksTarih': yks.sinav?.tyt ?? '',
    'yksTahmini': yks.tahmini,
  };
});
