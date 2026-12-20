import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart' show IconData;

import '../../core/kurallar/aralikli_tekrar.dart';
import '../../veri/ortak.dart';
import '../../veri/hesap.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/veritabani.dart';
import 'klasor_agaci.dart';

/// Dört defter.
class DefterTuru {
  const DefterTuru(this.kod, this.ad, this.ikon, this.aciklama);
  final String kod;
  final String ad;
  final IconData ikon;
  final String aciklama;
}

const defterTurleri = [
  DefterTuru(
    'yanlislar',
    'Yanlışlar',
    Symbols.cancel,
    'Yanlış yaptığın soruları fotoğrafıyla kaydet. 1, 7 ve 30 gün sonra tekrar listesine düşer.',
  ),
  DefterTuru(
    'iyi_sorular',
    'İyi sorular',
    Symbols.star,
    'Öğretici ya da zorlayıcı bulduğun soruları sakla.',
  ),
  DefterTuru(
    'notlar',
    'Notlar',
    Symbols.edit_note,
    'Konu özetleri ve kısa notlar.',
  ),
  DefterTuru(
    'onemli',
    'Önemli bilgiler',
    Symbols.priority_high,
    'Formüller, istisnalar, unutmak istemediğin bilgiler.',
  ),
];

DefterTuru defterTuru(String kod) => defterTurleri.firstWhere(
  (d) => d.kod == kod,
  orElse: () => defterTurleri.first,
);

const iyiSoruEtiketleri = {'ogretici': 'Öğretici', 'zorlayici': 'Zorlayıcı'};

/// Bir defterin kayıtları (yeniden eskiye).
final defterKayitlariProvider =
    StreamProvider.family<List<DefterKaydi>, String>((ref, defter) {
      final db = ref.watch(veritabaniProvider);
      return (db.select(db.defterKayitlari)
            ..where((t) => t.defter.equals(defter) & t.silindi.equals(false))
            ..orderBy([(t) => OrderingTerm.desc(t.olusturuldu)]))
          .watch();
    });

/// Bir defterin klasörleri.
final klasorlerProvider = StreamProvider.family<List<Klasor>, String>((
  ref,
  defter,
) {
  final db = ref.watch(veritabaniProvider);
  return (db.select(
    db.klasorler,
  )..where((t) => t.defter.equals(defter) & t.silindi.equals(false))).watch();
});

/// Bir defterin klasör ağacı (klasörler yüklenene kadar boş ağaç).
final klasorAgaciProvider = Provider.family<KlasorAgaci, String>(
  (ref, defter) =>
      KlasorAgaci(ref.watch(klasorlerProvider(defter)).value ?? const []),
);

/// Her defterde o an açık olan klasör (null: defterin ana sayfası).
/// Sekme değişince ya da kayıt açıp dönünce kaldığın klasörde kalırsın.
final acikKlasorProvider = NotifierProvider.family<AcikKlasor, String?, String>(
  AcikKlasor.new,
);

class AcikKlasor extends Notifier<String?> {
  AcikKlasor(this.defter);
  final String defter;

  @override
  String? build() => null;

  void ac(String? id) => state = id;
}

/// Tüm yanlışlar (kaynak ekranı ve istatistik için).
final tumYanlislarProvider = StreamProvider<List<DefterKaydi>>((ref) {
  final db = ref.watch(veritabaniProvider);
  return (db.select(db.defterKayitlari)
        ..where((t) => t.defter.equals('yanlislar') & t.silindi.equals(false)))
      .watch();
});

final defterKaydiProvider = StreamProvider.family<DefterKaydi?, String>((
  ref,
  id,
) {
  final db = ref.watch(veritabaniProvider);
  return (db.select(
    db.defterKayitlari,
  )..where((t) => t.id.equals(id))).watchSingleOrNull();
});

/// Tekrar zamanı gelmiş yanlışlar.
final tekrarListesiProvider = StreamProvider<List<DefterKaydi>>((ref) {
  final db = ref.watch(veritabaniProvider);
  final bugun = ref.watch(bugunProvider);
  return (db.select(db.defterKayitlari)
        ..where(
          (t) =>
              t.defter.equals('yanlislar') &
              t.silindi.equals(false) &
              t.tekrarAsama.isSmallerThanValue(tekrarTamam) &
              t.tekrarTarihi.isSmallerOrEqualValue(bugun),
        )
        ..orderBy([(t) => OrderingTerm.asc(t.tekrarTarihi)]))
      .watch();
});

/// Fotoğraf (kayıtla aynı id).
final fotoProvider = FutureProvider.family<Uint8List?, String>((ref, id) async {
  final db = ref.watch(veritabaniProvider);
  final f = await (db.select(
    db.fotograflar,
  )..where((t) => t.id.equals(id))).getSingleOrNull();
  if (f?.veri != null) return f!.veri;
  // Telefonda yoksa (başka cihazda çekilmiş) sunucudan indirip sakla.
  final depo = ref.watch(uzakDepoProvider);
  if (depo == null) return null;
  try {
    final veri = await depo.fotoIndir(id);
    if (veri == null) return null;
    await db
        .into(db.fotograflar)
        .insertOnConflictUpdate(
          FotograflarCompanion(
            id: Value(id),
            veri: Value(veri),
            guncellendi: Value(f?.guncellendi ?? simdi()),
            kirli: const Value(false),
          ),
        );
    return veri;
  } catch (_) {
    return null;
  }
});

