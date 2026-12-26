import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show mapEquals;

import 'saglayicilar.dart';
import 'uzak_depo.dart';
import 'veritabani.dart';

/// Yerel veritabanı ile sunucu arasında iki yönlü senkronizasyon.
///
/// İlke: her kayıt önce telefona yazılır (kirli = true). Bu sınıf kirli
/// kayıtları sunucuya gönderir, sunucudaki yenileri indirir. Çakışmada en son
/// düzenlenen (guncellendi) kazanır. Silinen kayıtlar "silindi" işaretiyle
/// taşınır ki diğer cihazdan da silinsin.
class Senkron {
  Senkron(this.db, this.depo);
  final Veritabani db;
  final UzakDepo depo;

  static const _parca = 500;
  static const _ortusme = Duration(seconds: 5);

  /// Sunucudaki "kayitlar" tablosuna giden yerel tablolar.
  Map<String, TableInfo<Table, DataClass>> get _tablolar => {
    'soru_kayitlari': db.soruKayitlari,
    'gorevler': db.gorevler,
    'sablonlar': db.sablonlar,
    'aylik_hedefler': db.aylikHedefler,
    'defter_kayitlari': db.defterKayitlari,
    'klasorler': db.klasorler,
    'kaynaklar': db.kaynaklar,
    'denemeler': db.denemeler,
    'konu_durumlari': db.konuDurumlari,
    'uyku_kayitlari': db.uykuKayitlari,
    'gunluk_hedefler': db.gunlukHedefler,
    'konu_tekrarlari': db.konuTekrarlari,
  };

  static final Map<String, DataClass Function(Map<String, dynamic>)> _cozucu = {
    'soru_kayitlari': SoruKaydi.fromJson,
    'gorevler': Gorev.fromJson,
    'sablonlar': Sablon.fromJson,
    'aylik_hedefler': AylikHedef.fromJson,
    'defter_kayitlari': DefterKaydi.fromJson,
    'klasorler': Klasor.fromJson,
    'kaynaklar': Kaynak.fromJson,
    'denemeler': Deneme.fromJson,
    'konu_durumlari': KonuDurumu.fromJson,
    'uyku_kayitlari': UykuKaydi.fromJson,
    'gunluk_hedefler': GunlukHedef.fromJson,
    'konu_tekrarlari': KonuTekrari.fromJson,
  };

  /// Görevlerle gönderilen işaret: "bu sürüm, otomatik taşımada düzenlenme
  /// zamanını yenilemiyor". İşareti olmayan kayıt eski sürümden gelmiştir.
  static const _aktarmaIsareti = 'aktarmaKurali';

  Expression<bool> _kirli(TableInfo t) =>
      t.columnsByName['kirli']! as Expression<bool>;
  Expression<String> _id(TableInfo t) =>
      t.columnsByName['id']! as Expression<String>;

  /// Sunucuya gönderilecek bir değişiklik var mı?
  Future<bool> gonderilecekVar() async {
    for (final t in <TableInfo<Table, DataClass>>[
      db.odakSeanslari,
      ..._tablolar.values,
      db.fotograflar,
    ]) {
      final l =
          await (db.select(t)
                ..where((_) => _kirli(t).equals(true))
                ..limit(1))
              .get();
      if (l.isNotEmpty) return true;
    }
    final ayar = await (db.select(
      db.ayarlar,
    )..where((t) => t.kirli.equals(true))).get();
    return ayar.any((a) => !a.anahtar.startsWith('_'));
  }

  /// Bu turda sunucuya giden kayıt sayısı (hata olsa da sayılır).
  int _gonderilen = 0;

  /// Gönder ve al. Dönen değer: (gönderilen, alınan) kayıt sayısı.
  /// Sunucuya bir şey yazıldıysa almayı beklemeden [gonderildi] çağrılır.
  Future<(int, int)> calistir({void Function()? gonderildi}) async {
    // Gönderme hata verse de sunucudaki yenilikler yine alınır.
    Object? hata;
    StackTrace? iz;
    _gonderilen = 0;
    try {
      await gonder();
    } catch (e, s) {
      hata = e;
      iz = s;
    }
    // Bir kısmı hata verse de gidenler haber verilir. Hiçbir şey gitmediyse
    // haber verilmez; yoksa hata alan cihazlar birbirini sürekli uyandırırdı.
    if (_gonderilen > 0) gonderildi?.call();
    final alinan = await al();
    if (hata != null) Error.throwWithStackTrace(hata, iz!);
    return (_gonderilen, alinan);
  }

