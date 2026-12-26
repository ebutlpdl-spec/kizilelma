import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kizilelma/core/dersler.dart';
import 'package:kizilelma/core/tema.dart';
import 'package:kizilelma/ozellikler/ana_sayfa/ana_sayfa.dart';
import 'package:kizilelma/core/yks_sayaci.dart';
import 'package:kizilelma/ozellikler/konular/konular_ekrani.dart';
import 'package:kizilelma/core/zaman.dart';
import 'package:kizilelma/veri/veritabani.dart';

Veritabani dosyaDb(File f) => Veritabani(
  DatabaseConnection(NativeDatabase(f), closeStreamsSynchronously: true),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Maarif konuları', () {
    test('Maarif AYT matematikte integral yok, türev var', () {
      final m = konular('AYT', 'Matematik', mufredat: Mufredat.maarif);
      expect(m.any((k) => k.contains('İntegral')), isFalse);
      expect(m, contains('Türev'));
      expect(maarifteOlmayanlar('AYT', 'Matematik'), contains('İntegral'));
    });
    test('Klasik liste değişmedi, integral duruyor', () {
      expect(
        konular('AYT', 'Matematik').any((k) => k.contains('İntegral')),
        isTrue,
      );
    });
    test('Her dersin Maarif listesi var; klasikte alt konu yok', () {
      for (final alan in ['TYT', 'AYT']) {
        for (final d in dersler(alan)) {
          expect(maarifListesiVar(alan, d), isTrue, reason: '$alan $d');
          expect(uniteler(alan, d).every((u) => u.altlar.isEmpty), isTrue);
        }
      }
    });
    test('Üniteler alt konulara ayrılıyor', () {
      final u = uniteler(
        'AYT',
        'Fizik',
        mufredat: Mufredat.maarif,
      ).firstWhere((u) => u.ad.startsWith('Kuvvet ve Hareket'));
      expect(u.altlar, containsAll(['Serbest Düşme', 'Sürtünme Kuvveti']));
    });
    test('Aynı derste iki konu aynı adı taşımıyor', () {
      for (final alan in ['TYT', 'AYT']) {
        for (final d in dersler(alan)) {
          final adlar = [
            for (final u in uniteler(alan, d, mufredat: Mufredat.maarif)) ...[
              u.ad,
              ...u.altlar,
            ],
          ];
          expect(adlar.toSet().length, adlar.length, reason: '$alan $d');
        }
      }
    });
    test('Eski ünite işareti alt konularda geçerli, alt konununki önce', () {
      const u = Unite('Yeni', ['a', 'b'], ['Eski']);
      final m = {'TYT|Fizik|Eski': 3, 'TYT|Fizik|b': 1};
      expect(konuDurumu(m, 'TYT', 'Fizik', u, 'a'), 3);
      expect(konuDurumu(m, 'TYT', 'Fizik', u, 'b'), 1);
      expect(konuDurumu(const {}, 'TYT', 'Fizik', u, 'a'), 0);
    });
    test('Kod çevirisi bilinmeyende klasik', () {
      expect(Mufredat.koddan('maarif'), Mufredat.maarif);
      expect(Mufredat.koddan(null), Mufredat.klasik);
      expect(Mufredat.koddan('xyz'), Mufredat.klasik);
    });
  });

  group('YKS sayacı · Maarif', () {
    test('Maarif öğrencisi 2027 yerine 2028 sınavına sayar', () {
      final d = yksDurumu('2026-12-19', enErkenYil: maarifIlkYksYili);
      expect(d.yil, 2028);
      expect(d.tahmini, isTrue);
      expect(d.kalanGun, gunFarki('2026-12-19', '2028-06-17'));
    });
    test('2028 listede varsa ona sayar', () {
      const liste = [
        YksSinavi(2027, '2027-06-19', '2027-06-20'),
        YksSinavi(2028, '2028-06-17', '2028-06-18'),
      ];
      final d = yksDurumu('2026-12-19', liste: liste, enErkenYil: 2028);
      expect(d.yil, 2028);
      expect(d.kalanGun, gunFarki('2026-12-19', '2028-06-17'));
    });
  });

  test('Eski (sürüm 1) veritabanı kayıtları koruyarak yükselir', () async {
    final klasor = await Directory.systemTemp.createTemp('kizilelma');
    final f = File('${klasor.path}/vt.sqlite');
    final t = DateTime.utc(2026, 12, 19);

    // Önce güncel şemayla oluştur, sonra sütunları silip sürüm 1'e indir.
    var db = dosyaDb(f);
    await db
        .into(db.soruKayitlari)
        .insert(
          SoruKayitlariCompanion.insert(
            id: 'a',
            guncellendi: t,
            tarih: t,
            gun: '2026-12-19',
            alan: 'TYT',
            ders: 'Türkçe',
            dogru: const Value(12),
          ),
        );
    await db.customStatement('ALTER TABLE soru_kayitlari DROP COLUMN mufredat');
    await db.customStatement(
      'ALTER TABLE defter_kayitlari DROP COLUMN mufredat',
    );
    // Sürüm 5'te gelen klasörler de yoktu.
    await db.customStatement(
      'ALTER TABLE defter_kayitlari DROP COLUMN klasor_id',
    );
    await db.customStatement('DROP TABLE klasorler');
    // Sürüm 6'da gelen günlük hedefler ve sürüm 7'de gelen deneme notu da yoktu.
    await db.customStatement('DROP TABLE gunluk_hedefler');
    await db.customStatement('DROP TABLE konu_tekrarlari');
    await db.customStatement('ALTER TABLE denemeler DROP COLUMN not_metni');
    // Sürüm 3'te gelen takvim sütunları da sürüm 1'de yoktu.
    await db.customStatement('DROP INDEX IF EXISTS gorev_seri');
    for (final c in [
      'renk',
      'not_metni',
      'hatirlatma_dk',
      'tekrar',
      'tekrar_bitis',
      'seri_id',
      'etkinlik',
      'konu_tekrar_id',
      'tekrar_adimi',
    ]) {
      await db.customStatement('ALTER TABLE gorevler DROP COLUMN $c');
    }
    await db.customStatement('PRAGMA user_version = 1');
    await db.close();

    db = dosyaDb(f);
    final kayit = await db.select(db.soruKayitlari).getSingle();
    expect(kayit.dogru, 12);
    expect(kayit.mufredat, isNull);
    final v = await db.customSelect('PRAGMA user_version').getSingle();
    expect(v.data.values.first, db.schemaVersion);
    final gorevSutunlari = await db
        .customSelect('PRAGMA table_info(gorevler)')
        .get();
    expect(
      gorevSutunlari.map((r) => r.data['name']),
      containsAll([
        'renk',
        'seri_id',
        'hatirlatma_dk',
        'etkinlik',
        'konu_tekrar_id',
        'tekrar_adimi',
      ]),
    );
    final defterSutunlari = await db
        .customSelect('PRAGMA table_info(defter_kayitlari)')
        .get();
    expect(defterSutunlari.map((r) => r.data['name']), contains('klasor_id'));
    expect(await db.select(db.klasorler).get(), isEmpty);
    expect(await db.select(db.gunlukHedefler).get(), isEmpty);
    expect(await db.select(db.konuTekrarlari).get(), isEmpty);
    final denemeSutunlari = await db
        .customSelect('PRAGMA table_info(denemeler)')
        .get();
    expect(denemeSutunlari.map((r) => r.data['name']), contains('not_metni'));
    await db.close();
    await klasor.delete(recursive: true);
  });

  testWidgets('YKS kartı: Maarif öğrencisine 2028 (tahmini) sayar', (t) async {
    await t.pumpWidget(
      MaterialApp(
        theme: temaOlustur(koyu: false, renk: TemaRengi.kizil),
        home: const Scaffold(body: YksKarti(bugun: '2026-12-19', maarif: true)),
      ),
    );
    expect(find.text("2028 YKS'ye kalan · tahmini"), findsOneWidget);
    final gun = gunFarki('2026-12-19', '2028-06-17');
    expect(find.text('$gun gün'), findsOneWidget);
    expect(find.textContaining('ÖSYM henüz açıklamadı'), findsOneWidget);

    await t.pumpWidget(
      MaterialApp(
        theme: temaOlustur(koyu: false, renk: TemaRengi.kizil),
        home: const Scaffold(body: YksKarti(bugun: '2026-12-19')),
      ),
    );
    expect(find.text("2027 YKS'ye kalan"), findsOneWidget);
    expect(find.textContaining('tahmini'), findsNothing);
  });
}