extension DefterIslemleri on Veritabani {
  Future<void> defterKaydet(DefterKayitlariCompanion k) => into(defterKayitlari)
      .insertOnConflictUpdate(
        k.copyWith(guncellendi: Value(simdi()), kirli: const Value(true)),
      );

  Future<void> fotoKaydet(String id, Uint8List? veri) async {
    if (veri == null) {
      await (update(fotograflar)..where((t) => t.id.equals(id))).write(
        FotograflarCompanion(
          silindi: const Value(true),
          veri: const Value(null),
          guncellendi: Value(simdi()),
          kirli: const Value(true),
        ),
      );
      return;
    }
    await into(fotograflar).insertOnConflictUpdate(
      FotograflarCompanion.insert(
        id: id,
        guncellendi: simdi(),
        veri: Value(veri),
      ),
    );
  }

  Future<void> defterSil(String id) async {
    await (update(defterKayitlari)..where((t) => t.id.equals(id))).write(
      DefterKayitlariCompanion(
        silindi: const Value(true),
        guncellendi: Value(simdi()),
        kirli: const Value(true),
      ),
    );
    await fotoKaydet(id, null);
  }

  /// Yeni klasör; kimliğini döndürür.
  Future<String> klasorEkle(String defter, String? ustId, String ad) async {
    final id = yeniId();
    await into(klasorler).insert(
      KlasorlerCompanion.insert(
        id: id,
        guncellendi: simdi(),
        defter: defter,
        ustId: Value(ustId),
        ad: ad.trim(),
        olusturuldu: simdi(),
      ),
    );
    return id;
  }

  Future<void> klasorAdDegistir(String id, String ad) =>
      (update(klasorler)..where((t) => t.id.equals(id))).write(
        KlasorlerCompanion(
          ad: Value(ad.trim()),
          guncellendi: Value(simdi()),
          kirli: const Value(true),
        ),
      );

  /// Klasörü başka bir klasörün içine (null: ana sayfaya) taşır. Bir klasör
  /// kendi içine ya da kendi alt klasörüne taşınamaz (false döner).
  Future<bool> klasorTasi(KlasorAgaci agac, String id, String? yeniUst) async {
    if (yeniUst != null && agac.icindeMi(yeniUst, id)) return false;
    await (update(klasorler)..where((t) => t.id.equals(id))).write(
      KlasorlerCompanion(
        ustId: Value(yeniUst),
        guncellendi: Value(simdi()),
        kirli: const Value(true),
      ),
    );
    return true;
  }

  /// Klasörü siler; içindeki alt klasörler ve kayıtlar bir üst klasöre
  /// taşınır (hiçbir kayıt silinmez).
  Future<void> klasorSil(KlasorAgaci agac, String id) async {
    final ust = agac.ustu(id);
    final zaman = simdi();
    await transaction(() async {
      for (final a in agac.altlar(id)) {
        await (update(klasorler)..where((t) => t.id.equals(a.id))).write(
          KlasorlerCompanion(
            ustId: Value(ust),
            guncellendi: Value(zaman),
            kirli: const Value(true),
          ),
        );
      }
      await (update(
        defterKayitlari,
      )..where((t) => t.klasorId.equals(id) & t.silindi.equals(false))).write(
        DefterKayitlariCompanion(
          klasorId: Value(ust),
          guncellendi: Value(zaman),
          kirli: const Value(true),
        ),
      );
      await (update(klasorler)..where((t) => t.id.equals(id))).write(
        KlasorlerCompanion(
          silindi: const Value(true),
          guncellendi: Value(zaman),
          kirli: const Value(true),
        ),
      );
    });
  }

  /// Kayıtları bir klasöre (null: ana sayfaya) taşır.
  Future<void> kayitlariTasi(Iterable<String> idler, String? klasorId) async {
    final zaman = simdi();
    await (update(
      defterKayitlari,
    )..where((t) => t.id.isIn(idler.toList()))).write(
      DefterKayitlariCompanion(
        klasorId: Value(klasorId),
        guncellendi: Value(zaman),
        kirli: const Value(true),
      ),
    );
  }

  /// "Tekrar çöz" sonucu.
  Future<void> tekrarIsaretle(DefterKaydi k, bool dogru, String bugun) async {
    final s = tekrarSonucu(k.tekrarAsama, dogru, bugun);
    await (update(defterKayitlari)..where((t) => t.id.equals(k.id))).write(
      DefterKayitlariCompanion(
        tekrarAsama: Value(s.asama),
        tekrarTarihi: Value(s.tarih),
        guncellendi: Value(simdi()),
        kirli: const Value(true),
      ),
    );
  }
}
