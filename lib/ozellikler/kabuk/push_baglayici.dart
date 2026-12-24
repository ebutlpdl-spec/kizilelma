
import 'package:flutter/foundation.dart';

import '../../servisler/bildirim_servisi.dart';
import '../../veri/uzak_depo.dart';

/// Web bildirimi açıksa (Ayarlar'da izin verilmiş ve hesap varsa), zamanlanan
/// bildirimleri sunucuya da yazar; böylece iPhone'da uygulama kapalıyken de gelir.
/// Kapalıysa ya da hesap yoksa bağlantıyı keser (yerel davranış aynen kalır).
void pushBaglantisiniAyarla(UzakDepo? depo, bool acik) {
  final b = BildirimServisi.ornek;
  if (!kIsWeb || depo == null || !acik) {
    b.uzakPlan = null;
    b.uzakIptal = null;
    return;
  }
  b.uzakPlan = (anahtar, an, baslik, govde) async {
    try {
      await depo.bildirimPlanla(anahtar, an, baslik, govde);
    } catch (e) {
      debugPrint('Bildirim sunucuya yazılamadı: $e');
    }
  };
  b.uzakIptal = (anahtar) async {
    try {
      await depo.bildirimIptal(anahtar);
    } catch (e) {
      debugPrint('Bildirim sunucudan silinemedi: $e');
    }
  };
}
