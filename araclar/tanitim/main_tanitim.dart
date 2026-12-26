// Tanıtım görselleri için uygulamayı ÖRNEK verilerle açar.
// Yayınlanan uygulamaya girmez; sadece cek.js ile ekran görüntüsü almak için:
//   flutter build web -t araclar/tanitim/main_tanitim.dart ...
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:math';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/semantics.dart' show SemanticsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kizilelma/core/zaman.dart';
import 'package:kizilelma/ozellikler/konu_tekrari/tekrar_islemleri.dart';
import 'package:kizilelma/ozellikler/oda/oda_islemleri.dart';
import 'package:kizilelma/servisler/bildirim_servisi.dart';
import 'package:kizilelma/servisler/web_kabugu.dart';
import 'package:kizilelma/uygulama.dart';
import 'package:kizilelma/veri/hesap.dart';
import 'package:kizilelma/veri/saglayicilar.dart';
import 'package:kizilelma/veri/sorgular.dart';
import 'package:kizilelma/veri/uzak_depo.dart';
import 'package:kizilelma/veri/veritabani.dart';
import 'package:material_ui/material_ui.dart';

import 'ornek_foto.dart';

late ProviderContainer kap;

/// Bellekte örnek oda.
class OrnekOda implements OdaDeposu {
  @override
  String get kullaniciId => 'ben';
  @override
  Future<List<Oda>> odalarim() async => const [
    Oda(id: 'o1', ad: '12-A Çalışma', kod: 'KZL7QX', uyeSayisi: 5),
  ];
  @override
  Future<Oda> kur(String ad) async => (await odalarim()).first;
  @override
  Future<String> katil(String kod) async => 'o1';
  @override
  Future<void> ayril(String odaId) async {}
  @override
  Future<List<OdaUyesi>> tablo(String odaId) async {
    // Kendi satırı, uygulamadaki kayıtlardan hesaplanır.
    final sureler = kap.read(gunlukSurelerProvider).value ?? const {};
    await kap.read(uykuKayitlariProvider.future);
    final seri = kap.read(serilerProvider);
    final bugun = kap.read(bugunProvider);
    final hafta = [
      for (var i = 0; i < haftaGunu(bugun); i++)
        sureler[gunEkle(bugun, -i)]?.toplamDk ?? 0,
    ].fold(0, (a, b) => a + b);
    return [
      OdaUyesi(
        id: 'e',
        ad: 'Elif',
        bugunDk: 165,
        haftaDk: 735,
        calismaSerisi: 21,
        uykuSerisi: 6,
        calisiyorDers: 'Fizik',
        calisiyorDk: 18,
        cikisSayisi: 1,
      ),
      OdaUyesi(
        id: 'ben',
        ad: 'Deniz',
        ben: true,
        bugunDk: sureler[bugun]?.toplamDk ?? 0,
        haftaDk: hafta,
        calismaSerisi: seri.calisma,
        uykuSerisi: seri.uyku,
        cikisSayisi: 0,
      ),
      OdaUyesi(
        id: 'm',
        ad: 'Mert',
        bugunDk: 210,
        haftaDk: 560,
        calismaSerisi: 9,
        uykuSerisi: 2,
        hedefeUlasti: true,
        cikisSayisi: 2,
        sonDenemeNet: 84.25,
      ),
      OdaUyesi(
        id: 'z',
        ad: 'Zeynep',
        bugunDk: 95,
        haftaDk: 415,
        calismaSerisi: 5,
        uykuSerisi: 8,
        calisiyorDers: 'Kimya',
        calisiyorDk: 38,
        cikisSayisi: 0,
      ),
      OdaUyesi(id: 'k', ad: 'Kaan', bugunDk: 0, haftaDk: 190, calismaSerisi: 1),
    ];
  }

  @override
  Future<List<OrtakSeans>> ortakSeanslar(String odaId) async {
    final s = DateTime.now();
    return [
      OrtakSeans(
        id: 's1',
        odaId: 'o1',
        baslatan: 'e',
        baslatanAd: 'Elif',
        ders: 'Fizik',
        sureDk: 50,
        baslangic: s.subtract(const Duration(minutes: 18)),
        bitis: s.add(const Duration(minutes: 32)),
      ),
    ];
  }

