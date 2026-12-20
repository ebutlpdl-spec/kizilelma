import 'package:flutter_test/flutter_test.dart';
import 'package:kizilelma/core/kurallar/deneme.dart';

void main() {
  test('Deneme toplam neti ve JSON gidiş-dönüş', () {
    final l = [
      const DersSonucu('Türkçe', 32, 4, 4), // 31
      const DersSonucu('Matematik', 20, 6, 4), // 18,5
      const DersSonucu('Fizik', 0, 0, 0), // boş, kaydedilmez
    ];
    expect(toplamNet(l), 49.5);
    final geri = sonuclariCoz(sonuclariYaz(l));
    expect(geri.length, 2);
    expect(toplamNet(geri), 49.5);
    expect(sonuclariCoz('bozuk'), isEmpty);
  });

  test('Kombinasyonlar ortalama nete göre sıralanır', () {
    final g = gruplaVeKarsilastir([
      ('Türkçe → Matematik → Fen → Sosyal', 70),
      ('Türkçe → Matematik → Fen → Sosyal', 80),
      ('Matematik → Türkçe → Sosyal → Fen', 76),
      ('', 99), // sırası kaydedilmemiş deneme karşılaştırmaya girmez
    ]);
    expect(g.length, 2);
    expect(g.first.ad, 'Matematik → Türkçe → Sosyal → Fen');
    expect(g.first.ortalama, 76);
    expect(g.last.ortalama, 75);
    expect(g.last.sayi, 2);
  });

  test('Özel deneme: boş kendiliğinden, toplam ve doğru oranı', () {
    final a = DersSonucu.ozel(
      ders: 'Matematik',
      konu: 'Türev',
      soru: 10,
      d: 6,
      y: 2,
    );
    expect(a.b, 2);
    expect(a.net, 5.5);
    expect(a.tasti, isFalse);
    expect(DersSonucu.ozel(ders: 'Fizik', soru: 5, d: 4, y: 3).tasti, isTrue);
    final b = DersSonucu.ozel(ders: 'Fizik', soru: 5, d: 2, y: 2);
    final t = DenemeToplami.hesapla([a, b]);
    expect(t.soru, 15);
    expect(t.d, 8);
    expect(t.b, 3);
    expect(t.net, 7);
    expect(t.oran, closeTo(8 / 15, 1e-9));
    // JSON gidiş-dönüş: konu ve soru sayısı korunur.
    final geri = sonuclariCoz(sonuclariYaz([a, b]));
    expect(geri.first.konu, 'Türev');
    expect(geri.first.soruSayisi, 10);
    expect(geri.last.konu, isNull);
    expect(geri.last.soruSayisi, 5);
    // Eski kayıtlar (soru alanı yok): soru sayısı D + Y + B.
    expect(const DersSonucu('Türkçe', 30, 5, 5).soruSayisi, 40);
  });

  test('Konulara göre başarı: en zayıf konu üstte', () {
    final l = konuBasarilari([
      [
        DersSonucu.ozel(ders: 'Matematik', konu: 'Türev', soru: 10, d: 4, y: 4),
        DersSonucu.ozel(ders: 'Matematik', konu: 'Limit', soru: 10, d: 9, y: 1),
      ],
      [
        DersSonucu.ozel(ders: 'Matematik', konu: 'Türev', soru: 10, d: 6, y: 2),
        DersSonucu.ozel(ders: 'Fizik', soru: 4, d: 1, y: 1),
      ],
    ]);
    expect(l.map((k) => '${k.ders}|${k.konu}'), [
      'Fizik|',
      'Matematik|Türev',
      'Matematik|Limit',
    ]);
    final turev = l[1];
    expect(turev.toplam.soru, 20);
    expect(turev.toplam.d, 10);
    expect(turev.deneme, 2);
  });
}
