import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kizilelma/core/kurallar/seri.dart';
import 'package:kizilelma/core/zaman.dart';
import 'package:kizilelma/ozellikler/ana_sayfa/dondurma.dart';
import 'package:kizilelma/veri/saglayicilar.dart';
import 'package:kizilelma/veri/sorgular.dart';
import 'package:kizilelma/veri/veritabani.dart';
import 'package:material_ui/material_ui.dart';

import 'senkron_test.dart' show yeniDb;

/// [bas]tan itibaren [eksik] dışındaki günler tamam.
SeriSonucu hesapla(
  String bas,
  String bugun, {
  Set<String> eksik = const {},
  Set<String>? uykuEksik,
  DondurmaSecimi secim = const DondurmaSecimi(),
}) {
  Set<String> gunler(Set<String> e) => {
    for (var g = bas; g.compareTo(bugun) < 0; g = gunEkle(g, 1))
      if (!e.contains(g)) g,
  };
  return serileriHesapla(
    bugun: bugun,
    calismaBaslangici: bas,
    calismaTamamGunler: gunler(eksik),
    uykuBaslangici: uykuEksik == null ? null : bas,
    uykuTamamGunler: uykuEksik == null ? const {} : gunler(uykuEksik),
    secim: secim,
  );
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('Hak kendiliğinden kullanılmaz; istenince seri sürer', () {
    const eksik = {'2027-01-08', '2027-01-09'};
    var s = hesapla('2027-01-01', '2027-01-12', eksik: eksik);
    expect((s.calisma, s.kalanHak), (2, 3));
    final k = s.kopmalar.single;
    expect((k.onceki, k.hakYeter), (7, true));
    expect(k.gunler, eksik.toList());
    final secim = const DondurmaSecimi().hakKullan(k.anahtarlar);
    s = hesapla('2027-01-01', '2027-01-12', eksik: eksik, secim: secim);
    expect((s.calisma, s.kalanHak, s.kopmalar.length), (9, 1, 0));
    // Geri alınca hak döner, seri yine o günde bozulur.
    s = hesapla(
      '2027-01-01',
      '2027-01-12',
      eksik: eksik,
      secim: secim.hakGeriAl('c:2027-01-09'),
    );
    expect((s.calisma, s.kalanHak), (2, 2));
    // O günün hedefi sonradan tutarsa hak harcanmış sayılmaz.
    s = hesapla('2027-01-01', '2027-01-12', secim: secim);
    expect((s.calisma, s.kalanHak), (11, 3));
  });

  test('Uyku serisi çalışma serisinin hakkını kendiliğinden harcamaz', () {
    final s = hesapla(
      '2027-01-01',
      '2027-01-12',
      uykuEksik: {'2027-01-05', '2027-01-08'},
    );
    expect((s.calisma, s.uyku, s.kalanHak), (11, 3, 3));
  });

  test('Ayda 3 haktan fazlası kullanılamaz, haklar ay bazında sayılır', () {
    const eksik = {'2027-01-29', '2027-01-30', '2027-01-31', '2027-02-01'};
    final s = hesapla('2027-01-20', '2027-02-02', eksik: eksik);
    expect(s.kopmalar.single.hakYeter, isTrue);
    final d = hesapla(
      '2027-01-20',
      '2027-02-02',
      eksik: {...eksik, '2027-01-28'},
    );
    expect(d.kopmalar.single.hakYeter, isFalse);
    final zorla = hesapla(
      '2027-01-20',
      '2027-02-02',
      eksik: {...eksik, '2027-01-28'},
      secim: const DondurmaSecimi().hakKullan(d.kopmalar.single.anahtarlar),
    );
    expect(zorla.calisma, 0);
  });

  test('Eskiden otomatik dondurulan günler korunur, istenirse geri alınır', () {
    const eksik = {'2026-12-10', '2026-12-20', '2026-12-28'};
    var s = hesapla('2026-12-01', '2026-12-30', eksik: eksik);
    // 28'i elle döneminde: seri bozulur, 10 ve 20 korunur.
    expect((s.calisma, s.kalanHak), (1, 1));
    expect(s.kopmalar.single.onceki, 25);
    s = hesapla(
      '2026-12-01',
      '2026-12-30',
      eksik: eksik,
      secim: const DondurmaSecimi().hakGeriAl('c:2026-12-10'),
    );
    expect(s.kalanHak, 2);
    expect(s.dondurulanGunler, {'2026-12-20'});
  });

  test('Seçim metni bozuksa boş sayılır', () {
    final s = const DondurmaSecimi().hakKullan(['c:x']).sorma('u:y');
    final d = DondurmaSecimi.coz(s.metin());
    expect(d.kullan, {'c:x'});
    expect(d.gec, {'u:y'});
    expect(DondurmaSecimi.coz('{"kullan":3').kullan, isEmpty);
  });

  testWidgets('Ana sayfa kartı sorar; pencereden geri alınır', (t) async {
    final db = yeniDb();
    final bugun = gunAnahtari(DateTime.now());
    // Dün hariç önceki 5 gün tamam. (Otomatik dönemden kalan hak geri alınmış.)
    for (var i = 2; i < 7; i++) {
      final g = gunEkle(bugun, -i);
      final b = gunBaslangici(g).add(const Duration(hours: 9));
      await db
          .into(db.odakSeanslari)
          .insert(
            OdakSeanslariCompanion.insert(
              id: '$i',
              guncellendi: DateTime.now().toUtc(),
              baslangic: b,
              bitis: b.add(const Duration(hours: 4)),
              olculenSn: 4 * 3600,
              gun: g,
              elle: const Value(false),
            ),
          );
    }
    final dun = 'c:${gunEkle(bugun, -1)}';
    await dondurmaDegistir(db, (_) => DondurmaSecimi(geri: {dun}));
    final kap = ProviderContainer(
      overrides: [veritabaniProvider.overrideWithValue(db)],
    );
    Future<void> bekle() async {
      for (var i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 150));
      }
    }

    await t.pumpWidget(
      UncontrolledProviderScope(
        container: kap,
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (c) => Column(
                children: [
                  const SeriKurtarmaKarti(),
                  TextButton(
                    onPressed: () => dondurmaPenceresi(c),
                    child: const Text('aç'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await bekle();
    expect(find.text('5 günlük çalışma serisi bozuldu'), findsOneWidget);
    expect(kap.read(serilerProvider).calisma, 0);
    await t.tap(find.text('1 hak kullan'));
    await bekle();
    expect(kap.read(serilerProvider).calisma, 5);
    expect(find.text('5 günlük çalışma serisi bozuldu'), findsNothing);
    await t.tap(find.text('aç'));
    await bekle();
    await t.tap(find.text('Geri al'));
    await bekle();
    expect(kap.read(serilerProvider).calisma, 0);
    expect(find.text('1 hak kullan'), findsOneWidget); // pencerede
    expect(find.text('5 günlük çalışma serisi bozuldu'), findsNothing);
    await t.pumpWidget(const SizedBox());
    kap.dispose();
    await db.close();
    await t.pump(const Duration(seconds: 1));
  });
}
