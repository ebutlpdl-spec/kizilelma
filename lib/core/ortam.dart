/// Derleme sırasında GitHub Actions'ın "--dart-define" ile verdiği değerler.
/// Depoya yazılmazlar. Boşsa hesap özellikleri "henüz bağlı değil" olur.
abstract final class Ortam {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Web sürümünün adresi (GitHub Pages). Şifre sıfırlama bağlantısı buraya döner.
  static const webAdresi = String.fromEnvironment('WEB_URL');

  /// Web bildirimi için herkese açık VAPID anahtarı (gizli olan Supabase'de durur).
  static const vapidAnahtari = String.fromEnvironment('VAPID_PUBLIC_KEY');

  static bool get hesapBagli =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
