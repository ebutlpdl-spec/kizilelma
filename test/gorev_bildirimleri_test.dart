import 'package:drift/drift.dart'
    show DatabaseConnection, Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kizilelma/core/zaman.dart';
import 'package:kizilelma/ozellikler/takvim/gorev_bildirimleri.dart';
import 'package:kizilelma/ozellikler/takvim/gorev_islemleri.dart';
import 'package:kizilelma/servisler/bildirim_servisi.dart';
import 'package:kizilelma/uygulama.dart';
import 'package:kizilelma/veri/hesap.dart';
import 'package:kizilelma/veri/saglayicilar.dart';
import 'package:kizilelma/veri/veritabani.dart';
import 'package:material_ui/material_ui.dart';

import 'senkron_test.dart' show SahteDepo;

Veritabani yeniDb() => Veritabani(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

final bugun = gunAnahtari(DateTime.now());

Future<Gorev> ekle(
  Veritabani db,
  String id, {
  int gunSonra = 2,
  bool hatirlatici = true,
}) async {
  await db.gorevKaydet(
    GorevlerCompanion.insert(
      id: id,
      guncellendi: DateTime.now().toUtc(),
      baslik: 'Görev $id',
      tarih: gunEkle(bugun, gunSonra),
      saatDk: const Value(600),
      hatirlatici: Value(hatirlatici),
    ),
  );
  return oku(db, id);
}

Future<Gorev> oku(Veritabani db, String id) =>
    (db.select(db.gorevler)..where((t) => t.id.equals(id))).getSingle();

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('Görev numarası sabit ve platformdan bağımsız', () {
    // Elle hesaplanan değer: ((7*31+97)*31+98) = 9832.
    expect(BildirimNo.gorev('ab'), 1000 + 9832);
    expect(
      BildirimNo.gorev('kt_0b7e1c1e-9a3f-4f0e-8d4e-1b6f7a_12'),
      inInclusiveRange(1000, 1000999),
    );
  });

  test('Silinen, yapılan, taşınan ve kapatılan görevin bildirimi listede '
      'güncellenir', () async {
    final db = yeniDb();
    addTearDown(db.close);
    final simdi = DateTime.now();
    Future<Set<String>> liste() async => {
      for (final b in await db.gorevBildirimleri(simdi)) b.gorevId,
    };
    final sil = await ekle(db, 'sil');
    final yap = await ekle(db, 'yap');
    final tasi = await ekle(db, 'tasi');
    await ekle(db, 'kapat');
    await ekle(db, 'sessiz', hatirlatici: false);
    await ekle(db, 'uzak', gunSonra: 40);
    expect(await liste(), {'sil', 'yap', 'tasi', 'kapat'});
    await db.gorevSil(sil);
    await db.gorevYapildi(yap, true);
    await db.gorevZamaniniDegistir(
      tasi,
      tarih: gunEkle(bugun, 3),
      saatDk: 900,
      sureDk: 60,
    );
    await ekle(db, 'kapat', hatirlatici: false);
    final son = await db.gorevBildirimleri(simdi);
    expect(son.single.gorevId, 'tasi');
    expect(son.single.an, gunVeDakika(gunEkle(bugun, 3), 900));
    // İşareti kaldırılan görevin bildirimi geri gelir.
    await db.gorevYapildi(await oku(db, 'yap'), false);
    expect(await liste(), {'yap', 'tasi'});
  });

  test('Sunucuda önceki açılıştan kalan bildirimler temizlenir', () async {
    final db = yeniDb();
    addTearDown(db.close);
    final depo = SahteDepo()..kuyruk['n123456'] = 'Eskiden silinmiş görev';
    final a = await ekle(db, 'a');
    await ekle(db, 'b');
    // Yeni açılış: bu nesne daha önce hiçbir şey planlamadı.
    var uzak = UzakGorevBildirimleri();
    await uzak.gonder(db, depo, pushAcik: true);
    expect(depo.kuyruk.keys, {'g:a', 'g:b'});
    // Liste değişmediyse sunucuya yeniden gidilmez.
    await uzak.gonder(db, depo, pushAcik: true);
    expect(depo.esitlemeSayisi, 1);
    uzak = UzakGorevBildirimleri();
    await db.gorevSil(a);
    await uzak.gonder(db, depo, pushAcik: true);
    expect(depo.kuyruk.keys, {'g:b'});
  });

  test('Şeması eski sunucuda da silinen görevin bildirimi kalkar', () async {
    final db = yeniDb();
    addTearDown(db.close);
    final depo = SahteDepo()..esitlemeVar = false;
    final a = await ekle(db, 'a');
    await ekle(db, 'b');
    await UzakGorevBildirimleri().gonder(db, depo, pushAcik: true);
    expect(depo.kuyruk.values, {'Görev a', 'Görev b'});
    await db.gorevSil(a);
    await UzakGorevBildirimleri().gonder(db, depo, pushAcik: true);
    expect(depo.kuyruk.values, {'Görev b'});
  });

  testWidgets('Uygulamada görev silinince sunucudaki bildirimi de silinir', (
    t,
  ) async {
    final db = yeniDb();
    final depo = SahteDepo()..kuyruk['n999'] = 'eski';
    final a = await ekle(db, 'a');
    await ekle(db, 'b');
    final kap = ProviderContainer(
      overrides: [
        veritabaniProvider.overrideWithValue(db),
        uzakDepoProvider.overrideWithValue(depo),
      ],
    );
    Future<void> bekle() async {
      for (var i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    await t.pumpWidget(
      UncontrolledProviderScope(
        container: kap,
        child: const KizilelmaUygulamasi(),
      ),
    );
    await bekle();
    kap.read(senkronIstegiProvider.notifier).iste();
    await bekle();
    expect(depo.kuyruk.keys, {'g:a', 'g:b'});
    await db.gorevSil(a);
    await bekle();
    expect(depo.kuyruk.keys, {'g:b'});
    await t.pumpWidget(const SizedBox());
    kap.dispose();
    await db.close();
    await t.pump(const Duration(seconds: 1));
  });
}
