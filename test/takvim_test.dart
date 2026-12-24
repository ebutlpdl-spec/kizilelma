import 'package:drift/drift.dart' show DatabaseConnection, OrderingTerm, Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kizilelma/core/zaman.dart';
import 'package:kizilelma/ozellikler/takvim/gorev_bildirimleri.dart';
import 'package:kizilelma/ozellikler/takvim/gorev_islemleri.dart';
import 'package:kizilelma/ozellikler/takvim/takvim_modeli.dart';
import 'package:kizilelma/veri/saglayicilar.dart';
import 'package:kizilelma/veri/veritabani.dart';

Veritabani bellekDb() => Veritabani(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

GorevlerCompanion taslak(String baslik, String tarih, {int? saat = 16 * 60}) =>
    GorevlerCompanion.insert(
      id: 'x',
      guncellendi: DateTime.utc(2026),
      baslik: baslik,
      tarih: tarih,
      saatDk: Value(saat),
      sureDk: const Value(60),
    );

Future<List<Gorev>> hepsi(Veritabani db) =>
    (db.select(db.gorevler)
          ..where((t) => t.silindi.equals(false))
          ..orderBy([(t) => OrderingTerm(expression: t.tarih)]))
        .get();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Tekrar kuralı', () {
    test('Her gün: bitiş dahil', () {
      const k = TekrarKurali.hergun();
      expect(k.gunleri('2026-12-19', '2026-12-22'), [
        '2026-12-19',
        '2026-12-20',
        '2026-12-21',
        '2026-12-22',
      ]);
    });
    test('İki günde bir', () {
      const k = TekrarKurali.hergun(aralik: 2);
      expect(k.gunleri('2026-12-19', '2026-12-24'), [
        '2026-12-19',
        '2026-12-21',
        '2026-12-23',
      ]);
    });
    test('Hafta içi her gün: Cumartesi-Pazar atlanır', () {
      // 19 Aralık 2026 Cumartesi
      final g = const TekrarKurali.haftaici().gunleri(
        '2026-12-19',
        '2026-12-25',
      );
      expect(g.first, '2026-12-21');
      expect(g.length, 5);
    });
    test('Her hafta Pazartesi ve Çarşamba, iki haftada bir', () {
      final k = TekrarKurali.haftalik({1, 3}, aralik: 2);
      expect(k.gunleri('2026-12-21', '2027-01-08'), [
        '2026-12-21',
        '2026-12-23',
        '2027-01-04',
        '2027-01-06',
      ]);
    });
    test('Her ay: 31 olmayan ay atlanır', () {
      final g = const TekrarKurali.aylik().gunleri('2027-01-31', '2027-05-31');
      expect(g, ['2027-01-31', '2027-03-31', '2027-05-31']);
    });
    test('Metne çevirip geri okuma', () {
      for (final k in [
        const TekrarKurali.hergun(),
        const TekrarKurali.hergun(aralik: 3),
        const TekrarKurali.haftaici(),
        TekrarKurali.haftalik({5, 1}),
        TekrarKurali.haftalik({2}, aralik: 2),
        const TekrarKurali.aylik(),
      ]) {
        final m = k.metin;
        expect(TekrarKurali.coz(m)!.metin, m);
      }
      expect(TekrarKurali.coz('bozuk'), isNull);
      expect(TekrarKurali.coz(null), isNull);
    });
    test('Yazı', () {
      expect(
        TekrarKurali.haftalik({1, 5}).yazi('2026-12-21'),
        'Her hafta: Pazartesi, Cuma',
      );
      expect(const TekrarKurali.aylik().yazi('2026-12-19'), 'Her ay 19. gün');
    });
  });

  group('Çakışan görevlerin yerleşimi', () {
    Yerlesim y0(double sol, double sag, int k, {bool ic = false}) =>
        Yerlesim(sol, sag, katman: k, ic: ic);

    test('Çakışmayanlar tam genişlik', () {
      final y = bloklariYerlestir(const [
        Blok('a', 60, 120),
        Blok('b', 120, 180),
      ]);
      expect(y['a'], y0(0, 1, 0));
      expect(y['b'], y0(0, 1, 1));
    });

    test('Uzun görevin içinde başlayan kısa görev içinde çizilir', () {
      // Okul 08:00–15:00, içinde Matematik 10:00–11:00.
      final y = bloklariYerlestir(const [
        Blok('mat', 600, 660),
        Blok('okul', 480, 900),
      ], girinti: 0.1);
      expect(y['okul'], y0(0, 1, 0));
      expect(y['mat'], y0(0.1, 1, 1, ic: true));
    });

    test('Aynı anda (eşikten yakın) başlayanlar yan yana', () {
      final y = bloklariYerlestir(const [
        Blok('a', 600, 720),
        Blok('b', 600, 630),
        Blok('c', 610, 650),
      ]);
      expect(y['a'], y0(0, 1 / 3, 0));
      expect(y['b'], y0(1 / 3, 2 / 3, 1));
      expect(y['c'], y0(2 / 3, 1, 2));
    });

    test('Taşan görev de içte; içteki görevin içine görev girer', () {
      final y = bloklariYerlestir(const [
        Blok('a', 480, 600),
        Blok('b', 540, 660), // a'nın içinde başlar, sonra biter
        Blok('c', 570, 600), // b'nin içinde
        Blok('d', 630, 690), // a bitti, b sürüyor
      ], girinti: 0.1);
      expect(y['a'], y0(0, 1, 0));
      expect(y['b'], y0(0.1, 1, 1, ic: true));
      expect(y['c'], y0(0.2, 1, 2, ic: true));
      expect(y['d'], y0(0.2, 1, 3, ic: true));
    });

    test('İçte yan yana başlayanlar: içinde oldukları görevi paylaşır', () {
      final y = bloklariYerlestir(const [
        Blok('okul', 480, 900),
        Blok('a', 600, 660),
        Blok('b', 605, 640),
      ], girinti: 0.2);
      expect(y['a'], y0(0.2, 0.6, 1, ic: true));
      expect(y['b'], y0(0.6, 1, 2, ic: true));
    });

    test('Çok iç içe girince en az genişlik korunur', () {
      final y = bloklariYerlestir([
        for (var i = 0; i < 8; i++) Blok('$i', 480 + i * 30, 1200 - i * 30),
      ], girinti: 0.2);
      for (final e in y.values) {
        expect(e.genislik, greaterThanOrEqualTo(0.4 - 1e-9));
      }
    });

    test('Eşik saat yüksekliğine göre 15–30 dakika', () {
      expect(icIceEsigi(56), 15);
      expect(icIceEsigi(128), 15);
      expect(icIceEsigi(32), 30);
      expect(icIceEsigi(40), 25);
    });
  });

  test('Yuvarlama 15 dakikaya ve gün sınırına', () {
    expect(yuvarla(487), 480);
    expect(yuvarla(488), 495);
    expect(yuvarla(-20), 0);
    expect(yuvarla(1500), 1440);
  });

  test('Gece yarısını geçen görev ertesi güne taşar', () {
    // 23:00'te başlayan 8 saatlik görev: 23:00–24:00 ve ertesi gün 00:00–07:00.
    expect(geceyiGecer(23 * 60, 480), isTrue);
    expect(gunParcalari(23 * 60, gorunenSon(23 * 60, 480)), [
      (0, 23 * 60, 1440),
      (1, 0, 7 * 60),
    ]);
    // Tam gece yarısında biten görev taşmaz.
    expect(geceyiGecer(23 * 60, 60), isFalse);
    expect(gunParcalari(23 * 60, 1440), [(0, 23 * 60, 1440)]);
    // Süresiz görev 30 dakika, en kısa 15, en uzun 24 saat sayılır.
    expect(gorunenSon(600, null), 630);
    expect(gorunenSon(600, 5), 615);
    expect(gorunenSon(600, 5000), 600 + 1440);
    expect(saatAraligi(23 * 60, 480), '23:00 – 07:00');
    expect(saatAraligi(23 * 60, 480, uzun: true), '23:00 – 07:00 (ertesi gün)');
    expect(saatAraligi(9 * 60, 60, uzun: true), '09:00 – 10:00');
  });

  test('Renk: elle seçilen, yoksa ders rengi', () {
    expect(renkSirasi(ders: 'Fizik'), 8);
    expect(renkSirasi(renk: 2, ders: 'Fizik'), 2);
    expect(renkSirasi(), varsayilanRenk);
    expect(renkSirasi(renk: 99), varsayilanRenk);
    // Sosyal derslerin kendi rengi yok; renk adları ders adları.
    for (final d in ['Tarih', 'Coğrafya', 'Felsefe', 'Din Kültürü']) {
      expect(dersRengiVar(d), isFalse);
      expect(renkSirasi(ders: d), varsayilanRenk);
    }
    for (final d in ['Matematik', 'Geometri', 'Fizik', 'Kimya', 'Biyoloji']) {
      expect(gorevRenkleri[renkSirasi(ders: d)].$1, d);
    }
    expect(
      gorevRenkleri[renkSirasi(ders: 'Edebiyat')].$1,
      contains('Edebiyat'),
    );
    // Seçicide her renk bir kez görünür.
    final sira = [...dersRenkleri, ...digerRenkler];
    expect(sira.toSet().length, gorevRenkleri.length);
    expect(sira.length, gorevRenkleri.length);
  });

  group('Tekrarlayan görevler', () {
    test('Seri kurulur, her güne bir görev', () async {
      final db = bellekDb();
      await db.gorevVeSeriKaydet(
        yeni: taslak('Paragraf', '2026-12-21'),
        kural: const TekrarKurali.hergun(),
        bitis: '2026-12-25',
      );
      final l = await hepsi(db);
      expect(l.length, 5);
      expect(l.map((g) => g.seriId).toSet().length, 1);
      expect(l.first.tekrar, 'gun');
      await db.close();
    });

    test('"Bu ve sonrakiler" saati değiştirir, öncekiler kalır', () async {
      final db = bellekDb();
      await db.gorevVeSeriKaydet(
        yeni: taslak('Paragraf', '2026-12-21'),
        kural: const TekrarKurali.hergun(),
        bitis: '2026-12-25',
      );
      var l = await hepsi(db);
      final ucuncu = l[2];
      await db.gorevVeSeriKaydet(
        eski: ucuncu,
        yeni: taslak('Paragraf', ucuncu.tarih, saat: 18 * 60),
        kural: const TekrarKurali.hergun(),
        kapsam: Kapsam.buVeSonrakiler,
      );
      l = await hepsi(db);
      expect(l.length, 5);
      expect(l.where((g) => g.saatDk == 16 * 60).length, 2);
      expect(l.where((g) => g.saatDk == 18 * 60).length, 3);
      expect(l.first.tekrarBitis, '2026-12-22');
      await db.close();
    });

    test('"Tümü" tamamlananları korur, yerine yenisini eklemez', () async {
      final db = bellekDb();
      await db.gorevVeSeriKaydet(
        yeni: taslak('Paragraf', '2026-12-21'),
        kural: const TekrarKurali.hergun(),
        bitis: '2026-12-23',
      );
      var l = await hepsi(db);
      await db.gorevYapildi(l[0], true);
      await db.gorevVeSeriKaydet(
        eski: l[1],
        yeni: taslak('Paragraf 40 soru', l[1].tarih),
        kural: const TekrarKurali.hergun(),
        kapsam: Kapsam.tumu,
      );
      l = await hepsi(db);
      expect(l.length, 3);
      expect(l[0].yapildi, isTrue);
      expect(l[0].baslik, 'Paragraf');
      expect(l.skip(1).every((g) => g.baslik == 'Paragraf 40 soru'), isTrue);
      await db.close();
    });

    test('"Sadece bu" diğerlerine dokunmaz', () async {
      final db = bellekDb();
      await db.gorevVeSeriKaydet(
        yeni: taslak('Paragraf', '2026-12-21'),
        kural: const TekrarKurali.hergun(),
        bitis: '2026-12-23',
      );
      var l = await hepsi(db);
      await db.gorevVeSeriKaydet(
        eski: l[1],
        yeni: taslak('Özel', l[1].tarih),
        kural: const TekrarKurali.hergun(),
      );
      l = await hepsi(db);
      expect(l.map((g) => g.baslik), ['Paragraf', 'Özel', 'Paragraf']);
      expect(l[1].seriId, l[0].seriId);
      await db.close();
    });

    test('Silme: bu ve sonrakiler', () async {
      final db = bellekDb();
      await db.gorevVeSeriKaydet(
        yeni: taslak('Paragraf', '2026-12-21'),
        kural: const TekrarKurali.hergun(),
        bitis: '2026-12-25',
      );
      var l = await hepsi(db);
      await db.seridenSil(l[3], Kapsam.buVeSonrakiler);
      l = await hepsi(db);
      expect(l.length, 3);
      await db.seridenSil(l[0], Kapsam.tumu);
      expect(await hepsi(db), isEmpty);
      await db.close();
    });

    test('Tekrarsız görev tekrarlayana dönüşür', () async {
      final db = bellekDb();
      await db.gorevKaydet(taslak('Deneme', '2026-12-21'));
      var l = await hepsi(db);
      await db.gorevVeSeriKaydet(
        eski: l.single,
        yeni: taslak('Deneme', '2026-12-21'),
        kural: TekrarKurali.haftalik({1}),
        bitis: '2027-01-11',
      );
      l = await hepsi(db);
      expect(l.map((g) => g.tarih), [
        '2026-12-21',
        '2026-12-28',
        '2027-01-04',
        '2027-01-11',
      ]);
      await db.close();
    });
  });

  test('Sürükleyerek taşıma sadece o görevi değiştirir', () async {
    final db = bellekDb();
    await db.gorevKaydet(taslak('A', '2026-12-21'));
    final g = (await hepsi(db)).single;
    await db.gorevZamaniniDegistir(
      g,
      tarih: '2026-12-22',
      saatDk: 9 * 60 + 15,
      sureDk: 45,
    );
    final y = (await hepsi(db)).single;
    expect((y.tarih, y.saatDk, y.sureDk), ('2026-12-22', 555, 45));
    await db.close();
  });

  test('Hatırlatma anı: saatten "kaç dakika önce" çıkarılır', () async {
    final db = bellekDb();
    await db.gorevKaydet(
      taslak(
        'A',
        '2026-12-21',
      ).copyWith(hatirlatici: const Value(true), hatirlatmaDk: const Value(10)),
    );
    final g = (await hepsi(db)).single;
    expect(hatirlatmaAni(g), gunVeDakika('2026-12-21', 16 * 60 - 10));
    await db.close();
  });

  test('Etkinlik (uyku, okul): aktarılmaz, gün durumuna girmez', () async {
    final db = bellekDb();
    await db.gorevKaydet(
      taslak(
        'Okul',
        '2026-12-18',
      ).copyWith(id: const Value('okul'), etkinlik: const Value(true)),
    );
    await db.gorevKaydet(
      taslak('Paragraf', '2026-12-18').copyWith(id: const Value('p')),
    );
    // Sadece işaretlenen görev bugüne taşınır.
    expect(await db.gorevleriAktar('2026-12-19'), 1);
    final l = await hepsi(db);
    expect(l.firstWhere((g) => g.id == 'okul').tarih, '2026-12-18');
    expect(l.firstWhere((g) => g.id == 'p').tarih, '2026-12-19');

    // Gün durumu (yeşil/turuncu nokta) etkinliği saymaz.
    await db.gorevKaydet(
      taslak(
        'Uyku',
        '2026-12-20',
      ).copyWith(id: const Value('uyku'), etkinlik: const Value(true)),
    );
    final kap = ProviderContainer(
      overrides: [veritabaniProvider.overrideWithValue(db)],
    );
    final p = aralikDurumuProvider(('2026-12-18', '2026-12-20'));
    final dinle = kap.listen(p, (_, _) {});
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final durum = kap.read(p).value!;
    expect(durum['2026-12-20'], isNull);
    expect(durum['2026-12-18'], isNull); // Okul etkinlik, Paragraf taşındı
    expect(durum['2026-12-19'], (1, 0));
    dinle.close();
    kap.dispose();
    await db.close();
  });
}
