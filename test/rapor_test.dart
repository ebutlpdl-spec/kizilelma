import 'package:flutter_test/flutter_test.dart';
import 'package:kizilelma/core/kurallar/rapor.dart';

void main() {
  test('Haftalık rapor son 7 günü önceki 7 günle karşılaştırır', () {
    final r = haftalikRapor(
      bugun: '2026-12-19',
      sureler: {
        '2026-12-19': 120,
        '2026-12-13': 60,
        '2026-12-12': 30,
        '2026-12-05': 999,
      },
      sorular: [
        const SoruOzeti(
          gun: '2026-12-18',
          ders: 'Matematik',
          konu: 'Problemler',
          dogru: 6,
          yanlis: 4,
          bos: 2,
          hatalar: {'İşlem hatası': 3, 'Dikkat': 1},
        ),
        const SoruOzeti(
          gun: '2026-12-17',
          ders: 'Türkçe',
          konu: 'Paragraf',
          dogru: 18,
          yanlis: 1,
          bos: 1,
          hatalar: {'Dikkat': 1},
        ),
        const SoruOzeti(
          gun: '2026-12-16',
          ders: 'Fizik',
          konu: 'Optik',
          dogru: 1,
          yanlis: 3,
          bos: 0,
        ), // 4 soru: az
        const SoruOzeti(
          gun: '2026-12-10',
          ders: 'Türkçe',
          dogru: 10,
          yanlis: 0,
          bos: 0,
        ),
      ],
    );
    expect(r.bu.sureDk, 180); // 19 ve 13 Aralık
    expect(r.onceki.sureDk, 30); // 12 Aralık; 5 Aralık dışarıda
    expect(r.bu.soru, 36);
    expect(r.bu.dogru, 25);
    expect(r.onceki.dogruOrani, 1);
    expect(r.enZayifKonu, 'Matematik · Problemler');
    expect(r.enZayifOran, 0.5);
    expect(r.enSikHata, 'İşlem hatası');
    expect(r.enSikHataSayisi, 3);
  });

  test('Veri yoksa zayıf konu ve hata türü boş kalır', () {
    final r = haftalikRapor(
      bugun: '2026-12-19',
      sureler: const {},
      sorular: const [],
    );
    expect(r.enZayifKonu, isNull);
    expect(r.enSikHata, isNull);
    expect(r.bu.dogruOrani, isNull);
  });

  test('Isı haritası tonu', () {
    expect(isiTonu(0, 180), 0);
    expect(isiTonu(60, 180), 1);
    expect(isiTonu(120, 180), 2);
    expect(isiTonu(180, 180), 3);
    expect(isiTonu(300, 180), 4);
  });
}
