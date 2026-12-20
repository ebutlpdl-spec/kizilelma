import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kizilelma/core/kurallar/deneme.dart';
import 'package:kizilelma/uygulama.dart';
import 'package:kizilelma/veri/saglayicilar.dart';
import 'package:material_ui/material_ui.dart';

import 'ekranlar_test.dart' show ornekVeri;

Future<ProviderContainer> ac(
  WidgetTester t,
  String yol, {
  bool ustune = false,
}) async {
  final db = await ornekVeri();
  await t.binding.setSurfaceSize(const Size(390, 844));
  final kap = ProviderContainer(
    overrides: [veritabaniProvider.overrideWithValue(db)],
  );
  addTearDown(() async {
    await t.pumpWidget(const SizedBox());
    kap.dispose();
    await db.close();
    await t.pump(const Duration(seconds: 1));
  });
  await t.pumpWidget(
    UncontrolledProviderScope(
      container: kap,
      child: const KizilelmaUygulamasi(),
    ),
  );
  await t.pump(const Duration(milliseconds: 800));
  final y = kap.read(yonlendiriciProvider);
  if (ustune) {
    y.go('/denemeler');
    await t.pump(const Duration(milliseconds: 300));
    y.push(yol);
  } else {
    y.go(yol);
  }
  for (var i = 0; i < 4; i++) {
    await t.pump(const Duration(milliseconds: 300));
  }
  return kap;
}

void main() {
  testWidgets('Özel sekmesi: grafik, son deneme ve konulara göre başarı', (
    t,
  ) async {
    await ac(t, '/denemeler');
    await t.tap(find.text('Özel'));
    for (var i = 0; i < 3; i++) {
      await t.pump(const Duration(milliseconds: 300));
    }
    expect(find.text('Doğru oranı gelişimi'), findsOneWidget);
    expect(find.text('Son özel deneme'), findsOneWidget);
    // Son deneme (o2): Türev 7/10, Limit 4/6, Fizik 2/5 → 13/21.
    expect(find.text('%62 doğru'), findsWidgets);
    expect(find.text('Not: Süre yetmedi'), findsOneWidget);
    await t.scrollUntilVisible(
      find.text('Konulara göre'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    // Türev hem son denemenin tablosunda hem konu listesinde.
    expect(find.text('Matematik · Türev'), findsNWidgets(2));
    // Ders süzgeci: sadece Fizik; konu listesinden Türev çıkar.
    await t.tap(find.widgetWithText(ChoiceChip, 'Fizik'));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Matematik · Türev'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('Özel deneme eklenir: ders, konu, soru, doğru, yanlış', (
    t,
  ) async {
    final kap = await ac(t, '/deneme-ekle?tur=ozel&alan=AYT', ustune: true);
    expect(find.text('Özel deneme ekle'), findsOneWidget);
    await t.enterText(find.widgetWithText(TextField, 'Deneme adı'), 'Yazılı');
    await t.tap(find.text('Ders seç'));
    for (var i = 0; i < 3; i++) {
      await t.pump(const Duration(milliseconds: 300));
    }
    await t.tap(find.text('Kimya').last);
    for (var i = 0; i < 3; i++) {
      await t.pump(const Duration(milliseconds: 300));
    }
    await t.enterText(find.widgetWithText(TextField, 'Soru'), '12');
    await t.enterText(find.widgetWithText(TextField, 'Doğru'), '8');
    await t.enterText(find.widgetWithText(TextField, 'Yanlış'), '2');
    await t.pump();
    expect(find.text('Boş 2'), findsOneWidget);
    expect(find.text('12 soru · %67 doğru'), findsOneWidget);
    // Doğru + yanlış soru sayısını geçerse uyarır, kaydetmez.
    await t.enterText(find.widgetWithText(TextField, 'Yanlış'), '6');
    await t.pump();
    expect(find.text('En fazla 12 soru'), findsOneWidget);
    await t.enterText(find.widgetWithText(TextField, 'Yanlış'), '2');
    await t.tap(find.text('Kaydet'));
    for (var i = 0; i < 3; i++) {
      await t.pump(const Duration(milliseconds: 300));
    }
    final db = kap.read(veritabaniProvider);
    final d = await (db.select(
      db.denemeler,
    )..where((x) => x.ad.equals('Yazılı'))).getSingle();
    expect(d.tur, 'ozel');
    final s = sonuclariCoz(d.sonuclar).single;
    expect(s.ders, 'Kimya');
    expect(s.soruSayisi, 12);
    expect(s.b, 2);
    expect(t.takeException(), isNull);
  });
}
