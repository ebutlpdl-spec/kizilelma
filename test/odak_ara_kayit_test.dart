import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kizilelma/core/zaman.dart';
import 'package:kizilelma/servisler/odak_servisi.dart';
import 'package:kizilelma/veri/saglayicilar.dart';
import 'package:kizilelma/veri/sorgular.dart';
import 'package:kizilelma/veri/veritabani.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('Süren seans ara kaydedilir; oda için sunucuya gider, '
      'yerel toplam iki kez saymaz', () async {
    final db = Veritabani(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    final kap = ProviderContainer(
      overrides: [veritabaniProvider.overrideWithValue(db)],
    );
    addTearDown(() async {
      kap.dispose();
      await db.close();
    });
    final servis = kap.read(odakProvider.notifier);
    final bas = DateTime.now().subtract(const Duration(minutes: 5));
    await servis.baslat(odakDk: 50, molaDk: 10, baslangic: bas);
    final id = kap.read(odakProvider).seansId;
    expect(id, isNotNull);

    await servis.araKaydetTest();
    var satirlar = await db.select(db.odakSeanslari).get();
    expect(satirlar, hasLength(1));
    expect(satirlar.single.id, id);
    expect(satirlar.single.kirli, isTrue);
    expect(satirlar.single.olculenSn, inInclusiveRange(299, 301));

    // Yerel günlük toplam süren seansı saymaz (ekran canlı süreyi ekler).
    final dinle = kap.listen(gunlukSurelerProvider, (_, _) {});
    addTearDown(dinle.close);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final sureler = kap.read(gunlukSurelerProvider).value!;
    expect(sureler[gunAnahtari(bas)]?.toplamDk ?? 0, 0);

    // Bitirince aynı satırın üzerine yazılır, ikinci satır oluşmaz.
    await servis.bitir();
    satirlar = await db.select(db.odakSeanslari).get();
    expect(satirlar, hasLength(1));
    expect(satirlar.single.id, id);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final son = kap.read(gunlukSurelerProvider).value!;
    expect(son[gunAnahtari(bas)]?.toplamDk, 5);
  });

  test('Eski kayıtlı seans durumuna kimlik verilir', () {
    final d = OdakDurumu.fromJson('{"hesap":null,"molaDk":5}');
    expect(d.seansId, isNotNull);
    expect(d.surenAraKayit, isNull);
  });

  test('Elle eklenen süre günlük toplama ve seriye sayılır; '
      'silinen seans düşer', () async {
    final db = Veritabani(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    final kap = ProviderContainer(
      overrides: [veritabaniProvider.overrideWithValue(db)],
    );
    addTearDown(() async {
      kap.dispose();
      await db.close();
    });
    final bugun = kap.read(bugunProvider);
    await db.ayarYaz(AyarAnahtari.gunlukMinimumDk, '60');
    await db.ayarYaz(AyarAnahtari.baslangicGunu, bugun);
    await elleSureEkle(db, gun: bugun, dakika: 45, ders: 'Fizik');
    await elleSureEkle(db, gun: bugun, dakika: 20);
    final d1 = kap.listen(bugunSuresiProvider, (_, _) {});
    final d2 = kap.listen(serilerProvider, (_, _) {});
    final d3 = kap.listen(sonSeanslarProvider, (_, _) {});
    addTearDown(() {
      d1.close();
      d2.close();
      d3.close();
    });
    await Future<void>.delayed(const Duration(milliseconds: 150));
    var sure = kap.read(bugunSuresiProvider);
    expect(sure.toplamDk, 65);
    expect(sure.elleDk, 65);
    expect(kap.read(serilerProvider).calisma, 1);

    // Son seanslar listesinde ikisi de var; biri silinince toplamdan düşer.
    final liste = kap.read(sonSeanslarProvider).value!;
    expect(liste, hasLength(2));
    final kirk5 = liste.firstWhere((s) => s.olculenSn == 45 * 60);
    await seansSil(db, kirk5.id);
    await Future<void>.delayed(const Duration(milliseconds: 150));
    sure = kap.read(bugunSuresiProvider);
    expect(sure.toplamDk, 20);
    expect(kap.read(sonSeanslarProvider).value, hasLength(1));
    final silinen = await (db.select(
      db.odakSeanslari,
    )..where((t) => t.id.equals(kirk5.id))).getSingle();
    expect(silinen.silindi, isTrue);
    expect(silinen.kirli, isTrue);
  });
}