  // ------------------------------------------------------------- GÖNDER
  /// Odak seansları önce gider (oda sıralaması onlardan hesaplanır).
  /// Bir tablo hata verirse diğerleri yine gönderilir; ilk hata en sonda
  /// bildirilir.
  Future<int> gonder() async {
    _gonderilen = 0;
    Object? ilkHata;
    StackTrace? ilkIz;
    Future<void> dene(Future<int> Function() is_) async {
      try {
        await is_();
      } catch (e, iz) {
        ilkHata ??= e;
        ilkIz ??= iz;
      }
    }

    await dene(_seanslariGonder);
    for (final e in _tablolar.entries) {
      await dene(() => _tabloGonder(e.key, e.value));
    }
    await dene(_fotograflariGonder);
    await dene(_ayarlariGonder);
    if (ilkHata != null) Error.throwWithStackTrace(ilkHata!, ilkIz!);
    return _gonderilen;
  }

  Future<int> _tabloGonder(String ad, TableInfo<Table, DataClass> t) async {
    var sayi = 0;
    while (true) {
      final satirlar =
          await (db.select(t)
                ..where((_) => _kirli(t).equals(true))
                ..limit(_parca))
              .get();
      if (satirlar.isEmpty) return sayi;
      await depo.kayitlariYaz([
        for (final s in satirlar)
          () {
            final j = s.toJson()..remove('kirli');
            if (ad == 'gorevler') j[_aktarmaIsareti] = 2;
            return {
              'tablo': ad,
              'id': j['id'],
              'veri': j,
              'silindi': j['silindi'] ?? false,
              'guncellendi': DateTime.fromMillisecondsSinceEpoch(
                j['guncellendi'] as int,
                isUtc: true,
              ).toIso8601String(),
            };
          }(),
      ]);
      _gonderilen += satirlar.length;
      await _temizle(t, satirlar.map((s) => s.toJson()));
      sayi += satirlar.length;
      if (satirlar.length < _parca) return sayi;
    }
  }

  /// Gönderilen kayıtları "temiz" işaretle. Bu arada yeniden düzenlenen
  /// kayıt (guncellendi değişmiş) kirli kalır, bir sonraki turda gider.
  Future<void> _temizle(
    TableInfo t,
    Iterable<Map<String, dynamic>> satirlar,
  ) async {
    await db.transaction(() async {
      for (final j in satirlar) {
        // Zaman saniye hassasiyetinde: gönderilirken aynı saniyede bir daha
        // değişen kayıt "gönderildi" sayılmaz. (Fotoğrafın içeriği değişmez.)
        if (t != db.fotograflar) {
          final simdiki = await (db.select(
            t as TableInfo<Table, DataClass>,
          )..where((_) => _id(t).equals(j['id'] as String))).getSingleOrNull();
          if (!mapEquals(simdiki?.toJson(), j)) continue;
        }
        final g = DateTime.fromMillisecondsSinceEpoch(
          j['guncellendi'] as int,
          isUtc: true,
        );
        await db.customUpdate(
          'UPDATE ${t.actualTableName} SET kirli = 0 WHERE id = ? AND guncellendi = ?',
          variables: [
            Variable<String>(j['id'] as String),
            Variable<DateTime>(g),
          ],
          updates: {t},
        );
      }
    });
  }

  Future<int> _seanslariGonder() async {
    var sayi = 0;
    while (true) {
      final l =
          await (db.select(db.odakSeanslari)
                ..where((t) => t.kirli.equals(true))
                ..limit(_parca))
              .get();
      if (l.isEmpty) return sayi;
      await depo.seanslariYaz([for (final s in l) seansSunucuya(s)]);
      _gonderilen += l.length;
      await _temizle(db.odakSeanslari, l.map((s) => s.toJson()));
      sayi += l.length;
      if (l.length < _parca) return sayi;
    }
  }

  static Map<String, dynamic> seansSunucuya(OdakSeansi s) => {
    'id': s.id,
    'baslangic': s.baslangic.toUtc().toIso8601String(),
    'bitis': s.bitis.toUtc().toIso8601String(),
    'olculen_sn': s.olculenSn,
    'elle': s.elle,
    'ders': s.ders,
    'gun': s.gun,
    'cikis_sayisi': s.cikisSayisi,
    'silindi': s.silindi,
    'guncellendi': s.guncellendi.toUtc().toIso8601String(),
  };

