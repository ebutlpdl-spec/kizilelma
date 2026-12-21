/// Konu tekrarı kuralları (veritabanından bağımsız, test edilir).
///
/// Bir konunun tekrar planı adımlardan oluşur: "konuyu çalıştıktan N gün
/// sonra, şunu yap". Her adım bir görevdir (kimliği `kt_<tekrar>_<adım>`).
/// Görevler sırayla açılır: bir adım işaretlenince sıradakinin görevi yazılır.
/// Bir adım geç yapılırsa sonrakiler o kadar ileri kayar.
library;

import 'dart:convert';

import '../zaman.dart';

/// Planın bir adımı: konuyu çalıştıktan [gun] gün sonra [is_].
class TekrarAdimi {
  const TekrarAdimi(this.gun, this.is_);
  final int gun;
  final String is_;

  TekrarAdimi kopya({int? gun, String? is_}) =>
      TekrarAdimi(gun ?? this.gun, is_ ?? this.is_);

  Map<String, Object> toJson() => {'g': gun, 'i': is_};

  @override
  bool operator ==(Object other) =>
      other is TekrarAdimi && other.gun == gun && other.is_ == is_;
  @override
  int get hashCode => Object.hash(gun, is_);
  @override
  String toString() => 'TekrarAdimi($gun, $is_)';
}

/// Bir adım en çok bu kadar gün sonra olabilir; plan en çok bu kadar adım.
const tekrarEnCokGun = 365;
const tekrarEnCokAdim = 12;

/// Uygulamanın önerdiği başlangıç planı (kullanıcı değiştirebilir).
const varsayilanTekrarPlani = [
  TekrarAdimi(1, 'Konu özetini oku'),
  TekrarAdimi(3, 'Özeti oku, 15 soru çöz'),
  TekrarAdimi(7, '25 soru çöz, yanlışları deftere ekle'),
  TekrarAdimi(15, 'Karışık 20 soru'),
  TekrarAdimi(30, 'Süre tutarak 15 soru'),
];

/// Tekrarda ne yapılacağı için hazır seçenekler.
const tekrarIsOnerileri = [
  'Özeti oku',
  'Formülleri yaz',
  '10 soru çöz',
  '20 soru çöz',
  'Yanlışlarıma bak',
  'Video izle',
  'Konu testi',
];

/// Planı düzene sokar: günler 1–365 arası, artan sırada, aynı gün bir kez,
/// en çok 12 adım, iş metni kırpılmış.
List<TekrarAdimi> planDuzenle(Iterable<TekrarAdimi> l) {
  final sirali = [
    for (final a in l)
      TekrarAdimi(a.gun.clamp(1, tekrarEnCokGun), a.is_.trim()),
  ]..sort((a, b) => a.gun.compareTo(b.gun));
  final sonuc = <TekrarAdimi>[];
  for (final a in sirali) {
    if (sonuc.isNotEmpty && sonuc.last.gun == a.gun) continue;
    sonuc.add(a);
    if (sonuc.length == tekrarEnCokAdim) break;
  }
  return sonuc;
}

/// JSON'dan plan; bozuk ya da boşsa [yedek].
List<TekrarAdimi> planOku(
  String? json, {
  List<TekrarAdimi> yedek = varsayilanTekrarPlani,
}) {
  if (json == null || json.isEmpty) return yedek;
  try {
    final l = jsonDecode(json);
    if (l is! List) return yedek;
    final plan = planDuzenle([
      for (final e in l)
        if (e is Map && e['g'] is num)
          TekrarAdimi((e['g'] as num).toInt(), '${e['i'] ?? ''}'),
    ]);
    return plan.isEmpty ? yedek : plan;
  } catch (_) {
    return yedek;
  }
}

String planYaz(List<TekrarAdimi> plan) =>
    jsonEncode([for (final a in planDuzenle(plan)) a.toJson()]);

/// Tekrar adımının görev kimliği (iki telefonda da aynı olsun diye sabit).
String tekrarGorevId(String tekrarId, int adim) => 'kt_${tekrarId}_$adim';

/// Görev başlığı: "Türev · 2. tekrar".
String tekrarBasligi(String konu, int adim) => '$konu · ${adim + 1}. tekrar';

/// [adim]'ın planlanan günü. İlk adım çalışma gününden, sonrakiler bir önceki
/// adımın yapıldığı günden sayılır (aradaki fark kadar).
String adimGunu({
  required String calismaGunu,
  required List<TekrarAdimi> plan,
  required int adim,
  String? oncekiYapildi,
}) {
  if (adim == 0 || oncekiYapildi == null) {
    return gunEkle(calismaGunu, plan[adim].gun);
  }
  return gunEkle(oncekiYapildi, plan[adim].gun - plan[adim - 1].gun);
}

