import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/kurallar/aktarma.dart';
import '../../core/zaman.dart';
import '../../servisler/bildirim_servisi.dart';
import '../../veri/ortak.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/veritabani.dart';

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
            'FROM gorevler WHERE silindi = 0 AND tarih >= ? AND tarih <= ? '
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

  Future<void> gorevSil(Gorev g) async {
    await (update(gorevler)..where((t) => t.id.equals(g.id))).write(
      GorevlerCompanion(
        silindi: const Value(true),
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
  final an = gunVeDakika(g.tarih, g.saatDk!);
  await b.zamanla(
    no: no,
    baslik: g.alarm ? 'Alarm: ${g.baslik}' : g.baslik,
    govde: [
      if (g.ders != null) g.ders!,
      if (g.sureDk != null) '${g.sureDk} dakika',
    ].join(' · '),
    an: an,
    kanal: g.alarm ? BildirimKanali.alarm : BildirimKanali.hatirlatici,
  );
}