  @override
  Future<String> ortakSeansBaslat(String o, int dk, String? d) async => 's2';
  @override
  void Function() dinle(String odaId, void Function() degisti) => () {};
}

class BosBaglanti implements CanliBaglanti {
  @override
  void haberVer() {}
  @override
  void kapat() {}
}

/// Hiçbir yere bağlanmayan sunucu katmanı.
class BosDepo implements UzakDepo {
  @override
  String get kullaniciId => 'ben';
  @override
  Future<void> kayitlariYaz(List<Map<String, dynamic>> s) async {}
  @override
  Future<List<Map<String, dynamic>>> kayitlariCek(
    DateTime? sonra, {
    int adet = 1000,
  }) async => [];
  @override
  Future<void> seanslariYaz(List<Map<String, dynamic>> s) async {}
  @override
  Future<List<Map<String, dynamic>>> seanslariCek(
    DateTime? sonra, {
    int adet = 1000,
  }) async => [];
  @override
  Future<void> ayarlariYaz(Map<String, dynamic> s) async {}
  @override
  Future<Map<String, dynamic>?> ayarlariCek() async => null;
  @override
  Future<void> durumYaz(Map<String, dynamic> s) async {}
  @override
  Future<String> widgetKoduYenile() async => 'ORNEK';
  @override
  Future<void> widgetKoduIptal() async {}
  @override
  Future<void> pushKaydet(String e, String p, String a) async {}
  @override
  Future<void> pushBirak(String e) async {}
  @override
  Future<bool> pushHazirla(String s, String a) async => true;
  @override
  Future<String?> pushGenelAnahtar() async => null;
  @override
  Future<void> bildirimPlanla(String a, DateTime z, String b, String g) async {}
  @override
  Future<void> bildirimIptal(String a) async {}
  @override
  Future<bool> bildirimEsitle(List<Map<String, dynamic>> l) async => true;
  @override
  Future<void> fotoYukle(String id, Uint8List v) async {}
  @override
  Future<void> fotoSil(String id) async {}
  @override
  CanliBaglanti canliBaglan({
    required void Function() degisti,
    required void Function(bool) bagli,
  }) => BosBaglanti();
  @override
  Future<Uint8List?> fotoIndir(String id) async => null;
}

