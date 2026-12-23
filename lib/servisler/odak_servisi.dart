import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart'
    show BooleanExpressionOperators, ComparableExpr, OrderingTerm, Value;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show AppLifecycleListener;
import 'package:wakelock_plus/wakelock_plus.dart';

import '../core/kurallar/odak_hesap.dart';
import '../core/zaman.dart';
import '../veri/hesap.dart';
import '../veri/ortak.dart';
import '../veri/saglayicilar.dart';
import '../veri/veritabani.dart';
import 'bildirim_servisi.dart';
import 'platform_servisi.dart';
import 'ses.dart';

enum OdakAsamasi { hazir, odak, mola }

/// Aktif odak seansının durumu (kalıcıdır: uygulama kapansa da sürer).
class OdakDurumu {
  const OdakDurumu({
    this.hesap,
    this.ders,
    this.molaDk = 0,
    this.ortakSeansId,
    this.kaydedildi = false,
    this.seansId,
    this.araKayitSn = 0,
    this.araKayitCikis = 0,
  });

  final OdakHesap? hesap;
  final String? ders;
  final int molaDk;
  final String? ortakSeansId;

  /// Odak bitti ve ölçülen seans kaydedildi mi?
  final bool kaydedildi;

  /// Seansın veritabanındaki kimliği. Seans sürerken de ara ara bu kimlikle
  /// kaydedilir; böylece odadaki süre seans bitmeden güncellenir.
  final String? seansId;

  /// En son ara kayıtta veritabanına yazılan ölçülen süre ve çıkış sayısı.
  final int araKayitSn;
  final int araKayitCikis;

  /// Sürmekte olan seansın ara kaydı: (gün, saniye, çıkış). Yerel
  /// istatistikler bunu toplamdan düşer; ekranlar canlı süreyi kendileri ekler.
  (String, int, int)? get surenAraKayit =>
      hesap != null && !kaydedildi && araKayitSn > 0
      ? (gunAnahtari(hesap!.baslangic), araKayitSn, araKayitCikis)
      : null;

  static const bos = OdakDurumu();

  OdakAsamasi asama(DateTime simdi) {
    final h = hesap;
    if (h == null) return OdakAsamasi.hazir;
    if (!h.bittiMi(simdi)) return OdakAsamasi.odak;
    if (simdi.isBefore(molaBitis!)) return OdakAsamasi.mola;
    return OdakAsamasi.hazir;
  }

  DateTime? get molaBitis => hesap?.bitis().add(Duration(minutes: molaDk));

  OdakDurumu kopya({
    OdakHesap? hesap,
    bool? kaydedildi,
    int? araKayitSn,
    int? araKayitCikis,
  }) => OdakDurumu(
    hesap: hesap ?? this.hesap,
    ders: ders,
    molaDk: molaDk,
    ortakSeansId: ortakSeansId,
    kaydedildi: kaydedildi ?? this.kaydedildi,
    seansId: seansId,
    araKayitSn: araKayitSn ?? this.araKayitSn,
    araKayitCikis: araKayitCikis ?? this.araKayitCikis,
  );

  String toJson() => jsonEncode({
    'hesap': hesap?.toJson(),
    'ders': ders,
    'molaDk': molaDk,
    'ortakSeansId': ortakSeansId,
    'kaydedildi': kaydedildi,
    'seansId': seansId,
    'araKayitSn': araKayitSn,
    'araKayitCikis': araKayitCikis,
  });

  static OdakDurumu fromJson(String s) {
    final j = jsonDecode(s) as Map<String, dynamic>;
    return OdakDurumu(
      hesap: j['hesap'] == null
          ? null
          : OdakHesap.fromJson((j['hesap'] as Map).cast<String, Object?>()),
      ders: j['ders'] as String?,
      molaDk: (j['molaDk'] as int?) ?? 0,
      ortakSeansId: j['ortakSeansId'] as String?,
      kaydedildi: (j['kaydedildi'] as bool?) ?? false,
      // Eski sürümden kalan seansta kimlik yoksa yenisi verilir.
      seansId: (j['seansId'] as String?) ?? yeniId(),
      araKayitSn: (j['araKayitSn'] as int?) ?? 0,
      araKayitCikis: (j['araKayitCikis'] as int?) ?? 0,
    );
  }
}

