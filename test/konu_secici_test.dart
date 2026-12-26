import 'package:flutter_test/flutter_test.dart';
import 'package:kizilelma/core/dersler.dart';
import 'package:kizilelma/core/tema.dart';
import 'package:kizilelma/ozellikler/ortak/secici.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late List<String?> sonuc;

  Future<void> ac(WidgetTester t, {String? secili}) async {
    sonuc = [];
    await t.pumpWidget(
      MaterialApp(
        theme: temaOlustur(koyu: false, renk: TemaRengi.kizil),
        home: Builder(
          builder: (c) => TextButton(
            onPressed: () async => sonuc.add(
              await konuSec(
                c,
                alan: 'AYT',
                ders: 'Fizik',
                mufredat: Mufredat.maarif,
                secili: secili,
              ),
            ),
            child: const Text('aç'),
          ),
        ),
      ),
    );
    await t.tap(find.text('aç'));
    await t.pumpAndSettle();
  }

  testWidgets('Üniteye girip tek konu seçilir', (t) async {
    await ac(t);
    await t.tap(find.text('Kuvvet ve Hareket (11. sınıf)'));
    await t.pumpAndSettle();
    await t.tap(find.text('Serbest Düşme'));
    await t.pumpAndSettle();
    expect(sonuc, ['Serbest Düşme']);
  });

  testWidgets('Tümü ünitenin adını seçer', (t) async {
    await ac(t);
    await t.tap(find.text('Kuvvet ve Hareket (11. sınıf)'));
    await t.pumpAndSettle();
    await t.tap(find.text('Tümü'));
    await t.pumpAndSettle();
    expect(sonuc, ['Kuvvet ve Hareket (11. sınıf)']);
  });

  testWidgets('Geri, pencereyi kapatmadan ünitelere döner', (t) async {
    await ac(t, secili: 'Serbest Düşme');
    expect(find.text('Sürtünme Kuvveti'), findsOneWidget); // içeride açılır
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('Optik'), findsOneWidget);
    expect(sonuc, isEmpty);
  });

  testWidgets('Arama alt konuları da bulur', (t) async {
    await ac(t);
    await t.enterText(find.byType(TextField), 'sürtünme');
    await t.pumpAndSettle();
    await t.tap(find.text('Sürtünme Kuvveti'));
    await t.pumpAndSettle();
    expect(sonuc, ['Sürtünme Kuvveti']);
  });
}
