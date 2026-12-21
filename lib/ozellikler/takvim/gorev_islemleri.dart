import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/kurallar/aktarma.dart';
import '../../core/zaman.dart';
import '../../servisler/bildirim_servisi.dart';
import '../../veri/ortak.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/veritabani.dart';
import 'takvim_modeli.dart';

/// Bildirimler en çok bu kadar gün ilerisi için kurulur (Android'de bir
/// uygulamanın bekleyen alarm sayısı sınırlı). Uygulama açıldıkça yenilenir.
const bildirimUfkuGun = 21;

/// Tekrarlayan görevde değişikliğin kapsamı.
enum Kapsam { sadeceBu, buVeSonrakiler, tumu }

/// Bir tarih aralığındaki görevler (gün ve saate göre).
final aralikGorevleriProvider = StreamProvider.autoDispose
    .family<List<Gorev>, (String, String)>((ref, aralik) {
      final db = ref.watch(veritabaniProvider);
      return (db.select(db.gorevler)
            ..where(
              (t) =>
                  t.silindi.equals(false) &
                  t.tarih.isBetweenValues(aralik.$1, aralik.$2),
            )
            ..orderBy([
              (t) => OrderingTerm(expression: t.tarih),
              (t) =>
                  OrderingTerm(expression: t.saatDk, nulls: NullsOrder.first),
              (t) => OrderingTerm(expression: t.baslik),
            ]))
          .watch();
    });

/// Başlıkta arama (takvim araması).
Future<List<Gorev>> gorevAra(Veritabani db, String metin) {
  final m = metin.trim();
  if (m.isEmpty) return Future.value(const []);
  return (db.select(db.gorevler)
        ..where((t) => t.silindi.equals(false) & t.baslik.like('%$m%'))
        ..orderBy([(t) => OrderingTerm.desc(t.tarih)])
        ..limit(100))
      .get();
}

/// Görevin ilk (aktarılmadan önceki) tarihi.
String asilTarih(Gorev g) => g.ilkTarih ?? g.tarih;

/// Bir günün görevleri (saate göre).
final gunGorevleriProvider = StreamProvider.family<List<Gorev>, String>((
  ref,
  gun,
) {
  final db = ref.watch(veritabaniProvider);
  return (db.select(db.gorevler)
        ..where((t) => t.tarih.equals(gun) & t.silindi.equals(false))
        ..orderBy([
          (t) => OrderingTerm(expression: t.saatDk, nulls: NullsOrder.last),
          (t) => OrderingTerm(expression: t.baslik),
        ]))
      .watch();
});

/// Bir tarih aralığındaki görevlerin gün gün durumu: (toplam, yapılan).
final aralikDurumuProvider =
    StreamProvider.family<Map<String, (int, int)>, (String, String)>((
      ref,
      aralik,
    ) {
      final db = ref.watch(veritabaniProvider);
      return db
          .customSelect(
            'SELECT tarih, COUNT(*) AS toplam, SUM(yapildi) AS yapilan '
            'FROM gorevler WHERE silindi = 0 AND etkinlik = 0 '
            'AND tarih >= ? AND tarih <= ? '
            'GROUP BY tarih',
            variables: [Variable(aralik.$1), Variable(aralik.$2)],
            readsFrom: {db.gorevler},
          )
          .watch()
          .map(
            (s) => {
              for (final r in s)
                r.read<String>('tarih'): (
                  r.read<int>('toplam'),
                  r.read<int?>('yapilan') ?? 0,
                ),
            },
          );
    });

extension GorevIslemleri on Veritabani {
  Future<void> gorevKaydet(GorevlerCompanion g) async {
    final id = g.id.present ? g.id.value : yeniId();
    final satir = g.copyWith(
      id: Value(id),
      guncellendi: Value(simdi()),
      kirli: const Value(true),
    );
    await into(gorevler).insertOnConflictUpdate(satir);
    final kayit = await (select(
      gorevler,
    )..where((t) => t.id.equals(id))).getSingle();
    await gorevBildirimiKur(kayit);
  }

  Future<void> gorevYapildi(Gorev g, bool yapildi) async {
    await (update(gorevler)..where((t) => t.id.equals(g.id))).write(
      GorevlerCompanion(
        yapildi: Value(yapildi),
        guncellendi: Value(simdi()),
        kirli: const Value(true),
      ),
    );
    if (yapildi) await BildirimServisi.ornek.iptal(BildirimNo.gorev(g.id));
  }