  Future<int> _fotograflariGonder() async {
    final l = await (db.select(
      db.fotograflar,
    )..where((t) => t.kirli.equals(true))).get();
    for (final f in l) {
      if (f.silindi || f.veri == null) {
        await depo.fotoSil(f.id);
      } else {
        await depo.fotoYukle(f.id, f.veri!);
      }
      _gonderilen++;
      await _temizle(db.fotograflar, [
        {'id': f.id, 'guncellendi': f.guncellendi.millisecondsSinceEpoch},
      ]);
    }
    return l.length;
  }

  /// Sunucunun bildiği ayarlar ayrı sütunlarda, diğerleri "veri" içinde.
  Future<int> _ayarlariGonder() async {
    Future<List<Ayar>> oku() async => (await db.select(db.ayarlar).get())
        .where((a) => !a.anahtar.startsWith('_'))
        .toList();
    if (!(await oku()).any((a) => a.kirli)) return 0;
    // Ayarlar tek parça gönderilir. Önce diğer cihazda değişenler alınır ki
    // burada değişmemiş eski ayarlar onları ezmesin.
    await _uzakAyarlariBirlestir();
    final tum = await oku();
    final veri = {for (final a in tum) a.anahtar: a.deger};
    final a = AyarDegerleri(veri);
    final enSon = tum
        .map((a) => a.guncellendi)
        .reduce((x, y) => x.isAfter(y) ? x : y);
    await depo.ayarlariYaz({
      'gunluk_minimum_dk': a.gunlukMinimumDk.clamp(15, 720),
      'oda_su_an_calisiyor': a.odaSuAnCalisiyor,
      'oda_cikis_sayisi': a.odaCikisSayisi,
      'oda_deneme_neti': a.odaDenemeNeti,
      'veri': veri,
      'guncellendi': enSon.toUtc().toIso8601String(),
    });
    _gonderilen++;
    await db.transaction(() async {
      for (final x in tum.where((x) => x.kirli)) {
        await (db.update(db.ayarlar)..where(
              (t) =>
                  t.anahtar.equals(x.anahtar) &
                  t.deger.equals(x.deger) &
                  t.guncellendi.equals(x.guncellendi),
            ))
            .write(const AyarlarCompanion(kirli: Value(false)));
      }
    });
    return 1;
  }

  // ---------------------------------------------------------------- AL
  /// Odak seansları önce alınır (günlük süre ve seri onlardan hesaplanır).
  /// Bir parça hata verirse diğerleri yine alınır; ilk hata en sonda bildirilir.
  Future<int> al() async {
    var sayi = 0;
    Object? ilkHata;
    StackTrace? ilkIz;
    for (final is_ in [_seanslariAl, _kayitlariAl, _ayarlariAl]) {
      try {
        sayi += await is_();
      } catch (e, iz) {
        ilkHata ??= e;
        ilkIz ??= iz;
      }
    }
    if (ilkHata != null) Error.throwWithStackTrace(ilkHata, ilkIz!);
    return sayi;
  }

  /// Bu cihaz bir hesaba ilk kez bağlanırken çağrılır (senkrondan önce).
  /// Hesapta zaten ayar varsa onlar geçerli olur; sadece bu cihazda olan
  /// ayarlar korunur ve gönderilir. Başlangıç günü ikisinin erkenidir.
  /// Böylece yeni bir telefonun varsayılan ayarları hesabı ezmez.
  Future<void> ilkBaglanti() async {
    await imlecleriSifirla(db);
    final r = await depo.ayarlariCek();
    final veri = r?['veri'];
    if (veri is! Map || veri.isEmpty) return;
    final yerel = {
      for (final a in await db.select(db.ayarlar).get())
        if (!a.anahtar.startsWith('_')) a.anahtar: a.deger,
    };
    final simdi = DateTime.now().toUtc();
    await db.transaction(() async {
      for (final e in veri.entries) {
        final k = e.key as String;
        if (k.startsWith('_')) continue;
        var deger = '${e.value}';
        var kirli = false;
        if (k == AyarAnahtari.baslangicGunu &&
            yerel[k] != null &&
            yerel[k]!.compareTo(deger) < 0) {
          deger = yerel[k]!;
          kirli = true;
        }
        await db
            .into(db.ayarlar)
            .insertOnConflictUpdate(
              AyarlarCompanion.insert(
                anahtar: k,
                deger: deger,
                guncellendi: simdi,
                kirli: Value(kirli),
              ),
            );
      }
    });
  }

