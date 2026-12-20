/// Bu cihazın web bildirimi durumu.
enum PushDurumu {
  /// Tarayıcı bildirimi desteklemiyor (ya da Android/iPhone uygulaması).
  desteklenmiyor,

  /// iPhone: bildirim için uygulamanın ana ekrana eklenmiş olması gerekir.
  anaEkranaEkle,

  /// Henüz izin istenmedi.
  izinGerek,

  /// Kullanıcı izni reddetmiş (iPhone Ayarlar'dan açılır).
  izinVerilmedi,

  /// İzin var ama bu cihaz abone değil.
  kapali,

  /// Bildirimler açık.
  acik,
}

/// Tarayıcının verdiği bildirim adresi ve anahtarları (sunucuya kaydedilir).
class PushAbonelik {
  const PushAbonelik(this.endpoint, this.p256dh, this.auth);
  final String endpoint;
  final String p256dh;
  final String auth;
}
