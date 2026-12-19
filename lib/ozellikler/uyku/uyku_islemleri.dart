import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../core/bicim.dart';
import '../../core/kurallar/uyku.dart';
import '../../core/zaman.dart';
import '../../servisler/bildirim_servisi.dart';
import '../../veri/ortak.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/veritabani.dart';

/// Açık (kalkış girilmemiş) son uyku kaydı; 18 saatten eskiyse yok sayılır.
Future<UykuKaydi?> acikUykuKaydi(Veritabani db) async {
  final s =
      await (db.select(db.uykuKayitlari)
            ..where((t) => t.silindi.equals(false) & t.kalkis.isNull())
            ..orderBy([(t) => OrderingTerm.desc(t.yatis)])
            ..limit(1))
          .getSingleOrNull();
  if (s == null) return null;
  if (DateTime.now().difference(s.yatis).inHours > 18) return null;
  return s;
}

/// "Yatıyorum": yatış saatini kaydeder, istenirse sabah alarmını kurar.
Future<void> yatiyorum(Veritabani db) async {
  final simdiAn = simdi();
  final acik = await acikUykuKaydi(db);
  if (acik != null) {
    await (db.update(
      db.uykuKayitlari,
    )..where((t) => t.id.equals(acik.id))).write(
      UykuKayitlariCompanion(
        yatis: Value(simdiAn),
        guncellendi: Value(simdiAn),
        kirli: const Value(true),
      ),
    );
  } else {
    await db
        .into(db.uykuKayitlari)
        .insert(
          UykuKayitlariCompanion.insert(
            id: yeniId(),
            guncellendi: simdiAn,
            yatis: simdiAn,
          ),
        );
  }
  final alarm = await db.ayarOku(AyarAnahtari.sabahAlarmi) == '1';
  if (alarm && !kIsWeb) await sabahAlarmiKur(db);
}

/// "Kalktım": açık kaydın kalkış saatini yazar. Kayıt yoksa false döner.
Future<bool> kalktimKaydet(Veritabani db) async {
  await BildirimServisi.ornek.iptal(BildirimNo.sabahAlarmi);
  final acik = await acikUykuKaydi(db);
  if (acik == null) return false;
  final an = simdi();
  await (db.update(db.uykuKayitlari)..where((t) => t.id.equals(acik.id))).write(
    UykuKayitlariCompanion(
      kalkis: Value(an),
      gece: Value(geceAnahtari(an)),
      guncellendi: Value(an),
      kirli: const Value(true),
    ),
  );
  return true;
}

/// Hedef kalkış saatinde alarm. Alarm "Kalktım" ile kapatılınca kalkış saati
/// otomatik kaydedilir (Android).
Future<void> sabahAlarmiKur(Veritabani db) async {
  final kalkisDk =
      int.tryParse(await db.ayarOku(AyarAnahtari.uykuKalkisDk) ?? '') ?? 390;
  final simdiAn = DateTime.now();
  var gun = gunAnahtari(simdiAn);
  var an = gunVeDakika(gun, kalkisDk);
  if (!an.isAfter(simdiAn)) {
    gun = gunEkle(gun, 1);
    an = gunVeDakika(gun, kalkisDk);
  }
  await BildirimServisi.ornek.zamanla(
    no: BildirimNo.sabahAlarmi,
    baslik: 'Günaydın',
    govde:
        'Saat ${dakikaSaatYaz(kalkisDk)}. "Kalktım"a dokununca kalkış saatin kaydedilir.',
    an: an,
    kanal: BildirimKanali.alarm,
    yuk: 'sabah_alarmi',
    eylem: const [
      AndroidNotificationAction(
        'kalktim',
        'Kalktım',
        showsUserInterface: true,
        cancelNotification: true,
      ),
    ],
  );
}
