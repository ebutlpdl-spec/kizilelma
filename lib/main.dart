import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/hata_yakalayici.dart';
import 'core/ortam.dart';
import 'core/zaman.dart';
import 'servisler/bildirim_servisi.dart';
import 'servisler/web_kabugu.dart';
import 'uygulama.dart';
import 'veri/hesap.dart';
import 'veri/saglayicilar.dart';
import 'veri/veritabani.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  hatalariYakala();
  final db = Veritabani.ac();
  await BildirimServisi.ornek.baslat();

  // Supabase sadece adres ve anahtar verildiyse başlar; yoksa uygulama
  // tamamen yerel çalışır.
  if (Ortam.hesapBagli) {
    try {
      await Supabase.initialize(
        url: Ortam.supabaseUrl,
        publishableKey: Ortam.supabaseAnonKey,
      );
      supabaseHazir = true;
    } catch (e) {
      debugPrint('Supabase başlatılamadı: $e');
    }
  }

  // İlk açılış günü (çalışma serisi bu günden başlar).
  if (await db.ayarOku(AyarAnahtari.baslangicGunu) == null) {
    await db.ayarYaz(AyarAnahtari.baslangicGunu, gunAnahtari(DateTime.now()));
  }

  // Ayarları açılıştan önce oku: ilk kare doğru temayla (koyu/açık) çizilsin.
  final ilkAyarlar = AyarDegerleri({
    for (final s in await db.select(db.ayarlar).get()) s.anahtar: s.deger,
  });

  runApp(
    ProviderScope(
      overrides: [
        veritabaniProvider.overrideWithValue(db),
        ilkAyarlarProvider.overrideWithValue(ilkAyarlar),
      ],
      child: const KizilelmaUygulamasi(),
    ),
  );
  // Web: ilk kare çizilince index.html'deki açılış ekranı solarak kalkar.
  WidgetsBinding.instance.addPostFrameCallback((_) => uygulamaHazir());
}
