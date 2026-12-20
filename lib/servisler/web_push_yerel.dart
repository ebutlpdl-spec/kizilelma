import 'web_push_tip.dart';

/// Android/iPhone (yerel) sürümünde web bildirimi yok; telefonun kendi bildirimleri kullanılır.
Future<PushDurumu> pushDurumu() async => PushDurumu.desteklenmiyor;

Future<bool> pushIzinIste() async => false;

Future<PushAbonelik?> pushAboneOl(String vapidAnahtari) async => null;

/// Bu cihazın bildirim adresi (abone değilse boş).
Future<String?> pushMevcutAdres() async => null;

/// Tarayıcıdaki aboneliği kaldırır; eski adresi döndürür.
Future<String?> pushVazgec() async => null;
