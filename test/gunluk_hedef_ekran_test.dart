import 'package:flutter_test/flutter_test.dart';
import 'package:kizilelma/ozellikler/ana_sayfa/gunluk_hedef.dart';
import 'package:kizilelma/veri/saglayicilar.dart';
import 'package:material_ui/material_ui.dart';

import 'ekran_test.dart' show uygulamayiAc, kapat;

void main() {
  setUp(() => GunlukHedefSorucu.etkin = true);
  tearDown(() => GunlukHedefSorucu.etkin = false);

  testWidgets('Günün ilk açılışında hedef sorulur ve kaydedilir', (t) async {
    final db = await uygulamayiAc(t);
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 300));
    }
    expect(find.text('Bugünkü hedefin ne?'), findsOneWidget);
    // Varsayılan en az hedef 3 saat: daha aşağı inilemez.
    final azalt = find.ancestor(
      of: find.byTooltip('15 dakika azalt'),
      matching: find.byType(IconButton),
    );
    expect(t.widget<IconButton>(azalt).onPressed, isNull);
    await t.tap(find.byTooltip('15 dakika artır'));
    await t.tap(find.byTooltip('15 dakika artır'));
    await t.pump();
    expect(find.text('3s 30dk'), findsWidgets);
    await t.tap(find.text('Hedefi kaydet'));
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 300));
    }
    final h = await db.select(db.gunlukHedefler).getSingle();
    expect(h.hedefDk, 210);
    expect(find.text('Bugünkü hedefin ne?'), findsNothing);
    // Ana sayfadaki halka yeni hedefi gösterir.
    expect(find.text('0dk / 3s 30dk'), findsOneWidget);
    await kapat(t, db);
  });

  testWidgets('Pencere kapatılırsa o gün tekrar sorulmaz', (t) async {
    final db = await uygulamayiAc(t);
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 300));
    }
    expect(find.text('Bugünkü hedefin ne?'), findsOneWidget);
    await t.pump(const Duration(milliseconds: 600));
    await t.tapAt(const Offset(20, 20));
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 300));
    }
    expect(find.text('Bugünkü hedefin ne?'), findsNothing);
    expect(await db.select(db.gunlukHedefler).get(), isEmpty);
    expect(await db.ayarOku(AyarAnahtari.hedefSoruldu), isNotNull);
    await kapat(t, db);
  });
}
