import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kizilelma/core/kurallar/konu_tekrari.dart';
import 'package:kizilelma/ozellikler/konu_tekrari/tekrar_islemleri.dart';
import 'package:kizilelma/ozellikler/takvim/gorev_islemleri.dart';
import 'package:kizilelma/veri/saglayicilar.dart';
import 'package:kizilelma/veri/veritabani.dart';

Veritabani bellekDb() => Veritabani(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

/// Bir tekrarın görevleri (silinenler dahil), adıma göre.
Future<Map<int, Gorev>> gorevleri(Veritabani db, String id) async {
  final l = await (db.select(
    db.gorevler,
  )..where((t) => t.konuTekrarId.equals(id))).get();
  return {for (final g in l) g.tekrarAdimi!: g};
}

void main() {
  group('Kurallar', () {
    test('Plan düzenlenir: sıralı, tekil, sınırlı', () {
      final p = planDuzenle([
        const TekrarAdimi(7, ' 25 soru '),
        const TekrarAdimi(1, 'özet'),
        const TekrarAdimi(7, 'tekrar'),
        const TekrarAdimi(0, 'sıfır'),
        const TekrarAdimi(900, 'uzak'),
      ]);
      expect(p.map((a) => a.gun), [1, 7, 365]);
      expect(p[1].is_, '25 soru');
      expect(
        planDuzenle([for (var i = 1; i <= 20; i++) TekrarAdimi(i, '')]).length,
        tekrarEnCokAdim,
      );
    });

    test('Plan JSON: yazılıp okunur, bozuksa varsayılan', () {
      const p = [TekrarAdimi(2, 'a'), TekrarAdimi(5, 'b')];
      expect(planOku(planYaz(p)), p);
      expect(planOku('bozuk'), varsayilanTekrarPlani);
      expect(planOku('[]'), varsayilanTekrarPlani);
      expect(planOku(null), varsayilanTekrarPlani);
    });

    const plan = [
      TekrarAdimi(1, 'a'),
      TekrarAdimi(3, 'b'),
      TekrarAdimi(7, 'c'),
    ];

    test('İlk adım çalışma gününden sayılır', () {
      final d = tekrarDurumu(
        calismaGunu: '2026-12-18',
        plan: plan,
        gorevler: const {},
        bugun: '2026-12-18',
      );
      expect(d.siradaki, 0);
      expect(d.olusturulacak, (0, '2026-12-19', null));
    });

    test('Geç yapılan adım sonrakileri ileri kaydırır', () {
      // 1. tekrar 19 yerine 21'de yapıldı: 2. tekrar 21 + (3 - 1) = 23.
      final d = tekrarDurumu(
        calismaGunu: '2026-12-18',
        plan: plan,
        gorevler: const {
          0: TekrarGorevi(adim: 0, tarih: '2026-12-21', yapildi: true),
        },
        bugun: '2026-12-21',
      );
      expect(d.yapilan, 1);
      expect(d.olusturulacak, (1, '2026-12-23', null));
    });

    test('Planlanan gün geçmişte kaldıysa görev bugüne yazılır', () {
      final d = tekrarDurumu(
        calismaGunu: '2026-12-01',
        plan: plan,
        gorevler: const {},
        bugun: '2026-12-10',
      );
      expect(d.olusturulacak, (0, '2026-12-10', '2026-12-02'));
    });

    test('Bekleyen görev varsa yenisi yazılmaz, sonrakiler silinir', () {
      final d = tekrarDurumu(
        calismaGunu: '2026-12-18',
        plan: plan,
        gorevler: const {
          0: TekrarGorevi(adim: 0, tarih: '2026-12-19', yapildi: false),
          1: TekrarGorevi(adim: 1, tarih: '2026-12-21', yapildi: false),
        },
        bugun: '2026-12-19',
      );
      expect(d.siradaki, 0);
      expect(d.olusturulacak, isNull);
      expect(d.silinecek, [1]);
    });

    test('Hepsi yapılınca bitti; atlanan adım geçilmiş sayılır', () {
      final d = tekrarDurumu(
        calismaGunu: '2026-12-01',
        plan: plan,
        gorevler: const {
          0: TekrarGorevi(adim: 0, tarih: '2026-12-02', yapildi: true),
          1: TekrarGorevi(
            adim: 1,
            tarih: '2026-12-04',
            yapildi: true,
            silindi: true,
          ),
          2: TekrarGorevi(adim: 2, tarih: '2026-12-08', yapildi: true),
        },
        bugun: '2026-12-20',
      );
      expect(d.bitti, isTrue);
      expect(d.olusturulacak, isNull);
    });

    test('Sadece silinmiş (yapılmamış) görev yokmuş gibi sayılır', () {
      final d = tekrarDurumu(
        calismaGunu: '2026-12-18',
        plan: plan,
        gorevler: const {
          0: TekrarGorevi(
            adim: 0,
            tarih: '2026-12-19',
            yapildi: false,
            silindi: true,
          ),
        },
        bugun: '2026-12-18',
      );
      expect(d.olusturulacak, (0, '2026-12-19', null));
    });

    test('Tekrardan çıkarılınca bekleyen görev silinir', () {
      final d = tekrarDurumu(
        calismaGunu: '2026-12-18',
        plan: plan,
        gorevler: const {
          0: TekrarGorevi(adim: 0, tarih: '2026-12-19', yapildi: true),
          1: TekrarGorevi(adim: 1, tarih: '2026-12-21', yapildi: false),
        },
        bugun: '2026-12-20',
        aktif: false,
      );
      expect(d.silinecek, [1]);
      expect(d.olusturulacak, isNull);
    });
  });

  group('Görevler', () {
    late Veritabani db;
    setUp(() => db = bellekDb());
    tearDown(() => db.close());

    Future<String> ekle({String gun = '2026-12-18'}) async {
      await db.ayarYaz(
        AyarAnahtari.konuTekrarPlani,
        planYaz(const [
          TekrarAdimi(1, 'Özeti oku'),
          TekrarAdimi(3, '15 soru çöz'),
        ]),
      );
      return db.konuTekrarEkle(
        alan: 'AYT',
        ders: 'Matematik',
        konu: 'Türev',
        bugun: gun,
      );
    }

    test('Eklenince ilk tekrarın görevi yazılır', () async {
      final id = await ekle();
      final g = await gorevleri(db, id);
      expect(g.keys, [0]);
      expect(g[0]!.id, tekrarGorevId(id, 0));
      expect(g[0]!.tarih, '2026-12-19');
      expect(g[0]!.baslik, 'Türev · 1. tekrar');
      expect(g[0]!.notMetni, 'Özeti oku');
      expect(g[0]!.ders, 'Matematik');
      expect(g[0]!.sureDk, 30);
      // Aynı konu ikinci kez eklenmez.
      expect(await ekle(), id);
    });

    test('Uzlaştırma tekrar çalışınca bir şey değişmez', () async {
      final id = await ekle();
      final once = await gorevleri(db, id);
      await db.tekrarlariUzlastir(bugun: '2026-12-18');
      await db.tekrarlariUzlastir(bugun: '2026-12-18');
      final sonra = await gorevleri(db, id);
      expect(sonra.length, 1);
      expect(sonra[0]!.guncellendi, once[0]!.guncellendi);
    });

    test('İşaretlenince sıradaki yazılır; geri alınca silinir', () async {
      final id = await ekle();
      var g = await gorevleri(db, id);
      // 1. tekrar iki gün geç (21'inde) yapıldı.
      await db.gorevleriAktar('2026-12-21');
      g = await gorevleri(db, id);
      expect(g[0]!.tarih, '2026-12-21');
      expect(g[0]!.ilkTarih, '2026-12-19');
      await db.gorevYapildi(g[0]!, true);
      await db.tekrarlariUzlastir(bugun: '2026-12-21');
      g = await gorevleri(db, id);
      expect(g[1]!.tarih, '2026-12-23');
      expect(g[1]!.notMetni, '15 soru çöz');
      // İşaret geri alındı: 2. tekrar silinir.
      await db.gorevYapildi(g[0]!, false);
      await db.tekrarlariUzlastir(bugun: '2026-12-21');
      g = await gorevleri(db, id);
      expect(g[1]!.silindi, isTrue);
      // Yeniden işaretlenince aynı kimlikle geri gelir.
      await db.gorevYapildi(g[0]!, true);
      await db.tekrarlariUzlastir(bugun: '2026-12-21');
      g = await gorevleri(db, id);
      expect(g[1]!.silindi, isFalse);
      expect(g[1]!.yapildi, isFalse);
    });

    test('Görev silinirse tekrar atlanır, sıradaki planlanır', () async {
      final id = await ekle();
      var g = await gorevleri(db, id);
      await db.gorevSil(g[0]!);
      await db.tekrarlariUzlastir(bugun: '2026-12-19');
      g = await gorevleri(db, id);
      expect(g[0]!.silindi && g[0]!.yapildi, isTrue);
      expect(g[1]!.tarih, '2026-12-21');
    });

    test('Plan değişince bekleyen görev yeni güne ve işe geçer', () async {
      final id = await ekle();
      await db.konuTekrarGuncelle(
        id,
        plan: const [TekrarAdimi(2, 'Formülleri yaz'), TekrarAdimi(5, '')],
        saatDk: const Value(17 * 60),
        bugun: '2026-12-18',
      );
      final g = await gorevleri(db, id);
      expect(g[0]!.tarih, '2026-12-20');
      expect(g[0]!.notMetni, 'Formülleri yaz');
      expect(g[0]!.saatDk, 17 * 60);
    });

    test('Tekrardan çıkarılınca bekleyen görev silinir', () async {
      final id = await ekle();
      await db.konuTekrarSil(id, bugun: '2026-12-18');
      final g = await gorevleri(db, id);
      expect(g[0]!.silindi, isTrue);
      expect(g[0]!.yapildi, isFalse);
    });

    test('Aynı konu iki telefonda eklendiyse biri kalır', () async {
      await db.ayarYaz(
        AyarAnahtari.konuTekrarPlani,
        planYaz(const [TekrarAdimi(1, '')]),
      );
      for (final id in ['b-ikinci', 'a-ilk']) {
        await db
            .into(db.konuTekrarlari)
            .insert(
              KonuTekrarlariCompanion.insert(
                id: id,
                guncellendi: DateTime.utc(2026),
                alan: 'TYT',
                ders: 'Fizik',
                konu: 'Optik',
                calismaGunu: '2026-12-18',
                plan: planYaz(const [TekrarAdimi(1, '')]),
              ),
            );
      }
      await db.tekrarlariUzlastir(bugun: '2026-12-18');
      final kalan = await (db.select(
        db.konuTekrarlari,
      )..where((t) => t.silindi.equals(false))).get();
      expect(kalan.map((t) => t.id), ['a-ilk']);
      expect((await gorevleri(db, 'a-ilk')).length, 1);
      expect(await gorevleri(db, 'b-ikinci'), isEmpty);
    });
  });
}
