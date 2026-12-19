import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../veri/ortak.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/veritabani.dart';

/// Kaynak (kitap) listesi.
final kaynaklarProvider = StreamProvider<List<Kaynak>>((ref) {
  final db = ref.watch(veritabaniProvider);
  return (db.select(db.kaynaklar)
        ..where((t) => t.silindi.equals(false))
        ..orderBy([(t) => OrderingTerm(expression: t.ad)]))
      .watch();
});

/// Kimliğe göre kaynak adı (yoksa null).
final kaynakAdlariProvider = Provider<Map<String, String>>((ref) {
  final l = ref.watch(kaynaklarProvider).value ?? const [];
  return {for (final k in l) k.id: k.ad};
});

const birimler = {'sayfa': 'Sayfa', 'test': 'Test', 'unite': 'Ünite'};

extension KaynakIslemleri on Veritabani {
  Future<String> kaynakKaydet(KaynaklarCompanion k) async {
    final id = k.id.present ? k.id.value : yeniId();
    await into(kaynaklar).insertOnConflictUpdate(
      k.copyWith(
        id: Value(id),
        guncellendi: Value(simdi()),
        kirli: const Value(true),
      ),
    );
    return id;
  }

  Future<void> kaynakSil(String id) =>
      (update(kaynaklar)..where((t) => t.id.equals(id))).write(
        KaynaklarCompanion(
          silindi: const Value(true),
          guncellendi: Value(simdi()),
          kirli: const Value(true),
        ),
      );
}