  /// Görevi siler. Konu tekrarı görevi silinirse o tekrar atlanmış sayılır
  /// (yapıldı da işaretlenir), sıradaki tekrar planlanır.
  Future<void> gorevSil(Gorev g) async {
    await (update(gorevler)..where((t) => t.id.equals(g.id))).write(
      GorevlerCompanion(
        silindi: const Value(true),
        yapildi: g.konuTekrarId != null
            ? const Value(true)
            : const Value.absent(),
        guncellendi: Value(simdi()),
        kirli: const Value(true),
      ),
    );
    await BildirimServisi.ornek.iptal(BildirimNo.gorev(g.id));
  }

  /// Otomatik aktarma: geçmiş günlerde yapılmamış görevleri bugüne taşır.
  Future<int> gorevleriAktar(String bugun) async {
    final eski =
        await (select(gorevler)..where(
              (t) =>
                  t.silindi.equals(false) &
                  t.yapildi.equals(false) &
                  t.etkinlik.equals(false) &
                  t.tarih.isSmallerThanValue(bugun),
            ))
            .get();
    final liste = aktarilacaklar([
      for (final g in eski)
        AktarmaGirdisi(
          id: g.id,
          tarih: g.tarih,
          yapildi: g.yapildi,
          ilkTarih: g.ilkTarih,
        ),
    ], bugun);
    await transaction(() async {
      for (final a in liste) {
        await (update(gorevler)..where((t) => t.id.equals(a.id))).write(
          GorevlerCompanion(
            tarih: Value(a.yeniTarih),
            ilkTarih: Value(a.ilkTarih),
            guncellendi: Value(simdi()),
            kirli: const Value(true),
          ),
        );
      }
    });
    for (final a in liste) {
      final g = await (select(
        gorevler,
      )..where((t) => t.id.equals(a.id))).getSingle();
      await gorevBildirimiKur(g);
    }
    return liste.length;
  }

  /// Tekrarlayan görev oluşturur: kuralın düştüğü her güne bir görev.
  /// [atla] günlerine (tamamlanmış eski görevlerin günleri) görev eklenmez.
  Future<int> tekrarliKaydet({
    required GorevlerCompanion taslak,
    required String baslangic,
    required TekrarKurali kural,
    required String bitis,
    String? seriId,
    Set<String> atla = const {},
  }) async {
    final seri = seriId ?? yeniId();
    final gunler = kural
        .gunleri(baslangic, bitis)
        .where((g) => !atla.contains(g))
        .toList();
    final an = simdi();
    final satirlar = [
      for (final g in gunler)
        taslak.copyWith(
          id: Value(yeniId()),
          guncellendi: Value(an),
          tarih: Value(g),
          yapildi: const Value(false),
          ilkTarih: const Value(null),
          silindi: const Value(false),
          tekrar: Value(kural.metin),
          tekrarBitis: Value(bitis),
          seriId: Value(seri),
          kirli: const Value(true),
        ),
    ];
    await batch((b) => b.insertAllOnConflictUpdate(gorevler, satirlar));
    final ufuk = gunAnahtari(an.add(const Duration(days: bildirimUfkuGun)));
    final yakin =
        await (select(gorevler)..where(
              (t) =>
                  t.seriId.equals(seri) & t.tarih.isSmallerOrEqualValue(ufuk),
            ))
            .get();
    for (final g in yakin) {
      await gorevBildirimiKur(g);
    }
    return gunler.length;
  }

  /// Serinin görevleri (silinmemiş).
  Future<List<Gorev>> seriGorevleri(String seriId) => (select(
    gorevler,
  )..where((t) => t.seriId.equals(seriId) & t.silindi.equals(false))).get();

  Future<void> _topluSil(Iterable<Gorev> liste) async {
    final an = simdi();
    await batch((b) {
      for (final g in liste) {
        b.update(
          gorevler,
          GorevlerCompanion(
            silindi: const Value(true),
            guncellendi: Value(an),
            kirli: const Value(true),
          ),
          where: (t) => t.id.equals(g.id),
        );
      }
    });
    for (final g in liste) {
      await BildirimServisi.ornek.iptal(BildirimNo.gorev(g.id));
    }
  }

