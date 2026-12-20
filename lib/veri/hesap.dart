import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'saglayicilar.dart';
import 'senkron.dart' show KayitOkunamadi;
import 'uzak_depo.dart';
import 'veritabani.dart';

/// Supabase başarıyla başlatıldı mı? (main.dart ayarlar.)
/// Adres/anahtar yoksa ya da başlatma hata verdiyse false: uygulama yerel çalışır.
bool supabaseHazir = false;

/// Giriş yapılmış oturum (yoksa null).
final oturumProvider = StreamProvider<Session?>((ref) async* {
  if (!supabaseHazir) {
    yield null;
    return;
  }
  final auth = Supabase.instance.client.auth;
  yield auth.currentSession;
  yield* auth.onAuthStateChange.map((d) => d.session);
});

/// Giriş yapılmışsa sunucu katmanı; değilse null.
final uzakDepoProvider = Provider<UzakDepo?>((ref) {
  final s = ref.watch(oturumProvider).value;
  if (s == null || !supabaseHazir) return null;
  return SupabaseDepo(Supabase.instance.client, s.user.id);
});

/// Senkronizasyon durumu (Hesap ekranında gösterilir).
class SenkronDurumu {
  const SenkronDurumu({this.calisiyor = false, this.sonBasari, this.hata});
  final bool calisiyor;
  final DateTime? sonBasari;
  final String? hata;
}

class SenkronDurumuBildirici extends Notifier<SenkronDurumu> {
  @override
  SenkronDurumu build() => const SenkronDurumu();
  void basladi() => state = SenkronDurumu(
    calisiyor: true,
    sonBasari: state.sonBasari,
    hata: state.hata,
  );
  void bitti() => state = SenkronDurumu(sonBasari: DateTime.now());
  void hataVerdi(String h) =>
      state = SenkronDurumu(sonBasari: state.sonBasari, hata: h);
}

final senkronDurumuProvider =
    NotifierProvider<SenkronDurumuBildirici, SenkronDurumu>(
      SenkronDurumuBildirici.new,
    );

/// Supabase hata mesajlarını Türkçeye çevirir.
String hataMetni(Object e) {
  if (e is KayitOkunamadi) {
    return '${e.sayi} kayıt bu cihaza alınamadı (${e.tablo}). Diğerleri alındı; '
        'uygulama güncellenince yeniden denenir.';
  }
  final m = switch (e) {
    AuthException(:final message) => message,
    PostgrestException(:final message) => message,
    StorageException(:final message) => message,
    _ => '$e',
  };
  final k = m.toLowerCase();
  if (k.contains('permission denied for table')) {
    return 'Sunucuda tablo izinleri eksik. Supabase SQL Editor\'da schema.sql '
        'dosyasını yeniden çalıştır (kurulum rehberi 5.4 ve 5.5).';
  }
  if (k.contains('kayitlar_tablo_check')) {
    return 'Defter klasörleri sunucuya gönderilemedi. Supabase SQL Editor\'da '
        'schema.sql dosyasını yeniden çalıştır (kurulum rehberi 5.4 ve 5.5). '
        'Klasörler bu telefonda çalışmaya devam eder.';
  }
  if (k.contains('invalid login credentials')) {
    return 'E-posta ya da şifre yanlış.';
  }
  if (k.contains('already registered') ||
      k.contains('already been registered')) {
    return 'Bu e-postayla zaten bir hesap var. "Giriş yap"ı dene.';
  }
  if (k.contains('email not confirmed')) {
    return 'E-postan henüz onaylanmamış. Gelen kutundaki bağlantıya dokun.';
  }
  if (k.contains('password should be') || k.contains('weak password')) {
    return 'Şifre çok kısa ya da zayıf. En az 8 karakter kullan.';
  }
  if (k.contains('rate limit') || k.contains('too many')) {
    return 'Çok fazla deneme oldu. Birkaç dakika sonra tekrar dene.';
  }
  if (k.contains('invalid') && k.contains('email')) {
    return 'E-posta adresi geçersiz görünüyor.';
  }
  if (k.contains('failed host lookup') ||
      k.contains('socketexception') ||
      k.contains('clientexception') ||
      k.contains('xmlhttprequest') ||
      k.contains('network')) {
    return 'İnternete bağlanılamadı. Bağlantını kontrol et.';
  }
  if (k.contains('oda dolu') ||
      k.contains('kodla bir oda') ||
      k.contains('en fazla 10 odada') ||
      k.contains('üyesi değilsin') ||
      k.contains('giriş yapmalısın')) {
    return m;
  }
  if (k.contains('paused') ||
      k.contains('503') ||
      k.contains('project not found')) {
    return 'Sunucu şu an kapalı görünüyor (Supabase projesi duraklatılmış olabilir).';
  }
  return 'Bir sorun oldu: $m';
}

/// Bu cihazdaki tüm kişisel verileri siler (hesaptan çıkarken isteğe bağlı).
Future<void> cihazVerileriniSil(Veritabani db) async {
  await db.transaction(() async {
    for (final t in db.allTables) {
      await db.delete(t).go();
    }
  });
  await db.ayarYaz(
    AyarAnahtari.baslangicGunu,
    DateTime.now().toUtc().toIso8601String().substring(0, 10),
  );
}

/// Elle senkron isteği (Hesap ekranındaki buton, hesap seçimi sonrası).
/// Sayı her istekte artar; SenkronTetikleyici dinler.
class SenkronIstegi extends Notifier<int> {
  @override
  int build() => 0;
  void iste() => state++;
}

final senkronIstegiProvider = NotifierProvider<SenkronIstegi, int>(
  SenkronIstegi.new,
);

/// Bu cihazda olup henüz sunucuya gitmemiş kayıt sayısı (ayarlar hariç).
/// Hesap ekranında gösterilir: 0 değilse bu telefondaki bazı kayıtlar
/// diğer cihazlarda ve odada henüz görünmez.
final bekleyenKayitProvider = StreamProvider<int>((ref) {
  final db = ref.watch(veritabaniProvider);
  return bekleyenKayitSayisi(db);
});

Stream<int> bekleyenKayitSayisi(Veritabani db) {
  final tablolar = [
    for (final t in db.allTables)
      if (t.columnsByName.containsKey('kirli') && t != db.ayarlar) t,
  ];
  final sql = tablolar
      .map((t) => '(SELECT COUNT(*) FROM ${t.actualTableName} WHERE kirli = 1)')
      .join(' + ');
  return db
      .customSelect('SELECT $sql AS n', readsFrom: tablolar.toSet())
      .watchSingle()
      .map((r) => r.read<int>('n'));
}
