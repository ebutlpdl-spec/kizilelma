/// Saat dilimi yardımcıları. Uygulama her zaman Europe/Istanbul saatine göre
/// çalışır. Türkiye 2016'dan beri yaz/kış saati uygulamadığı için sabit UTC+3.
library;

const istanbulFarki = Duration(hours: 3);

/// Bir anın İstanbul'daki duvar saatini döndürür (alanları okumak için).
DateTime ist(DateTime an) => an.toUtc().add(istanbulFarki);

/// "2026-12-19" biçiminde gün anahtarı (İstanbul'a göre).
String gunAnahtari(DateTime an) {
  final t = ist(an);
  return '${t.year.toString().padLeft(4, '0')}-${_iki(t.month)}-${_iki(t.day)}';
}

String _iki(int n) => n.toString().padLeft(2, '0');

/// Gün anahtarını tarih parçalarına çevirir (saat 00:00, UTC bayraklı).
DateTime gunTarihi(String gun) {
  final p = gun.split('-');
  return DateTime.utc(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

/// O günün İstanbul'da 00:00 olduğu an.
DateTime gunBaslangici(String gun) => gunTarihi(gun).subtract(istanbulFarki);

/// Gün anahtarına gün ekler.
String gunEkle(String gun, int gunSayisi) {
  final t = gunTarihi(gun).add(Duration(days: gunSayisi));
  return '${t.year.toString().padLeft(4, '0')}-${_iki(t.month)}-${_iki(t.day)}';
}

/// İki gün anahtarı arasındaki gün farkı (b - a).
int gunFarki(String a, String b) =>
    gunTarihi(b).difference(gunTarihi(a)).inDays;

/// "2026-12" biçiminde ay anahtarı.
String ayAnahtari(String gun) => gun.substring(0, 7);

/// Haftanın günü: 1 = Pazartesi ... 7 = Pazar.
int haftaGunu(String gun) => gunTarihi(gun).weekday;

/// Gün anahtarının içinde olduğu haftanın Pazartesi günü.
String haftaBasi(String gun) => gunEkle(gun, -(haftaGunu(gun) - 1));

/// Günün İstanbul saatine göre dakikası (0..1439).
int gununDakikasi(DateTime an) {
  final t = ist(an);
  return t.hour * 60 + t.minute;
}

/// Belirli bir günün belirli dakikasına karşılık gelen an.
DateTime gunVeDakika(String gun, int dakika) =>
    gunBaslangici(gun).add(Duration(minutes: dakika));
