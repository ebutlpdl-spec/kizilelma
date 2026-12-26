import 'dart:convert';

import 'package:drift/drift.dart'
    show DatabaseConnection, Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kizilelma/core/zaman.dart';
import 'package:kizilelma/uygulama.dart';
import 'package:kizilelma/veri/hesap.dart';
import 'package:kizilelma/veri/saglayicilar.dart';
import 'package:kizilelma/veri/veritabani.dart';
import 'package:material_ui/material_ui.dart';

/// Örnek kayıtlarla her ekranı açar: taşma ya da hata olursa test kırılır.
Future<Veritabani> ornekVeri() async {
  final db = Veritabani(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
  final simdi = DateTime.now().toUtc();
  final bugun = gunAnahtari(simdi);
  for (var i = 0; i < 12; i++) {
    final g = gunEkle(bugun, -i);
    final b = gunBaslangici(g).add(const Duration(hours: 9));
    await db
        .into(db.odakSeanslari)
        .insert(
          OdakSeanslariCompanion.insert(
            id: 'o$i',
            guncellendi: simdi,
            baslangic: b,
            bitis: b.add(Duration(minutes: 30 + i * 15)),
            olculenSn: (30 + i * 15) * 60,
            gun: g,
            ders: const Value('Matematik'),
          ),
        );
    await db
        .into(db.soruKayitlari)
        .insert(
          SoruKayitlariCompanion.insert(
            id: 's$i',
            guncellendi: simdi,
            tarih: b,
            gun: g,
            alan: 'TYT',
            ders: 'Matematik',
            konu: const Value('Problemler'),
            kaynakId: const Value('k1'),
            dogru: Value(10 + i),
            yanlis: const Value(4),
            bos: const Value(1),
            islemHatasi: const Value(2),
            dikkat: const Value(1),
            bilgiEksigi: const Value(1),
          ),
        );
    final yat = gunBaslangici(gunEkle(g, -1))
        .add(Duration(hours: 23, minutes: 10 + i * 5));
    await db
        .into(db.uykuKayitlari)
        .insert(
          UykuKayitlariCompanion.insert(
            id: 'u$i',
            guncellendi: simdi,
            yatis: yat,
            kalkis: Value(yat.add(const Duration(hours: 7, minutes: 20))),
            gece: Value(g),
          ),
        );
  }
  await db
      .into(db.kaynaklar)
      .insert(
        KaynaklarCompanion.insert(
          id: 'k1',
          guncellendi: simdi,
          ad: 'Problemler Soru Bankası',
          ders: 'Matematik',
          birim: 'sayfa',
          toplam: const Value(400),
          biten: const Value(120),
        ),
      );
  for (var i = 0; i < 4; i++) {
    await db
        .into(db.defterKayitlari)
        .insert(
          DefterKayitlariCompanion.insert(
            id: 'd$i',
            guncellendi: simdi,
            defter: i < 3 ? 'yanlislar' : 'iyi_sorular',
            ders: const Value('Matematik'),
            konu: const Value('Problemler'),
            kaynakId: const Value('k1'),
            yer: Value('s. ${100 + i} / 7'),
            notMetni: const Value(
              'Oran orantıyı yanlış kurdum, ters orantı olacaktı.',
            ),
            hataTuru: Value(i < 3 ? 'İşlem hatası' : null),
            etiket: Value(i == 3 ? 'zorlayici' : null),
            zorluk: Value(i == 3 ? 4 : null),
            tekrarAsama: Value(i == 0 ? 1 : 0),
            tekrarTarihi: Value(gunEkle(bugun, i == 2 ? 3 : -1)),
            olusturuldu: simdi,
          ),
        );
  }
  // Özel (okul konu denemesi) örnekleri.
  for (var i = 0; i < 3; i++) {
    await db
        .into(db.denemeler)
        .insert(
          DenemelerCompanion.insert(
            id: 'o$i',
            guncellendi: simdi,
            tur: 'ozel',
            alan: 'AYT',
            gun: gunEkle(bugun, -15 + i * 5),
            ad: Value(i == 0 ? 'Okul · Türev taraması' : null),
            notMetni: Value(i == 2 ? 'Süre yetmedi' : null),
            sonuclar: Value(
              jsonEncode([
                {
                  'ders': 'Matematik',
                  'konu': 'Türev',
                  'soru': 10,
                  'd': 5 + i,
                  'y': 3,
                  'b': 2 - (i > 2 ? 2 : i),
                },
                {
                  'ders': 'Matematik',
                  'konu': 'Limit ve Süreklilik',
                  'soru': 6,
                  'd': 4,
                  'y': 1,
                  'b': 1,
                },
                {'ders': 'Fizik', 'soru': 5, 'd': 2, 'y': 2, 'b': 1},
              ]),
            ),
          ),
        );
  }
  final siralar = [
    ['Türkçe', 'Sosyal', 'Matematik', 'Fen'],
    ['Matematik', 'Fen', 'Türkçe', 'Sosyal'],
  ];
  for (var i = 0; i < 5; i++) {
    await db
        .into(db.denemeler)
        .insert(
          DenemelerCompanion.insert(
            id: 'n$i',
            guncellendi: simdi,
            tur: 'genel',
            alan: 'TYT',
            gun: gunEkle(bugun, -30 + i * 6),
            ad: Value(i.isEven ? 'Deneme ${i + 1}' : null),
            sonuclar: Value(
              jsonEncode([
                {'ders': 'Türkçe', 'd': 28 + i, 'y': 6, 'b': 6},
                {'ders': 'Matematik', 'd': 18 + i, 'y': 5, 'b': 7},
                {'ders': 'Fizik', 'd': 3, 'y': 2, 'b': 2},
              ]),
            ),
            cozumSirasi: Value(jsonEncode(siralar[i % 2])),
            sureler: Value(
              jsonEncode({
                'Türkçe': 40,
                'Matematik': 60,
                'Fen': 20,
                'Sosyal': 15,
              }),
            ),
          ),
        );
    await db
        .into(db.denemeler)
        .insert(
          DenemelerCompanion.insert(
            id: 'b$i',
            guncellendi: simdi,
            tur: 'brans',
            alan: 'TYT',
            ders: const Value('Matematik'),
            gun: gunEkle(bugun, -20 + i * 4),
            toplamSureDk: const Value(45),
            strateji: Value(
              i.isEven ? 'İki tur: önce kolaylar' : 'Baştan sona sırayla',
            ),
            sonuclar: Value(
              jsonEncode([
                {'ders': 'Matematik', 'd': 20 + i, 'y': 4, 'b': 6},
              ]),
            ),
          ),
        );
  }
  await db
      .into(db.sablonlar)
      .insert(
        SablonlarCompanion.insert(
          id: 'sb',
          guncellendi: simdi,
          ad: 'Hafta içi',
          tur: 'gunluk',
          gunler: const Value('1,2,3,4,5'),
          gorevler: Value(
            jsonEncode([
              {
                'baslik': 'Paragraf 20 soru',
                'ders': 'Türkçe',
                'saatDk': 1020,
                'sureDk': 30,
              },
            ]),
          ),
        ),
      );
  await db
      .into(db.gorevler)
      .insert(
        GorevlerCompanion.insert(
          id: 'g1',
          guncellendi: simdi,
          baslik: 'Türev testi',
          tarih: bugun,
          ilkTarih: Value(gunEkle(bugun, -1)),
          ders: const Value('Matematik'),
        ),
      );
  // Dün 23:00'te başlayıp bugün 07:00'de biten etkinlik (gece yarısını geçer).
  await db
      .into(db.gorevler)
      .insert(
        GorevlerCompanion.insert(
          id: 'uyku',
          guncellendi: simdi,
          baslik: 'Uyku',
          tarih: gunEkle(bugun, -1),
          saatDk: const Value(23 * 60),
          sureDk: const Value(8 * 60),
          etkinlik: const Value(true),
        ),
      );
  // Konu tekrarı: biri sürüyor (ilk tekrar yapılmış), biri bitmiş.
  await db
      .into(db.konuTekrarlari)
      .insert(
        KonuTekrarlariCompanion.insert(
          id: 'kt1',
          guncellendi: simdi,
          alan: 'TYT',
          ders: 'Matematik',
          konu: 'Problemler',
          calismaGunu: gunEkle(bugun, -4),
          plan: '[{"g":1,"i":"Konu özetini oku"},{"g":4,"i":"Özeti oku, 15 soru çöz"},{"g":10,"i":""}]',
        ),
      );
  await db
      .into(db.gorevler)
      .insert(
        GorevlerCompanion.insert(
          id: 'kt_kt1_0',
          guncellendi: simdi,
          baslik: 'Problemler · 1. tekrar',
          tarih: gunEkle(bugun, -3),
          yapildi: const Value(true),
          konuTekrarId: const Value('kt1'),
          tekrarAdimi: const Value(0),
        ),
      );
  await db
      .into(db.gorevler)
      .insert(
        GorevlerCompanion.insert(
          id: 'kt_kt1_1',
          guncellendi: simdi,
          baslik: 'Problemler · 2. tekrar',
          tarih: bugun,
          ders: const Value('Matematik'),
          notMetni: const Value('Özeti oku, 15 soru çöz'),
          sureDk: const Value(30),
          konuTekrarId: const Value('kt1'),
          tekrarAdimi: const Value(1),
        ),
      );
  await db
      .into(db.konuTekrarlari)
      .insert(
        KonuTekrarlariCompanion.insert(
          id: 'kt2',
          guncellendi: simdi,
          alan: 'TYT',
          ders: 'Matematik',
          konu: 'Kümeler',
          calismaGunu: gunEkle(bugun, -10),
          plan: '[{"g":1,"i":""}]',
        ),
      );
  await db
      .into(db.gorevler)
      .insert(
        GorevlerCompanion.insert(
          id: 'kt_kt2_0',
          guncellendi: simdi,
          baslik: 'Kümeler · 1. tekrar',
          tarih: gunEkle(bugun, -9),
          yapildi: const Value(true),
          konuTekrarId: const Value('kt2'),
          tekrarAdimi: const Value(0),
        ),
      );
  return db;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  const yollar = [
    '/ana',
    '/takvim',
    '/programlar',
    '/kayan-gorevler',
    '/defterler',
    '/tekrar',
    '/defter-kaydi?defter=yanlislar&id=d0',
    '/kaynaklar',
    '/kaynaklar/k1',
    '/denemeler',
    '/deneme-ekle?id=n1&tur=genel&alan=TYT',
    '/deneme-ekle?tur=brans&alan=TYT&ders=Matematik',
    '/deneme-ekle?tur=ozel&alan=AYT',
    '/deneme-ekle?id=o1&tur=ozel&alan=AYT',
    '/konular',
    '/konu-tekrari',
    '/konu-tekrari/kt1',
    '/konu-tekrari/yok',
    '/uyku',
    '/istatistik',
    '/ayarlar',
    '/soru',
    '/odak',
    '/hesap',
    '/oda',
  ];
  for (final yol in yollar) {
    testWidgets('Örnek veriyle açılır: $yol', (t) async {
      final db = await ornekVeri();
      await t.binding.setSurfaceSize(const Size(360, 740));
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
      kap.read(yonlendiriciProvider).go(yol);
      for (var i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 300));
      }
      expect(t.takeException(), isNull);
      expect(find.text('Hazırlanıyor'), findsNothing);
      await t.pumpWidget(const SizedBox());
      kap.dispose();
      await db.close();
      await t.pump(const Duration(seconds: 1));
    });
  }

  testWidgets('Giriş formu: boş gönderilince uyarı verir', (t) async {
    final db = await ornekVeri();
    await t.binding.setSurfaceSize(const Size(360, 740));
    supabaseHazir = true;
    addTearDown(() => supabaseHazir = false);
    final kap = ProviderContainer(
      overrides: [
        veritabaniProvider.overrideWithValue(db),
        oturumProvider.overrideWith((ref) => Stream.value(null)),
      ],
    );
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: kap,
        child: const KizilelmaUygulamasi(),
      ),
    );
    await t.pump(const Duration(milliseconds: 800));
    kap.read(yonlendiriciProvider).go('/hesap');
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 300));
    }
    expect(find.text('Yorulmak serbest, durmak yasak.'), findsOneWidget);
    await t.tap(find.widgetWithText(FilledButton, 'Giriş yap'));
    await t.pump();
    expect(find.text('E-posta adresini yaz.'), findsOneWidget);
    expect(find.text('Şifreni yaz.'), findsOneWidget);
    // Kayıt ol: ad alanı ve 8 karakter kuralı
    await t.tap(find.text('Kayıt ol').first);
    await t.pump();
    await t.enterText(find.widgetWithText(TextFormField, 'Şifre'), '1234');
    await t.tap(find.widgetWithText(FilledButton, 'Kayıt ol'));
    await t.pump();
    expect(find.text('Adını yaz.'), findsOneWidget);
    expect(find.text('Şifre en az 8 karakter olmalı.'), findsOneWidget);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    kap.dispose();
    await db.close();
    await t.pump(const Duration(seconds: 1));
  });
}
