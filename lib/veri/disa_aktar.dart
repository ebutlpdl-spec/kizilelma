import 'dart:convert';

import 'package:drift/drift.dart' hide JsonKey;
import 'package:share_plus/share_plus.dart';

import '../core/zaman.dart';
import 'veritabani.dart';

/// Tüm verileri tek bir JSON belgesine çevirir ("Verilerimi dışa aktar").
/// Supabase ücretsiz planında otomatik yedek olmadığı için kişinin kendi yedeği.
Future<Map<String, Object?>> veriBelgesi(
  Veritabani db, {
  bool fotograflar = false,
}) async {
  Future<List<Map<String, dynamic>>> tablo(
    Future<List<DataClass>> Function() oku,
  ) async => [for (final s in await oku()) s.toJson()];

  final belge = <String, Object?>{
    'uygulama': 'Kızılelma',
    'surum': 1,
    'olusturuldu': DateTime.now().toUtc().toIso8601String(),
    'soru_kayitlari': await tablo(
      () => (db.select(
        db.soruKayitlari,
      )..where((t) => t.silindi.equals(false))).get(),
    ),
    'odak_seanslari': await tablo(
      () => (db.select(
        db.odakSeanslari,
      )..where((t) => t.silindi.equals(false))).get(),
    ),
    'gorevler': await tablo(
      () =>
          (db.select(db.gorevler)..where((t) => t.silindi.equals(false))).get(),
    ),
    'sablonlar': await tablo(
      () => (db.select(
        db.sablonlar,
      )..where((t) => t.silindi.equals(false))).get(),
    ),
    'aylik_hedefler': await tablo(
      () => (db.select(
        db.aylikHedefler,
      )..where((t) => t.silindi.equals(false))).get(),
    ),
    'defter_kayitlari': await tablo(
      () => (db.select(
        db.defterKayitlari,
      )..where((t) => t.silindi.equals(false))).get(),
    ),
    'klasorler': await tablo(
      () => (db.select(
        db.klasorler,
      )..where((t) => t.silindi.equals(false))).get(),
    ),
    'kaynaklar': await tablo(
      () => (db.select(
        db.kaynaklar,
      )..where((t) => t.silindi.equals(false))).get(),
    ),
    'denemeler': await tablo(
      () => (db.select(
        db.denemeler,
      )..where((t) => t.silindi.equals(false))).get(),
    ),
    'konu_durumlari': await tablo(
      () => (db.select(
        db.konuDurumlari,
      )..where((t) => t.silindi.equals(false))).get(),
    ),
    'uyku_kayitlari': await tablo(
      () => (db.select(
        db.uykuKayitlari,
      )..where((t) => t.silindi.equals(false))).get(),
    ),
    'gunluk_hedefler': await tablo(
      () => (db.select(
        db.gunlukHedefler,
      )..where((t) => t.silindi.equals(false))).get(),
    ),
    'konu_tekrarlari': await tablo(
      () => (db.select(
        db.konuTekrarlari,
      )..where((t) => t.silindi.equals(false))).get(),
    ),
    'ayarlar': {
      for (final a in await db.select(db.ayarlar).get())
        if (!a.anahtar.startsWith('_')) a.anahtar: a.deger,
    },
  };
  if (fotograflar) {
    final f = await (db.select(
      db.fotograflar,
    )..where((t) => t.silindi.equals(false) & t.veri.isNotNull())).get();
    belge['fotograflar'] = {for (final x in f) x.id: base64Encode(x.veri!)};
  }
  return belge;
}

/// JSON dosyasını paylaşır (telefonda paylaş menüsü, web'de indirme).
Future<void> verileriDisaAktar(
  Veritabani db, {
  bool fotograflar = false,
}) async {
  final belge = await veriBelgesi(db, fotograflar: fotograflar);
  final bayt = Uint8List.fromList(
    utf8.encode(const JsonEncoder.withIndent(' ').convert(belge)),
  );
  final ad = 'kizilelma_yedek_${gunAnahtari(DateTime.now())}.json';
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile.fromData(bayt, mimeType: 'application/json', name: ad)],
      fileNameOverrides: [ad],
      subject: 'Kızılelma yedeği',
    ),
  );
}
