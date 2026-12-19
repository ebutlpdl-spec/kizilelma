import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dersler.dart';
import '../../veri/ortak.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/veritabani.dart';

/// Tüm denemeler (eskiden yeniye).
final denemelerProvider = StreamProvider<List<Deneme>>((ref) {
  final db = ref.watch(veritabaniProvider);
  return (db.select(db.denemeler)
        ..where((t) => t.silindi.equals(false))
        ..orderBy([
          (t) => OrderingTerm.asc(t.gun),
          (t) => OrderingTerm.asc(t.guncellendi),
        ]))
      .watch();
});

/// Bir alanın branş denemesi yapılabilecek dersleri.
List<String> bransDersleri(String alan) => [
  for (final b in denemeBolumleri(alan))
    for (final d in b.dersler) d.ders,
];

/// Bir dersin soru sayısı (genel denemede).
int dersSoruSayisi(String alan, String ders) {
  for (final b in denemeBolumleri(alan)) {
    for (final d in b.dersler) {
      if (d.ders == ders) return d.soru;
    }
  }
  return 0;
}

extension DenemeIslemleri on Veritabani {
  Future<void> denemeKaydet(DenemelerCompanion d) =>
      into(denemeler).insertOnConflictUpdate(
        d.copyWith(
          id: d.id.present ? d.id : Value(yeniId()),
          guncellendi: Value(simdi()),
          kirli: const Value(true),
        ),
      );

  Future<void> denemeSil(String id) =>
      (update(denemeler)..where((t) => t.id.equals(id))).write(
        DenemelerCompanion(
          silindi: const Value(true),
          guncellendi: Value(simdi()),
          kirli: const Value(true),
        ),
      );
}
