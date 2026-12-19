/// Derleme sırasında GitHub Actions'ın "--dart-define" ile verdiği değerler.
/// Depoya yazılmazlar. Boşsa hesap özellikleri "henüz bağlı değil" olur.
abstract final class Ortam {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get hesapBagli =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
