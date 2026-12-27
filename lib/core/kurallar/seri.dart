/// Çalışma ve uyku serisi hesabı (CLAUDE.md bölüm 7; dondurma hakkı
/// kullanıcının isteğiyle elle kullanılır).
///
/// - Çalışma serisi: o günkü çalışma süresi (odak + elle eklenen) >= günlük
///   hedef ise +1.
/// - Uyku serisi: yatış ve kalkış hedef ± tolerans içindeyse +1.
/// - Tutturulamayan günde seri bozulur; kullanıcı isterse o güne dondurma hakkı
///   kullanır ve seri kaldığı yerden sürer. Ayda 3 hak (iki seri ortak
///   kullanır), her ayın 1'inde yenilenir.
/// - [elleDondurmaGunu]nden önceki günlerde hak otomatik kullanılıyordu; o
///   günlerin sonucu, kullanıcı geri almadıkça aynen korunur.
/// - Hedef sonradan tutarsa (ör. elle süre eklenince) o günün hakkı geri gelir.
/// - Bugün henüz bitmediği için bugün tutturulmadıysa seri bozulmaz.
library;

import 'dart:convert';

import '../zaman.dart';

/// Dondurma hakkının otomatik kullanılmadığı ilk gün.
const elleDondurmaGunu = '2026-12-27';

/// Ayda kaç dondurma hakkı var.
const aylikDondurmaHakki = 3;

enum SeriTuru {
  calisma('c', 'Çalışma serisi'),
  uyku('u', 'Uyku serisi');

  const SeriTuru(this.kod, this.ad);
  final String kod;
  final String ad;

  /// Ayarlarda saklanan anahtar: seri + gün.
  String anahtar(String gun) => '$kod:$gun';
}

/// Kullanıcının dondurma hakkı seçimleri (ayarlarda JSON olarak saklanır).
class DondurmaSecimi {
  const DondurmaSecimi({
    this.kullan = const {},
    this.geri = const {},
    this.gec = const {},
  });

  /// Hak kullanılan günler.
  final Set<String> kullan;

  /// Eskiden otomatik kullanılmış, kullanıcının geri aldığı günler.
  final Set<String> geri;

  /// Ana sayfada bir daha sorulmayacak günler.
  final Set<String> gec;

  /// Bozuk metin boş seçim sayılır.
  factory DondurmaSecimi.coz(String? metin) {
    if (metin == null || metin.isEmpty) return const DondurmaSecimi();
    try {
      final j = jsonDecode(metin) as Map<String, dynamic>;
      Set<String> al(String k) => {...?(j[k] as List?)?.whereType<String>()};
      return DondurmaSecimi(
        kullan: al('kullan'),
        geri: al('geri'),
        gec: al('gec'),
      );
    } catch (_) {
      return const DondurmaSecimi();
    }
  }

  String metin() => jsonEncode({
    'kullan': [...kullan],
    'geri': [...geri],
    'gec': [...gec],
  });

  DondurmaSecimi hakKullan(Iterable<String> k) => DondurmaSecimi(
    kullan: {...kullan, ...k},
    geri: geri.difference(k.toSet()),
    gec: gec,
  );

  /// Geri alınan gün Ana sayfada yeniden sorulmaz.
  DondurmaSecimi hakGeriAl(String k) => DondurmaSecimi(
    kullan: kullan.difference({k}),
    geri: {...geri, k},
    gec: {...gec, k},
  );

  DondurmaSecimi sorma(String k) =>
      DondurmaSecimi(kullan: kullan, geri: geri, gec: {...gec, k});
}

/// Serinin bozulduğu yer: art arda tutturulamayan [gunler]e hak kullanılırsa
/// [onceki] günlük seri kaldığı yerden sürer.
class SeriKopmasi {
  SeriKopmasi(this.tur, this.onceki, String gun) : gunler = [gun];
  final SeriTuru tur;
  final int onceki;
  final List<String> gunler;

  /// Günlerin ayında yeterli hak kaldı mı?
  bool hakYeter = false;

  Iterable<String> get anahtarlar => gunler.map(tur.anahtar);
}

class SeriSonucu {
  const SeriSonucu({
    required this.calisma,
    required this.uyku,
    required this.kalanHak,
    required this.dondurulanGunler,
    this.kullanilanlar = const [],
    this.kopmalar = const [],
    required this.bugunCalismaTamam,
    required this.bugunUykuTamam,
  });

  final int calisma;
  final int uyku;

  /// Bu ay kalan dondurma hakkı.
  final int kalanHak;

  /// Dondurma hakkı kullanılan günler.
  final Set<String> dondurulanGunler;

  /// Yakın zamanda hak kullanılan günler (yeniden eskiye).
  final List<(SeriTuru, String)> kullanilanlar;

  /// Yakın zamanda serinin bozulduğu yerler (yeniden eskiye).
  final List<SeriKopmasi> kopmalar;
  final bool bugunCalismaTamam;
  final bool bugunUykuTamam;
}

