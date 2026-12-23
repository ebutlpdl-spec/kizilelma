import 'package:drift/drift.dart'
    show DatabaseConnection, Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kizilelma/core/zaman.dart';
import 'package:kizilelma/servisler/odak_servisi.dart';
import 'package:kizilelma/uygulama.dart';
import 'package:kizilelma/veri/saglayicilar.dart';
import 'package:kizilelma/veri/veritabani.dart';
import 'package:material_ui/material_ui.dart';

Veritabani yeniDb() => Veritabani(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

Future<void> olculenEkle(Veritabani db, String gun) {
  final bas = gunVeDakika(gun, 15 * 60);
  return db
      .into(db.odakSeanslari)
      .insert(
        OdakSeanslariCompanion.insert(
          id: 'olculen',
          guncellendi: DateTime.now().toUtc(),
          baslangic: bas,
          bitis: bas.add(const Duration(minutes: 40)),
          olculenSn: 38 * 60 + 12,
          gun: gun,
          ders: const Value('Fizik'),
          kirli: const Value(false),
        ),
      );
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final bugun = gunAnahtari(DateTime.now());
  final dun = gunEkle(bugun, -1);

  test('Ölçülen seansta sadece ders değişir', () async {
    final db = yeniDb();
    addTearDown(db.close);
    await olculenEkle(db, dun);
    final s = await db.select(db.odakSeanslari).getSingle();
    await seansDuzenle(db, s, ders: 'Kimya', gun: bugun, dakika: 500);
    final y = await db.select(db.odakSeanslari).getSingle();
    expect((y.ders, y.gun, y.olculenSn), ('Kimya', dun, 38 * 60 + 12));
    expect((y.baslangic, y.bitis), (s.baslangic, s.bitis));
    expect(y.kirli, isTrue);
  });

  test('Elle eklenen seansta ders, gün ve süre değişir', () async {
    final db = yeniDb();
    addTearDown(db.close);
    await elleSureEkle(db, gun: bugun, dakika: 30, ders: 'Fizik');
    final s = await db.select(db.odakSeanslari).getSingle();
    await seansDuzenle(db, s, ders: 'Tarih', gun: dun, dakika: 75);
    final y = await db.select(db.odakSeanslari).getSingle();
    expect((y.ders, y.gun, y.olculenSn), ('Tarih', dun, 75 * 60));
    expect(gunAnahtari(y.baslangic), dun);
    expect(y.bitis.difference(y.baslangic).inMinutes, 75);
    expect(y.elle, isTrue);
  });

  testWidgets('Dünkü seansa dokunup dersi değiştirme', (t) async {
    final db = yeniDb();
    await olculenEkle(db, dun);
    await t.binding.setSurfaceSize(const Size(390, 1500));
    final kap = ProviderContainer(
      overrides: [veritabaniProvider.overrideWithValue(db)],
    );
    Future<void> bekle() async {
      for (var i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 200));
      }
    }

    await t.pumpWidget(
      UncontrolledProviderScope(
        container: kap,
        child: const KizilelmaUygulamasi(),
      ),
    );
    await t.pump(const Duration(milliseconds: 800));
    kap.read(yonlendiriciProvider).go('/odak');
    await bekle();
    await t.tap(find.textContaining('Dün · '));
    await bekle();
    expect(find.text('Seansı düzenle'), findsOneWidget);
    expect(find.text('Süre'), findsNothing);
    await t.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Fizik'),
      ),
    );
    await bekle();
    await t.tap(find.text('Matematik').last);
    await bekle();
    await t.tap(find.text('Kaydet'));
    await bekle();
    expect((await db.select(db.odakSeanslari).getSingle()).ders, 'Matematik');

    // Elle eklemede gün satırı var.
    await t.tap(find.text('Elle süre ekle'));
    await bekle();
    expect(find.text('Gün'), findsOneWidget);
    expect(find.text('Bugün'), findsWidgets);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    kap.dispose();
    await db.close();
    await t.pump(const Duration(seconds: 1));
  });
}
