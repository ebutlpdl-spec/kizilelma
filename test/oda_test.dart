import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kizilelma/ozellikler/oda/oda_islemleri.dart';
import 'package:kizilelma/servisler/odak_servisi.dart';
import 'package:kizilelma/uygulama.dart';
import 'package:kizilelma/veri/hesap.dart';
import 'package:kizilelma/veri/saglayicilar.dart';
import 'package:kizilelma/veri/veritabani.dart';
import 'package:material_ui/material_ui.dart';

/// Bellekte sahte oda sunucusu.
class SahteOdaDeposu implements OdaDeposu {
  @override
  String get kullaniciId => 'ben';
  final odalar = <Oda>[];
  final uyeler = <OdaUyesi>[];
  final seanslar = <OrtakSeans>[];
  var dinleyenSayisi = 0;

  @override
  Future<List<Oda>> odalarim() async => [...odalar];
  @override
  Future<Oda> kur(String ad) async {
    final o = Oda(
      id: 'o${odalar.length + 1}',
      ad: ad,
      kod: 'ABC234',
      uyeSayisi: 1,
    );
    odalar.add(o);
    return o;
  }

  @override
  Future<String> katil(String kod) async => odalar.first.id;
  @override
  Future<void> ayril(String odaId) async =>
      odalar.removeWhere((o) => o.id == odaId);
  @override
  Future<List<OdaUyesi>> tablo(String odaId) async => [...uyeler];
  @override
  Future<List<OrtakSeans>> ortakSeanslar(String odaId) async => [...seanslar];
  @override
  Future<String> ortakSeansBaslat(
    String odaId,
    int sureDk,
    String? ders,
  ) async => 's-yeni';
  @override
  void Function() dinle(String odaId, void Function() degisti) {
    dinleyenSayisi++;
    return () => dinleyenSayisi--;
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('Oda kuralları', () {
    test('Sıralama haftalık ölçülen süreye göre, eşitlikte aynı sıra', () {
      final l = siralaUyeler(const [
        OdaUyesi(id: 'a', ad: 'Ali', haftaDk: 300, bugunDk: 10),
        OdaUyesi(id: 'b', ad: 'Elif', haftaDk: 500),
        OdaUyesi(id: 'c', ad: 'Can', haftaDk: 300, bugunDk: 40),
        OdaUyesi(id: 'd', ad: 'Deniz', haftaDk: 0),
      ]);
      expect(l.map((u) => u.ad), ['Elif', 'Can', 'Ali', 'Deniz']);
      expect(siraNumaralari(l), [1, 2, 2, 4]);
    });

    test('Çalışıyor metni', () {
      expect(calisiyorMetni('Kimya', 38), 'Kimya çalışıyor · 38 dk');
      expect(calisiyorMetni('-', 5), 'Çalışıyor · 5 dk');
    });

    test('Davet kodu düzeltme', () {
      expect(kodDuzelt(' abc 2xi '), 'ABC2XI');
      expect(kodGecerli(kodDuzelt('ab c23 4')), isTrue);
      expect(kodGecerli('ABC12'), isFalse);
      expect(kodGecerli('ABC12!'), isFalse);
    });

    test('Birlikte seansın kalan süresi', () {
      final s = OrtakSeans(
        id: 's',
        odaId: 'o',
        baslatan: 'x',
        baslatanAd: 'Elif',
        sureDk: 50,
        baslangic: DateTime.utc(2026, 12, 19, 10),
        bitis: DateTime.utc(2026, 12, 19, 10, 50),
      );
      expect(s.kalanDk(DateTime.utc(2026, 12, 19, 10, 20, 30)), 30);
      expect(s.kalanDk(DateTime.utc(2026, 12, 19, 11)), 0);
      expect(s.suren(DateTime.utc(2026, 12, 19, 11)), isFalse);
    });

    test('Sunucu satırı okunurken gizli alanlar boş kalır', () {
      final u = OdaUyesi.json({
        'user_id': 'u',
        'ad': 'Can',
        'ben': false,
        'bugun_dk': 40,
        'hafta_dk': 300,
        'calisma_serisi': 4,
        'uyku_serisi': 2,
        'hedefe_ulasti': false,
        'calisiyor_ders': null,
        'calisiyor_dk': null,
        'ortak_seans_id': null,
        'cikis_sayisi': null,
        'son_deneme_net': null,
      });
      expect(u.calisiyor, isFalse);
      expect(u.cikisSayisi, isNull);
      expect(u.sonDenemeNet, isNull);
    });
  });

  testWidgets('Oda ekranı: tablo, birlikte seansa katılma, gizlilik notu', (
    t,
  ) async {
    final db = Veritabani(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    await t.binding.setSurfaceSize(const Size(360, 740));
    supabaseHazir = true;
    addTearDown(() => supabaseHazir = false);
    final depo = SahteOdaDeposu()
      ..odalar.add(const Oda(id: 'o1', ad: '12-A', kod: 'KZL7QX', uyeSayisi: 3))
      ..uyeler.addAll(const [
        OdaUyesi(
          id: 'ben',
          ad: 'Ece',
          ben: true,
          bugunDk: 30,
          haftaDk: 200,
          calismaSerisi: 3,
        ),
        OdaUyesi(
          id: 'e',
          ad: 'Elif',
          bugunDk: 130,
          haftaDk: 610,
          calismaSerisi: 12,
          uykuSerisi: 5,
          hedefeUlasti: true,
          calisiyorDers: 'Fizik',
          calisiyorDk: 18,
          cikisSayisi: 1,
        ),
        OdaUyesi(id: 'c', ad: 'Can', haftaDk: 0, sonDenemeNet: 72.5),
      ]);
    final simdi = DateTime.now();
    depo.seanslar.add(
      OrtakSeans(
        id: 's1',
        odaId: 'o1',
        baslatan: 'e',
        baslatanAd: 'Elif',
        ders: 'Fizik',
        sureDk: 50,
        baslangic: simdi.subtract(const Duration(minutes: 10)),
        bitis: simdi.add(const Duration(minutes: 40)),
      ),
    );
    final kap = ProviderContainer(
      overrides: [
        veritabaniProvider.overrideWithValue(db),
        odaDeposuProvider.overrideWithValue(depo),
      ],
    );
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: kap,
        child: const KizilelmaUygulamasi(),
      ),
    );
    await t.pump(const Duration(milliseconds: 800));
    kap.read(yonlendiriciProvider).go('/oda');
    for (var i = 0; i < 5; i++) {
      await t.pump(const Duration(milliseconds: 300));
    }
    expect(t.takeException(), isNull);
    expect(find.text('KZL7QX'), findsOneWidget);
    expect(find.text('3 / 20 kişi'), findsOneWidget);
    expect(find.text('Elif birlikte seans başlattı · 50 dk'), findsOneWidget);
    expect(find.text('Fizik çalışıyor · 18 dk'), findsOneWidget);
    expect(find.text('Ece (sen)'), findsOneWidget);
    // Sıralama: Elif (610) önce, sonra Ece (200)
    expect(
      t.getTopLeft(find.text('Elif')).dy,
      lessThan(t.getTopLeft(find.text('Ece (sen)')).dy),
    );
    // Oda ekranı açıkken canlı dinleme var
    expect(depo.dinleyenSayisi, 1);

    await t.scrollUntilVisible(
      find.textContaining('Sıralamada odak modunda'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text(
        'Sıralamada odak modunda ölçülen ve elle eklenen süre sayılır. Soru sayıları ve netler gizli.',
      ),
      findsOneWidget,
    );
    expect(find.text('Son deneme 72,50 net'), findsOneWidget);
    await t.drag(find.byType(Scrollable).first, const Offset(0, 3000));
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 300));
    }

