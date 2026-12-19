import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Android ve iPhone'a özel küçük kodlar (platform kanalı).
/// - Ekranın kapandığı/kilitlendiği son an (odaktan çıkış kuralı için)
/// - Android: kişinin kendi toplam ekran süresi (UsageStatsManager)
/// - Android: ana ekran widget'ının verisi
class PlatformServisi {
  PlatformServisi._();
  static final ornek = PlatformServisi._();

  static const _kanal = MethodChannel('kizilelma/platform');

  bool get yerel => !kIsWeb;
  bool get android =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Kilit ile uygulama değiştirme ayırt edilebiliyor mu? (Web'de hayır.)
  bool get kilitAyirtEdilebilir =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Ekranın son kapandığı / cihazın son kilitlendiği an.
  Future<DateTime?> sonEkranKapanma() async {
    if (!kilitAyirtEdilebilir) return null;
    try {
      final ms = await _kanal.invokeMethod<int>('sonEkranKapanma');
      if (ms == null || ms <= 0) return null;
      return DateTime.fromMillisecondsSinceEpoch(ms);
    } catch (_) {
      return null;
    }
  }

  /// Android: kullanım erişimi izni var mı?
  Future<bool> ekranSuresiIzniVar() async {
    if (!android) return false;
    try {
      return await _kanal.invokeMethod<bool>('ekranSuresiIzni') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Android: "Kullanım erişimi" ayar sayfasını açar.
  Future<void> ekranSuresiAyariniAc() async {
    if (!android) return;
    try {
      await _kanal.invokeMethod<void>('ekranSuresiAyarAc');
    } catch (_) {}
  }

  /// Android: ana ekran widget'ını günceller. Veriyi telefonda saklar;
  /// widget uygulama kapalıyken de bu veriyle çizilir.
  Future<void> widgetGuncelle(Map<String, Object?> veri) async {
    if (!android) return;
    try {
      await _kanal.invokeMethod<void>('widgetGuncelle', veri);
    } catch (_) {}
  }

  /// Android: bugün (gece 00:00'dan beri) toplam ekran süresi, dakika.
  /// Sadece kişinin kendisine gösterilir; sunucuya ve odaya gönderilmez.
  Future<int?> bugunEkranSuresiDk(DateTime gunBasi) async {
    if (!android) return null;
    try {
      return await _kanal.invokeMethod<int>('bugunEkranSuresiDk', {
        'baslangic': gunBasi.millisecondsSinceEpoch,
      });
    } catch (_) {
      return null;
    }
  }
}