final odakProvider = NotifierProvider<OdakServisi, OdakDurumu>(OdakServisi.new);

/// Odak modunu yönetir: başlat, duraklat, bitir, odaktan çıkış.
class OdakServisi extends Notifier<OdakDurumu> {
  AppLifecycleListener? _dinleyici;
  Timer? _cikisKontrol;
  Timer? _bitisKontrol;

  /// Seans sürerken bu aralıkla ara kayıt yapılır (oda süresi için).
  static const araKayitAraligiSn = 120;

  Veritabani get _db => ref.read(veritabaniProvider);
  BildirimServisi get _bildirim => BildirimServisi.ornek;
  PlatformServisi get _platform => PlatformServisi.ornek;

  @override
  OdakDurumu build() {
    _dinleyici = AppLifecycleListener(
      onHide: _arkaPlanaGecti,
      onShow: _onPlanaDondu,
    );
    ref.onDispose(() {
      _dinleyici?.dispose();
      _cikisKontrol?.cancel();
      _bitisKontrol?.cancel();
    });
    _yukle();
    return OdakDurumu.bos;
  }

  Future<void> _yukle() async {
    final s = await _db.ayarOku(AyarAnahtari.aktifOdak);
    if (s == null) return;
    try {
      state = OdakDurumu.fromJson(s);
      // Uygulama dışarıdayken tamamen kapatıldıysa dönüş kararı şimdi verilir.
      if (state.hesap?.disaridanBeri != null) await _onPlanaDondu();
      await kontrolEt();
      _zamanlayiciKur();
      await _canliGuncelle();
    } catch (_) {
      await _db.ayarSil(AyarAnahtari.aktifOdak);
    }
  }

  Future<void> _kaydet() async {
    if (state.hesap == null) {
      await _db.ayarSil(AyarAnahtari.aktifOdak);
    } else {
      await _db.ayarYaz(AyarAnahtari.aktifOdak, state.toJson());
    }
  }

  /// Odak seansı başlat. [serbest]: süre yok, sayaç ileri sayar, kişi
  /// bitirene kadar sürer (mola yok).
  Future<void> baslat({
    required int odakDk,
    required int molaDk,
    String? ders,
    String? ortakSeansId,
    int? planSn,
    bool serbest = false,
    @visibleForTesting DateTime? baslangic,
  }) async {
    final simdi = baslangic ?? DateTime.now();
    state = OdakDurumu(
      hesap: OdakHesap(
        baslangic: simdi,
        planSn: serbest ? serbestEnCokSn : (planSn ?? odakDk * 60),
        serbest: serbest,
      ),
      ders: ders,
      molaDk: serbest ? 0 : molaDk,
      ortakSeansId: ortakSeansId,
      seansId: yeniId(),
    );
    await _kaydet();
    await _bildirimleriZamanla();
    _zamanlayiciKur();
    await _canliGuncelle();
    if (!kIsWeb) await _bildirim.izinIste(kesinAlarm: !serbest);
    try {
      await WakelockPlus.enable();
    } catch (_) {}
  }

  Future<void> duraklat() async {
    final h = state.hesap;
    if (h == null || h.duraklatilmis) return;
    await _araKaydet();
    state = state.kopya(hesap: h.duraklat(DateTime.now()));
    await _bildirim.iptal(BildirimNo.odakBitti);
    await _bildirim.iptal(BildirimNo.molaBitti);
    await _kaydet();
    await _canliGuncelle();
  }

  Future<void> devamEt() async {
    final h = state.hesap;
    if (h == null || !h.duraklatilmis) return;
    state = state.kopya(hesap: h.devamEt(DateTime.now()));
    await _kaydet();
    await _bildirimleriZamanla();
    await _canliGuncelle();
  }

