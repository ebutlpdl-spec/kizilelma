import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kizilelma/core/kurallar/istatistik.dart';
import 'package:kizilelma/core/kurallar/rapor.dart';
import 'package:kizilelma/uygulama.dart';
import 'package:kizilelma/veri/saglayicilar.dart';
import 'package:material_ui/material_ui.dart';

import 'ekranlar_test.dart' show ornekVeri;

SoruOzeti soru(
  String gun,
  int d,
  int y,
  int b, {
  Map<String, int> hatalar = const {},
}) => SoruOzeti(
  gun: gun,
  ders: 'Matematik',
  dogru: d,
  yanlis: y,
  bos: b,
  hatalar: hatalar,
);

void main() {
  group('İstatistik hesapları', () {
    test('sonGunler bugünü içerir ve eskiden yeniye sıralar', () {
      expect(sonGunler('2026-12-20', 3), [
        '2026-12-18',
        '2026-12-19',
        '2026-12-20',
      ]);
      expect(sonGunler('2027-01-01', 2), ['2026-12-31', '2027-01-01']);
    });

    test('gunlukCalisma: gün hedefi, yoksa en az hedef', () {
      final l = gunlukCalisma(
        gunler: ['2026-12-19', '2026-12-20'],
        sureler: {'2026-12-19': 200, '2026-12-20': 90},
        hedefler: {'2026-12-20': 240},
        enAzDk: 180,
      );
      expect(l[0].hedefDk, 180);
      expect(l[0].tamam, isTrue);
      expect(l[1].hedefDk, 240);
      expect(l[1].tamam, isFalse);
      final o = AralikOzeti.hesapla(l);
      expect(o.toplamDk, 290);
      expect(o.ortalamaDk, 145);
      expect(o.tamamGun, 1);
      expect(AralikOzeti.hesapla(const []).ortalamaDk, 0);
    });

    test('ilk kullanımdan önceki günlerde hedef yok, ortalamaya girmez', () {
      expect(
        ilkKayitGunu(['2026-12-19', '2026-12-17'], ['2026-12-18']),
        '2026-12-17',
      );
      expect(ilkKayitGunu(const [], const []), isNull);
      final l = gunlukCalisma(
        gunler: ['2026-12-18', '2026-12-19', '2026-12-20'],
        sureler: {'2026-12-19': 120},
        hedefler: const {},
        enAzDk: 180,
        baslangic: '2026-12-19',
      );
      expect(l.map((g) => g.hedefDk), [0, 180, 180]);
      final o = AralikOzeti.hesapla(l);
      expect(o.gunSayisi, 2);
      expect(o.ortalamaDk, 60);
      expect(o.tamamGun, 0);
    });

    test('gunlukSorular aralık dışını saymaz, boş günler sıfır', () {
      final l = gunlukSorular(
        [
          soru('2026-12-18', 5, 1, 0),
          soru('2026-12-19', 10, 2, 3),
          soru('2026-12-19', 4, 0, 1),
        ],
        ['2026-12-19', '2026-12-20'],
      );
      expect(l.map((g) => (g.d, g.y, g.b)), [(14, 2, 4), (0, 0, 0)]);
      expect(l.first.toplam, 20);
    });

    test('hataDagilimi çoktan aza, sıfırlar yok', () {
      final l = hataDagilimi(
        [
          soru(
            '2026-12-19',
            1,
            3,
            0,
            hatalar: {'Dikkat': 1, 'Bilgi eksiği': 2},
          ),
          soru(
            '2026-12-20',
            1,
            3,
            0,
            hatalar: {'Dikkat': 3, 'Süre yetmedi': 0},
          ),
          soru('2026-12-01', 1, 9, 0, hatalar: {'İşlem hatası': 9}),
        ],
        ['2026-12-19', '2026-12-20'],
      );
      expect(l, [('Dikkat', 4), ('Bilgi eksiği', 2)]);
    });

    test('haftalikDogruOrani pazartesiden başlar, boş haftayı atlar', () {
      // 2026-12-20 pazar; bu hafta 14 Aralık pazartesi başlıyor.
      final l = haftalikDogruOrani([
        soru('2026-12-14', 6, 2, 2),
        soru('2026-12-20', 3, 1, 0),
        soru('2026-11-30', 1, 1, 0),
        soru('2026-10-01', 9, 0, 0), // 8 haftadan eski
      ], '2026-12-20');
      expect(l.length, 2);
      expect(l[0].$1, '2026-11-30');
      expect(l[0].$2, closeTo(50, 0.001));
      expect(l[1].$1, '2026-12-14');
      expect(l[1].$2, closeTo(64.2857, 0.001));
    });

    test('dersSureleri dakikaya çevirir, dersizleri sona koyar', () {
      final l = dersSureleri({
        'Fizik': 1800,
        'Matematik': 5400,
        null: 600,
        '': 120,
        'Kimya': 30, // 1 dakikadan az
      });
      expect(l, [('Matematik', 90), ('Fizik', 30), (dersizDers, 12)]);
    });
  });

  testWidgets('İstatistik grafikleri dar ekranda taşmadan açılır', (t) async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final db = await ornekVeri();
    await t.binding.setSurfaceSize(const Size(320, 700));
    final kap = ProviderContainer(
      overrides: [veritabaniProvider.overrideWithValue(db)],
    );
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: kap,
        child: const KizilelmaUygulamasi(),
      ),
    );
    await t.pump(const Duration(milliseconds: 800));
    kap.read(yonlendiriciProvider).go('/istatistik');
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 300));
    }
    expect(find.text('Günlük çalışma'), findsOneWidget);
    expect(find.text('Toplam'), findsOneWidget);

    // 30 güne geç; sonra listenin sonuna kadar kaydır.
    await t.tap(find.text('Son 30 gün'));
    await t.pump(const Duration(milliseconds: 400));
    for (final yazi in [
      'Derslere göre süre',
      'Sorular',
      'Yanlış sebepleri',
      'Haftalık doğru oranı',
      'Aylık görünüm',
    ]) {
      await t.scrollUntilVisible(
        find.text(yazi),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await t.pump(const Duration(milliseconds: 100));
      expect(find.text(yazi), findsOneWidget);
    }
    expect(find.textContaining('İşlem hatası'), findsWidgets);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    kap.dispose();
    await db.close();
    await t.pump(const Duration(seconds: 1));
  });
}
