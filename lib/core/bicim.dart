import 'zaman.dart';

/// Türkçe biçimlendirme yardımcıları.
const aylar = [
  'Ocak',
  'Şubat',
  'Mart',
  'Nisan',
  'Mayıs',
  'Haziran',
  'Temmuz',
  'Ağustos',
  'Eylül',
  'Ekim',
  'Kasım',
  'Aralık',
];
const gunler = [
  'Pazartesi',
  'Salı',
  'Çarşamba',
  'Perşembe',
  'Cuma',
  'Cumartesi',
  'Pazar',
];
const kisaGunler = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

/// 17.25 -> "17,25"
String ondalikYaz(num sayi, {int basamak = 2}) =>
    sayi.toStringAsFixed(basamak).replaceAll('.', ',');

/// 17.0 -> "17,00 net"
String netYaz(double net) => '${ondalikYaz(net)} net';

/// "2026-12-19" -> "19 Aralık 2026"
String tarihYaz(String gun, {bool gunAdi = false, bool yil = true}) {
  final t = gunTarihi(gun);
  final metin = '${t.day} ${aylar[t.month - 1]}${yil ? ' ${t.year}' : ''}';
  return gunAdi ? '$metin ${gunler[t.weekday - 1]}' : metin;
}

/// "2026-12" -> "Aralık 2026"
String ayYaz(String ay) {
  final p = ay.split('-');
  return '${aylar[int.parse(p[1]) - 1]} ${p[0]}';
}

/// 130 -> "2s 10dk", 45 -> "45dk", 180 -> "3s", 0 -> "0dk"
String sureYaz(int dakika) {
  if (dakika <= 0) return '0dk';
  final s = dakika ~/ 60;
  final d = dakika % 60;
  if (s == 0) return '${d}dk';
  if (d == 0) return '${s}s';
  return '${s}s ${d}dk';
}

/// Bir anı "23:30" biçiminde (İstanbul saatiyle) yazar.
String saatYaz(DateTime an) {
  final t = ist(an);
  return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}

/// Günün dakikasını "06:30" biçiminde yazar.
String dakikaSaatYaz(int dakika) {
  final d = ((dakika % 1440) + 1440) % 1440;
  return '${(d ~/ 60).toString().padLeft(2, '0')}:${(d % 60).toString().padLeft(2, '0')}';
}

/// Geri sayım: 1499 sn -> "24:59"
String geriSayimYaz(int saniye) {
  final s = saniye < 0 ? 0 : saniye;
  final dk = s ~/ 60;
  final sn = s % 60;
  return '${dk.toString().padLeft(2, '0')}:${sn.toString().padLeft(2, '0')}';
}

/// İleri sayan süre: 65 sn -> "01:05", 3725 sn -> "1:02:05".
String kronometreYaz(int saniye) {
  final s = saniye < 0 ? 0 : saniye;
  final sa = s ~/ 3600;
  final dk = (s % 3600) ~/ 60;
  final sn = s % 60;
  final ds =
      '${dk.toString().padLeft(2, '0')}:${sn.toString().padLeft(2, '0')}';
  return sa > 0 ? '$sa:$ds' : ds;
}

/// Yüzde: 0.72 -> "%72"
String yuzdeYaz(double oran) => '%${(oran * 100).round()}';

/// Türkçe büyük harf (i -> İ, ı -> I).
String buyukHarf(String s) =>
    s.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();

/// Türkçe küçük harf ve aksan sadeleştirme (arama için).
String aramaMetni(String s) => s
    .replaceAll('İ', 'i')
    .replaceAll('I', 'ı')
    .toLowerCase()
    .replaceAll('ı', 'i')
    .replaceAll('ğ', 'g')
    .replaceAll('ü', 'u')
    .replaceAll('ş', 's')
    .replaceAll('ö', 'o')
    .replaceAll('ç', 'c');
