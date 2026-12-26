import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kizilelma/core/zaman.dart';
import 'package:kizilelma/uygulama.dart';
import 'package:kizilelma/veri/saglayicilar.dart';
import 'package:kizilelma/veri/veritabani.dart';
import 'package:material_ui/material_ui.dart';

import 'senkron_test.dart' show yeniDb;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets(
    'Kayan görevler: yapılan eski gününe, silinen silinir, geri alınır',
    (t) async {
      final db = yeniDb();
      final bugun = gunAnahtari(DateTime.now());
      final dun = gunEkle(bugun, -1), once = gunEkle(bugun, -2);
      for (final (id, ilk) in [
        ('Fizik testi', once),
        ('Paragraf', dun),
        ('Deneme', dun),
        ('Bugünkü iş', null),
      ]) {
        await db
            .into(db.gorevler)
            .insert(
              GorevlerCompanion.insert(
                id: id,
                guncellendi: DateTime.now().toUtc(),
                baslik: id,
                tarih: bugun,
                ilkTarih: Value(ilk),
                saatDk: const Value(9 * 60),
                sureDk: const Value(60),
              ),
            );
      }
      Future<Gorev> gorev(String id) =>
          (db.select(db.gorevler)..where((g) => g.id.equals(id))).getSingle();
      Future<void> bekle() async {
        for (var i = 0; i < 5; i++) {
          await t.pump(const Duration(milliseconds: 200));
        }
      }

      await t.binding.setSurfaceSize(const Size(390, 844));
      final kap = ProviderContainer(
        overrides: [veritabaniProvider.overrideWithValue(db)],
      );
      await t.pumpWidget(
        UncontrolledProviderScope(
          container: kap,
          child: const KizilelmaUygulamasi(),
        ),
      );
      await bekle();
      kap.read(yonlendiriciProvider).push('/kayan-gorevler');
      await bekle();
      expect(find.text('Bugünkü iş').hitTestable(), findsNothing);
      Finder dugme(String gorevAdi, String ad) => find.descendant(
        of: find.widgetWithText(ListTile, gorevAdi),
        matching: find.byTooltip(ad),
      );
      await t.tap(dugme('Fizik testi', 'yapıldı').hitTestable());
      await t.tap(dugme('Paragraf', 'sil').hitTestable());
      await bekle();
      await t.tap(find.text('Uygula: 1 yapıldı, 1 silinecek'));
      await bekle();
      final f = await gorev('Fizik testi');
      expect(
        (f.tarih, f.yapildi, f.saatDk, f.ilkTarih),
        (once, true, 540, null),
      );
      expect((await gorev('Paragraf')).silindi, isTrue);
      expect((await gorev('Deneme')).tarih, bugun);
      await t.tap(find.text('Geri al'));
      await bekle();
      final g = await gorev('Fizik testi');
      expect((g.tarih, g.yapildi, g.ilkTarih), (bugun, false, once));
      expect((await gorev('Paragraf')).silindi, isFalse);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      kap.dispose();
      await db.close();
      await t.pump(const Duration(seconds: 1));
    },
  );
}