  /// Tekrarlayan görevi siler.
  Future<void> seridenSil(Gorev g, Kapsam k) async {
    if (g.seriId == null || k == Kapsam.sadeceBu) return gorevSil(g);
    final hepsi = await seriGorevleri(g.seriId!);
    final silinecek = k == Kapsam.tumu
        ? hepsi
        : hepsi.where((x) => asilTarih(x).compareTo(asilTarih(g)) >= 0);
    await _topluSil(silinecek.toList());
    if (k == Kapsam.buVeSonrakiler) {
      await _seriyiKes(hepsi, asilTarih(g));
    }
  }

  /// Seride [gun] ve sonrası kaldırıldığında kalanların bitişini düzeltir.
  Future<void> _seriyiKes(List<Gorev> hepsi, String gun) async {
    final kalan = hepsi.where((x) => asilTarih(x).compareTo(gun) < 0);
    final bitis = gunEkle(gun, -1);
    final an = simdi();
    await batch((b) {
      for (final x in kalan) {
        b.update(
          gorevler,
          GorevlerCompanion(
            tekrarBitis: Value(bitis),
            guncellendi: Value(an),
            kirli: const Value(true),
          ),
          where: (t) => t.id.equals(x.id),
        );
      }
    });
  }

  /// Görevi kaydeder; tekrar varsa seriyi kurar ya da yeniden kurar.
  ///
  /// [eski] düzenlenen görev (yoksa yeni görev). [yeni] formdaki değerler
  /// (tarih dahil). [kural] boşsa görev tekrarlamaz.
  Future<void> gorevVeSeriKaydet({
    Gorev? eski,
    required GorevlerCompanion yeni,
    TekrarKurali? kural,
    String? bitis,
    Kapsam kapsam = Kapsam.sadeceBu,
  }) async {
    final tarih = yeni.tarih.value;
    final eskiSeri = eski?.seriId;
    // Tekrarsız görev, tekrarsız kalıyor ya da sadece bu görev değişiyor.
    if ((eskiSeri == null && kural == null) ||
        (eskiSeri != null && kapsam == Kapsam.sadeceBu)) {
      await gorevKaydet(
        yeni.copyWith(
          id: Value(eski?.id ?? yeniId()),
          tekrar: Value(eskiSeri == null ? null : eski!.tekrar),
          tekrarBitis: Value(eskiSeri == null ? null : eski!.tekrarBitis),
          seriId: Value(eskiSeri),
        ),
      );
      return;
    }
    final taslak = yeni.copyWith(
      yapildi: const Value(false),
      ilkTarih: const Value(null),
    );
    // Tekrarsız görev tekrarlayana dönüşüyor.
    if (eskiSeri == null) {
      if (eski != null) await gorevSil(eski);
      await tekrarliKaydet(
        taslak: taslak,
        baslangic: tarih,
        kural: kural!,
        bitis: bitis ?? varsayilanBitis(tarih),
      );
      return;
    }
    // Seride "bu ve sonrakiler" ya da "tümü".
    final hepsi = await seriGorevleri(eskiSeri);
    final esik = kapsam == Kapsam.tumu ? null : asilTarih(eski!);
    final etkilenen = hepsi
        .where((x) => esik == null || asilTarih(x).compareTo(esik) >= 0)
        .toList();
    final tamamlanan = etkilenen.where((x) => x.yapildi).toList();
    await _topluSil(etkilenen.where((x) => !x.yapildi));
    var baslangic = tarih;
    if (kapsam == Kapsam.tumu && hepsi.isNotEmpty) {
      final ilk = hepsi
          .map(asilTarih)
          .reduce((a, b) => a.compareTo(b) < 0 ? a : b);
      baslangic = gunEkle(ilk, gunFarki(asilTarih(eski!), tarih));
    } else {
      await _seriyiKes(hepsi, esik!);
    }
    if (kural == null) {
      await gorevKaydet(
        taslak.copyWith(
          id: Value(yeniId()),
          tekrar: const Value(null),
          tekrarBitis: const Value(null),
          seriId: const Value(null),
        ),
      );
      return;
    }
    await tekrarliKaydet(
      taslak: taslak,
      baslangic: baslangic,
      kural: kural,
      bitis: bitis ?? eski!.tekrarBitis ?? varsayilanBitis(baslangic),
      seriId: kapsam == Kapsam.tumu ? eskiSeri : null,
      atla: {for (final x in tamamlanan) asilTarih(x)},
    );
  }