  /// Odak sırasında "Bitir": o ana kadar ölçülen süre kaydedilir.
  /// Mola sırasında "Bitir": mola sonlanır.
  Future<void> bitir() async {
    final h = state.hesap;
    if (h == null) return;
    final simdi = DateTime.now();
    if (!state.kaydedildi) {
      await _seansiKaydet(
        h,
        simdi.isBefore(h.bitis()) ? simdi : h.bitis(),
        h.olculenSn(simdi),
      );
    }
    await _temizle();
  }

  Future<void> _temizle() async {
    state = OdakDurumu.bos;
    _bitisKontrol?.cancel();
    await _bildirim.iptal(BildirimNo.odakBitti);
    await _bildirim.iptal(BildirimNo.molaBitti);
    await _bildirim.iptal(BildirimNo.odaktanCikis);
    await _bildirim.iptal(BildirimNo.canliSayac);
    await _kaydet();
    try {
      await WakelockPlus.disable();
    } catch (_) {}
  }

  /// Ölçülen seansı yerel veritabanına yazar (1 dakikadan kısaysa yazmaz).
  /// Aynı seans aynı kimlikle yazılır: ara kayıtların üzerine yazar.
  Future<void> _seansiKaydet(OdakHesap h, DateTime bitis, int olculenSn) async {
    if (olculenSn < 60) return;
    await _db
        .into(_db.odakSeanslari)
        .insertOnConflictUpdate(
          OdakSeanslariCompanion.insert(
            id: state.seansId ?? yeniId(),
            kirli: const Value(true),
            guncellendi: simdi(),
            baslangic: h.baslangic.toUtc(),
            bitis: bitis.toUtc(),
            olculenSn: olculenSn,
            ders: Value(state.ders),
            gun: gunAnahtari(h.baslangic),
            cikisSayisi: Value(h.cikisSayisi),
          ),
        );
    // Oda süresi hemen güncellensin: değişiklik beklemesi olmadan gönder.
    ref.read(senkronIstegiProvider.notifier).iste();
  }

  @visibleForTesting
  Future<void> araKaydetTest() => _araKaydet();

  /// Sürmekte olan seansın o ana kadarki ölçülen süresini kaydeder.
  /// Sunucuya gider, oda tablosu seans bitmeden güncellenir.
  Future<void> _araKaydet() async {
    final h = state.hesap;
    if (h == null || state.kaydedildi) return;
    final an = DateTime.now();
    if (h.bittiMi(an)) return; // Kesin kayıt kontrolEt'te yapılır.
    final sn = h.olculenSn(an);
    if (sn < 60 || sn == state.araKayitSn) return;
    state = state.kopya(araKayitSn: sn, araKayitCikis: h.cikisSayisi);
    await _seansiKaydet(h, an, sn);
    await _kaydet();
  }

  /// Android: bildirimdeki canlı sayacı odak durumuna göre günceller.
  Future<void> _canliGuncelle() async {
    if (!_platform.android) return;
    final h = state.hesap;
    final simdi = DateTime.now();
    final ders = state.ders;
    switch (state.asama(simdi)) {
      case OdakAsamasi.odak when h!.serbest:
        final sn = h.olculenSn(simdi);
        if (h.duraklatilmis) {
          await _bildirim.canliSayac(
            baslik: 'Serbest odak duraklatıldı',
            govde:
                '${sn ~/ 60} dk çalıştın. Devam etmek için Kızılelma\'yı aç.',
          );
        } else {
          await _bildirim.canliSayac(
            baslik: ders == null ? 'Serbest odak' : '$ders · serbest odak',
            govde: 'Geçen süre',
            baslangic: simdi.subtract(Duration(seconds: sn)),
          );
        }
      case OdakAsamasi.odak:
        if (h!.duraklatilmis) {
          final dk = (h.kalanSn(simdi) / 60).ceil();
          await _bildirim.canliSayac(
            baslik: 'Odak duraklatıldı',
            govde: '$dk dk kaldı. Devam etmek için Kızılelma\'yı aç.',
          );
        } else {
          await _bildirim.canliSayac(
            baslik: ders == null ? 'Odak' : '$ders · odak',
            govde: 'Kalan süre',
            bitis: h.bitis(),
          );
        }
      case OdakAsamasi.mola:
        await _bildirim.canliSayac(
          baslik: 'Mola',
          govde: 'Mola bitince yeni seans başlatabilirsin.',
          bitis: state.molaBitis,
        );
      case OdakAsamasi.hazir:
        await _bildirim.iptal(BildirimNo.canliSayac);
    }
  }

