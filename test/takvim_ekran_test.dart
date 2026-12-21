import 'package:drift/drift.dart'
    show DatabaseConnection, Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kizilelma/core/bicim.dart';
import 'package:kizilelma/core/zaman.dart';
import 'package:kizilelma/ozellikler/takvim/hizli_ekle.dart';
import 'package:kizilelma/ozellikler/takvim/takvim_ekrani.dart';
import 'package:kizilelma/uygulama.dart';
import 'package:kizilelma/veri/saglayicilar.dart';
import 'package:kizilelma/veri/veritabani.dart';
import 'package:material_ui/material_ui.dart';

/// Takvim ekranını gerçek uygulamanın içinde açar.
Future<(Veritabani, ProviderContainer)> takvimiAc(
  WidgetTester t, {
  Gorunum gorunum = Gorunum.gun,
  Future<void> Function(Veritabani)? hazirla,
}) async {
  final db = Veritabani(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
  await db.ayarYaz(AyarAnahtari.takvimGorunumu, gorunum.name);
  if (hazirla != null) await hazirla(db);
  await t.binding.setSurfaceSize(const Size(390, 800));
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
    await t.pump(const Duration(milliseconds: 200));
  }
  return (db, kap);
}

Future<void> kapat(WidgetTester t, Veritabani db, ProviderContainer k) async {
  await t.pumpWidget(const SizedBox());
  k.dispose();
  await db.close();
  await t.pump(const Duration(seconds: 1));
}

Future<List<Gorev>> gorevler(Veritabani db) =>
    (db.select(db.gorevler)..where((x) => x.silindi.equals(false))).get();

