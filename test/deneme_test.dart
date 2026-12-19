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
}