  /// Bu cihazdaki tüm kayıtları "gönderilecek" işaretler (başka bir hesaptan
  /// kalan verileri yeni hesaba eklemek için).
  static Future<void> hepsiniKirlet(Veritabani db) async {
    for (final t in db.allTables) {
      if (t.columnsByName.containsKey('kirli')) {
        await db.customUpdate(
          'UPDATE ${t.actualTableName} SET kirli = 1',
          updates: {t},
        );
      }
    }
  }

  /// Hesap değişince tüm verinin baştan indirilmesi için imleçleri siler.
  static Future<void> imlecleriSifirla(Veritabani db) async {
    await db.ayarSil('${AyarAnahtari.sonCekme}_kayit');
    await db.ayarSil('${AyarAnahtari.sonCekme}_seans');
  }

  Future<DateTime?> _imlec(String anahtar) async {
    final s = await db.ayarOku(anahtar);
    return s == null ? null : DateTime.tryParse(s);
  }

  Future<int> _kayitlariAl() async {
    const anahtar = '${AyarAnahtari.sonCekme}_kayit';
    final ilk = await _imlec(anahtar);
    var imlec = ilk;
    var sonra = imlec?.subtract(_ortusme);
    var sayi = 0;
    var okunamayan = 0;
    Object? ilkHata;
    String? hataliTablo;
    while (true) {
      final l = await depo.kayitlariCek(sonra);
      if (l.isEmpty) break;
      await db.transaction(() async {
        for (final r in l) {
          // Bir kayıt okunamazsa diğerleri yine yazılır.
          try {
            if (await _kayitUygula(r)) sayi++;
          } catch (e) {
            okunamayan++;
            ilkHata ??= e;
            hataliTablo ??= '${r['tablo']}';
          }
        }
      });
      final enSon = DateTime.parse(l.last['sunucu_zamani'] as String);
      if (imlec == null || enSon.isAfter(imlec)) imlec = enSon;
      if (l.length < 1000) break;
      sonra = enSon;
    }
    // İmleç sadece değiştiyse yazılır (gereksiz yazma yeni senkron tetiklemesin).
    // Okunamayan kayıt varsa imleç ilerlemez: bir sonraki turda yeniden denenir.
    if (okunamayan == 0 && imlec != null && imlec != ilk) {
      await db.ayarYaz(anahtar, imlec.toUtc().toIso8601String());
    }
    if (ilkHata != null) {
      throw KayitOkunamadi(hataliTablo!, okunamayan, ilkHata!);
    }
    return sayi;
  }

  /// Sütunun JSON'daki adı. Drift, Dart adını (notMetni) SQL'de
  /// snake_case (not_metni) yazar; toJson Dart adını kullanır.
  static String jsonAdi(String sqlAdi) {
    final p = sqlAdi.split('_');
    return p.first +
        p
            .skip(1)
            .map((x) => x.isEmpty ? x : x[0].toUpperCase() + x.substring(1))
            .join();
  }

  /// Uygulamanın eski sürümünün gönderdiği kayıtta sonradan eklenen alanlar
  /// yoktur (ör. görevlerdeki "etkinlik"). Eksik alan yereldeki kayıttan, o da
  /// yoksa sütunun varsayılanından doldurulur. Doldurulamayan zorunlu alan
  /// kalırsa StateError atar.
  static Map<String, dynamic> eksikleriDoldur(
    TableInfo t,
    Map<String, dynamic> veri,
    Map<String, dynamic>? yerel,
  ) {
    for (final c in t.$columns) {
      final k = jsonAdi(c.$name);
      final eksik = !veri.containsKey(k) || (veri[k] == null && !c.$nullable);
      if (!eksik) continue;
      Object? v = yerel?[k];
      if (v == null) {
        final d = c.defaultValue;
        if (d is Constant) {
          v = d.value;
        } else if (c.clientDefault != null) {
          v = c.clientDefault!();
        }
      }
      if (v is DateTime) v = v.millisecondsSinceEpoch;
      if (v == null && !c.$nullable) {
        throw StateError('${t.actualTableName}.$k alanı boş');
      }
      veri[k] = v;
    }
    return veri;
  }

