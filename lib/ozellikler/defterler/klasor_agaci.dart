import '../../core/bicim.dart' show aramaMetni;
import '../../veri/veritabani.dart';

/// Bir defterin klasörlerinden kurulan ağaç (bilgisayardaki klasörler gibi).
///
/// İki telefonda aynı anda yapılan değişiklikler ağacı bozabilir: üst klasörü
/// silinmiş ya da başka cihazda kaldırılmış bir klasör, ya da birbirinin içine
/// taşınmış iki klasör (döngü). Böyle bir klasör defterin ana sayfasında
/// gösterilir; hiçbir kayıt ya da klasör kaybolmaz.
class KlasorAgaci {
  KlasorAgaci(Iterable<Klasor> klasorler)
    : _hepsi = {
        for (final k in klasorler)
          if (!k.silindi) k.id: k,
      } {
    for (final k in _hepsi.values) {
      _ust[k.id] = _gecerliUst(k);
    }
    for (final k in _hepsi.values) {
      (_altlar[_ust[k.id]] ??= []).add(k);
    }
    for (final l in _altlar.values) {
      l.sort((a, b) => aramaMetni(a.ad).compareTo(aramaMetni(b.ad)));
    }
  }

  final Map<String, Klasor> _hepsi;
  final _ust = <String, String?>{};
  final _altlar = <String?, List<Klasor>>{};

  bool get bos => _hepsi.isEmpty;
  Klasor? operator [](String? id) => id == null ? null : _hepsi[id];

  /// Kayıt ya da klasör için geçerli klasör kimliği: klasör yoksa ana sayfa (null).
  String? gecerli(String? id) =>
      id != null && _hepsi.containsKey(id) ? id : null;

  /// Klasörün gösterildiği üst klasör (ana sayfadaysa null).
  String? ustu(String id) => _ust[id];

  /// Bir klasörün (null: ana sayfa) doğrudan alt klasörleri, ada göre sıralı.
  List<Klasor> altlar(String? id) => _altlar[gecerli(id)] ?? const [];

  /// Ana sayfadan bu klasöre giden yol (ilk eleman en üstteki klasör).
  List<Klasor> yol(String? id) {
    final l = <Klasor>[];
    var k = gecerli(id);
    while (k != null) {
      l.add(_hepsi[k]!);
      k = _ust[k];
    }
    return l.reversed.toList();
  }

  /// "Matematik › Türev" gibi yol metni (ana sayfadaysa boş).
  String yolMetni(String? id) => yol(id).map((k) => k.ad).join(' › ');

  /// [id] klasörü [ata]nın kendisi ya da içinde (herhangi bir derinlikte) mi?
  bool icindeMi(String? id, String ata) {
    var k = gecerli(id);
    while (k != null) {
      if (k == ata) return true;
      k = _ust[k];
    }
    return false;
  }

  /// Bütün klasörler, ağaç sırasıyla (aramada kullanılır).
  List<Klasor> altAgacHepsi() {
    final l = <Klasor>[];
    void gez(String? id) {
      for (final k in altlar(id)) {
        l.add(k);
        gez(k.id);
      }
    }

    gez(null);
    return l;
  }

  /// Klasör ve içindeki bütün alt klasörlerin kimlikleri.
  Set<String> altAgac(String id) {
    final s = <String>{};
    void gez(String k) {
      if (!s.add(k)) return;
      for (final a in altlar(k)) {
        gez(a.id);
      }
    }

    if (_hepsi.containsKey(id)) gez(id);
    return s;
  }

  /// Üst klasör gerçekten varsa ve döngü oluşturmuyorsa onu döndürür.
  String? _gecerliUst(Klasor k) {
    final u = k.ustId;
    if (u == null || !_hepsi.containsKey(u)) return null;
    // Üst klasörden yukarı çıkarken kendimize dönüyorsak döngü vardır.
    final gorulen = <String>{};
    String? x = u;
    while (x != null && _hepsi.containsKey(x)) {
      if (x == k.id || !gorulen.add(x)) return null;
      x = _hepsi[x]!.ustId;
    }
    return u;
  }
}