Future<void> ornekVeri(Veritabani db, {required bool hedefSorulsun}) async {
  final an = DateTime.now().toUtc();
  final bugun = gunAnahtari(an);
  final r = Random(7);
  String gun(int f) => gunEkle(bugun, f);
  DateTime saat(int f, int dk) =>
      gunBaslangici(gun(f)).add(Duration(minutes: dk));

  await db.ayarYaz(AyarAnahtari.baslangicGunu, gun(-75));
  await db.ayarYaz(AyarAnahtari.sonAlan, 'TYT');
  await db.ayarYaz(AyarAnahtari.sonDers, 'Matematik');
  await db.ayarYaz(AyarAnahtari.sonKonu, 'Hareket Problemleri');
  await db.ayarYaz(AyarAnahtari.sonKaynak, 'k1');
  await db.ayarBayrak(AyarAnahtari.pushAcik, true);
  if (!hedefSorulsun) {
    await db.ayarYaz(AyarAnahtari.hedefSoruldu, bugun);
    await db
        .into(db.gunlukHedefler)
        .insert(
          GunlukHedeflerCompanion.insert(
            id: bugun,
            guncellendi: an,
            gun: bugun,
            hedefDk: 180,
          ),
        );
  }

  const dersler = [
    ('TYT', 'Matematik', ['Hareket Problemleri', 'Olasılık', 'Fonksiyonlar']),
    ('TYT', 'Türkçe', ['Paragraf', 'Anlatım Bozuklukları']),
    ('AYT', 'Matematik', ['Türev', 'Limit ve Süreklilik', 'Trigonometri']),
    ('AYT', 'Fizik', ['Tork ve Denge', 'İtme ve Momentum']),
    ('TYT', 'Kimya', ['Karışımlar', 'Mol ve Kimyasal Hesaplamalar']),
    ('AYT', 'Biyoloji', ['Protein Sentezi', 'Sinir Sistemi']),
    ('TYT', 'Geometri', ['Üçgende Benzerlik', 'Çemberde Açı']),
  ];
  await db.batch((b) {
    for (var i = 0; i < 72; i++) {
      // Son 33 gün hedef tutmuş (9 gün önce dondurma hakkı); eskisi karışık.
      final toplam = i == 0
          ? 130
          : i == 9
          ? 95
          : i <= 33
          ? 185 + r.nextInt(75)
          : (r.nextInt(6) == 0 ? 0 : 70 + r.nextInt(190));
      var kalan = toplam;
      var bas = i == 0 ? 15 * 60 + 20 : 16 * 60 + r.nextInt(30);
      for (var k = 0; kalan > 0; k++) {
        final dk = i == 0 ? (k == 0 ? 50 : (k == 1 ? 50 : 30)) : min(50, kalan);
        final d = dersler[(i + k) % dersler.length];
        b.insert(
          db.odakSeanslari,
          OdakSeanslariCompanion.insert(
            id: 'o${i}_$k',
            guncellendi: an,
            baslangic: saat(-i, bas),
            bitis: saat(-i, bas + dk),
            olculenSn: dk * 60,
            gun: gun(-i),
            ders: Value(d.$2),
            cikisSayisi: Value(k == 1 && i.isOdd ? 1 : 0),
          ),
        );
        kalan -= dk;
        bas += dk + 10;
      }
      if (toplam == 0) continue;
      for (var k = 0; k < 3; k++) {
        final d = dersler[(i + k) % dersler.length];
        final konu = d.$3[(i ~/ 2 + k) % d.$3.length];
        final zayif = konu == 'Tork ve Denge';
        final y = zayif ? 9 : 2 + r.nextInt(4);
        final bilgi = y ~/ 3, dikkat = (y + 1) ~/ 3;
        b.insert(
          db.soruKayitlari,
          SoruKayitlariCompanion.insert(
            id: 's${i}_$k',
            guncellendi: an,
            tarih: saat(-i, 18 * 60 + k * 20),
            gun: gun(-i),
            alan: d.$1,
            ders: d.$2,
            konu: Value(konu),
            kaynakId: Value(
              d.$2 == 'Matematik'
                  ? 'k1'
                  : d.$2 == 'Türkçe'
                  ? 'k2'
                  : d.$2 == 'Fizik'
                  ? 'k3'
                  : null,
            ),
            sureDk: Value(25 + r.nextInt(20)),
            dogru: Value(zayif ? 9 : 18 + r.nextInt(14)),
            yanlis: Value(y),
            bos: Value(r.nextInt(3)),
            bilgiEksigi: Value(bilgi),
            dikkat: Value(dikkat),
            islemHatasi: Value(y - bilgi - dikkat),
          ),
        );
      }
      // Uyku: son 4 gece hedefte.
      final kayma = i == 6 ? 48 : r.nextInt(44) - 20;
      b.insert(
        db.uykuKayitlari,
        UykuKayitlariCompanion.insert(
          id: 'u$i',
          guncellendi: an,
          yatis: saat(-i - 1, 23 * 60 + 30 + kayma),
          kalkis: Value(saat(-i, 6 * 60 + 30 + r.nextInt(30) - 12)),
          gece: Value(gun(-i)),
        ),
      );
    }

    for (final (id, ad, ders, birim, t, n) in [
      ('k1', 'Matematik Soru Bankası', 'Matematik', 'sayfa', 420, 268),
      ('k2', 'Paragraf Kitabı', 'Türkçe', 'test', 120, 97),
      ('k3', 'AYT Fizik Fasikülleri', 'Fizik', 'unite', 21, 9),
      ('k4', 'TYT Kimya Soru Bankası', 'Kimya', 'test', 90, 31),
      ('k5', 'Biyoloji Konu Anlatımı', 'Biyoloji', 'sayfa', 310, 124),
    ]) {
      b.insert(
        db.kaynaklar,
        KaynaklarCompanion.insert(
          id: id,
          guncellendi: an,
          ad: ad,
          ders: ders,
          birim: birim,
          toplam: Value(t),
          biten: Value(n),
        ),
      );
    }

    // Defterler
    final kayitlar = [
      (
        'd0',
        'yanlislar',
        'Matematik',
        'Türev',
        'k1',
        's. 142 / 7',
        'Yerel minimum için ikinci kökü denemeyi unuttum.',
        'Bilgi eksiği',
        null,
        null,
        0,
        0,
        true,
      ),
      (
        'd1',
        'yanlislar',
        'Fizik',
        'Tork ve Denge',
        'k3',
        'Deneme 5 · soru 12',
        'Desteğe göre tork alırken yönü ters yazdım.',
        'İşlem hatası',
        null,
        null,
        1,
        0,
        true,
      ),
      (
        'd2',
        'yanlislar',
        'Matematik',
        'Çarpanlara Ayırma',
        'k1',
        's. 96 / 3',
        'a² + b² = (a+b)² − 2ab',
        'Dikkat',
        null,
        null,
        2,
        9,
        true,
      ),
      (
        'd3',
        'yanlislar',
        'Türkçe',
        'Paragraf',
        'k2',
        'Test 61 / 4',
        'Kökte "değinilmemiştir" yazıyordu, gözden kaçtı.',
        'Dikkat',
        null,
        null,
        0,
        1,
        false,
      ),
      (
        'i0',
        'iyi_sorular',
        'Matematik',
        'Limit ve Süreklilik',
        'k1',
        's. 201 / 11',
        'Belirsizliği çarpanlara ayırarak kaldırma.',
        null,
        'ogretici',
        3,
        0,
        null,
        true,
      ),
      (
        'i1',
        'iyi_sorular',
        'Fizik',
        'İtme ve Momentum',
        'k3',
        'Ünite 7 / 18',
        'Üç adımlı momentum korunumu.',
        null,
        'zorlayici',
        5,
        0,
        null,
        true,
      ),
      (
        'n0',
        'notlar',
        'Biyoloji',
        'Protein Sentezi',
        null,
        null,
        'mRNA kodonu, tRNA antikodonu. Başlatma kodonu: AUG.',
        null,
        null,
        null,
        0,
        null,
        false,
      ),
      (
        'm0',
        'onemli',
        'Matematik',
        'Trigonometri',
        null,
        null,
        'sin2x = 2·sinx·cosx',
        null,
        null,
        null,
        0,
        null,
        false,
      ),
    ];
    for (final (i, k) in kayitlar.indexed) {
      b.insert(
        db.defterKayitlari,
        DefterKayitlariCompanion.insert(
          id: k.$1,
          guncellendi: an,
          defter: k.$2,
          ders: Value(k.$3),
          konu: Value(k.$4),
          kaynakId: Value(k.$5),
          yer: Value(k.$6),
          notMetni: Value(k.$7),
          hataTuru: Value(k.$8),
          etiket: Value(k.$9),
          zorluk: Value(k.$10),
          tekrarAsama: Value(k.$11),
          tekrarTarihi: Value(k.$12 == null ? null : gun(k.$12!)),
          klasorId: Value(switch (k.$1) {
            'd1' => 'kl1',
            'd2' || 'd3' => 'kl2',
            _ => null,
          }),
          fotoVar: Value(k.$13),
          olusturuldu: saat(-i, 17 * 60),
        ),
      );
      if (k.$13) {
        final f = k.$3 == 'Fizik' ? 1 : (k.$1 == 'd2' ? 2 : 0);
        b.insert(
          db.fotograflar,
          FotograflarCompanion.insert(
            id: k.$1,
            guncellendi: an,
            veri: Value(base64Decode(ornekFotolar[f])),
          ),
        );
      }
    }
    for (final (id, ad) in [
      ('kl1', 'Deneme yanlışları'),
      ('kl2', 'Tekrar sorulanlar'),
    ]) {
      b.insert(
        db.klasorler,
        KlasorlerCompanion.insert(
          id: id,
          guncellendi: an,
          defter: 'yanlislar',
          ad: ad,
          olusturuldu: an,
        ),
      );
    }

    // Denemeler
    const siralar = [
      ['Türkçe', 'Matematik', 'Fen', 'Sosyal'],
      ['Matematik', 'Türkçe', 'Sosyal', 'Fen'],
    ];
    for (var i = 0; i < 8; i++) {
      final a = i + (i.isEven ? 2 : 0);
      b.insert(
        db.denemeler,
        DenemelerCompanion.insert(
          id: 'g$i',
          guncellendi: an,
          tur: 'genel',
          alan: 'TYT',
          gun: gun(-60 + i * 8),
          ad: Value('TYT Deneme ${i + 1}'),
          sonuclar: Value(
            jsonEncode([
              {'ders': 'Türkçe', 'd': 26 + a ~/ 2, 'y': 6, 'b': 8 - a ~/ 2},
              {'ders': 'Matematik', 'd': 14 + a, 'y': 5, 'b': 11 - a},
              {'ders': 'Geometri', 'd': 4 + a ~/ 3, 'y': 2, 'b': 4 - a ~/ 3},
              {'ders': 'Fizik', 'd': 3 + a ~/ 4, 'y': 2, 'b': 2 - a ~/ 4},
              {'ders': 'Kimya', 'd': 4, 'y': 2, 'b': 1},
              {'ders': 'Biyoloji', 'd': 4, 'y': 1, 'b': 1},
              {'ders': 'Tarih', 'd': 3, 'y': 1, 'b': 1},
              {'ders': 'Coğrafya', 'd': 4, 'y': 1, 'b': 0},
              {'ders': 'Felsefe', 'd': 3, 'y': 2, 'b': 0},
              {'ders': 'Din Kültürü', 'd': 4, 'y': 1, 'b': 0},
            ]),
          ),
          cozumSirasi: Value(jsonEncode(siralar[i % 2])),
          sureler: Value(
            jsonEncode({
              'Türkçe': 45,
              'Matematik': 70,
              'Fen': 28,
              'Sosyal': 20,
            }),
          ),
          toplamSureDk: const Value(163),
        ),
      );
      if (i < 6) {
        b.insert(
          db.denemeler,
          DenemelerCompanion.insert(
            id: 'b$i',
            guncellendi: an,
            tur: 'brans',
            alan: 'TYT',
            ders: const Value('Matematik'),
            gun: gun(-40 + i * 7),
            toplamSureDk: Value(58 - i * 2),
            strateji: Value(
              i.isEven ? 'İki tur: önce kolaylar' : 'Baştan sona sırayla',
            ),
            sonuclar: Value(
              jsonEncode([
                {
                  'ders': 'Matematik',
                  'd': 17 + i + (i.isEven ? 2 : 0),
                  'y': 4,
                  'b': 9 - i - (i.isEven ? 2 : 0),
                },
              ]),
            ),
          ),
        );
      }
    }
    for (var i = 0; i < 3; i++) {
      b.insert(
        db.denemeler,
        DenemelerCompanion.insert(
          id: 'z$i',
          guncellendi: an,
          tur: 'ozel',
          alan: 'AYT',
          gun: gun(-20 + i * 8),
          ad: Value(
            ['Okul · Türev taraması', 'Limit ve Türev', 'Okul denemesi 3'][i],
          ),
          sonuclar: Value(
            jsonEncode([
              {
                'ders': 'Matematik',
                'konu': 'Türev',
                'soru': 12,
                'd': 6 + i * 2,
                'y': 2,
                'b': 4 - i * 2,
              },
              {
                'ders': 'Matematik',
                'konu': 'Limit ve Süreklilik',
                'soru': 8,
                'd': 5 + i,
                'y': 1,
                'b': 2 - i,
              },
              {
                'ders': 'Fizik',
                'konu': 'Tork ve Denge',
                'soru': 6,
                'd': 2 + i,
                'y': 2,
                'b': 2 - i,
              },
            ]),
          ),
        ),
      );
    }

    // Konular
    const tyt = [
      'Temel Kavramlar',
      'Sayı Basamakları',
      'Bölme ve Bölünebilme',
      'EBOB - EKOK',
      'Rasyonel Sayılar',
      'Basit Eşitsizlikler',
      'Mutlak Değer',
      'Üslü Sayılar',
      'Köklü Sayılar',
      'Çarpanlara Ayırma',
      'Oran - Orantı',
      'Denklem Çözme',
      'Sayı Problemleri',
      'Kesir Problemleri',
      'Hareket Problemleri',
      'Kümeler',
    ];
    for (final (i, k) in tyt.indexed) {
      b.insert(
        db.konuDurumlari,
        KonuDurumlariCompanion.insert(
          id: 'TYT|Matematik|$k',
          guncellendi: an,
          durum: Value(i == 3 || i == 6 ? 2 : (i > 12 ? 1 : 3)),
        ),
      );
    }

    // Programlar ve aylık hedef
    b.insert(
      db.aylikHedefler,
      AylikHedeflerCompanion.insert(
        id: 'ay',
        guncellendi: an,
        ay: bugun.substring(0, 7),
        odakSaat: const Value(100),
        soruSayisi: const Value(2500),
      ),
    );
    Map<String, Object> g(String ad, String ders, int bas, [int? gn]) => {
      'baslik': ad,
      'ders': ders,
      'saatDk': bas,
      'sureDk': 60,
      'gun': ?gn,
    };
    b.insert(
      db.sablonlar,
      SablonlarCompanion.insert(
        id: 'sb1',
        guncellendi: an,
        ad: 'Hafta içi akşam',
        tur: 'gunluk',
        gunler: const Value('1,2,3,4,5'),
        gorevler: Value(
          jsonEncode([
            g('Paragraf 40 soru', 'Türkçe', 1020),
            g('Matematik testi', 'Matematik', 1090),
            g('Fizik konu', 'Fizik', 1200),
          ]),
        ),
      ),
    );
    b.insert(
      db.sablonlar,
      SablonlarCompanion.insert(
        id: 'sb2',
        guncellendi: an,
        ad: 'Hafta sonu programı',
        tur: 'haftalik',
        gorevler: Value(
          jsonEncode([
            g('TYT denemesi', 'Matematik', 600, 6),
            g('Deneme analizi', 'Matematik', 840, 6),
            g('Biyoloji tekrar', 'Biyoloji', 660, 7),
          ]),
        ),
      ),
    );

    // Takvim: bu hafta ve çevresi
    void gorev(
      int f,
      String baslik,
      String? ders,
      int? bas,
      int sure, {
      bool yapildi = false,
      bool etkinlik = false,
      int? ilk,
      int? hatirlat,
      String? not,
    }) => b.insert(
      db.gorevler,
      GorevlerCompanion.insert(
        id: 'g_${f}_${bas}_$baslik',
        guncellendi: an,
        baslik: baslik,
        ders: Value(ders),
        tarih: gun(f),
        saatDk: Value(bas),
        sureDk: Value(sure),
        yapildi: Value(yapildi),
        etkinlik: Value(etkinlik),
        ilkTarih: Value(ilk == null ? null : gun(ilk)),
        hatirlatici: Value(hatirlat != null),
        hatirlatmaDk: Value(hatirlat),
        notMetni: Value(not),
      ),
    );
    for (var f = -26; f <= 16; f++) {
      final hg = haftaGunu(gun(f));
      final gecti = f < 0;
      if (hg <= 5) {
        gorev(f, 'Okul', null, 8 * 60 + 30, 390, etkinlik: true);
        if (f != 0) {
          gorev(f, 'Paragraf 40 soru', 'Türkçe', 1020, 45, yapildi: gecti);
          final d = dersler[(f + 30) % dersler.length];
          gorev(f, '${d.$2} testi', d.$2, 1080, 60, yapildi: gecti);
          if (hg.isOdd) {
            gorev(f, 'Fizik konu', 'Fizik', 1200, 75, yapildi: gecti);
          }
        }
      } else {
        gorev(f, 'TYT denemesi', 'Matematik', 600, 165, yapildi: gecti);
        gorev(f, 'Deneme analizi', 'Matematik', 840, 60, yapildi: gecti);
        gorev(f, 'Biyoloji tekrar', 'Biyoloji', 960, 60, yapildi: gecti);
      }
    }
    gorev(0, 'Paragraf 40 soru', 'Türkçe', 1020, 45, yapildi: true);
    gorev(
      0,
      'Hareket problemleri testi',
      'Matematik',
      1080,
      60,
      hatirlat: 10,
      not: 'Soru bankası s. 268–275',
    );
    gorev(0, 'Karışımlar konu özeti', 'Kimya', 1170, 45, ilk: -1);
  });

  // Konu tekrarları: uygulamanın kendi işleviyle.
  const plan =
      '[{"g":1,"i":"Konu özetini oku"},{"g":3,"i":"Özeti oku, 15 soru çöz"},'
      '{"g":7,"i":"25 soru çöz, yanlışları deftere ekle"},'
      '{"g":15,"i":"Karışık 20 soru"},{"g":30,"i":"Süre tutarak 15 soru"}]';
  for (final (id, konu, once, biten) in [
    ('t1', 'Türev', -3, 1),
    ('t2', 'Limit ve Süreklilik', -8, 2),
    ('t3', 'Trigonometri', -5, 2),
    ('t4', 'Logaritma', -1, 0),
  ]) {
    await db
        .into(db.konuTekrarlari)
        .insert(
          KonuTekrarlariCompanion.insert(
            id: id,
            guncellendi: an,
            alan: 'AYT',
            ders: 'Matematik',
            konu: konu,
            calismaGunu: gun(once),
            plan: plan,
          ),
        );
    const g = [1, 3, 7];
    for (var a = 0; a < biten; a++) {
      await db
          .into(db.gorevler)
          .insert(
            GorevlerCompanion.insert(
              id: 'kt_${id}_$a',
              guncellendi: an,
              baslik: '$konu · ${a + 1}. tekrar',
              tarih: gun(once + g[a]),
              yapildi: const Value(true),
              ders: const Value('Matematik'),
              konuTekrarId: Value(id),
              tekrarAdimi: Value(a),
            ),
          );
    }
  }
  await db.tekrarlariUzlastir(bugun: bugun);
}

