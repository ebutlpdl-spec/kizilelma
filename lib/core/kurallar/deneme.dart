import 'dart:convert';

import 'net.dart';

/// Denemede bir dersin sonucu. Özel denemede ([soru] dolu) her satır bir
/// konudur: soru sayısını kullanıcı belirler, boş = soru − doğru − yanlış.
class DersSonucu {
  const DersSonucu(this.ders, this.d, this.y, this.b, {this.konu, this.soru});

  /// Özel deneme satırı: boş kendiliğinden hesaplanır.
  factory DersSonucu.ozel({
    required String ders,
    String? konu,
    required int soru,
    required int d,
    required int y,
  }) => DersSonucu(
    ders,
    d,
    y,
    soru - d - y < 0 ? 0 : soru - d - y,
    konu: konu,
    soru: soru,
  );

  final String ders;
  final int d;
  final int y;
  final int b;

  /// Özel denemede konu (isteğe bağlı).
  final String? konu;

  /// Özel denemede bu satırın soru sayısı.
  final int? soru;
  double get net => netHesapla(d, y);
  bool get bos => d == 0 && y == 0 && b == 0;

  /// Toplam soru: özel denemede girilen, diğerlerinde D + Y + B.
  int get soruSayisi => soru ?? d + y + b;

  /// Doğru + yanlış soru sayısını geçiyor mu?
  bool get tasti => soru != null && d + y > soru!;

  Map<String, dynamic> toJson() => {
    'ders': ders,
    'd': d,
    'y': y,
    'b': b,
    if (konu != null && konu!.isNotEmpty) 'konu': konu,
    'soru': ?soru,
  };
  factory DersSonucu.fromJson(Map<String, dynamic> j) => DersSonucu(
    j['ders'] as String,
    (j['d'] as num?)?.toInt() ?? 0,
    (j['y'] as num?)?.toInt() ?? 0,
    (j['b'] as num?)?.toInt() ?? 0,
    konu: j['konu'] as String?,
    soru: (j['soru'] as num?)?.toInt(),
  );
}

/// Özel denemenin toplamı.
class DenemeToplami {
  const DenemeToplami(this.soru, this.d, this.y, this.b);
  factory DenemeToplami.hesapla(Iterable<DersSonucu> l) {
    var s = 0, d = 0, y = 0, b = 0;
    for (final x in l) {
      s += x.soruSayisi;
      d += x.d;
      y += x.y;
      b += x.b;
    }
    return DenemeToplami(s, d, y, b);
  }
  final int soru;
  final int d;
  final int y;
  final int b;
  double get net => netHesapla(d, y);

  /// Doğru oranı (0..1): doğru / soru.
  double get oran => soru == 0 ? 0 : d / soru;
}

/// Bir konunun bütün özel denemelerdeki toplamı.
class KonuBasarisi {
  const KonuBasarisi(this.ders, this.konu, this.toplam, this.deneme);
  final String ders;
  final String konu;
  final DenemeToplami toplam;

  /// Kaç denemede soruldu.
  final int deneme;
}

/// Özel denemelerdeki satırları ders + konuya göre toplar; doğru oranı en
/// düşük olan (en zayıf) konu en üstte. Konusu yazılmamış satırlar dersin
/// adıyla toplanır.
List<KonuBasarisi> konuBasarilari(Iterable<List<DersSonucu>> denemeler) {
  final satirlar = <String, List<DersSonucu>>{};
  final sayi = <String, int>{};
  for (final l in denemeler) {
    final buDenemede = <String>{};
    for (final x in l) {
      final k = '${x.ders}|${x.konu ?? ''}';
      (satirlar[k] ??= []).add(x);
      if (buDenemede.add(k)) sayi[k] = (sayi[k] ?? 0) + 1;
    }
  }
  final sonuc = [
    for (final e in satirlar.entries)
      KonuBasarisi(
        e.key.split('|').first,
        e.key.split('|').last,
        DenemeToplami.hesapla(e.value),
        sayi[e.key]!,
      ),
  ];
  sonuc.sort((a, b) {
    final f = a.toplam.oran.compareTo(b.toplam.oran);
    return f != 0 ? f : b.toplam.soru.compareTo(a.toplam.soru);
  });
  return sonuc;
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