  /// Sürükleyerek taşıma ya da uzatma: sadece bu görev değişir.
  Future<void> gorevZamaniniDegistir(
    Gorev g, {
    required String tarih,
    required int saatDk,
    required int? sureDk,
  }) async {
    await (update(gorevler)..where((t) => t.id.equals(g.id))).write(
      GorevlerCompanion(
        tarih: Value(tarih),
        saatDk: Value(saatDk),
        sureDk: Value(sureDk),
        guncellendi: Value(simdi()),
        kirli: const Value(true),
      ),
    );
    final yeni = await (select(
      gorevler,
    )..where((t) => t.id.equals(g.id))).getSingle();
    await gorevBildirimiKur(yeni);
  }

  /// Önümüzdeki günlerin bildirimlerini yeniden kurar (uygulama açılınca).
  Future<void> bildirimleriYenile(String bugun) async {
    final son = gunEkle(bugun, bildirimUfkuGun);
    final liste =
        await (select(gorevler)..where(
              (t) =>
                  t.silindi.equals(false) &
                  t.yapildi.equals(false) &
                  t.saatDk.isNotNull() &
                  (t.hatirlatici.equals(true) | t.alarm.equals(true)) &
                  t.tarih.isBetweenValues(bugun, son),
            ))
            .get();
    for (final g in liste) {
      await gorevBildirimiKur(g);
    }
  }

  /// Şablonu seçilen günlere görev olarak ekler.
  Future<int> sablonuUygula(Sablon s, String baslangic, String bitis) async {
    final gorevlerListesi = (jsonDecode(s.gorevler) as List).cast<Map>();
    final gunler = s.gunler
        .split(',')
        .where((e) => e.isNotEmpty)
        .map(int.parse)
        .toSet();
    var sayi = 0;
    for (
      var gun = baslangic;
      gun.compareTo(bitis) <= 0;
      gun = gunEkle(gun, 1)
    ) {
      final hg = haftaGunu(gun);
      for (final m in gorevlerListesi) {
        final ozelGun = m['gun'] as int?;
        final uygun = s.tur == 'haftalik' ? ozelGun == hg : gunler.contains(hg);
        if (!uygun) continue;
        await gorevKaydet(
          GorevlerCompanion.insert(
            id: yeniId(),
            guncellendi: simdi(),
            baslik: m['baslik'] as String,
            ders: Value(m['ders'] as String?),
            tarih: gun,
            saatDk: Value(m['saatDk'] as int?),
            sureDk: Value(m['sureDk'] as int?),
            sablonId: Value(s.id),
          ),
        );
        sayi++;
      }
    }
    return sayi;
  }
}

/// Görevin hatırlatıcı / alarm bildirimini (yeniden) kurar.
Future<void> gorevBildirimiKur(Gorev g) async {
  final b = BildirimServisi.ornek;
  final no = BildirimNo.gorev(g.id);
  await b.iptal(no);
  if (g.silindi || g.yapildi || g.saatDk == null) return;
  if (!g.hatirlatici && !g.alarm) return;
  final an = hatirlatmaAni(g);
  if (an.isAfter(DateTime.now().add(const Duration(days: bildirimUfkuGun)))) {
    return;
  }
  await b.zamanla(
    no: no,
    baslik: g.alarm ? 'Alarm: ${g.baslik}' : g.baslik,
    govde: [
      saatAraligi(g.saatDk!, g.sureDk),
      if (g.ders != null) g.ders!,
      if ((g.hatirlatmaDk ?? 0) > 0) hatirlatmaYaz(g.hatirlatmaDk!),
    ].join(' · '),
    an: an,
    kanal: g.alarm ? BildirimKanali.alarm : BildirimKanali.hatirlatici,
  );
}

/// Bildirimin çalacağı an: görev saati eksi "kaç dakika önce".
DateTime hatirlatmaAni(Gorev g) => gunVeDakika(
  g.tarih,
  g.saatDk!,
).subtract(Duration(minutes: g.hatirlatmaDk ?? 0));