    // Katıl: odak seansı ortak seansın bitişine göre başlar
    await t.tap(find.text('Katıl'));
    for (var i = 0; i < 5; i++) {
      await t.pump(const Duration(milliseconds: 300));
    }
    final odak = kap.read(odakProvider);
    expect(odak.ortakSeansId, 's1');
    final fark = odak.hesap!
        .bitis()
        .difference(depo.seanslar.first.bitis)
        .inSeconds
        .abs();
    expect(fark, lessThanOrEqualTo(2));

    // Başka sekmeye geçince canlı dinleme kapanır
    kap.read(yonlendiriciProvider).go('/ana');
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 300));
    }
    expect(depo.dinleyenSayisi, 0);

    // Seansı kapat (veritabanı işleri gerçek zamanda çalışsın diye runAsync).
    await t.runAsync(() => kap.read(odakProvider.notifier).bitir());
    await t.pump(const Duration(milliseconds: 300));
    await t.pumpWidget(const SizedBox());
    kap.dispose();
    await db.close();
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('Odası olmayan kişi oda kurabilir', (t) async {
    final db = Veritabani(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    await t.binding.setSurfaceSize(const Size(360, 740));
    supabaseHazir = true;
    addTearDown(() => supabaseHazir = false);
    final depo = SahteOdaDeposu();
    final kap = ProviderContainer(
      overrides: [
        veritabaniProvider.overrideWithValue(db),
        odaDeposuProvider.overrideWithValue(depo),
      ],
    );
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: kap,
        child: const KizilelmaUygulamasi(),
      ),
    );
    await t.pump(const Duration(milliseconds: 800));
    kap.read(yonlendiriciProvider).go('/oda');
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 300));
    }
    expect(find.text('Henüz bir odada değilsin'), findsOneWidget);
    await t.tap(find.text('Oda kur'));
    await t.pump(const Duration(milliseconds: 400));
    await t.enterText(find.byType(TextField), 'Sayısal grup');
    await t.tap(find.text('Kur'));
    for (var i = 0; i < 5; i++) {
      await t.pump(const Duration(milliseconds: 300));
    }
    expect(depo.odalar.single.ad, 'Sayısal grup');
    expect(find.text('ABC234'), findsOneWidget);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    kap.dispose();
    await db.close();
    await t.pump(const Duration(seconds: 1));
  });
}
