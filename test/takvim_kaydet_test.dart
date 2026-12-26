import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kizilelma/ozellikler/takvim/gorev_duzenle.dart';
import 'package:kizilelma/ozellikler/takvim/takvim_ekrani.dart';
import 'package:kizilelma/uygulama.dart';
import 'package:kizilelma/veri/saglayicilar.dart';
import 'package:material_ui/material_ui.dart';

import 'ekranlar_test.dart' show ornekVeri;

/// Telefonda kaydetme anlık bitmez. O sırada ikinci kez dokunmak ya da pencereyi
/// elle kapatmak arkadaki Takvim sayfasını da kapatmamalı (beyaz ekran).
void main() {
  for (final durum in ['tek dokunma', 'çift dokunma', 'pencereyi kapatma']) {
    testWidgets('Yavaş kaydetme, $durum: takvim yerinde kalır', (t) async {
      final db = await ornekVeri();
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
      await t.pump(const Duration(milliseconds: 800));
      kap.read(yonlendiriciProvider).go('/takvim');
      for (var i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 300));
      }
      final g = (await db.select(db.gorevler).get()).firstWhere(
        (g) => g.id == 'g1',
      );
      final sayfa = t.element(find.byType(TakvimEkrani));
      unawaited(gorevDuzenle(sayfa, gorev: g, gun: g.tarih));
      for (var i = 0; i < 4; i++) {
        await t.pump(const Duration(milliseconds: 200));
      }
      // Veritabanı meşgul: kaydetme kilit açılana kadar bekler.
      final kilit = Completer<void>();
      final islem = db.transaction(() => kilit.future);
      await t.pump();
      final dugme = find.text('Kaydet').last;
      await t.ensureVisible(dugme);
      await t.pump(const Duration(milliseconds: 300));
      await t.tap(dugme);
      await t.pump(const Duration(milliseconds: 100));
      if (durum == 'çift dokunma') {
        await t.tap(dugme, warnIfMissed: false);
        await t.pump(const Duration(milliseconds: 100));
      }
      if (durum == 'pencereyi kapatma') {
        Navigator.pop(t.element(dugme));
        await t.pump(const Duration(milliseconds: 20));
      }
      kilit.complete();
      await islem;
      for (var i = 0; i < 8; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(t.takeException(), isNull);
      expect(find.text('Kaydet'), findsNothing);
      expect(find.byType(TakvimEkrani), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      kap.dispose();
      await db.close();
      await t.pump(const Duration(seconds: 1));
    });
  }
}
