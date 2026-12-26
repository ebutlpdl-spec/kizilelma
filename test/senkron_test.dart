import 'dart:async';
import 'dart:typed_data';

import 'package:drift/drift.dart'
    show DatabaseConnection, Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kizilelma/ozellikler/defterler/defter_islemleri.dart';
import 'package:kizilelma/veri/hesap.dart' show bekleyenKayitSayisi;
import 'package:kizilelma/veri/saglayicilar.dart';
import 'package:kizilelma/veri/senkron.dart';
import 'package:kizilelma/veri/uzak_depo.dart';
import 'package:kizilelma/veri/veritabani.dart';

class SahteCanli implements CanliBaglanti {
  SahteCanli(this._hepsi, this.degisti);
  final List<SahteCanli> _hepsi;
  final void Function() degisti;
  @override
  void haberVer() {
    for (final x in [..._hepsi]) {
      if (x != this) x.degisti();
    }
  }

  @override
  void kapat() => _hepsi.remove(this);
}

/// Bellekte çalışan sahte sunucu (Supabase'in yerine).
class SahteDepo implements UzakDepo {
  @override
  String get kullaniciId => 'u1';
  final kayitlar = <String, Map<String, dynamic>>{};
  final seanslar = <String, Map<String, dynamic>>{};
  final fotolar = <String, Uint8List>{};
  Map<String, dynamic>? ayarlar;
  var _saat = DateTime.utc(2026, 12, 19, 10);
  String _damga() =>
      (_saat = _saat.add(const Duration(milliseconds: 10))).toIso8601String();

  @override
  Future<void> kayitlariYaz(List<Map<String, dynamic>> l) async {
    for (final s in l) {
      final k = '${s['tablo']}/${s['id']}';
      // Sunucudaki gibi: eski düzenleme yenisinin üzerine yazamaz.
      final eski = kayitlar[k];
      if (eski != null &&
          DateTime.parse(s['guncellendi'] as String)
              .isBefore(DateTime.parse(eski['guncellendi'] as String))) {
        continue;
      }
      kayitlar[k] = {...s, 'sunucu_zamani': _damga()};
    }
  }

  List<Map<String, dynamic>> _cek(
    Map<String, Map<String, dynamic>> m,
    DateTime? sonra,
  ) =>
      m.values
          .where(
            (r) =>
                sonra == null ||
                DateTime.parse(r['sunucu_zamani'] as String).isAfter(sonra),
          )
          .toList()
        ..sort(
          (a, b) => (a['sunucu_zamani'] as String).compareTo(
            b['sunucu_zamani'] as String,
          ),
        );

  @override
  Future<List<Map<String, dynamic>>> kayitlariCek(
    DateTime? sonra, {
    int adet = 1000,
  }) async => _cek(kayitlar, sonra);
  @override
  Future<void> seanslariYaz(List<Map<String, dynamic>> l) async {
    for (final s in l) {
      seanslar[s['id'] as String] = {...s, 'sunucu_zamani': _damga()};
    }
  }

  @override
  Future<List<Map<String, dynamic>>> seanslariCek(
    DateTime? sonra, {
    int adet = 1000,
  }) async => _cek(seanslar, sonra);
  @override
  Future<void> ayarlariYaz(Map<String, dynamic> s) async => ayarlar = s;
  @override
  Future<Map<String, dynamic>?> ayarlariCek() async => ayarlar;
  @override
  Future<void> durumYaz(Map<String, dynamic> s) async {}

  final canlilar = <SahteCanli>[];
  @override
  CanliBaglanti canliBaglan({
    required void Function() degisti,
    required void Function(bool) bagli,
  }) {
    final c = SahteCanli(canlilar, degisti);
    canlilar.add(c);
    scheduleMicrotask(() => bagli(true));
    return c;
  }

  @override
  Future<String> widgetKoduYenile() async => 'sahte-kod';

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
  Future<void> bildirimPlanla(String a, DateTime z, String b, String g) async =>
      kuyruk[a] = b;

