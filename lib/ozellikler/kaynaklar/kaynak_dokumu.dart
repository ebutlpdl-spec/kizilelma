import '../../veri/veritabani.dart';

/// Bir kaynağın yanlış dökümü (soru kayıtlarından).
class KaynakDokumu {
  KaynakDokumu({
    required this.cozulen,
    required this.yanlis,
    required this.hataTurleri,
    required this.konular,
    required this.defterdeki,
  });

  /// Bu kaynaktan çözülen soru (D+Y+B).
  final int cozulen;
  final int yanlis;

  /// Hata türü → sayı (sadece 0'dan büyükler, çoktan aza).
  final List<MapEntry<String, int>> hataTurleri;

  /// Konu → yanlış sayısı (çoktan aza).
  final List<MapEntry<String, int>> konular;

  /// Yanlışlar defterinde bu kaynaktan kaç kayıt var.
  final int defterdeki;
}

KaynakDokumu kaynakDokumu(
  String kaynakId,
  List<SoruKaydi> sorular,
  List<DefterKaydi> yanlislar,
) {
  var cozulen = 0, yanlis = 0;
  final hata = <String, int>{};
  final konu = <String, int>{};
  void ekle(Map<String, int> m, String k, int n) {
    if (n > 0) m[k] = (m[k] ?? 0) + n;
  }

  for (final s in sorular.where((s) => s.kaynakId == kaynakId)) {
    cozulen += s.dogru + s.yanlis + s.bos;
    yanlis += s.yanlis;
    ekle(hata, 'Bilgi eksiği', s.bilgiEksigi);
    ekle(hata, 'İşlem hatası', s.islemHatasi);
    ekle(hata, 'Dikkat', s.dikkat);
    ekle(hata, 'Süre yetmedi', s.sureYetmedi);
    ekle(konu, s.konu ?? 'Konu seçilmemiş', s.yanlis);
  }
  final defter = yanlislar.where((k) => k.kaynakId == kaynakId).toList();
  // Soru kaydı olmadan sadece deftere eklenen yanlışlar da dökümde görünsün.
  if (yanlis == 0) {
    for (final k in defter) {
      if (k.hataTuru != null) ekle(hata, k.hataTuru!, 1);
      ekle(konu, k.konu ?? 'Konu seçilmemiş', 1);
    }
  }
  List<MapEntry<String, int>> sirala(Map<String, int> m) =>
      m.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  return KaynakDokumu(
    cozulen: cozulen,
    yanlis: yanlis == 0 ? defter.length : yanlis,
    hataTurleri: sirala(hata),
    konular: sirala(konu),
    defterdeki: defter.length,
  );
}