  /// Odağın bitip bitmediğini, molanın sürüp sürmediğini kontrol eder.
  Future<void> kontrolEt() async {
    final h = state.hesap;
    if (h == null) return;
    final simdi = DateTime.now();
    if (h.bittiMi(simdi) && !state.kaydedildi) {
      await _seansiKaydet(h, h.bitis(), h.planSn);
      state = state.kopya(kaydedildi: true);
      await _kaydet();
      await _canliGuncelle();
      if (simdi.difference(h.bitis()).inSeconds < 10) {
        await uyariSesiCal();
      }
    }
    if (state.asama(simdi) == OdakAsamasi.hazir && state.kaydedildi) {
      if (simdi.difference(state.molaBitis!).inSeconds.abs() < 10) {
        await uyariSesiCal();
      }
      await _temizle();
    }
  }

  void _zamanlayiciKur() {
    _bitisKontrol?.cancel();
    _bitisKontrol = Timer.periodic(const Duration(seconds: 1), (_) {
      final h = state.hesap;
      if (h == null) {
        _bitisKontrol?.cancel();
        return;
      }
      final simdi = DateTime.now();
      if ((h.bittiMi(simdi) && !state.kaydedildi) ||
          (state.kaydedildi && !simdi.isBefore(state.molaBitis!))) {
        kontrolEt();
      } else if (!state.kaydedildi &&
          !h.duraklatilmis &&
          h.disaridanBeri == null &&
          h.olculenSn(simdi) - state.araKayitSn >= araKayitAraligiSn) {
        _araKaydet();
      }
    });
  }

  Future<void> _bildirimleriZamanla() async {
    final h = state.hesap;
    // Serbest seansın bitiş anı yok: bildirim zamanlanmaz.
    if (h == null || h.duraklatilmis || h.serbest) return;
    if (!state.kaydedildi) {
      await _bildirim.zamanla(
        no: BildirimNo.odakBitti,
        baslik: 'Odak bitti',
        govde: state.molaDk > 0
            ? '${state.molaDk} dakika mola zamanı.'
            : 'Seans kaydedildi.',
        an: h.bitis(),
      );
    }
    if (state.molaDk > 0) {
      await _bildirim.zamanla(
        no: BildirimNo.molaBitti,
        baslik: 'Mola bitti',
        govde: 'Yeni bir odak seansı başlatabilirsin.',
        an: state.molaBitis!,
      );
    }
  }

  // ---- Odaktan çıkış kuralı ----

  void _arkaPlanaGecti() {
    final h = state.hesap;
    if (h == null || state.kaydedildi) return;
    final an = DateTime.now();
    _araKaydet();
    state = state.kopya(hesap: h.arkaPlanaGecti(an));
    _kaydet();
    if (_platform.kilitAyirtEdilebilir) {
      // Kilit mi uygulama değişimi mi? Ekran kapanma olayı birkaç saniye
      // içinde gelir. Uygulama değiştiyse süre durur: bitiş bildirimi iptal.
      _cikisKontrol?.cancel();
      _cikisKontrol = Timer(const Duration(seconds: 3), () async {
        final kapanma = await _platform.sonEkranKapanma();
        if (state.hesap?.disaridanBeri == null) return;
        if (!kilitMi(an, kapanma)) {
          await _bildirim.iptal(BildirimNo.odakBitti);
          await _bildirim.iptal(BildirimNo.molaBitti);
          await _bildirim.iptal(BildirimNo.canliSayac);
          await _bildirim.goster(
            no: BildirimNo.odaktanCikis,
            baslik: 'Odaktan çıktın',
            govde:
                'Süre durdu. Kızılelma\'ya dönünce kaldığı yerden devam eder.',
          );
        }
      });
    }
  }