  /// Uygulamanın eski sürümü, bilgisi eski kalmış cihazda görevi bugüne taşıyıp
  /// "en yeni" diye gönderiyordu; burada yapılmış ya da silinmiş görev yeniden
  /// yapılmamış görünüyordu. Böyle bir kayıt mı?
  static bool _eskiSurumTasimasi(
    Gorev yerel,
    Map<Object?, Object?> uzak,
    Map<String, dynamic> satir,
  ) =>
      (yerel.yapildi || yerel.silindi) &&
      !uzak.containsKey(_aktarmaIsareti) &&
      satir['silindi'] != true &&
      uzak['yapildi'] != true &&
      uzak['ilkTarih'] != null &&
      '${uzak['tarih']}'.compareTo(yerel.tarih) >= 0;

  /// Sunucudaki kayıt yereldekinden yeniyse uygular.
  Future<bool> _kayitUygula(Map<String, dynamic> r) async {
    final ad = r['tablo'] as String;
    final t = _tablolar[ad];
    final cozucu = _cozucu[ad];
    if (t == null || cozucu == null) return false;
    final uzakZaman = DateTime.parse(r['guncellendi'] as String);
    final yerel = await (db.select(
      t,
    )..where((_) => _id(t).equals(r['id'] as String))).getSingleOrNull();
    if (yerel != null) {
      final yerelZaman = DateTime.fromMillisecondsSinceEpoch(
        yerel.toJson()['guncellendi'] as int,
        isUtc: true,
      );
      if (uzakZaman.isBefore(yerelZaman)) return false;
      if (uzakZaman == yerelZaman) {
        // Aynı saniye: gönderilmemiş yerel değişiklik ya da aynı içerik kalır;
        // değilse sunucudaki son hâldir.
        final y = yerel.toJson();
        if (y['kirli'] == true) return false;
        final u = {
          ...Map<String, dynamic>.from(r['veri'] as Map),
          'silindi': r['silindi'] ?? false,
        };
        if (y.keys.every(
          (k) => k == 'guncellendi' || !u.containsKey(k) || u[k] == y[k],
        )) {
          return false;
        }
      } else if (yerel is Gorev &&
          _eskiSurumTasimasi(yerel, r['veri'] as Map, r)) {
        // Buradaki hâl korunur ve sunucuya geri yazılır.
        await (db.update(
          db.gorevler,
        )..where((g) => g.id.equals(yerel.id))).write(
          GorevlerCompanion(
            guncellendi: Value(uzakZaman.add(const Duration(seconds: 1))),
            kirli: const Value(true),
          ),
        );
        return false;
      }
    }
    final veri = Map<String, dynamic>.from(r['veri'] as Map)
      ..['id'] = r['id']
      ..['kirli'] = false
      ..['silindi'] = r['silindi'] ?? false
      ..['guncellendi'] = uzakZaman.millisecondsSinceEpoch;
    eksikleriDoldur(t, veri, yerel?.toJson());
    await db
        .into(t)
        .insertOnConflictUpdate(cozucu(veri) as Insertable<DataClass>);
    return true;
  }

