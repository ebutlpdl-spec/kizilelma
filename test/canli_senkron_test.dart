import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kizilelma/ozellikler/kabuk/senkron_tetikleyici.dart';
import 'package:kizilelma/ozellikler/takvim/gorev_islemleri.dart';
import 'package:kizilelma/veri/hesap.dart';
import 'package:kizilelma/veri/saglayicilar.dart';
import 'package:kizilelma/veri/senkron.dart';
import 'package:kizilelma/veri/uzak_depo.dart';
import 'package:kizilelma/veri/veritabani.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

import 'senkron_test.dart' show SahteDepo, yeniDb;

class SayanDepo extends SahteDepo {
  int cekme = 0;
  bool bozuk = false;
  Future<void> Function()? gonderirken;

  @override
  Future<Map<String, dynamic>?> ayarlariCek() {
    cekme++;
    return super.ayarlariCek();
  }

  @override
  Future<void> kayitlariYaz(List<Map<String, dynamic>> l) async {
    if (bozuk) throw Exception('bozuk');
    await super.kayitlariYaz(l);
    await gonderirken?.call();
  }
}

/// Aynı hesapla açık iki cihaz: birindeki değişiklik diğerinde hemen görünür.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<void> gorevEkle(Veritabani db, String id) => db
      .into(db.gorevler)
      .insert(
        GorevlerCompanion.insert(
          id: id,
          guncellendi: DateTime.now().toUtc(),
          baslik: id,
          tarih: '2026-12-26',
        ),
      );
  Future<Gorev?> gorev(Veritabani db, String id) =>
      (db.select(db.gorevler)..where((g) => g.id.equals(id))).getSingleOrNull();

  Future<void> gecsin(WidgetTester t, int ms) async {
    for (var i = 0; i < ms ~/ 100; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> ikiCihaz(
    WidgetTester t,
    Future<void> Function(SayanDepo, Veritabani, Veritabani) is_,
  ) async {
    final depo = SayanDepo();
    final telefon = yeniDb(), tablet = yeniDb();
    await t.pumpWidget(
      Column(
        children: [
          for (final db in [telefon, tablet])
            ProviderScope(
              overrides: [
                veritabaniProvider.overrideWithValue(db),
                uzakDepoProvider.overrideWithValue(depo),
              ],
              child: const SenkronTetikleyici(child: SizedBox()),
            ),
        ],
      ),
    );
    await gecsin(t, 500);
    await is_(depo, telefon, tablet);
    await t.pumpWidget(const SizedBox());
    await telefon.close();
    await tablet.close();
    await t.pump(const Duration(seconds: 10));
  }

  testWidgets('Değişiklik diğer açık cihaza 2 saniye içinde gelir', (t) async {
    await ikiCihaz(t, (depo, telefon, tablet) async {
      await gorevEkle(telefon, 'a');
      await gorevEkle(telefon, 'b');
      await gecsin(t, 2000);
      expect(await gorev(tablet, 'a'), isNotNull);
      await telefon.gorevYapildi((await gorev(telefon, 'a'))!, true);
      await telefon.gorevSil((await gorev(telefon, 'b'))!);
      await gecsin(t, 2000);
      expect((await gorev(tablet, 'a'))!.yapildi, isTrue);
      expect((await gorev(tablet, 'b'))!.silindi, isTrue);
      // Ters yön: tablette yapılan telefonda görünür.
      await gorevEkle(tablet, 'c');
      await gecsin(t, 2000);
      expect(await gorev(telefon, 'c'), isNotNull);
    });
  });

  testWidgets('Değişiklik yokken ve hata varken sunucu yorulmaz', (t) async {
    await ikiCihaz(t, (depo, telefon, tablet) async {
      await gorevEkle(telefon, 'a');
      await gecsin(t, 3000);
      depo.cekme = 0;
      await gecsin(t, 15000);
      expect(depo.cekme, 0, reason: 'boşta istek');
      depo.bozuk = true;
      await gorevEkle(telefon, 'b');
      await gorevEkle(tablet, 'c');
      await gecsin(t, 15000);
      expect(depo.cekme, lessThan(8), reason: 'hatada art arda istek');
    });
  });

  test('Gönderilirken aynı saniyede yapılan değişiklik kaybolmaz', () async {
    final depo = SayanDepo();
    final telefon = yeniDb(), tablet = yeniDb();
    addTearDown(telefon.close);
    addTearDown(tablet.close);
    await gorevEkle(telefon, 'a');
    depo.gonderirken = () async {
      depo.gonderirken = null;
      final g = (await gorev(telefon, 'a'))!;
      await telefon.update(telefon.gorevler).replace(g.copyWith(yapildi: true));
    };
    await Senkron(telefon, depo).calistir();
    await Senkron(tablet, depo).calistir();
    expect((await gorev(tablet, 'a'))!.yapildi, isFalse);
    await Senkron(telefon, depo).calistir();
    await Senkron(tablet, depo).calistir();
    expect((await gorev(tablet, 'a'))!.yapildi, isTrue);
  });

  test('Eski ayarlı cihazda bir ayar değişince diğerleri ezilmez', () async {
    final depo = SahteDepo();
    final telefon = yeniDb(), tablet = yeniDb();
    addTearDown(telefon.close);
    addTearDown(tablet.close);
    Future<void> yaz(Veritabani db, String k, String d, int saat) => db
        .into(db.ayarlar)
        .insertOnConflictUpdate(
          AyarlarCompanion.insert(
            anahtar: k,
            deger: d,
            guncellendi: DateTime.utc(2026, 12, 26, saat),
            kirli: const Value(true),
          ),
        );
    await yaz(telefon, 'x', 'eski', 8);
    await yaz(telefon, 'y', 'eski', 8);
    await Senkron(telefon, depo).calistir();
    await Senkron(tablet, depo).calistir();
    await yaz(telefon, 'x', 'telefon', 9);
    await Senkron(telefon, depo).calistir();
    await yaz(tablet, 'y', 'tablet', 10);
    await Senkron(tablet, depo).calistir();
    await Senkron(telefon, depo).calistir();
    for (final db in [telefon, tablet]) {
      expect(await db.ayarOku('x'), 'telefon');
      expect(await db.ayarOku('y'), 'tablet');
    }
  });

  test(
    'Canlı bağlantı: Supabase istemcisi haberi diğer cihaza iletir',
    () async {
      // Supabase Realtime'ın küçük taklidi: katılmayı onaylar, yayını iletir.
      final sunucu = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final baglilar = <WebSocket, String>{};
      sunucu.listen((istek) async {
        final ws = await WebSocketTransformer.upgrade(istek);
        ws.listen((ham) {
          final [katilma, ref, konu as String, olay, veri] =
              jsonDecode(ham as String) as List;
          void cevap() => ws.add(
            jsonEncode([
              katilma,
              ref,
              konu,
              'phx_reply',
              {'status': 'ok', 'response': <String, Object>{}},
            ]),
          );
          if (olay == 'phx_join') baglilar[ws] = konu;
          if (olay == 'broadcast') {
            for (final e in baglilar.entries) {
              if (e.key != ws && e.value == konu) {
                e.key.add(jsonEncode([null, null, konu, 'broadcast', veri]));
              }
            }
          } else {
            cevap();
          }
        }, onDone: () => baglilar.remove(ws));
      });
      final adres = 'http://127.0.0.1:${sunucu.port}';
      final istemciler = [
        for (var i = 0; i < 3; i++) SupabaseClient(adres, 'k'),
      ];
      final haber = [0, 0, 0];
      final bagli = [for (var i = 0; i < 3; i++) Completer<void>()];
      // Üçüncü istemci başka bir hesap: haber ona gitmemeli.
      final canli = [
        for (final (i, k) in ['ben', 'ben', 'baskasi'].indexed)
          SupabaseDepo(istemciler[i], k).canliBaglan(
            degisti: () => haber[i]++,
            bagli: (b) {
              if (b && !bagli[i].isCompleted) bagli[i].complete();
            },
          ),
      ];
      await Future.wait([for (final b in bagli) b.future])
          .timeout(const Duration(seconds: 10));
      canli[0].haberVer();
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(haber, [0, 1, 0]);
      canli[1].kapat();
      canli[0].haberVer();
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(haber, [0, 1, 0]);
      for (final c in canli) {
        c.kapat();
      }
      for (final c in istemciler) {
        await c.dispose();
      }
      await sunucu.close(force: true);
    },
  );
}
