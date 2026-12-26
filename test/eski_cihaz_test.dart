import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:kizilelma/ozellikler/konu_tekrari/tekrar_islemleri.dart';
import 'package:kizilelma/ozellikler/takvim/gorev_islemleri.dart';
import 'package:kizilelma/veri/senkron.dart';
import 'package:kizilelma/veri/veritabani.dart';

import 'senkron_test.dart' show SahteDepo, yeniDb;

/// Bir süredir açılmamış cihaz (tablet), diğer cihazdaki (telefon) işaretleri
/// ezmemeli.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SahteDepo sunucu;
  late Veritabani telefon, tablet;

  Future<void> esitle(Veritabani db) => Senkron(db, sunucu).calistir();
  Future<Gorev> gorev(Veritabani db, String id) =>
      (db.select(db.gorevler)..where((g) => g.id.equals(id))).getSingle();

  setUp(() async {
    sunucu = SahteDepo();
    telefon = yeniDb();
    tablet = yeniDb();
    for (final id in ['yapilan', 'silinen', 'kalan']) {
      await telefon
          .into(telefon.gorevler)
          .insert(
            GorevlerCompanion.insert(
              id: id,
              guncellendi: DateTime.utc(2026, 12, 25, 8),
              baslik: id,
              tarih: '2026-12-25',
            ),
          );
    }
    await esitle(telefon);
    await esitle(tablet);
  });
  tearDown(() async {
    await telefon.close();
    await tablet.close();
  });

  Future<void> kontrol() async {
    for (final db in [telefon, tablet]) {
      expect((await gorev(db, 'yapilan')).yapildi, isTrue);
      expect((await gorev(db, 'yapilan')).tarih, '2026-12-25');
      expect((await gorev(db, 'silinen')).silindi, isTrue);
      final k = await gorev(db, 'kalan');
      expect((k.yapildi, k.silindi, k.tarih), (false, false, '2026-12-26'));
      expect(k.ilkTarih, '2026-12-25');
    }
  }

  test('Ertesi gün açılan tablet yapılanı ve silineni geri getirmez', () async {
    await telefon.gorevYapildi(await gorev(telefon, 'yapilan'), true);
    await telefon.gorevSil(await gorev(telefon, 'silinen'));
    await esitle(telefon);
    // Tablet internetsiz açılır, eski bilgiyle taşır; sonra internet gelir.
    await tablet.gorevleriAktar('2026-12-26');
    await esitle(tablet);
    await telefon.gorevleriAktar('2026-12-26');
    await esitle(telefon);
    await esitle(tablet);
    await kontrol();
  });

  test('Eski sürümlü tabletin bozduğu görevi telefon onarır', () async {
    await telefon.gorevYapildi(await gorev(telefon, 'yapilan'), true);
    await telefon.gorevSil(await gorev(telefon, 'silinen'));
    await esitle(telefon);
    // Eski sürüm: taşıma "şimdi" düzenlenmiş gibi ve işaretsiz gönderilir.
    final an = DateTime.now().toUtc().add(const Duration(minutes: 1));
    for (final id in ['yapilan', 'silinen']) {
      final g = (await gorev(tablet, id)).copyWith(
        tarih: '2026-12-26',
        ilkTarih: const Value('2026-12-25'),
        guncellendi: an,
      );
      await tablet.update(tablet.gorevler).replace(g);
      await sunucu.kayitlariYaz([
        {
          'tablo': 'gorevler',
          'id': id,
          'veri': g.toJson()..remove('kirli'),
          'silindi': false,
          'guncellendi': an.toIso8601String(),
        },
      ]);
    }
    await esitle(telefon); // korur
    await telefon.gorevleriAktar('2026-12-26');
    await esitle(telefon); // sunucuya geri yazar
    await esitle(tablet);
    await kontrol();
  });

  test(
    'Diğer cihazda geri alınan "yapıldı" işareti geri alınmış kalır',
    () async {
      await telefon.gorevYapildi(await gorev(telefon, 'yapilan'), true);
      await esitle(telefon);
      await esitle(tablet);
      await Future<void>.delayed(const Duration(milliseconds: 2100));
      await tablet.gorevYapildi(await gorev(tablet, 'yapilan'), false);
      await tablet.gorevleriAktar('2026-12-26');
      await esitle(tablet);
      await esitle(telefon);
      final g = await gorev(telefon, 'yapilan');
      expect((g.yapildi, g.tarih), (false, '2026-12-26'));
    },
  );

  test(
    'Konu tekrarı: eski bilgili tablet yapılan adımı geri getirmez',
    () async {
      final t = await telefon.konuTekrarEkle(
        alan: 'TYT',
        ders: 'Matematik',
        konu: 'Problemler',
        bugun: '2026-12-20',
      );
      final (ilk, ikinci) = ('kt_${t}_0', 'kt_${t}_1');
      await telefon.gorevYapildi(await gorev(telefon, ilk), true);
      await esitle(telefon);
      await esitle(tablet); // ilk adım yapılmış, ikincinin görevi henüz yok
      await Future<void>.delayed(const Duration(milliseconds: 2100));
      await telefon.tekrarlariUzlastir(bugun: '2026-12-21');
      await telefon.gorevYapildi(await gorev(telefon, ikinci), true);
      await esitle(telefon);
      await tablet.tekrarlariUzlastir(bugun: '2026-12-26');
      await tablet.gorevleriAktar('2026-12-26');
      await esitle(tablet);
      await esitle(telefon);
      for (final db in [telefon, tablet]) {
        expect((await gorev(db, ikinci)).yapildi, isTrue);
      }
    },
  );
}
