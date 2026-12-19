import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/zaman.dart';
import '../../veri/ortak.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/veritabani.dart';

/// Bir günün soru kayıtları (yeniden eskiye).
final gunSorulariProvider = StreamProvider.family<List<SoruKaydi>, String>((
  ref,
  gun,
) {
  final db = ref.watch(veritabaniProvider);
  return (db.select(db.soruKayitlari)
        ..where((t) => t.gun.equals(gun) & t.silindi.equals(false))
        ..orderBy([(t) => OrderingTerm.desc(t.tarih)]))
      .watch();
});

/// Son 7 günün soru kayıtları (yeniden eskiye): yanlış kayıt silinebilsin.
final sonSorularProvider = StreamProvider<List<SoruKaydi>>((ref) {
  final db = ref.watch(veritabaniProvider);
  final ilk = gunEkle(ref.watch(bugunProvider), -6);
  return (db.select(db.soruKayitlari)
        ..where(
          (t) => t.silindi.equals(false) & t.gun.isBiggerOrEqualValue(ilk),
        )
        ..orderBy([(t) => OrderingTerm.desc(t.tarih)])
        ..limit(50))
      .watch();
});

/// Tüm soru kayıtları (istatistik ve kaynak dökümü için).
final tumSorularProvider = StreamProvider<List<SoruKaydi>>((ref) {
  final db = ref.watch(veritabaniProvider);
  return (db.select(
    db.soruKayitlari,
  )..where((t) => t.silindi.equals(false))).watch();
});

extension SoruIslemleri on Veritabani {
  Future<void> soruSil(String id) =>
      (update(soruKayitlari)..where((t) => t.id.equals(id))).write(
        SoruKayitlariCompanion(
          silindi: const Value(true),
          guncellendi: Value(simdi()),
          kirli: const Value(true),
        ),
      );
}