/// Yazısı [aranan] ile başlayan öğeyi ekranın üstüne getirir ('!son': en alt).
Future<void> _bul(String aranan) async {
  ScrollableState? kap;
  Element? hedef;
  void gez(Element e) {
    if (e is StatefulElement && e.state is ScrollableState) {
      final k = e.state as ScrollableState;
      if (k.position.axis == Axis.vertical &&
          k.position.maxScrollExtent > 0 &&
          (ModalRoute.of(k.context)?.isCurrent ?? false) &&
          TickerMode.valuesOf(k.context).enabled) {
        kap = k;
      }
    }
    final w = e.widget;
    if (w is Text && (w.data ?? '').startsWith(aranan)) hedef = e;
    e.visitChildren(gez);
  }

  for (var i = 0; i < 40; i++) {
    hedef = null;
    WidgetsBinding.instance.rootElement!.visitChildren(gez);
    final p = kap?.position;
    if (p == null) return;
    if (hedef != null && Scrollable.maybeOf(hedef!) == kap) {
      await Scrollable.ensureVisible(hedef!);
      p.jumpTo(max(0, p.pixels - 14));
      return;
    }
    if (p.pixels >= p.maxScrollExtent) return;
    p.jumpTo(min(p.pixels + 300, p.maxScrollExtent));
    await Future<void>.delayed(const Duration(milliseconds: 60));
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // cek.js düğmeleri adlarıyla bulabilsin.
  SemanticsBinding.instance.ensureSemantics();
  final sorgu = Uri.base.queryParameters;
  final db = Veritabani.ac();
  await BildirimServisi.ornek.baslat();
  if (await db.ayarOku(AyarAnahtari.baslangicGunu) == null) {
    await ornekVeri(db, hedefSorulsun: sorgu.containsKey('hedef'));
    if (sorgu.containsKey('koyu')) {
      await db.ayarBayrak(AyarAnahtari.koyuMod, true);
    }
    if (sorgu.containsKey('mavi')) {
      await db.ayarYaz(AyarAnahtari.temaRengi, 'mavi');
    }
  }
  supabaseHazir = true;
  final ilk = AyarDegerleri({
    for (final s in await db.select(db.ayarlar).get()) s.anahtar: s.deger,
  });
  kap = ProviderContainer(
    overrides: [
      veritabaniProvider.overrideWithValue(db),
      ilkAyarlarProvider.overrideWithValue(ilk),
      oturumProvider.overrideWith((ref) => Stream.value(null)),
      uzakDepoProvider.overrideWithValue(BosDepo()),
      odaDeposuProvider.overrideWithValue(OrnekOda()),
    ],
  );
  runApp(
    UncontrolledProviderScope(
      container: kap,
      child: const KizilelmaUygulamasi(),
    ),
  );
  WidgetsBinding.instance.addPostFrameCallback((_) => uygulamaHazir());
  final GoRouter y = kap.read(yonlendiriciProvider);
  // cek.js buradan sayfa açar: git('/ana'), it('/odak')
  globalContext['git'] = ((JSString s) => y.go(s.toDart)).toJS;
  globalContext['bul'] = ((JSString s) {
    _bul(s.toDart);
  }).toJS;
  globalContext['it'] = ((JSString s) {
    y.push(s.toDart);
  }).toJS;
}