  @override
  Future<void> bildirimIptal(String a) async => kuyruk.remove(a);

  /// Sunucudaki bekleyen görev bildirimleri: anahtar → başlık.
  final kuyruk = <String, String>{};
  bool esitlemeVar = true;
  int esitlemeSayisi = 0;

  @override
  Future<bool> bildirimEsitle(List<Map<String, dynamic>> l) async {
    if (!esitlemeVar) return false;
    esitlemeSayisi++;
    kuyruk
      ..clear()
      ..addAll({
        for (final b in l) b['anahtar'] as String: b['baslik'] as String,
      });
    return true;
  }

  @override
  Future<void> fotoYukle(String id, Uint8List v) async => fotolar[id] = v;
  @override
  Future<void> fotoSil(String id) async => fotolar.remove(id);
  @override
  Future<Uint8List?> fotoIndir(String id) async => fotolar[id];
}

/// Kayıt tablosuna yazarken hata veren sunucu (ör. bozuk bir kayıt).
class KayitHatasiVerenDepo extends SahteDepo {
  @override
  Future<void> kayitlariYaz(List<Map<String, dynamic>> l) async =>
      throw Exception('kayıt reddedildi');
}

Veritabani yeniDb() => Veritabani(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('Telefon A’daki kayıtlar sunucu üzerinden telefon B’ye geçer', () async {
    final sunucu = SahteDepo();
    final a = yeniDb(), b = yeniDb();
    final t = DateTime.utc(2026, 12, 19, 9);
    await a
        .into(a.soruKayitlari)
        .insert(
          SoruKayitlariCompanion.insert(
            id: 's1',
            guncellendi: t,
            tarih: t,
            gun: '2026-12-19',
            alan: 'TYT',
            ders: 'Türkçe',
            dogru: const Value(30),
          ),
        );
    await a
        .into(a.odakSeanslari)
        .insert(
          OdakSeanslariCompanion.insert(
            id: 'o1',
            guncellendi: t,
            baslangic: t,
            bitis: t.add(const Duration(minutes: 50)),
            olculenSn: 3000,
            gun: '2026-12-19',
          ),
        );
    await a
        .into(a.fotograflar)
        .insert(
          FotograflarCompanion.insert(
            id: 'f1',
            guncellendi: t,
            veri: Value(Uint8List.fromList([9, 9])),
          ),
        );
    await a.ayarYaz(AyarAnahtari.gunlukMinimumDk, '240');
    await a.ayarYaz(AyarAnahtari.sonDers, 'Fizik'); // cihaza özel, gitmemeli

    final (gonderilen, _) = await Senkron(a, sunucu).calistir();
    expect(gonderilen, 4); // soru + seans + foto + ayarlar
    expect(sunucu.kayitlar.keys, ['soru_kayitlari/s1']);
    expect(sunucu.seanslar['o1']!['olculen_sn'], 3000);
    expect(sunucu.fotolar['f1'], [9, 9]);
    expect(sunucu.ayarlar!['gunluk_minimum_dk'], 240);
    expect(
      (sunucu.ayarlar!['veri'] as Map).containsKey(AyarAnahtari.sonDers),
      isFalse,
    );
    // Gönderilenler artık temiz
    expect((await a.select(a.soruKayitlari).getSingle()).kirli, isFalse);

    final (_, alinan) = await Senkron(b, sunucu).calistir();
    expect(alinan, 3); // soru + seans + ayarlar (foto gerektiğinde indirilir)
    final s = await b.select(b.soruKayitlari).getSingle();
    expect(s.ders, 'Türkçe');
    expect(s.dogru, 30);
    expect(s.kirli, isFalse);
    expect((await b.select(b.odakSeanslari).getSingle()).olculenSn, 3000);
    expect(await b.ayarOku(AyarAnahtari.gunlukMinimumDk), '240');

    // İkinci turda yeni bir şey yoksa hiçbir şey gitmez
    final (g2, a2) = await Senkron(b, sunucu).calistir();
    expect(g2, 0);
    expect(a2, 0);
    await a.close();
    await b.close();
  });

  test(
    'Çakışmada en son düzenlenen kazanır, silme diğer cihaza geçer',
    () async {
      final sunucu = SahteDepo();
      final a = yeniDb(), b = yeniDb();
      final t = DateTime.utc(2026, 12, 19, 9);
      await a
          .into(a.kaynaklar)
          .insert(
            KaynaklarCompanion.insert(
              id: 'k1',
              guncellendi: t,
              ad: 'Eski ad',
              ders: 'Fizik',
              birim: 'test',
            ),
          );
      await Senkron(a, sunucu).calistir();
      await Senkron(b, sunucu).calistir();

      // B daha sonra düzenler, A daha önce (eski saatle) düzenlemişti
      await (a.update(a.kaynaklar)..where((x) => x.id.equals('k1'))).write(
        KaynaklarCompanion(
          ad: const Value('A adı'),
          guncellendi: Value(t.add(const Duration(minutes: 1))),
          kirli: const Value(true),
        ),
      );
      await (b.update(b.kaynaklar)..where((x) => x.id.equals('k1'))).write(
        KaynaklarCompanion(
          ad: const Value('B adı'),
          guncellendi: Value(t.add(const Duration(minutes: 5))),
          kirli: const Value(true),
        ),
      );
      await Senkron(b, sunucu).calistir();
      await Senkron(
        a,
        sunucu,
      ).calistir(); // A gönderir (eski), sonra B'ninkini alır
      await Senkron(b, sunucu).calistir();
      await Senkron(a, sunucu).calistir();
      expect((await b.select(b.kaynaklar).getSingle()).ad, 'B adı');
      expect((await a.select(a.kaynaklar).getSingle()).ad, 'B adı');

      // A siler → B'de de silinmiş görünür
      await (a.update(a.kaynaklar)..where((x) => x.id.equals('k1'))).write(
        KaynaklarCompanion(
          silindi: const Value(true),
          guncellendi: Value(t.add(const Duration(minutes: 9))),
          kirli: const Value(true),
        ),
      );
      await Senkron(a, sunucu).calistir();
      await Senkron(b, sunucu).calistir();
      expect((await b.select(b.kaynaklar).getSingle()).silindi, isTrue);
      await a.close();
      await b.close();
    },
  );

  test('Gönderim sırasında yeniden düzenlenen kayıt kirli kalır', () async {
    final sunucu = SahteDepo();
    final a = yeniDb();
    final t = DateTime.utc(2026, 12, 19, 9);
    await a
        .into(a.gorevler)
        .insert(
          GorevlerCompanion.insert(
            id: 'g1',
            guncellendi: t,
            baslik: 'Paragraf',
            tarih: '2026-12-19',
          ),
        );
    final s = Senkron(a, sunucu);
    final satirlar = await a.select(a.gorevler).get();
    // Gönderildikten hemen sonra düzenlendi
    await (a.update(a.gorevler)..where((x) => x.id.equals('g1'))).write(
      GorevlerCompanion(
        yapildi: const Value(true),
        guncellendi: Value(t.add(const Duration(seconds: 3))),
      ),
    );
    await s.gonder();
    // İlk gönderimde son hâl gitti ve temizlendi; eski satır bilgisiyle temizleme yeni hâli temizlemez
    expect(satirlar.single.kirli, isTrue);
    expect((await a.select(a.gorevler).getSingle()).kirli, isFalse);
    expect((sunucu.kayitlar['gorevler/g1']!['veri'] as Map)['yapildi'], isTrue);
    await a.close();
  });

  test('Yeni telefon ilk girişte hesabın ayarlarını ezmez', () async {
    final sunucu = SahteDepo();
    final a = yeniDb();
    await a.ayarYaz(AyarAnahtari.gunlukMinimumDk, '240');
    await a.ayarYaz(AyarAnahtari.baslangicGunu, '2026-11-01');
    await Senkron(a, sunucu).calistir();

    // B yeni kuruldu: sadece kendi başlangıç günü ve bir yerel ayar var
    final b = yeniDb();
    await b.ayarYaz(AyarAnahtari.baslangicGunu, '2026-12-19');
    await b.ayarYaz(AyarAnahtari.koyuMod, '1');
    final sb = Senkron(b, sunucu);
    await sb.ilkBaglanti();
    await sb.calistir();
    expect(await b.ayarOku(AyarAnahtari.gunlukMinimumDk), '240');
    expect(await b.ayarOku(AyarAnahtari.baslangicGunu), '2026-11-01');
    expect(await b.ayarOku(AyarAnahtari.koyuMod), '1');

    // A geri aldığında kendi ayarlarını kaybetmez
    await Senkron(a, sunucu).calistir();
    expect(await a.ayarOku(AyarAnahtari.gunlukMinimumDk), '240');
    expect(await a.ayarOku(AyarAnahtari.baslangicGunu), '2026-11-01');
    await a.close();
    await b.close();
  });

  test(
    'Başka hesaptan kalan veriler birleştirilince yeniden gönderilir',
    () async {
      final sunucu = SahteDepo();
      final a = yeniDb();
      await a
          .into(a.gorevler)
          .insert(
            GorevlerCompanion.insert(
              id: 'g1',
              guncellendi: DateTime.utc(2026, 12, 19, 9),
              baslik: 'Paragraf',
              tarih: '2026-12-19',
              kirli: const Value(false),
            ),
          );
      await Senkron.hepsiniKirlet(a);
      expect((await a.select(a.gorevler).getSingle()).kirli, isTrue);
      await Senkron(a, sunucu).calistir();
      expect(sunucu.kayitlar.containsKey('gorevler/g1'), isTrue);
      await a.close();
    },
  );

  test('Bir tablo hata verse de odak seansları sunucuya gider', () async {
    final sunucu = KayitHatasiVerenDepo();
    final a = yeniDb();
    final t = DateTime.utc(2026, 12, 19, 9);
    await a
        .into(a.gorevler)
        .insert(
          GorevlerCompanion.insert(
            id: 'g1',
            guncellendi: t,
            baslik: 'Paragraf',
            tarih: '2026-12-19',
          ),
        );
    await a
        .into(a.odakSeanslari)
        .insert(
          OdakSeanslariCompanion.insert(
            id: 'o1',
            guncellendi: t,
            baslangic: t,
            bitis: t.add(const Duration(minutes: 1)),
            olculenSn: 60,
            gun: '2026-12-19',
          ),
        );
    // Hata yine bildirilir (Hesap ve Oda ekranında görünsün diye)...
    await expectLater(Senkron(a, sunucu).calistir(), throwsException);
    // ...ama seans gönderilmiş ve temiz işaretlenmiştir.
    expect(sunucu.seanslar.containsKey('o1'), isTrue);
    expect((await a.select(a.odakSeanslari).getSingle()).kirli, isFalse);
    // Görev gönderilemediği için kirli kalır, sonraki turda yeniden denenir.
    expect((await a.select(a.gorevler).getSingle()).kirli, isTrue);
    await a.close();
  });

  test('İki telefonda aynı gün çalışılınca ikisi de toplamı görür', () async {
    final sunucu = SahteDepo();
    final iphone = yeniDb(), android = yeniDb();
    final t = DateTime.utc(2026, 12, 20, 7);
    Future<void> seans(Veritabani db, String id, int dk, DateTime bas) => db
        .into(db.odakSeanslari)
        .insert(
          OdakSeanslariCompanion.insert(
            id: id,
            guncellendi: bas,
            baslangic: bas,
            bitis: bas.add(Duration(minutes: dk)),
            olculenSn: dk * 60,
            gun: '2026-12-20',
          ),
        );
    Future<int> bugunDk(Veritabani db) async =>
        (await (db.select(
          db.odakSeanslari,
        )..where((s) => s.gun.equals('2026-12-20'))).get()).fold<int>(
          0,
          (t, s) => t + s.olculenSn ~/ 60,
        );

    await seans(iphone, 'i1', 75, t);
    expect(await bekleyenKayitSayisi(iphone).first, 1);
    // Android önce senkronize olur (iPhone henüz göndermemiş).
    await seans(android, 'a1', 45, t.add(const Duration(hours: 3)));
    await Senkron(android, sunucu).calistir();
    expect(await bugunDk(android), 45);
    // iPhone gönderir; Android bir sonraki turda iPhone'un süresini de alır.
    await Senkron(iphone, sunucu).calistir();
    expect(await bekleyenKayitSayisi(iphone).first, 0);
    await Senkron(android, sunucu).calistir();
    expect(await bugunDk(android), 120);
    await Senkron(iphone, sunucu).calistir();
    expect(await bugunDk(iphone), 120);
    await iphone.close();
    await android.close();
  });

  test(
    'Eski sürümün gönderdiği görev (etkinlik alanı yok) yeni telefona iner',
    () async {
      final sunucu = SahteDepo();
      final t = DateTime.utc(2026, 12, 19, 9);
      // Sürüm 4'ten önceki uygulamanın gönderdiği görev: "etkinlik" yok.
      await sunucu.kayitlariYaz([
        {
          'tablo': 'gorevler',
          'id': 'g-eski',
          'veri': {
            'id': 'g-eski',
            'guncellendi': t.millisecondsSinceEpoch,
            'silindi': false,
            'baslik': 'Paragraf',
            'tarih': '2026-12-19',
          },
          'silindi': false,
          'guncellendi': t.toIso8601String(),
        },
      ]);
      await sunucu.seanslariYaz([
        {
          'id': 'o1',
          'baslangic': t.toIso8601String(),
          'bitis': t.add(const Duration(minutes: 75)).toIso8601String(),
          'olculen_sn': 4500,
          'elle': false,
          'ders': null,
          'gun': '2026-12-19',
          'cikis_sayisi': 0,
          'silindi': false,
          'guncellendi': t.toIso8601String(),
        },
      ]);
      final b = yeniDb();
      await Senkron(b, sunucu).calistir();
      final g = await b.select(b.gorevler).getSingle();
      expect(g.baslik, 'Paragraf');
      expect(g.etkinlik, isFalse);
      expect((await b.select(b.odakSeanslari).getSingle()).olculenSn, 4500);
      await b.close();
    },
  );

  test(
    'Okunamayan bir kayıt seansları ve diğer kayıtları engellemez',
    () async {
      final sunucu = SahteDepo();
      final t = DateTime.utc(2026, 12, 19, 9);
      await sunucu.kayitlariYaz([
        {
          'tablo': 'gorevler',
          'id': 'bozuk',
          'veri': {'id': 'bozuk'}, // başlık ve tarih yok: okunamaz
          'silindi': false,
          'guncellendi': t.toIso8601String(),
        },
        {
          'tablo': 'gorevler',
          'id': 'iyi',
          'veri': {'id': 'iyi', 'baslik': 'Fizik', 'tarih': '2026-12-19'},
          'silindi': false,
          'guncellendi': t.toIso8601String(),
        },
      ]);
      await sunucu.seanslariYaz([
        {
          'id': 'o1',
          'baslangic': t.toIso8601String(),
          'bitis': t.add(const Duration(minutes: 30)).toIso8601String(),
          'olculen_sn': 1800,
          'gun': '2026-12-19',
          'silindi': false,
          'guncellendi': t.toIso8601String(),
        },
      ]);
      final b = yeniDb();
      await expectLater(
        Senkron(b, sunucu).calistir(),
        throwsA(isA<KayitOkunamadi>()),
      );
      expect((await b.select(b.odakSeanslari).getSingle()).olculenSn, 1800);
      expect((await b.select(b.gorevler).get()).map((g) => g.id), ['iyi']);
      // İmleç ilerlemedi: bir sonraki turda yeniden denenir.
      expect(await b.ayarOku('${AyarAnahtari.sonCekme}_kayit'), isNull);
      await b.close();
    },
  );

  test('JSON alan adı SQL adından doğru çıkar', () {
    expect(Senkron.jsonAdi('not_metni'), 'notMetni');
    expect(Senkron.jsonAdi('olculen_sn'), 'olculenSn');
    expect(Senkron.jsonAdi('etkinlik'), 'etkinlik');
    final db = yeniDb();
    final t = DateTime.utc(2026, 12, 19, 9);
    final g = Gorev.fromJson(
      Senkron.eksikleriDoldur(db.gorevler, {
        'id': 'g',
        'guncellendi': t.millisecondsSinceEpoch,
        'baslik': 'x',
        'tarih': '2026-12-19',
      }, null),
    );
    // Sütunlardan türetilen adlar toJson'daki anahtarlarla aynı olmalı.
    expect(
      db.gorevler.$columns.map((c) => Senkron.jsonAdi(c.$name)).toSet(),
      g.toJson().keys.toSet(),
    );
    db.close();
  });

  test('Klasörler ve klasördeki kayıt diğer telefona geçer', () async {
    final sunucu = SahteDepo();
    final a = yeniDb(), b = yeniDb();
    final m = await a.klasorEkle('yanlislar', null, 'Matematik');
    final t = await a.klasorEkle('yanlislar', m, 'Türev');
    await a.defterKaydet(
      DefterKayitlariCompanion.insert(
        id: 'd1',
        guncellendi: DateTime.utc(2026, 12, 20),
        defter: 'yanlislar',
        olusturuldu: DateTime.utc(2026, 12, 20),
        klasorId: Value(t),
      ),
    );
    await Senkron(a, sunucu).calistir();
    expect(sunucu.kayitlar.keys, containsAll(['klasorler/$m', 'klasorler/$t']));
    await Senkron(b, sunucu).calistir();
    final kl = await b.select(b.klasorler).get();
    expect(kl.map((k) => k.ad).toSet(), {'Matematik', 'Türev'});
    expect(kl.firstWhere((k) => k.id == t).ustId, m);
    expect((await b.select(b.defterKayitlari).getSingle()).klasorId, t);
    await a.close();
    await b.close();
  });

  test('Eski sürümde düzenlenen kayıt klasöründen çıkmaz', () async {
    final sunucu = SahteDepo();
    final b = yeniDb();
    await b.defterKaydet(
      DefterKayitlariCompanion.insert(
        id: 'd1',
        guncellendi: DateTime.utc(2026, 12, 20),
        defter: 'notlar',
        olusturuldu: DateTime.utc(2026, 12, 20),
        klasorId: const Value('k1'),
      ),
    );
    await Senkron(b, sunucu).calistir();
    // Klasörü bilmeyen eski uygulama aynı kaydı düzenleyip gönderir.
    final eski = Map<String, dynamic>.from(
      sunucu.kayitlar['defter_kayitlari/d1']!['veri'] as Map,
    )..remove('klasorId');
    final sonra = DateTime.now().toUtc().add(const Duration(minutes: 1));
    eski['notMetni'] = 'eski sürümden';
    await sunucu.kayitlariYaz([
      {
        'tablo': 'defter_kayitlari',
        'id': 'd1',
        'veri': eski,
        'silindi': false,
        'guncellendi': sonra.toIso8601String(),
      },
    ]);
    await Senkron(b, sunucu).calistir();
    final k = await b.select(b.defterKayitlari).getSingle();
    expect(k.notMetni, 'eski sürümden');
    expect(k.klasorId, 'k1');
    await b.close();
  });
}
