import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/dersler.dart' show Mufredat;
import '../core/kurallar/gunluk_hedef.dart';
import '../core/kurallar/seri.dart';
import '../core/tema.dart';
import '../core/zaman.dart';
import 'ortak.dart';
import 'veritabani.dart';

/// Veritabanı: main.dart içinde gerçek nesneyle değiştirilir.
final veritabaniProvider = Provider<Veritabani>(
  (ref) => throw UnimplementedError('Veritabanı main.dart içinde verilir'),
);

/// Her 20 saniyede bir güncellenen saat (gün değişimini yakalamak için).
final saatProvider = StreamProvider<DateTime>((ref) async* {
  yield DateTime.now();
  yield* Stream.periodic(const Duration(seconds: 20), (_) => DateTime.now());
});

/// Bugünün gün anahtarı (İstanbul). Sadece gün değişince yeniden hesaplanır.
final bugunProvider = Provider<String>((ref) {
  return ref.watch(
    saatProvider.select((s) => gunAnahtari(s.value ?? DateTime.now())),
  );
});

/// Ayar anahtarları.
abstract final class AyarAnahtari {
  static const gunlukMinimumDk = 'gunluk_minimum_dk';

  /// En az hedefin eski değerleri (gün → o güne kadar geçerli değer, JSON).
  static const enAzHedefGecmisi = 'en_az_hedef_gecmisi';

  /// Kullanıcının dondurma hakkı seçimleri (JSON).
  static const dondurma = 'dondurma';
  static const odakDk = 'odak_dk';
  static const molaDk = 'mola_dk';
  static const aktarma = 'aktarma';
  static const koyuMod = 'koyu_mod';
  static const temaRengi = 'tema_rengi';
  static const odaSuAnCalisiyor = 'oda_su_an_calisiyor';
  static const odaCikisSayisi = 'oda_cikis_sayisi';
  static const odaDenemeNeti = 'oda_deneme_neti';
  static const uykuYatisDk = 'uyku_yatis_dk';
  static const uykuKalkisDk = 'uyku_kalkis_dk';
  static const uykuToleransDk = 'uyku_tolerans_dk';
  static const baslangicGunu = 'baslangic_gunu';
  static const mufredat = 'mufredat';
  static const konuTekrarPlani = 'konu_tekrar_plani';

  // Sadece bu cihazda kalanlar ("_" ile başlar)
  static const ekranSuresiGoster = '_ekran_suresi_goster';
  static const sabahAlarmi = '_sabah_alarmi';
  static const pushAcik = '_push_acik';
  static const sonAlan = '_son_alan';
  static const sonDers = '_son_ders';
  static const sonKonu = '_son_konu';
  static const sonKaynak = '_son_kaynak';
  static const aktifOdak = '_aktif_odak';
  static const sonCekme = '_son_cekme';
  static const kullaniciId = '_kullanici_id';
  static const sonOda = '_son_oda';
  static const takvimGorunumu = '_takvim_gorunumu';
  static const takvimSaatYuksekligi = '_takvim_saat_yuksekligi';
  static const odakSerbest = '_odak_serbest';
  static const hedefSoruldu = '_hedef_soruldu';
}

/// Tüm ayarların tipli hâli.
class AyarDegerleri {
  const AyarDegerleri(this.ham);
  final Map<String, String> ham;

  String? metin(String k) => ham[k];
  int sayi(String k, int v) => int.tryParse(ham[k] ?? '') ?? v;
  bool bayrak(String k, bool v) => ham[k] == null ? v : ham[k] == '1';

  int get gunlukMinimumDk => sayi(AyarAnahtari.gunlukMinimumDk, 180);
  Map<String, int> get enAzHedefGecmisi =>
      enAzGecmisiCoz(ham[AyarAnahtari.enAzHedefGecmisi]);
  DondurmaSecimi get dondurma => DondurmaSecimi.coz(ham[AyarAnahtari.dondurma]);
  int get odakDk => sayi(AyarAnahtari.odakDk, 50);
  int get molaDk => sayi(AyarAnahtari.molaDk, 10);
  bool get aktarma => bayrak(AyarAnahtari.aktarma, true);
  bool get koyuMod => bayrak(AyarAnahtari.koyuMod, false);
  TemaRengi get temaRengi =>
      ham[AyarAnahtari.temaRengi] == 'mavi' ? TemaRengi.mavi : TemaRengi.kizil;
  bool get odaSuAnCalisiyor => bayrak(AyarAnahtari.odaSuAnCalisiyor, true);
  bool get odaCikisSayisi => bayrak(AyarAnahtari.odaCikisSayisi, true);
  bool get odaDenemeNeti => bayrak(AyarAnahtari.odaDenemeNeti, false);
  int get uykuYatisDk => sayi(AyarAnahtari.uykuYatisDk, 23 * 60 + 30);
  int get uykuKalkisDk => sayi(AyarAnahtari.uykuKalkisDk, 6 * 60 + 30);
  int get uykuToleransDk => sayi(AyarAnahtari.uykuToleransDk, 30);
  String? get baslangicGunu => ham[AyarAnahtari.baslangicGunu];
  bool get ekranSuresiGoster => bayrak(AyarAnahtari.ekranSuresiGoster, false);
  bool get pushAcik => bayrak(AyarAnahtari.pushAcik, false);
  bool get sabahAlarmi => bayrak(AyarAnahtari.sabahAlarmi, false);
  Mufredat get mufredat => Mufredat.koddan(ham[AyarAnahtari.mufredat]);
}

final ayarlarProvider = StreamProvider<AyarDegerleri>((ref) {
  final db = ref.watch(veritabaniProvider);
  return db
      .select(db.ayarlar)
      .watch()
      .map(
        (satirlar) =>
            AyarDegerleri({for (final s in satirlar) s.anahtar: s.deger}),
      );
});

/// Uygulama açılmadan önce okunan ayarlar (main.dart doldurur). İlk karede
/// koyu mod, tema rengi gibi değerlerin doğru gelmesini sağlar; böylece açılışta
/// açık temadan koyuya "yanıp sönme" olmaz.
final ilkAyarlarProvider = Provider<AyarDegerleri>(
  (ref) => const AyarDegerleri({}),
);

/// Ayarlar veritabanından gelene kadar açılışta okunan değerler kullanılır.
final ayarProvider = Provider<AyarDegerleri>(
  (ref) => ref.watch(ayarlarProvider).value ?? ref.watch(ilkAyarlarProvider),
);

extension AyarYazma on Veritabani {
  Future<void> ayarYaz(String anahtar, String deger) =>
      into(ayarlar).insertOnConflictUpdate(
        AyarlarCompanion.insert(
          anahtar: anahtar,
          deger: deger,
          guncellendi: simdi(),
          kirli: const Value(true),
        ),
      );

  Future<void> ayarBayrak(String anahtar, bool deger) =>
      ayarYaz(anahtar, deger ? '1' : '0');

  Future<String?> ayarOku(String anahtar) async {
    final s = await (select(
      ayarlar,
    )..where((t) => t.anahtar.equals(anahtar))).getSingleOrNull();
    return s?.deger;
  }

  Future<void> ayarSil(String anahtar) =>
      (delete(ayarlar)..where((t) => t.anahtar.equals(anahtar))).go();
}
