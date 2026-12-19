import '../zaman.dart';

/// Otomatik aktarma: gün bittiğinde yapılmamış görevler bugüne taşınır.
/// İlk tarih saklanır. Telefon günlerce kapalı kaldıysa da görev bugüne gelir.
class AktarmaGirdisi {
  const AktarmaGirdisi({
    required this.id,
    required this.tarih,
    required this.yapildi,
    this.ilkTarih,
  });
  final String id;
  final String tarih;
  final bool yapildi;
  final String? ilkTarih;
}

class Aktarim {
  const Aktarim(this.id, this.yeniTarih, this.ilkTarih);
  final String id;
  final String yeniTarih;
  final String ilkTarih;
}

List<Aktarim> aktarilacaklar(List<AktarmaGirdisi> gorevler, String bugun) => [
      for (final g in gorevler)
        if (!g.yapildi && g.tarih.compareTo(bugun) < 0)
          Aktarim(g.id, bugun, g.ilkTarih ?? g.tarih),
    ];

/// Görev kartındaki etiket: "dünden aktarıldı" ya da "3 gün önceden aktarıldı".
String? aktarmaEtiketi(String tarih, String? ilkTarih) {
  if (ilkTarih == null || ilkTarih == tarih) return null;
  final fark = gunFarki(ilkTarih, tarih);
  if (fark <= 0) return null;
  return fark == 1 ? 'dünden aktarıldı' : '$fark gün önceden aktarıldı';
}