  Future<int> _seanslariAl() async {
    const anahtar = '${AyarAnahtari.sonCekme}_seans';
    final ilk = await _imlec(anahtar);
    var imlec = ilk;
    var sonra = imlec?.subtract(_ortusme);
    var sayi = 0;
    while (true) {
      final l = await depo.seanslariCek(sonra);
      if (l.isEmpty) break;
      await db.transaction(() async {
        for (final r in l) {
          final uzakZaman = DateTime.parse(r['guncellendi'] as String);
          final yerel = await (db.select(
            db.odakSeanslari,
          )..where((t) => t.id.equals(r['id'] as String))).getSingleOrNull();
          if (yerel != null) {
            final ayniAn = uzakZaman.isAtSameMomentAs(yerel.guncellendi);
            if (!ayniAn && uzakZaman.isBefore(yerel.guncellendi)) continue;
            // Aynı saniye: içerik farklıysa sunucudaki son hâldir.
            if (ayniAn &&
                (yerel.kirli ||
                    (yerel.silindi == (r['silindi'] ?? false) &&
                        yerel.ders == r['ders'] &&
                        yerel.gun == r['gun'] &&
                        yerel.olculenSn == (r['olculen_sn'] as num).toInt()))) {
              continue;
            }
          }
          await db
              .into(db.odakSeanslari)
              .insertOnConflictUpdate(
                OdakSeanslariCompanion.insert(
                  id: r['id'] as String,
                  guncellendi: uzakZaman,
                  silindi: Value(r['silindi'] as bool? ?? false),
                  kirli: const Value(false),
                  baslangic: DateTime.parse(r['baslangic'] as String),
                  bitis: DateTime.parse(r['bitis'] as String),
                  olculenSn: (r['olculen_sn'] as num).toInt(),
                  elle: Value(r['elle'] as bool? ?? false),
                  ders: Value(r['ders'] as String?),
                  gun: r['gun'] as String,
                  cikisSayisi: Value((r['cikis_sayisi'] as num?)?.toInt() ?? 0),
                ),
              );
          sayi++;
        }
      });
      final enSon = DateTime.parse(l.last['sunucu_zamani'] as String);
      if (imlec == null || enSon.isAfter(imlec)) imlec = enSon;
      if (l.length < 1000) break;
      sonra = enSon;
    }
    // İmleç sadece değiştiyse yazılır (gereksiz yazma yeni senkron tetiklemesin).
    if (imlec != null && imlec != ilk) {
      await db.ayarYaz(anahtar, imlec.toUtc().toIso8601String());
    }
    return sayi;
  }

  /// Sunucudaki ayarlardan bu cihazdakinden yeni olanları yazar.
  Future<void> _uzakAyarlariBirlestir() async {
    final r = await depo.ayarlariCek();
    final zaman = DateTime.tryParse(r?['guncellendi'] as String? ?? '');
    final veri = r?['veri'];
    if (zaman == null || veri is! Map) return;
    await db.transaction(() async {
      final yerel = {
        for (final a in await db.select(db.ayarlar).get()) a.anahtar: a,
      };
      for (final e in veri.entries) {
        final k = e.key as String;
        if (k.startsWith('_')) continue;
        final y = yerel[k];
        if (y != null && !zaman.isAfter(y.guncellendi)) continue;
        await db
            .into(db.ayarlar)
            .insertOnConflictUpdate(
              AyarlarCompanion.insert(
                anahtar: k,
                deger: '${e.value}',
                guncellendi: zaman,
                kirli: const Value(false),
              ),
            );
      }
    });
  }

  /// Sunucudaki ayarlar daha yeniyse ve bu cihazda gönderilmemiş ayar yoksa uygula.
  Future<int> _ayarlariAl() async {
    final r = await depo.ayarlariCek();
    if (r == null) return 0;
    final uzakZaman = DateTime.tryParse(r['guncellendi'] as String? ?? '');
    final veri = r['veri'];
    if (uzakZaman == null || veri is! Map || veri.isEmpty) return 0;
    final yerel = (await db.select(db.ayarlar).get())
        .where((a) => !a.anahtar.startsWith('_'))
        .toList();
    if (yerel.any((a) => a.kirli)) return 0;
    final yerelSon = yerel.isEmpty
        ? null
        : yerel
              .map((a) => a.guncellendi)
              .reduce((x, y) => x.isAfter(y) ? x : y);
    if (yerelSon != null && !uzakZaman.isAfter(yerelSon)) return 0;
    await db.transaction(() async {
      for (final e in veri.entries) {
        final k = e.key as String;
        if (k.startsWith('_')) continue;
        await db
            .into(db.ayarlar)
            .insertOnConflictUpdate(
              AyarlarCompanion.insert(
                anahtar: k,
                deger: '${e.value}',
                guncellendi: uzakZaman,
                kirli: const Value(false),
              ),
            );
      }
    });
    return 1;
  }
}

/// Sunucudan inen bazı kayıtlar bu cihazda okunamadı.
class KayitOkunamadi implements Exception {
  KayitOkunamadi(this.tablo, this.sayi, this.sebep);
  final String tablo;
  final int sayi;
  final Object sebep;

  @override
  String toString() =>
      'Sunucudan $sayi kayıt bu cihaza alınamadı ($tablo). Sebep: $sebep';
}
