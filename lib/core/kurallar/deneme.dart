import 'dart:convert';

import 'net.dart';

/// Denemede bir dersin sonucu.
class DersSonucu {
  const DersSonucu(this.ders, this.d, this.y, this.b);
  final String ders;
  final int d;
  final int y;
  final int b;
  double get net => netHesapla(d, y);
  bool get bos => d == 0 && y == 0 && b == 0;

  Map<String, dynamic> toJson() => {'ders': ders, 'd': d, 'y': y, 'b': b};
  factory DersSonucu.fromJson(Map<String, dynamic> j) => DersSonucu(
    j['ders'] as String,
    (j['d'] as num?)?.toInt() ?? 0,
    (j['y'] as num?)?.toInt() ?? 0,
    (j['b'] as num?)?.toInt() ?? 0,
  );
}

List<DersSonucu> sonuclariCoz(String json) {
  try {
    return [
      for (final e in jsonDecode(json) as List)
        DersSonucu.fromJson(Map<String, dynamic>.from(e as Map)),
    ];
  } catch (_) {
    return const [];
  }
}

String sonuclariYaz(List<DersSonucu> l) => jsonEncode([
  for (final s in l)
    if (!s.bos) s.toJson(),
]);

double toplamNet(List<DersSonucu> l) => l.fold(0.0, (a, s) => a + s.net);

/// Çözüm sırası metni: "Türkçe → Matematik → Fen → Sosyal".
String siraMetni(List<String> sira) => sira.join(' → ');

/// Aynı gruptaki (kombinasyon ya da strateji) denemelerin ortalama neti.
class GrupOrtalamasi {
  const GrupOrtalamasi(this.ad, this.ortalama, this.sayi);
  final String ad;
  final double ortalama;
  final int sayi;
}

/// (grup adı, net) çiftlerini gruplar; ortalamaya göre yüksekten düşüğe sıralar.
/// "En iyi" etiketi, en az iki farklı grup varsa listenin ilkine verilir.
List<GrupOrtalamasi> gruplaVeKarsilastir(Iterable<(String, double)> kayitlar) {
  final toplam = <String, double>{};
  final sayi = <String, int>{};
  for (final (ad, net) in kayitlar) {
    if (ad.isEmpty) continue;
    toplam[ad] = (toplam[ad] ?? 0) + net;
    sayi[ad] = (sayi[ad] ?? 0) + 1;
  }
  final l =
      [
        for (final ad in toplam.keys)
          GrupOrtalamasi(ad, toplam[ad]! / sayi[ad]!, sayi[ad]!),
      ]..sort((a, b) {
        final f = b.ortalama.compareTo(a.ortalama);
        return f != 0 ? f : b.sayi.compareTo(a.sayi);
      });
  return l;
}
