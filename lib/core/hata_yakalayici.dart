
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../servisler/web_kabugu.dart';

/// Kısa sürede çok sayıda hata gelirse (her karede aynı hata) uygulama
/// takılmış demektir. Bu sayaç onu fark eder.
class HataSayaci {
  HataSayaci({this.esik = 15, this.pencere = const Duration(seconds: 3)});

  final int esik;
  final Duration pencere;
  final _anlar = <DateTime>[];
  bool _bildirildi = false;

  /// Hatayı kaydeder. Uygulama takıldıysa (ilk kez) true döner.
  bool kaydet(DateTime an) {
    _anlar
      ..add(an)
      ..removeWhere((t) => an.difference(t) > pencere);
    if (_bildirildi || _anlar.length < esik) return false;
    _bildirildi = true;
    return true;
  }
}

/// Uygulamanın her yerindeki beklenmeyen hataları yakalar.
/// - Tek tük hata: kaydedilir, uygulama çalışmaya devam eder.
/// - Hata her karede tekrarlıyorsa (ekran beyaz kalır ya da donar): web
///   sürümünde ekranın üstüne "Yeniden yükle" düğmesi çıkar; kullanıcı
///   uygulamayı kapatıp açmak zorunda kalmaz.
void hatalariYakala() {
  final sayac = HataSayaci();
  void kaydet(Object hata, StackTrace? iz) {
    debugPrint('Beklenmeyen hata: $hata\n$iz');
    if (sayac.kaydet(DateTime.now())) takildiGoster();
  }

  final onceki = FlutterError.onError;
  FlutterError.onError = (ayrinti) {
    onceki?.call(ayrinti);
    kaydet(ayrinti.exception, ayrinti.stack);
  };
  PlatformDispatcher.instance.onError = (hata, iz) {
    kaydet(hata, iz);
    return true;
  };
  // Çizilemeyen bir bölüm gri kutu yerine sade bir yazı olarak görünsün.
  if (kReleaseMode) {
    ErrorWidget.builder = (_) => const Material(
      type: MaterialType.transparency,
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('Bu bölüm gösterilemedi.', textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
