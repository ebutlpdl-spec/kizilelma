/// Odak seansı hesabı. Süre sayaçla değil zaman damgalarıyla hesaplanır:
/// uygulama arka planda dondurulsa da sonuç doğru kalır.
///
/// Odaktan çıkış kuralı:
/// - Başka uygulamaya geçmek 1 çıkış sayılır; dışarıda geçen süre ölçülen
///   süreye eklenmez ve seansın bitişi o kadar ileri kayar.
/// - Ekranı kilitlemek çıkış sayılmaz, süre saymaya devam eder.
/// - Web'de kilit ile uygulama değiştirme ayırt edilemez: sayfa görünmezken
///   süre saymaya devam eder (kilit gibi), çıkış yazılmaz. Karar
///   OdakServisi'nde verilir.
///
/// Serbest seans: belirli bir süresi yoktur, sayaç ileri sayar ve kişi
/// bitirene kadar sürer. Unutulursa diye en çok [serbestEnCokSn] (12 saat)
/// sayar ve kendiliğinden kaydedilir (sunucu da bir seansta en çok 12 saat
/// kabul eder).
const serbestEnCokSn = 12 * 3600;

class OdakHesap {
  const OdakHesap({
    required this.baslangic,
    required this.planSn,
    this.haricSn = 0,
    this.cikisSayisi = 0,
    this.disaridanBeri,
    this.duraklatildi,
    this.serbest = false,
  });

  final DateTime baslangic;

  /// Süreli seansta odak süresi; serbest seansta üst sınır (12 saat).
  final int planSn;

  /// Serbest (ileri sayan) seans mı?
  final bool serbest;

  /// Sayılmayan toplam süre (duraklatma + dışarıda geçen süre).
  final int haricSn;
  final int cikisSayisi;

  /// Uygulama arka plana geçtiyse o an (karar dönüşte verilir).
  final DateTime? disaridanBeri;

  /// Duraklatıldıysa o an.
  final DateTime? duraklatildi;

  OdakHesap _kopya({
    int? haricSn,
    int? cikisSayisi,
    DateTime? disaridanBeri,
    bool disariTemizle = false,
    DateTime? duraklatildi,
    bool duraklatmaTemizle = false,
  }) => OdakHesap(
    baslangic: baslangic,
    planSn: planSn,
    serbest: serbest,
    haricSn: haricSn ?? this.haricSn,
    cikisSayisi: cikisSayisi ?? this.cikisSayisi,
    disaridanBeri: disariTemizle ? null : (disaridanBeri ?? this.disaridanBeri),
    duraklatildi: duraklatmaTemizle
        ? null
        : (duraklatildi ?? this.duraklatildi),
  );

  /// Şu ana kadar ölçülen süre (saniye). Dışarıdaki ve duraklatılmış süre
  /// sayılmaz; plan süresini aşmaz.
  int olculenSn(DateTime simdi) {
    var bitisAni = simdi;
    if (duraklatildi != null && duraklatildi!.isBefore(bitisAni)) {
      bitisAni = duraklatildi!;
    }
    final gecen = bitisAni.difference(baslangic).inSeconds - haricSn;
    final s = gecen < 0 ? 0 : gecen;
    return s > planSn ? planSn : s;
  }

  int kalanSn(DateTime simdi) => planSn - olculenSn(simdi);

  /// Dışarıda / duraklatılmış süre eklenmiş tahmini bitiş anı.
  DateTime bitis() => baslangic.add(Duration(seconds: planSn + haricSn));

  bool bittiMi(DateTime simdi) => olculenSn(simdi) >= planSn;

  bool get duraklatilmis => duraklatildi != null;

  OdakHesap duraklat(DateTime simdi) =>
      duraklatilmis ? this : _kopya(duraklatildi: simdi);

  OdakHesap devamEt(DateTime simdi) {
    if (!duraklatilmis) return this;
    final ek = simdi.difference(duraklatildi!).inSeconds;
    return _kopya(
      haricSn: haricSn + (ek < 0 ? 0 : ek),
      duraklatmaTemizle: true,
    );
  }

  /// Uygulama arka plana geçti. Kilit mi uygulama değişimi mi, dönüşte belli olur.
  OdakHesap arkaPlanaGecti(DateTime simdi) =>
      disaridanBeri != null ? this : _kopya(disaridanBeri: simdi);

  /// Uygulamaya dönüldü.
  /// [kilitti]: arka plana geçiş ekran kilidinden mi kaynaklandı.
  /// [cikisSayilir]: platform kilidi ayırt edebiliyor mu (web'de false).
  OdakHesap onPlanaDondu(
    DateTime simdi, {
    required bool kilitti,
    bool cikisSayilir = true,
  }) {
    final cikis = disaridanBeri;
    if (cikis == null) return this;
    if (kilitti) return _kopya(disariTemizle: true);
    // Duraklatılmışken dışarı çıkılırsa o süre zaten sayılmıyor.
    if (duraklatilmis) {
      return _kopya(
        disariTemizle: true,
        cikisSayisi: cikisSayilir ? cikisSayisi + 1 : cikisSayisi,
      );
    }
    // Seans dışarıdayken bitmiş olamaz: süre durmuştu.
    final ek = simdi.difference(cikis).inSeconds;
    return _kopya(
      haricSn: haricSn + (ek < 0 ? 0 : ek),
      cikisSayisi: cikisSayilir ? cikisSayisi + 1 : cikisSayisi,
      disariTemizle: true,
    );
  }

  Map<String, Object?> toJson() => {
    'baslangic': baslangic.toUtc().toIso8601String(),
    'planSn': planSn,
    'serbest': serbest,
    'haricSn': haricSn,
    'cikisSayisi': cikisSayisi,
    'disaridanBeri': disaridanBeri?.toUtc().toIso8601String(),
    'duraklatildi': duraklatildi?.toUtc().toIso8601String(),
  };

  factory OdakHesap.fromJson(Map<String, Object?> j) => OdakHesap(
    baslangic: DateTime.parse(j['baslangic']! as String),
    planSn: j['planSn']! as int,
    serbest: (j['serbest'] as bool?) ?? false,
    haricSn: (j['haricSn'] as int?) ?? 0,
    cikisSayisi: (j['cikisSayisi'] as int?) ?? 0,
    disaridanBeri: j['disaridanBeri'] == null
        ? null
        : DateTime.parse(j['disaridanBeri']! as String),
    duraklatildi: j['duraklatildi'] == null
        ? null
        : DateTime.parse(j['duraklatildi']! as String),
  );
}

/// Arka plana geçiş ekran kilidinden mi? Ekranın kapandığı an, uygulamanın
/// arka plana geçtiği ana yeterince yakınsa kilit sayılır.
bool kilitMi(
  DateTime arkaPlanAni,
  DateTime? ekranKapanmaAni, {
  Duration tolerans = const Duration(seconds: 2),
}) {
  if (ekranKapanmaAni == null) return false;
  final fark = ekranKapanmaAni.difference(arkaPlanAni).abs();
  return fark <= tolerans;
}
