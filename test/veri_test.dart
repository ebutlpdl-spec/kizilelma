import 'dart:convert';

import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kizilelma/ozellikler/takvim/gorev_islemleri.dart';
import 'package:kizilelma/veri/veritabani.dart';

Veritabani bellekDb() => Veritabani(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Yapılmayan görev bugüne aktarılır, ilk tarih saklanır', () async {
    final db = bellekDb();
    await db.gorevKaydet(
      GorevlerCompanion.insert(
        id: 'a',
        guncellendi: DateTime.utc(2026),
        baslik: 'Paragraf',
        tarih: '2026-12-17',
      ),
    );
    await db.gorevKaydet(
      GorevlerCompanion.insert(
        id: 'b',
        guncellendi: DateTime.utc(2026),
        baslik: 'Türev',
        tarih: '2026-12-18',
        yapildi: const Value(true),
      ),
    );
    final n = await db.gorevleriAktar('2026-12-19');
    expect(n, 1);
    final a = await (db.select(
      db.gorevler,
    )..where((t) => t.id.equals('a'))).getSingle();
    expect(a.tarih, '2026-12-19');
    expect(a.ilkTarih, '2026-12-17');
    final b = await (db.select(
      db.gorevler,
    )..where((t) => t.id.equals('b'))).getSingle();
    expect(b.tarih, '2026-12-18');
    await db.close();
  });

  test('Günlük şablon sadece seçilen günlere eklenir', () async {
    final db = bellekDb();
    final s = Sablon(
      id: 's',
      guncellendi: DateTime.utc(2026),
      silindi: false,
      kirli: false,
      ad: 'Hafta içi',
      tur: 'gunluk',
      gunler: '1,2,3,4,5',
      gorevler: jsonEncode([
        {'baslik': 'Paragraf'},
        {'baslik': 'Problem'},
      ]),
    );
    // 14–20 Aralık 2026: Pzt–Paz
    final n = await db.sablonuUygula(s, '2026-12-14', '2026-12-20');
    expect(n, 10);
    final hafta = await (db.select(
      db.gorevler,
    )..where((t) => t.tarih.equals('2026-12-19'))).get();
    expect(hafta, isEmpty);
    await db.close();
  });

  test('Haftalık program görevi kendi gününe eklenir', () async {
    final db = bellekDb();
    final s = Sablon(
      id: 'h',
      guncellendi: DateTime.utc(2026),
      silindi: false,
      kirli: false,
      ad: 'Hafta',
      tur: 'haftalik',
      gunler: '',
      gorevler: jsonEncode([
        {'baslik': 'Deneme', 'gun': 6},
      ]),
    );
    final n = await db.sablonuUygula(s, '2026-12-14', '2026-12-27');
    expect(n, 2);
    final g = await db.select(db.gorevler).get();
    expect(g.map((e) => e.tarih).toSet(), {'2026-12-19', '2026-12-26'});
    await db.close();
  });
}
