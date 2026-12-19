import '../zaman.dart';

/// İki "günün dakikası" arasındaki en kısa fark (gece yarısını aşarak).
int dakikaFarki(int a, int b) {
  final f = ((a - b) % 1440 + 1440) % 1440;
  return f > 720 ? 1440 - f : f;
}

/// Yatış ve kalkış hedef ± tolerans içinde mi?
bool uykuHedefte({
  required DateTime yatis,
  required DateTime kalkis,
  required int hedefYatisDk,
  required int hedefKalkisDk,
  required int toleransDk,
}) =>
    dakikaFarki(gununDakikasi(yatis), hedefYatisDk) <= toleransDk &&
    dakikaFarki(gununDakikasi(kalkis), hedefKalkisDk) <= toleransDk;

/// Uyku serisinde bir gece, kalkılan sabahın gününe yazılır.
String geceAnahtari(DateTime kalkis) => gunAnahtari(kalkis);
