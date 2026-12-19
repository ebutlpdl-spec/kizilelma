import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kizilelma/core/dersler.dart';
import 'package:kizilelma/servisler/odak_servisi.dart';
import 'package:kizilelma/servisler/widget_verisi.dart';
import 'package:kizilelma/veri/saglayicilar.dart';
import 'package:kizilelma/veri/veritabani.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('Android widget verisi: boşta, odakta ve duraklatınca', () async {
    final db = Veritabani(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    await db.ayarYaz(AyarAnahtari.mufredat, Mufredat.maarif.kod);
    final kap = ProviderContainer(
      overrides: [veritabaniProvider.overrideWithValue(db)],
    );
    addTearDown(() async {
      kap.dispose();
      await db.close();
    });
    final dinle = kap.listen(widgetVerisiProvider, (_, _) {});
    addTearDown(dinle.close);
    await Future<void>.delayed(const Duration(milliseconds: 100));

    var v = kap.read(widgetVerisiProvider);
    expect(v['durum'], 'bos');
    expect(v['yksYil'], 2028); // Maarif
    expect(v['yksTahmini'], isTrue);
    expect(v['hedefDk'], 180);

    final servis = kap.read(odakProvider.notifier);
    await servis.baslat(odakDk: 50, molaDk: 10, ders: 'Fizik');
    v = kap.read(widgetVerisiProvider);
    expect(v['durum'], 'odak');
    expect(v['ders'], 'Fizik');
    final bitis = DateTime.fromMillisecondsSinceEpoch(v['bitisMs']! as int);
    expect(
      bitis.difference(DateTime.now()).inMinutes,
      inInclusiveRange(49, 50),
    );
    expect(v['bitinceDk'], 50);

    await servis.duraklat();
    v = kap.read(widgetVerisiProvider);
    expect(v['durum'], 'duraklatildi');
    expect(v['kalanSn'], inInclusiveRange(2990, 3000));

    await servis.bitir();
    expect(kap.read(widgetVerisiProvider)['durum'], 'bos');
  });
}