/// Görev, ekranın ortasına denk gelsin diye şimdiki saatte (21:00'i geçmez).
int gorunurSaat() => (gununDakikasi(DateTime.now()) ~/ 60).clamp(0, 21) * 60;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  for (final g in Gorunum.values) {
    testWidgets('Görünüm açılır: ${g.ad}', (t) async {
      final (db, k) = await takvimiAc(
        t,
        gorunum: g,
        hazirla: (db) async {
          final bugun = gunAnahtari(DateTime.now());
          for (var i = 0; i < 6; i++) {
            await db
                .into(db.gorevler)
                .insert(
                  GorevlerCompanion.insert(
                    id: 'g$i',
                    guncellendi: DateTime.now().toUtc(),
                    baslik: 'Çok uzun bir görev başlığı numara $i',
                    tarih: bugun,
                    saatDk: Value(i < 4 ? gorunurSaat() + i * 10 : null),
                    sureDk: const Value(45),
                    ders: const Value('Fizik'),
                  ),
                );
          }
        },
      );
      expect(t.takeException(), isNull);
      await kapat(t, db, k);
    });
  }

  testWidgets('Boş saate dokununca taslak ve panel; Kaydet görevi ekler', (
    t,
  ) async {
    final (db, k) = await takvimiAc(t);
    await t.tapAt(const Offset(250, 420));
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Başlık ekle'), findsOneWidget);
    expect(find.text('(Başlıksız)'), findsOneWidget);
    // Panel ekranın içinde, alt menünün üstünde.
    expect(
      t.getRect(find.byType(HizliEkle)).bottom,
      lessThanOrEqualTo(t.getRect(find.byType(TakvimEkrani)).bottom),
    );
    await t.enterText(find.byType(TextField).last, 'Limit tekrarı');
    await t.pump();
    expect(find.text('Limit tekrarı'), findsWidgets);
    await t.tap(find.text('Matematik').last);
    await t.pump();
    await t.tap(find.text('Kaydet'));
    await t.pump(const Duration(milliseconds: 400));
    final l = await gorevler(db);
    expect(l.single.baslik, 'Limit tekrarı');
    expect(l.single.sureDk, 60);
    expect(l.single.saatDk! % 60, 0);
    expect(l.single.ders, 'Matematik');
    expect(l.single.hatirlatmaDk, 10);
    expect(find.text('Başlık ekle'), findsNothing);
    await kapat(t, db, k);
  });

  testWidgets('Basılı tutup sürükleyince görev bir saat ileri kayar', (
    t,
  ) async {
    final saat = gorunurSaat();
    final (db, k) = await takvimiAc(
      t,
      hazirla: (db) => db
          .into(db.gorevler)
          .insert(
            GorevlerCompanion.insert(
              id: 'a',
              guncellendi: DateTime.now().toUtc(),
              baslik: 'Türev',
              tarih: gunAnahtari(DateTime.now()),
              saatDk: Value(saat),
              sureDk: const Value(60),
            ),
          ),
    );
    final blok = find.text('Türev');
    expect(blok, findsOneWidget);
    final g = await t.startGesture(t.getCenter(blok));
    await t.pump(const Duration(milliseconds: 700));
    for (var i = 0; i < 8; i++) {
      await g.moveBy(const Offset(0, 7));
      await t.pump(const Duration(milliseconds: 16));
    }
    await g.up();
    for (var i = 0; i < 5; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
    final l = await gorevler(db);
    expect(l.single.saatDk, saat + 60);
    expect(find.text('Geri al'), findsOneWidget);
    // Geri al: eski saate döner.
    await t.tap(find.text('Geri al'));
    await t.pump(const Duration(milliseconds: 400));
    expect((await gorevler(db)).single.saatDk, saat);
    await kapat(t, db, k);
  });

  /// Izgarayı en üste (00:00) kaydırır.
  Future<void> enUste(WidgetTester t) async {
    final dikey = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );
    t.state<ScrollableState>(dikey.first).position.jumpTo(0);
    await t.pump(const Duration(milliseconds: 100));
  }

  Future<void> uykuEkle(Veritabani db, String tarih) => db
      .into(db.gorevler)
      .insert(
        GorevlerCompanion.insert(
          id: 'uyku',
          guncellendi: DateTime.now().toUtc(),
          baslik: 'Uyku',
          tarih: tarih,
          saatDk: const Value(23 * 60),
          sureDk: const Value(8 * 60),
          etkinlik: const Value(true),
        ),
      );

  testWidgets('Gece yarısını geçen görev ertesi günün başında görünür', (
    t,
  ) async {
    final bugun = gunAnahtari(DateTime.now());
    final (db, k) = await takvimiAc(
      t,
      hazirla: (db) => uykuEkle(db, gunEkle(bugun, -1)),
    );
    await enUste(t);
    expect(
      find.bySemanticsLabel(
        RegExp('^Uyku, 23:00 – 07:00 \\(ertesi gün\\), önceki günden'),
      ),
      findsOneWidget,
    );
    await t.tap(find.text('Uyku'));
    for (var i = 0; i < 5; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
    expect(find.textContaining('23:00 – 07:00 (ertesi gün)'), findsWidgets);
    expect(t.takeException(), isNull);
    await kapat(t, db, k);
  });

  testWidgets('Taşan parçayı sürükleyince görev ertesi güne geçer', (t) async {
    final bugun = gunAnahtari(DateTime.now());
    final (db, k) = await takvimiAc(
      t,
      hazirla: (db) => uykuEkle(db, gunEkle(bugun, -1)),
    );
    await enUste(t);
    Future<void> surukle(Finder f, double dy) async {
      final g = await t.startGesture(t.getCenter(f));
      await t.pump(const Duration(milliseconds: 700));
      for (var i = 0; i < 8; i++) {
        await g.moveBy(Offset(0, dy / 8));
        await t.pump(const Duration(milliseconds: 16));
      }
      await g.up();
      for (var i = 0; i < 5; i++) {
        await t.pump(const Duration(milliseconds: 200));
      }
    }

    // Saat yüksekliği 56: bir saat yukarı. Görev dün 22:00'de başlar,
    // bugün 06:00'da biter.
    await surukle(find.text('Uyku'), -56);
    var l = await gorevler(db);
    expect(
      (l.single.tarih, l.single.saatDk, l.single.sureDk),
      (gunEkle(bugun, -1), 22 * 60, 480),
    );
    // Seçili kalan bloğu iki saat aşağı: görev bugün 00:00'da başlar.
    await surukle(find.text('Uyku').last, 112);
    l = await gorevler(db);
    expect((l.single.tarih, l.single.saatDk, l.single.sureDk), (bugun, 0, 480));
    expect(t.takeException(), isNull);
    await kapat(t, db, k);
  });

  testWidgets('Hafta görünümünde pazar gecesi pazartesiye taşar', (t) async {
    final pzt = haftaBasi(gunAnahtari(DateTime.now()));
    final (db, k) = await takvimiAc(
      t,
      gorunum: Gorunum.hafta,
      hazirla: (db) => uykuEkle(db, gunEkle(pzt, -1)),
    );
    await enUste(t);
    expect(
      find.bySemanticsLabel(RegExp('^Uyku, .*önceki günden')),
      findsOneWidget,
    );
    expect(t.takeException(), isNull);
    await kapat(t, db, k);
  });

  testWidgets('Göreve dokununca ayrıntı; tamamlandı işaretlenir', (t) async {
    final (db, k) = await takvimiAc(
      t,
      hazirla: (db) => db
          .into(db.gorevler)
          .insert(
            GorevlerCompanion.insert(
              id: 'a',
              guncellendi: DateTime.now().toUtc(),
              baslik: 'Paragraf',
              tarih: gunAnahtari(DateTime.now()),
              saatDk: Value(gorunurSaat()),
              sureDk: const Value(90),
              notMetni: const Value('Kitap 3, test 12'),
            ),
          ),
    );
    await t.tap(find.text('Paragraf'));
    for (var i = 0; i < 5; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('Kitap 3, test 12'), findsOneWidget);
    await t.tap(find.text('Tamamlandı olarak işaretle'));
    await t.pump(const Duration(milliseconds: 500));
    expect((await gorevler(db)).single.yapildi, isTrue);
    expect(t.takeException(), isNull);
    await kapat(t, db, k);
  });

  testWidgets('Hafta görünümünde güne dokununca gün görünümü açılır', (
    t,
  ) async {
    final (db, k) = await takvimiAc(t, gorunum: Gorunum.hafta);
    final bugun = gunAnahtari(DateTime.now());
    await t.tap(find.bySemanticsLabel(RegExp('gününü aç')).first);
    await t.pump(const Duration(milliseconds: 500));
    // Gün görünümünde hafta şeridi var ("Önceki hafta" düğmesi).
    expect(find.byTooltip('Önceki hafta'), findsOneWidget);
    expect(bugun, isNotEmpty);
    await kapat(t, db, k);
  });

  testWidgets('Gün görünümünden haftaya geçince hafta Pazartesi başlar', (
    t,
  ) async {
    final (db, k) = await takvimiAc(t);
    Future<void> bekle() async {
      for (var i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    await t.tap(find.byTooltip('Görünüm'));
    await bekle();
    await t.tap(find.text('Hafta').last);
    await bekle();
    final pazartesi = haftaBasi(gunAnahtari(DateTime.now()));
    expect(
      find.bySemanticsLabel('${tarihYaz(pazartesi, gunAdi: true)} gününü aç'),
      findsOneWidget,
    );
    expect(t.takeException(), isNull);
    await kapat(t, db, k);
  });

  testWidgets('Kopyala: boş saate dokununca yapışır, Geri al ve Bitti', (
    t,
  ) async {
    final (db, k) = await takvimiAc(
      t,
      hazirla: (db) => db
          .into(db.gorevler)
          .insert(
            GorevlerCompanion.insert(
              id: 'a',
              guncellendi: DateTime.now().toUtc(),
              baslik: 'Paragraf',
              tarih: gunAnahtari(DateTime.now()),
              saatDk: Value(gorunurSaat()),
              sureDk: const Value(45),
              ders: const Value('Türkçe'),
            ),
          ),
    );
    Future<void> bekle() async {
      for (var i = 0; i < 5; i++) {
        await t.pump(const Duration(milliseconds: 150));
      }
    }

    await t.tap(find.text('Paragraf'));
    await bekle();
    await t.tap(find.byTooltip('Kopyala'));
    await bekle();
    expect(find.text('"Paragraf" kopyalandı'), findsOneWidget);
    expect(find.text('Görev ekle'), findsNothing);

    // Boş bir saate dokun: kopya oraya yapışır, taslak paneli açılmaz.
    final blok = t.getRect(find.text('Paragraf'));
    final y = blok.top > 420 ? blok.top - 160 : blok.bottom + 160;
    await t.tapAt(Offset(250, y));
    await bekle();
    var l = await gorevler(db);
    expect(l, hasLength(2));
    final kopya = l.firstWhere((g) => g.id != 'a');
    expect(
      (kopya.baslik, kopya.ders, kopya.sureDk),
      ('Paragraf', 'Türkçe', 45),
    );
    expect(kopya.saatDk! % 15, 0);
    expect(find.text('Başlık ekle'), findsNothing);
    expect(find.text('Yapıştırıldı'), findsOneWidget);

    await t.tap(find.text('Geri al'));
    await bekle();
    l = await gorevler(db);
    expect(l.single.id, 'a');

    await t.tap(find.text('Bitti'));
    await bekle();
    expect(find.textContaining('kopyalandı'), findsNothing);
    expect(find.text('Görev ekle'), findsOneWidget);
    expect(t.takeException(), isNull);
    await kapat(t, db, k);
  });

  testWidgets('Etkinlikte "Tamamlandı" düğmesi yok', (t) async {
    final (db, k) = await takvimiAc(
      t,
      hazirla: (db) => db
          .into(db.gorevler)
          .insert(
            GorevlerCompanion.insert(
              id: 'u',
              guncellendi: DateTime.now().toUtc(),
              baslik: 'Okul',
              tarih: gunAnahtari(DateTime.now()),
              saatDk: Value(gorunurSaat()),
              sureDk: const Value(60),
              etkinlik: const Value(true),
            ),
          ),
    );
    await t.tap(find.text('Okul'));
    for (var i = 0; i < 5; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('Etkinlik · işaretlenmez'), findsOneWidget);
    expect(find.text('Tamamlandı olarak işaretle'), findsNothing);
    await kapat(t, db, k);
  });
}