/// Bir hesap turu. [dondur]: seri bozulacakken o güne hak kullanılsın mı?
({
  int calisma,
  int uyku,
  Map<String, int> ayKullanimi,
  List<(SeriTuru, String)> kullanilan,
  List<SeriKopmasi> kopmalar,
})
_tur({
  required String bugun,
  required Map<SeriTuru, (String?, Set<String>)> seriler,
  required int aylikHak,
  required bool Function(SeriTuru, String) dondur,
}) {
  final sayi = {for (final t in SeriTuru.values) t: 0};
  final acik = <SeriTuru, SeriKopmasi?>{};
  final ayKullanimi = <String, int>{};
  final kullanilan = <(SeriTuru, String)>[];
  final kopmalar = <SeriKopmasi>[];

  // Başlangıç: iki serinin en erken günü.
  final basla = seriler.values
      .map((s) => s.$1)
      .whereType<String>()
      .fold<String?>(null, (a, b) => a == null || b.compareTo(a) < 0 ? b : a);
  if (basla != null) {
    for (var gun = basla; gun.compareTo(bugun) < 0; gun = gunEkle(gun, 1)) {
      final ay = ayAnahtari(gun);
      // Önce çalışma, sonra uyku serisi.
      for (final t in SeriTuru.values) {
        final (bas, tamam) = seriler[t]!;
        if (bas == null || gun.compareTo(bas) < 0) continue;
        if (tamam.contains(gun)) {
          sayi[t] = sayi[t]! + 1;
          acik[t] = null;
        } else if (sayi[t]! > 0) {
          if ((ayKullanimi[ay] ?? 0) < aylikHak && dondur(t, gun)) {
            ayKullanimi[ay] = (ayKullanimi[ay] ?? 0) + 1;
            kullanilan.add((t, gun));
          } else {
            kopmalar.add(acik[t] = SeriKopmasi(t, sayi[t]!, gun));
            sayi[t] = 0;
          }
        } else {
          acik[t]?.gunler.add(gun);
        }
      }
    }
  }
  return (
    calisma: sayi[SeriTuru.calisma]!,
    uyku: sayi[SeriTuru.uyku]!,
    ayKullanimi: ayKullanimi,
    kullanilan: kullanilan,
    kopmalar: kopmalar,
  );
}

SeriSonucu serileriHesapla({
  required String bugun,
  required String? calismaBaslangici,
  required Set<String> calismaTamamGunler,
  required String? uykuBaslangici,
  required Set<String> uykuTamamGunler,
  DondurmaSecimi secim = const DondurmaSecimi(),
  int aylikHak = aylikDondurmaHakki,
}) {
  final seriler = {
    SeriTuru.calisma: (calismaBaslangici, calismaTamamGunler),
    SeriTuru.uyku: (uykuBaslangici, uykuTamamGunler),
  };
  // Önce eski kuralla otomatik kullanılmış günler bulunur; böylece birini geri
  // almak diğer günleri değiştirmez.
  final otomatik = {
    for (final (t, g) in _tur(
      bugun: bugun,
      seriler: seriler,
      aylikHak: aylikHak,
      dondur: (_, g) => g.compareTo(elleDondurmaGunu) < 0,
    ).kullanilan)
      t.anahtar(g),
  };
  final gecerli = {...otomatik.difference(secim.geri), ...secim.kullan};
  final s = _tur(
    bugun: bugun,
    seriler: seriler,
    aylikHak: aylikHak,
    dondur: (t, g) => gecerli.contains(t.anahtar(g)),
  );

  for (final k in s.kopmalar) {
    final gereken = <String, int>{};
    for (final g in k.gunler) {
      gereken.update(ayAnahtari(g), (n) => n + 1, ifAbsent: () => 1);
    }
    k.hakYeter = gereken.entries.every(
      (e) => (s.ayKullanimi[e.key] ?? 0) + e.value <= aylikHak,
    );
  }
  // Bu ayın günleri ve ay başında geçen aydan son 7 gün gösterilir.
  final hafta = gunEkle(bugun, -7);
  final ayBasi = '${ayAnahtari(bugun)}-01';
  final enEski = hafta.compareTo(ayBasi) < 0 ? hafta : ayBasi;
  bool yakin(String g) => g.compareTo(enEski) >= 0;

  final bugunCalisma = calismaTamamGunler.contains(bugun);
  final bugunUyku = uykuTamamGunler.contains(bugun);
  return SeriSonucu(
    calisma: s.calisma + (bugunCalisma ? 1 : 0),
    uyku: s.uyku + (bugunUyku ? 1 : 0),
    kalanHak: aylikHak - (s.ayKullanimi[ayAnahtari(bugun)] ?? 0),
    kullanilanlar: [
      for (final k in s.kullanilan.reversed)
        if (yakin(k.$2)) k,
    ],
    kopmalar: [
      for (final k in s.kopmalar.reversed)
        if (yakin(k.gunler.first)) k,
    ],
    dondurulanGunler: {for (final (_, g) in s.kullanilan) g},
    bugunCalismaTamam: bugunCalisma,
    bugunUykuTamam: bugunUyku,
  );
}
