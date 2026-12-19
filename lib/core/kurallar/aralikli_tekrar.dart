import '../zaman.dart';

/// Aralıklı tekrar: 1 → 7 → 30 gün, sonra tamam.
/// Aşama 0: 1 gün sonra, aşama 1: 7 gün sonra, aşama 2: 30 gün sonra,
/// aşama 3: tamamlandı.
const tekrarAraliklari = [1, 7, 30];
const tekrarTamam = 3;

class TekrarDurumu {
  const TekrarDurumu(this.asama, this.tarih);
  final int asama;

  /// Bir sonraki tekrar günü; tamamlandıysa null.
  final String? tarih;
  bool get tamamlandi => asama >= tekrarTamam;
}

/// Yeni yanlış kaydı: 1 gün sonra tekrar listesine düşer.
TekrarDurumu ilkTekrar(String kayitGunu) =>
    TekrarDurumu(0, gunEkle(kayitGunu, tekrarAraliklari[0]));

/// "Tekrar çöz" sonucu: doğruysa sonraki aralığa geçer, yanlışsa 1 güne döner.
TekrarDurumu tekrarSonucu(int asama, bool dogru, String bugun) {
  if (!dogru) return TekrarDurumu(0, gunEkle(bugun, tekrarAraliklari[0]));
  final yeni = asama + 1;
  if (yeni >= tekrarTamam) return const TekrarDurumu(tekrarTamam, null);
  return TekrarDurumu(yeni, gunEkle(bugun, tekrarAraliklari[yeni]));
}

/// Tekrar listesine düşmüş mü?
bool tekrarZamaniGeldi(int asama, String? tarih, String bugun) =>
    asama < tekrarTamam && tarih != null && tarih.compareTo(bugun) <= 0;
