import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kizilelma/core/kurallar/gunluk_hedef.dart';
import 'package:kizilelma/core/kurallar/seri.dart';
import 'package:kizilelma/core/zaman.dart';
import 'package:kizilelma/ozellikler/ana_sayfa/gunluk_hedef.dart';
import 'package:kizilelma/veri/saglayicilar.dart';
import 'package:kizilelma/veri/sorgular.dart';
import 'package:kizilelma/veri/veritabani.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('günlük hedef kuralları', () {
    test('yazılmamış günde en az hedef geçerli', () {
      expect(gununHedefi('2026-12-20', const {}, 240), 240);
      expect(gununHedefi('2026-12-20', const {'2026-12-20': 300}, 240), 300);
    });

    test('her gün, o gün geçerli olan en az hedefle sayılır', () {
      var g = enAzGecmisineEkle(const {}, '2026-12-10', 120);
      g = enAzGecmisineEkle(g, '2026-12-20', 180);
      g = enAzGecmisineEkle(g, '2026-12-20', 210); // aynı gün ikinci değişiklik
      expect(gununEnAzi('2026-12-01', g, 240), 120);
      expect(gununEnAzi('2026-12-09', g, 240), 120);
      expect(gununEnAzi('2026-12-10', g, 240), 180);
      expect(gununEnAzi('2026-12-19', g, 240), 180);
      expect(gununEnAzi('2026-12-20', g, 240), 240);
      expect(gununHedefi('2026-12-05', const {'2026-12-05': 300}, 240, g), 300);
      expect(enAzGecmisiCoz('bozuk'), isEmpty);
    });

    test('hedef en az hedeften küçük, 16 saatten büyük olamaz', () {
      expect(hedefSinirla(180, 240), 240);
      expect(hedefSinirla(300, 240), 300);
      expect(hedefSinirla(2000, 240), hedefEnCokDk);
      expect(hedefSinirla(0, 0), hedefAdimDk);
    });

    test('önerilen değer: bugünkü, yoksa en yakın önceki gün, yoksa en az', () {
      const h = {'2026-12-17': 360, '2026-12-18': 300, '2026-12-25': 600};
      expect(onerilenHedef('2026-12-20', h, 240), 300);
      expect(onerilenHedef('2026-12-18', h, 240), 300);
      expect(onerilenHedef('2026-12-16', h, 240), 240);
      // Dünkü hedef bugünkü en az hedeften küçükse en az hedefe çekilir.
      expect(onerilenHedef('2026-12-20', h, 330), 330);
    });

    test('seri o günün hedefine göre artar', () {
      final tamam = hedefTamamGunler(
        {'2026-12-18': 250, '2026-12-19': 250, '2026-12-20': 250},
        {'2026-12-19': 300},
        240,
      );
      // 19'unda hedef 300'dü: 250 dk yetmedi.
      expect(tamam, {'2026-12-18', '2026-12-20'});
      final s = serileriHesapla(
        bugun: '2026-12-20',
        calismaBaslangici: '2026-12-18',
        calismaTamamGunler: tamam,
        uykuBaslangici: null,
        uykuTamamGunler: const {},
      );
      // 19'u dondurma hakkıyla kurtarıldı: seri bozulmadı (dondurulan gün saymaz).
      expect(s.calisma, 2);
      expect(s.dondurulanGunler, {'2026-12-19'});
    });
  });

  group('günlük hedef kaydı', () {
    late Veritabani db;
    late ProviderContainer c;
    setUp(() {
      db = Veritabani(NativeDatabase.memory());
      c = ProviderContainer(
        overrides: [veritabaniProvider.overrideWithValue(db)],
      );
    });
    tearDown(() async {
      c.dispose();
      await db.close();
    });

    test('aynı güne ikinci yazış öncekinin yerine geçer', () async {
      await hedefYaz(db, '2026-12-20', 300);
      await hedefYaz(db, '2026-12-20', 360);
      final l = await db.select(db.gunlukHedefler).get();
      expect(l.length, 1);
      expect(l.single.id, '2026-12-20');
      expect(l.single.hedefDk, 360);
      expect(l.single.kirli, isTrue);
    });

    test('en az hedef yükselince bugünün hedefi de yükselir', () async {
      await hedefYaz(db, '2026-12-20', 240);
      await enAzHedefDegisti(db, '2026-12-20', 300);
      expect((await db.select(db.gunlukHedefler).getSingle()).hedefDk, 300);
      await enAzHedefDegisti(db, '2026-12-20', 120);
      expect((await db.select(db.gunlukHedefler).getSingle()).hedefDk, 300);
    });

    test('en az hedef artınca geçmiş günler seriden silinmez', () async {
      await db.ayarYaz(AyarAnahtari.gunlukMinimumDk, '120');
      final bugun = c.read(bugunProvider);
      for (var i = 1; i <= 3; i++) {
        final gun = gunEkle(bugun, -i);
        await db
            .into(db.odakSeanslari)
            .insert(
              OdakSeanslariCompanion.insert(
                id: 's$i',
                guncellendi: DateTime.now().toUtc(),
                gun: gun,
                baslangic: gunVeDakika(gun, 600).toUtc(),
                bitis: gunVeDakika(gun, 730).toUtc(),
                olculenSn: 130 * 60,
              ),
            );
      }
      c.listen(serilerProvider, (_, _) {});
      Future<void> bekle() =>
          Future<void>.delayed(const Duration(milliseconds: 80));
      await bekle();
      expect(c.read(serilerProvider).calisma, 3);
      // Aynı gün iki kez artırılır; dün ve öncesi 120'de kalır.
      await enAzHedefYaz(db, bugun, 180);
      await enAzHedefYaz(db, bugun, 240);
      await bekle();
      expect(c.read(serilerProvider).calisma, 3);
      expect(c.read(bugunHedefProvider), 240);
      expect(c.read(serilerProvider).kalanHak, 3);
    });

    test(
      '75 → 90 → 120: her değişiklikte önceki günler kapalı kalır',
      () async {
        await db.ayarYaz(AyarAnahtari.gunlukMinimumDk, '75');
        await enAzHedefYaz(db, '2026-12-01', 90);
        await enAzHedefYaz(db, '2026-12-31', 120);
        final a = AyarDegerleri({
          for (final x in await db.select(db.ayarlar).get()) x.anahtar: x.deger,
        });
        final tamam = hedefTamamGunler(
          {
            '2026-11-30': 75, // en az 75 iken
            '2026-12-01': 75, // artık 90 gerekiyor
            '2026-12-15': 90,
            '2026-12-30': 90,
            '2026-12-31': 90, // artık 120 gerekiyor
          },
          const {},
          a.gunlukMinimumDk,
          a.enAzHedefGecmisi,
        );
        expect(tamam, {'2026-11-30', '2026-12-15', '2026-12-30'});
      },
    );

    test('bugünün hedefi: yazılmamışsa ayardaki en az hedef', () async {
      await db.ayarYaz(AyarAnahtari.gunlukMinimumDk, '240');
      final bugun = c.read(bugunProvider);
      c.listen(bugunHedefProvider, (_, _) {});
      await c.read(ayarlarProvider.future);
      await c.read(gunlukHedeflerProvider.future);
      expect(c.read(bugunHedefProvider), 240);
      await hedefYaz(db, bugun, 330);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(c.read(bugunHedefProvider), 330);
    });
  });
}