  Future<void> _onPlanaDondu() async {
    _cikisKontrol?.cancel();
    final h = state.hesap;
    if (h == null) return;
    final cikis = h.disaridanBeri;
    if (cikis != null) {
      final simdi = DateTime.now();
      final kapanma = await _platform.sonEkranKapanma();
      // Web'de kilit ile uygulama değiştirme ayırt edilemez. Kullanıcının
      // isteğiyle web'de sayfa kapalıyken de süre sayar (kilit gibi).
      final kilitti =
          !_platform.kilitAyirtEdilebilir || kilitMi(cikis, kapanma);
      state = state.kopya(
        hesap: h.onPlanaDondu(
          simdi,
          kilitti: kilitti,
          cikisSayilir: _platform.kilitAyirtEdilebilir,
        ),
      );
      await _bildirim.iptal(BildirimNo.odaktanCikis);
      await _kaydet();
      if (!kilitti) await _bildirimleriZamanla();
    }
    await kontrolEt();
    await _canliGuncelle();
  }
}

/// Elle süre ekleme: günlük hedefe, seriye ve oda süresine sayılır.
Future<void> elleSureEkle(
  Veritabani db, {
  required String gun,
  required int dakika,
  String? ders,
}) async {
  final bas = gunVeDakika(gun, 12 * 60);
  await db
      .into(db.odakSeanslari)
      .insert(
        OdakSeanslariCompanion.insert(
          id: yeniId(),
          guncellendi: simdi(),
          baslangic: bas,
          bitis: bas.add(Duration(minutes: dakika)),
          olculenSn: dakika * 60,
          elle: const Value(true),
          ders: Value(ders),
          gun: gun,
        ),
      );
}

/// Kayıtlı seansı düzenler. Her seansın dersi değişebilir; gün ve süre
/// sadece elle eklenen seansta değişir (ölçülen süre olduğu gibi kalır).
Future<void> seansDuzenle(
  Veritabani db,
  OdakSeansi s, {
  required String? ders,
  required String gun,
  required int dakika,
}) {
  final bas = gunVeDakika(gun, 12 * 60);
  final zamanDegisti = s.elle && (gun != s.gun || dakika != s.olculenSn ~/ 60);
  return (db.update(db.odakSeanslari)..where((t) => t.id.equals(s.id))).write(
    OdakSeanslariCompanion(
      ders: Value(ders),
      gun: zamanDegisti ? Value(gun) : const Value.absent(),
      baslangic: zamanDegisti ? Value(bas) : const Value.absent(),
      bitis: zamanDegisti
          ? Value(bas.add(Duration(minutes: dakika)))
          : const Value.absent(),
      olculenSn: zamanDegisti ? Value(dakika * 60) : const Value.absent(),
      guncellendi: Value(simdi()),
      kirli: const Value(true),
    ),
  );
}

/// Son 7 günün seansları (ölçülen ve elle eklenen), yeniden eskiye.
/// Odak ekranında listelenir; seans buradan düzenlenir ya da silinir.
final sonSeanslarProvider = StreamProvider<List<OdakSeansi>>((ref) {
  final db = ref.watch(veritabaniProvider);
  final ilk = gunEkle(ref.watch(bugunProvider), -6);
  return (db.select(db.odakSeanslari)
        ..where(
          (t) => t.silindi.equals(false) & t.gun.isBiggerOrEqualValue(ilk),
        )
        ..orderBy([(t) => OrderingTerm.desc(t.baslangic)])
        ..limit(50))
      .watch();
});

/// Seansı siler (sunucuya da "silindi" olarak gider; oda süresinden düşer).
Future<void> seansSil(Veritabani db, String id) =>
    (db.update(db.odakSeanslari)..where((t) => t.id.equals(id))).write(
      OdakSeanslariCompanion(
        silindi: const Value(true),
        guncellendi: Value(simdi()),
        kirli: const Value(true),
      ),
    );
