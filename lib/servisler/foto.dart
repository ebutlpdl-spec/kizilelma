import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Fotoğrafı küçültür: uzun kenar en fazla 1280 piksel, JPEG kalite 70.
/// Hâlâ büyükse (yaklaşık 250 KB üstü) kaliteyi biraz daha düşürür.
/// Amaç: Supabase'in ücretsiz 1 GB alanını korumak (foto başına ~200 KB).
Uint8List? fotoKucult(Uint8List ham, {int uzunKenar = 1280, int kalite = 70}) {
  final resim = img.decodeImage(ham);
  if (resim == null) return null;
  // Telefon fotoğraflarındaki yön bilgisini uygula (yan dönmesin).
  var r = img.bakeOrientation(resim);
  final buyuk = r.width >= r.height ? r.width : r.height;
  if (buyuk > uzunKenar) {
    r = r.width >= r.height
        ? img.copyResize(
            r,
            width: uzunKenar,
            interpolation: img.Interpolation.average,
          )
        : img.copyResize(
            r,
            height: uzunKenar,
            interpolation: img.Interpolation.average,
          );
  }
  var jpg = img.encodeJpg(r, quality: kalite);
  var q = kalite;
  while (jpg.length > 250 * 1024 && q > 40) {
    q -= 10;
    jpg = img.encodeJpg(r, quality: q);
  }
  return jpg;
}
