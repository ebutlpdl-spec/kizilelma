import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kizilelma/veri/disa_aktar.dart';
import 'package:kizilelma/veri/veritabani.dart';

void main() {
  test(
    'Dışa aktarma JSON olarak yazılabilir, silinenler ve cihaz ayarları girmez',
    () async {
      final db = Veritabani(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
      final t = DateTime.utc(2026, 12, 19, 9);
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
              dogru: const Value(10),
            ),
          );
      await db
          .into(db.soruKayitlari)
          .insert(
            SoruKayitlariCompanion.insert(
              id: 'b',
              guncellendi: t,
              tarih: t,
              gun: '2026-12-19',
              alan: 'TYT',
              ders: 'Fizik',
              silindi: const Value(true),
            ),
          );
      await db
          .into(db.fotograflar)
          .insert(
            FotograflarCompanion.insert(
              id: 'f',
              guncellendi: t,
              veri: Value(Uint8List.fromList([1, 2, 3])),
            ),
          );
      await db
          .into(db.ayarlar)
          .insert(
            AyarlarCompanion.insert(
              anahtar: 'odak_dk',
              deger: '45',
              guncellendi: t,
            ),
          );
      await db
          .into(db.ayarlar)
          .insert(
            AyarlarCompanion.insert(
              anahtar: '_son_ders',
              deger: 'Fizik',
              guncellendi: t,
            ),
          );

      final b = await veriBelgesi(db, fotograflar: true);
      final metin = jsonEncode(b);
      final geri = jsonDecode(metin) as Map<String, dynamic>;
      expect((geri['soru_kayitlari'] as List).length, 1);
      expect((geri['soru_kayitlari'] as List).first['ders'], 'Türkçe');
      expect(geri['ayarlar'], {'odak_dk': '45'});
      expect(geri['fotograflar'], {
        'f': base64Encode([1, 2, 3]),
      });
      final fotosuz = await veriBelgesi(db);
      expect(fotosuz.containsKey('fotograflar'), isFalse);
      await db.close();
    },
  );
}
