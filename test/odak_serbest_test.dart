import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kizilelma/core/bicim.dart';
import 'package:kizilelma/core/kurallar/odak_hesap.dart';
import 'package:kizilelma/servisler/odak_servisi.dart';
import 'package:kizilelma/servisler/widget_verisi.dart';
import 'package:kizilelma/veri/durum_yayini.dart';
import 'package:kizilelma/veri/saglayicilar.dart';
import 'package:kizilelma/veri/veritabani.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('Serbest seans hesabı', () {
    final t0 = DateTime(2026, 12, 20, 14);
    OdakHesap yeni() =>
        OdakHesap(baslangic: t0, planSn: serbestEnCokSn, serbest: true);

    test('İleri sayar, plan süresiyle bitmez', () {
      final h = yeni();
      final s = t0.add(const Duration(hours: 3, minutes: 5));
      expect(h.olculenSn(s), 3 * 3600 + 300);
      expect(h.bittiMi(s), isFalse);
    });

    test('Unutulursa 12 saatte biter, fazlası sayılmaz', () {
      final h = yeni();
      final s = t0.add(const Duration(hours: 13));
      expect(h.olculenSn(s), serbestEnCokSn);
      expect(h.bittiMi(s), isTrue);
    });

    test('Odaktan çıkış kuralı aynı: dışarıdaki süre sayılmaz', () {
      var h = yeni();
      h = h.arkaPlanaGecti(t0.add(const Duration(minutes: 20)));
      h = h.onPlanaDondu(t0.add(const Duration(minutes: 30)), kilitti: false);
      expect(h.cikisSayisi, 1);
      expect(h.olculenSn(t0.add(const Duration(minutes: 60))), 50 * 60);
      // Kilit çıkış sayılmaz, süre işler.
      h = h.arkaPlanaGecti(t0.add(const Duration(minutes: 60)));
      h = h.onPlanaDondu(t0.add(const Duration(minutes: 70)), kilitti: true);
      expect(h.cikisSayisi, 1);
      expect(h.olculenSn(t0.add(const Duration(minutes: 70))), 60 * 60);
    });

    test('Kaydedilip geri okununca serbest kalır; eski kayıt süreli', () {
      final j = yeni().toJson();
      expect(OdakHesap.fromJson(j).serbest, isTrue);
      j.remove('serbest');
      expect(OdakHesap.fromJson(j).serbest, isFalse);
    });

    test('Kronometre yazımı', () {
      expect(kronometreYaz(65), '01:05');
      expect(kronometreYaz(3725), '1:02:05');
      expect(kronometreYaz(-3), '00:00');
    });
  });

  test('Serbest seans: molasız başlar, bitirince ölçülen süre kaydedilir, '
      'oda durumu ve widget ileri sayar', () async {
    final db = Veritabani(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    final kap = ProviderContainer(
      overrides: [veritabaniProvider.overrideWithValue(db)],
    );
    addTearDown(() async {
      kap.dispose();
      await db.close();
    });
    final w = kap.listen(widgetVerisiProvider, (_, _) {});
    final o = kap.listen(odaDurumuProvider, (_, _) {});
    addTearDown(w.close);
    addTearDown(o.close);
    final servis = kap.read(odakProvider.notifier);
    final bas = DateTime.now().subtract(const Duration(minutes: 95));
    await servis.baslat(
      odakDk: 50,
      molaDk: 10,
      ders: 'Kimya',
      serbest: true,
      baslangic: bas,
    );
    final d = kap.read(odakProvider);
    expect(d.hesap!.serbest, isTrue);
    expect(d.hesap!.planSn, serbestEnCokSn);
    expect(d.molaDk, 0);
    expect(d.asama(DateTime.now()), OdakAsamasi.odak);

    final v = kap.read(widgetVerisiProvider);
    expect(v['durum'], 'serbest');
    expect(v['gecenSn'], inInclusiveRange(95 * 60 - 1, 95 * 60 + 1));
    expect(v['bitinceDk'], v['bugunDk']);

    // Odada "çalışıyor" görünür; bitiş 12 saat sonra değil, yakın bir an.
    final od = kap.read(odaDurumuProvider);
    expect(od['su_an_ders'], 'Kimya');
    final bitis = DateTime.parse(od['seans_bitis']! as String);
    expect(
      bitis.difference(DateTime.now()).inMinutes,
      inInclusiveRange(29, 30),
    );

    await servis.bitir();
    final satir = await db.select(db.odakSeanslari).getSingle();
    expect(satir.olculenSn, inInclusiveRange(95 * 60 - 1, 95 * 60 + 1));
    expect(satir.elle, isFalse);
    expect(satir.ders, 'Kimya');
    expect(kap.read(odakProvider).hesap, isNull);
  });
}
