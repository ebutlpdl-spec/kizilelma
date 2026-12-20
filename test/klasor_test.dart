import 'package:drift/drift.dart'
    show DatabaseConnection, Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kizilelma/ozellikler/defterler/defter_islemleri.dart';
import 'package:kizilelma/ozellikler/defterler/klasor_agaci.dart';
import 'package:kizilelma/veri/veritabani.dart';

Klasor klasor(String id, String ad, {String? ust, bool silindi = false}) =>
    Klasor(
      id: id,
      guncellendi: DateTime.utc(2026, 12, 20),
      silindi: silindi,
      kirli: false,
      defter: 'yanlislar',
      ustId: ust,
      ad: ad,
      olusturuldu: DateTime.utc(2026, 12, 20),
    );

Veritabani yeniDb() => Veritabani(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('Klasör ağacı', () {
    final agac = KlasorAgaci([
      klasor('m', 'Matematik'),
      klasor('t', 'Türev', ust: 'm'),
      klasor('g', 'Grafik', ust: 't'),
      klasor('f', 'Fizik'),
      klasor('s', 'Silinmiş', silindi: true),
    ]);

    test('Ana sayfada üst klasörler ada göre sıralı', () {
      expect(agac.altlar(null).map((k) => k.ad), ['Fizik', 'Matematik']);
      expect(agac.altlar('m').map((k) => k.ad), ['Türev']);
      expect(agac.altlar('g'), isEmpty);
    });

    test('Yol ve yol metni', () {
      expect(agac.yol('g').map((k) => k.id), ['m', 't', 'g']);
      expect(agac.yolMetni('g'), 'Matematik › Türev › Grafik');
      expect(agac.yolMetni(null), '');
    });

    test('İç içe olma ve alt ağaç', () {
      expect(agac.icindeMi('g', 'm'), isTrue);
      expect(agac.icindeMi('m', 'm'), isTrue);
      expect(agac.icindeMi('f', 'm'), isFalse);
      expect(agac.altAgac('m'), {'m', 't', 'g'});
    });

    test('Silinmiş ya da bilinmeyen klasör ana sayfa sayılır', () {
      expect(agac.gecerli('s'), isNull);
      expect(agac.gecerli('yok'), isNull);
      expect(agac.gecerli('t'), 't');
    });

    test('Üst klasörü olmayan klasör ana sayfada görünür', () {
      final a = KlasorAgaci([
        klasor('x', 'Yetim', ust: 'silindi'),
        klasor('y', 'Alt', ust: 'x'),
      ]);
      expect(a.altlar(null).map((k) => k.id), ['x']);
      expect(a.yolMetni('y'), 'Yetim › Alt');
    });

    test('İki cihazda birbirinin içine taşınan klasörler kaybolmaz', () {
      final a = KlasorAgaci([
        klasor('a', 'A', ust: 'b'),
        klasor('b', 'B', ust: 'a'),
      ]);
      expect(a.altlar(null).map((k) => k.id), ['a', 'b']);
      expect(a.yol('a').map((k) => k.id), ['a']);
    });
  });

  group('Klasör işlemleri', () {
    late Veritabani db;
    setUp(() => db = yeniDb());
    tearDown(() => db.close());

    Future<KlasorAgaci> agacOku() async =>
        KlasorAgaci(await db.select(db.klasorler).get());

    Future<void> kayit(String id, String? klasorId) => db.defterKaydet(
      DefterKayitlariCompanion.insert(
        id: id,
        guncellendi: DateTime.utc(2026, 12, 20),
        defter: 'yanlislar',
        olusturuldu: DateTime.utc(2026, 12, 20),
      ).copyWith(klasorId: Value(klasorId)),
    );

    Future<String?> kayitKlasoru(String id) async => (await (db.select(
      db.defterKayitlari,
    )..where((t) => t.id.equals(id))).getSingle()).klasorId;

    test('Klasör oluşturma, iç içe, ad değiştirme', () async {
      final m = await db.klasorEkle('yanlislar', null, ' Matematik ');
      final t = await db.klasorEkle('yanlislar', m, 'Türev');
      await db.klasorAdDegistir(t, 'Türev ve uygulamaları');
      final a = await agacOku();
      expect(a.yolMetni(t), 'Matematik › Türev ve uygulamaları');
      expect(
        (await db.select(db.klasorler).get()).every((k) => k.kirli),
        isTrue,
      );
    });

    test('Klasör kendi alt klasörüne taşınamaz', () async {
      final m = await db.klasorEkle('yanlislar', null, 'Matematik');
      final t = await db.klasorEkle('yanlislar', m, 'Türev');
      final f = await db.klasorEkle('yanlislar', null, 'Fizik');
      expect(await db.klasorTasi(await agacOku(), m, t), isFalse);
      expect(await db.klasorTasi(await agacOku(), m, m), isFalse);
      expect(await db.klasorTasi(await agacOku(), t, f), isTrue);
      expect((await agacOku()).yolMetni(t), 'Fizik › Türev');
      expect(await db.klasorTasi(await agacOku(), t, null), isTrue);
      expect((await agacOku()).ustu(t), isNull);
    });

    test('Silinen klasörün içindekiler bir üst klasöre taşınır', () async {
      final m = await db.klasorEkle('yanlislar', null, 'Matematik');
      final t = await db.klasorEkle('yanlislar', m, 'Türev');
      final g = await db.klasorEkle('yanlislar', t, 'Grafik');
      await kayit('k1', t);
      await kayit('k2', g);
      await db.klasorSil(await agacOku(), t);
      final a = await agacOku();
      expect(a.gecerli(t), isNull);
      expect(a.yolMetni(g), 'Matematik › Grafik');
      expect(await kayitKlasoru('k1'), m);
      expect(await kayitKlasoru('k2'), g);
      // Kayıtlar silinmedi.
      expect(
        (await db.select(db.defterKayitlari).get()).where((k) => k.silindi),
        isEmpty,
      );
    });

    test('Birden çok kayıt bir klasöre taşınır', () async {
      final m = await db.klasorEkle('yanlislar', null, 'Matematik');
      await kayit('k1', null);
      await kayit('k2', null);
      await db.kayitlariTasi(['k1', 'k2'], m);
      expect(await kayitKlasoru('k1'), m);
      expect(await kayitKlasoru('k2'), m);
      await db.kayitlariTasi(['k2'], null);
      expect(await kayitKlasoru('k2'), isNull);
    });
  });
}
