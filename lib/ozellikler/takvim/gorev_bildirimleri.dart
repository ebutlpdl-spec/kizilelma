import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/zaman.dart';
import '../../servisler/bildirim_servisi.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/uzak_depo.dart';
import '../../veri/veritabani.dart';
import 'takvim_modeli.dart';

/// Görev bildirimlerinin tek kaynağı takvimin kendisidir. Görevler değişince
/// (bu telefonda ya da senkronla) hem telefonda kurulu bildirimler hem de
/// sunucudaki bekleyen bildirimler güncel listeyle eşitlenir; silinen, yapılan
/// ya da taşınan görevin eski bildirimi kalmaz.

/// Bildirimler en çok bu kadar gün ilerisi için kurulur (Android'de bir
/// uygulamanın bekleyen alarm sayısı sınırlı). Uygulama açıldıkça yenilenir.
const bildirimUfkuGun = 21;

DateTime hatirlatmaAni(Gorev g) => gunVeDakika(
  g.tarih,
  g.saatDk!,
).subtract(Duration(minutes: g.hatirlatmaDk ?? 0));

/// Görevin kurulacak bildirimi; gerekmiyorsa (silindi, yapıldı, saatsiz,
/// hatırlatması yok, zamanı geçti ya da çok ileride) boş.
GorevBildirimi? gorevBildirimi(Gorev g, DateTime an) {
  if (g.silindi || g.yapildi || g.saatDk == null) return null;
  if (!g.hatirlatici && !g.alarm) return null;
  final zaman = hatirlatmaAni(g);
  if (!zaman.isAfter(an) ||
      zaman.isAfter(an.add(const Duration(days: bildirimUfkuGun)))) {
    return null;
  }
  return GorevBildirimi(
    gorevId: g.id,
    an: zaman,
    alarm: g.alarm,
    baslik: g.alarm ? 'Alarm: ${g.baslik}' : g.baslik,
    govde: [
      saatAraligi(g.saatDk!, g.sureDk),
      if (g.ders != null) g.ders!,
      if ((g.hatirlatmaDk ?? 0) > 0) hatirlatmaYaz(g.hatirlatmaDk!),
    ].join(' · '),
  );
}

extension GorevBildirimSorgulari on Veritabani {
  /// Bildirimi olabilecek görevler (bugün ve sonrası).
  SimpleSelectStatement<$GorevlerTable, Gorev> _bildirimliler(String bugun) =>
      select(gorevler)..where(
        (t) =>
            t.silindi.equals(false) &
            t.yapildi.equals(false) &
            t.saatDk.isNotNull() &
            (t.hatirlatici.equals(true) | t.alarm.equals(true)) &
            t.tarih.isBetweenValues(bugun, gunEkle(bugun, bildirimUfkuGun + 2)),
      );

  /// Şu an kurulu olması gereken bildirimler, zamana göre.
  Future<List<GorevBildirimi>> gorevBildirimleri(DateTime an) async => [
    for (final g in await _bildirimliler(gunAnahtari(an)).get())
      ?gorevBildirimi(g, an),
  ]..sort((a, b) => a.an.compareTo(b.an));

  /// Telefondaki bildirimleri takvimle eşitler. Uygulama açılınca [hepsi]
  /// yeniden kurulur (ör. kesin alarm izni sonradan verilmiş olabilir).
  Future<void> bildirimleriYenile(String bugun, {bool hepsi = true}) async =>
      BildirimServisi.ornek.gorevleriEsitle(
        await gorevBildirimleri(DateTime.now()),
        hepsi: hepsi,
      );
}

/// Bildirimi olan görevler değişince haber verir.
final bildirimliGorevlerProvider = StreamProvider<List<Gorev>>(
  (ref) => ref
      .watch(veritabaniProvider)
      ._bildirimliler(ref.watch(bugunProvider))
      .watch(),
);

/// Sunucudaki bekleyen görev bildirimlerini takvimle eşitler. iPhone'da
/// uygulama kapalıyken gelen bildirimler sunucudaki bu listeden gönderilir.
class UzakGorevBildirimleri {
  String? _sonGonderilen;
  final _iptalEdilen = <String>{};

  /// Sadece bu cihaz sunucudaki son görevleri aldıktan sonra çağrılmalı;
  /// yoksa eski liste gönderilir.
  Future<void> gonder(
    Veritabani db,
    UzakDepo depo, {
    required bool pushAcik,
    DateTime? an,
  }) async {
    final simdi = an ?? DateTime.now();
    final liste = await db.gorevBildirimleri(simdi);
    final satirlar = [
      for (final b in liste)
        {
          'anahtar': b.anahtar,
          'zaman': b.an.toUtc().toIso8601String(),
          'baslik': b.baslik,
          'govde': b.govde,
        },
    ];
    final metin = '$pushAcik${jsonEncode(satirlar)}';
    if (metin == _sonGonderilen) return;
    if (!await depo.bildirimEsitle(satirlar)) {
      await _eskiSunucu(db, depo, liste, simdi, pushAcik);
    }
    _sonGonderilen = metin;
  }

  /// Şeması henüz güncellenmemiş sunucu: bildirimler tek tek kurulur, son
  /// haftalarda silinen ya da yapılan görevlerinki tek tek silinir.
  Future<void> _eskiSunucu(
    Veritabani db,
    UzakDepo depo,
    List<GorevBildirimi> liste,
    DateTime an,
    bool pushAcik,
  ) async {
    // Eski sürümlerin kullandığı anahtar.
    String anahtar(String id) =>
        'n${1000 + (id.hashCode & 0x3fffffff) % 1000000}';
    final kalan = {for (final b in liste) anahtar(b.gorevId)};
    final bugun = gunAnahtari(an);
    final eski =
        await (db.select(db.gorevler)
              ..where(
                (t) =>
                    t.guncellendi.isBiggerThanValue(
                      an.toUtc().subtract(
                        const Duration(days: bildirimUfkuGun),
                      ),
                    ) &
                    t.tarih.isBetweenValues(
                      bugun,
                      gunEkle(bugun, bildirimUfkuGun + 2),
                    ),
              )
              ..limit(300))
            .get();
    for (final g in eski) {
      final a = anahtar(g.id);
      if (kalan.contains(a) || !_iptalEdilen.add(a)) continue;
      await depo.bildirimIptal(a);
    }
    if (!pushAcik) return;
    for (final b in liste) {
      final a = anahtar(b.gorevId);
      _iptalEdilen.remove(a);
      await depo.bildirimPlanla(a, b.an, b.baslik, b.govde);
    }
  }
}