/// Bir tekrar adımının görevinin durumu.
class TekrarGorevi {
  const TekrarGorevi({
    required this.adim,
    required this.tarih,
    required this.yapildi,
    this.silindi = false,
  });
  final int adim;
  final String tarih;
  final bool yapildi;

  /// Kullanıcı görevi sildiyse adım atlanmış sayılır (yapildi da işaretlenir);
  /// sadece silinmiş (yapılmamış) görev hiç yokmuş gibi sayılır.
  final bool silindi;

  /// Adım geçildi mi (yapıldı ya da atlandı).
  bool get gecildi => yapildi;

  /// Görev ekranda var mı (bekleyen).
  bool get bekliyor => !yapildi && !silindi;
}

/// Uzlaştırma sonucu: yazılacak ve silinecek görevler, durum özeti.
class TekrarDurumu {
  const TekrarDurumu({
    required this.yapilan,
    required this.yapilanGunler,
    this.siradaki,
    this.siradakiGun,
    this.olusturulacak,
    this.silinecek = const [],
  });

  /// Art arda geçilen (yapılan ya da atlanan) adım sayısı.
  final int yapilan;

  /// Geçilen adımların günleri (sırayla).
  final List<String> yapilanGunler;

  /// Sıradaki adım; hepsi bittiyse null.
  final int? siradaki;

  /// Sıradaki adımın görevinin günü (görev varsa onun günü, yoksa
  /// planlanan gün, geçmişte kaldıysa bugün).
  final String? siradakiGun;

  /// Görevi yazılacak adım ve günü (ilk tarih geçmişteyse aktarma etiketi
  /// için): (adım, gün, ilk gün).
  final (int, String, String?)? olusturulacak;

  /// Silinecek bekleyen görevlerin adımları.
  final List<int> silinecek;

  bool get bitti => siradaki == null;
}

/// Planı ve mevcut görevleri karşılaştırıp ne yapılacağını hesaplar.
/// Aynı girdiyle hep aynı sonucu verir (iki telefonda da aynı görevler).
TekrarDurumu tekrarDurumu({
  required String calismaGunu,
  required List<TekrarAdimi> plan,
  required Map<int, TekrarGorevi> gorevler,
  required String bugun,
  bool aktif = true,
}) {
  final yapilanGunler = <String>[];
  if (!aktif) {
    return TekrarDurumu(
      yapilan: 0,
      yapilanGunler: const [],
      silinecek: [
        for (final g in gorevler.values)
          if (g.bekliyor) g.adim,
      ]..sort(),
    );
  }
  var k = 0;
  while (k < plan.length && (gorevler[k]?.gecildi ?? false)) {
    yapilanGunler.add(gorevler[k]!.tarih);
    k++;
  }
  // Sıradaki adımdan sonraki bekleyen görevler (ör. işaret geri alındı ya da
  // plan kısaldı) silinir.
  final silinecek = [
    for (final g in gorevler.values)
      if (g.bekliyor && g.adim > k) g.adim,
  ]..sort();
  if (k >= plan.length) {
    return TekrarDurumu(
      yapilan: k,
      yapilanGunler: yapilanGunler,
      silinecek: [
        for (final g in gorevler.values)
          if (g.bekliyor && g.adim >= k) g.adim,
      ]..sort(),
    );
  }
  final planlanan = adimGunu(
    calismaGunu: calismaGunu,
    plan: plan,
    adim: k,
    oncekiYapildi: k == 0 ? null : yapilanGunler.last,
  );
  final mevcut = gorevler[k];
  if (mevcut != null && mevcut.bekliyor) {
    return TekrarDurumu(
      yapilan: k,
      yapilanGunler: yapilanGunler,
      siradaki: k,
      siradakiGun: mevcut.tarih,
      silinecek: silinecek,
    );
  }
  final gecmis = planlanan.compareTo(bugun) < 0;
  return TekrarDurumu(
    yapilan: k,
    yapilanGunler: yapilanGunler,
    siradaki: k,
    siradakiGun: gecmis ? bugun : planlanan,
    olusturulacak: (k, gecmis ? bugun : planlanan, gecmis ? planlanan : null),
    silinecek: silinecek,
  );
}

/// Sıradaki adımın planlanan günü (plan değişince görevin taşınacağı gün;
/// geçmişte kaldıysa bugün).
String? siradakiPlanGunu({
  required String calismaGunu,
  required List<TekrarAdimi> plan,
  required TekrarDurumu durum,
  required String bugun,
}) {
  final k = durum.siradaki;
  if (k == null) return null;
  final g = adimGunu(
    calismaGunu: calismaGunu,
    plan: plan,
    adim: k,
    oncekiYapildi: k == 0 ? null : durum.yapilanGunler.last,
  );
  return g.compareTo(bugun) < 0 ? bugun : g;
}
