import 'dart:async';
import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bicim.dart';
import '../../core/tema.dart';
import '../../core/zaman.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/veritabani.dart';
import 'gorev_ayrinti.dart';
import 'gorev_islemleri.dart';
import 'hafta_seridi.dart';
import 'pano.dart';
import 'takvim_modeli.dart';

/// Izgarada seçili blok: yeni görev taslağı (gorev boş) ya da var olan görev.
class Secim {
  const Secim({
    this.gorev,
    required this.gun,
    required this.bas,
    required this.sure,
    this.ders,
    this.renk,
    this.baslik = '',
  });

  factory Secim.gorevden(Gorev g) => Secim(
    gorev: g,
    gun: g.tarih,
    bas: g.saatDk!,
    sure: gorunenSon(g.saatDk!, g.sureDk) - g.saatDk!,
  );

  final Gorev? gorev;
  final String gun;
  final int bas;
  final int sure;
  final String? ders;
  final int? renk;
  final String baslik;

  bool get taslak => gorev == null;
  Color get rengi =>
      gorevRengi(renk: gorev?.renk ?? renk, ders: gorev?.ders ?? ders);
  String get yazi =>
      gorev?.baslik ?? (baslik.trim().isEmpty ? '(Başlıksız)' : baslik);

  Secim kopya({
    Gorev? gorev,
    String? gun,
    int? bas,
    int? sure,
    Object? ders = _yok,
    Object? renk = _yok,
    String? baslik,
  }) => Secim(
    gorev: gorev ?? this.gorev,
    gun: gun ?? this.gun,
    bas: bas ?? this.bas,
    sure: sure ?? this.sure,
    ders: ders == _yok ? this.ders : ders as String?,
    renk: renk == _yok ? this.renk : renk as int?,
    baslik: baslik ?? this.baslik,
  );
}

const _yok = Object();

enum SurukleTuru { tasi, ustKenar, altKenar, olustur }

const double _sol = 52; // saat etiketlerinin genişliği
const double _ust = 10; // ızgaranın üst ve alt boşluğu
const double enAzSaat = 32;
const double enCokSaat = 128;
const _taban = 10000; // sonsuz sayfalama için orta sayfa
const panelYuksekligi = 300.0; // hızlı ekleme paneli (tahmini)

/// Gün (1), 3 gün (3) ya da hafta (7) için saatlere bölünmüş takvim.
class SaatIzgarasi extends ConsumerStatefulWidget {
  const SaatIzgarasi({
    super.key,
    required this.gunSayisi,
    required this.odak,
    required this.bugun,
    required this.odakDegisti,
    required this.gunAc,
    required this.secim,
    required this.saatYuksekligi,
    required this.yukseklikDegisti,
  });

  final int gunSayisi;
  final String odak;
  final String bugun;
  final ValueChanged<String> odakDegisti;
  final ValueChanged<String> gunAc;
  final ValueNotifier<Secim?> secim;
  final double saatYuksekligi;
  final ValueChanged<double> yukseklikDegisti;

  @override
  ConsumerState<SaatIzgarasi> createState() => SaatIzgarasiDurumu();
}

/// Sürüklenirken bloğun parmağı izleyen (15 dakikaya yuvarlanmamış) yeri.
/// gun: çapadan kaç gün sonra (ondalıklı), bas ve sure: dakika (ondalıklı).
class _Canli {
  const _Canli(this.gun, this.bas, this.sure);
  final double gun;
  final double bas;
  final double sure;

  static _Canli ara(_Canli a, _Canli b, double t) => _Canli(
    a.gun + (b.gun - a.gun) * t,
    a.bas + (b.bas - a.bas) * t,
    a.sure + (b.sure - a.sure) * t,
  );
}

/// Bir günün görevleri. Aynı haftanın günleri tek sorguyu paylaşır.
List<Gorev> gununGorevleri(WidgetRef ref, String gun) {
  final hepsi =
      ref.watch(aralikGorevleriProvider(haftaAraligi(gun))).value ??
      const <Gorev>[];
  return [
    for (final g in hepsi)
      if (g.tarih == gun) g,
  ];
}

/// Önceki gün başlayıp gece yarısını geçerek bu güne taşan görevler.
List<Gorev> gununDevamlari(WidgetRef ref, String gun) {
  final dun = gunEkle(gun, -1);
  final hepsi =
      ref.watch(aralikGorevleriProvider(haftaAraligi(dun))).value ??
      const <Gorev>[];
  return [
    for (final g in hepsi)
      if (g.tarih == dun &&
          g.saatDk != null &&
          geceyiGecer(g.saatDk!, g.sureDk))
        g,
  ];
}

/// Bir gün sütunundaki görev parçası. Gece yarısını geçen görevin ilk
/// parçası kendi gününde, ikincisi ([devam]) ertesi gün 00:00'da başlar.
class _Parca {
  const _Parca(this.gorev, this.bas, this.son, {this.devam = false});
  final Gorev gorev;
  final int bas;
  final int son;
  final bool devam;

  /// Yerleşim ve anahtar için: aynı görevin iki parçası ayrı tutulur.
  String get anahtar => devam ? '${gorev.id}>' : gorev.id;

  /// İlk parça ve görev ertesi güne taşıyor.
  bool get tasar => !devam && geceyiGecer(gorev.saatDk!, gorev.sureDk);
}

/// Günün içinde olduğu hafta (pazartesi–pazar).
(String, String) haftaAraligi(String gun) {
  final b = haftaBasi(gun);
  return (b, gunEkle(b, 6));
}

/// Seçili blokta sürükleme hemen başlasın (birkaç piksel). Yoksa sayfanın
/// dikey kaydırması (18 piksel) önce davranır ve blok yerine sayfa kayar.
const _kisaKayma = DeviceGestureSettings(touchSlop: 3);

/// Uzun basma biraz kısa: blok daha çabuk tutulur.
const _uzunBasma = Duration(milliseconds: 350);

/// Izgaranın yatay kaydırması. Her öğe bir gün; bırakınca gün sınırına
/// (3 gün ve gün görünümü) ya da pazartesiye (hafta) oturur.
class _GunFizigi extends ScrollPhysics {
  const _GunFizigi({required this.n, required this.adim, super.parent});
  final int n; // ekranda görünen gün
  final int adim; // bir kaydırmada en az kaç gün

  @override
  _GunFizigi applyTo(ScrollPhysics? ancestor) =>
      _GunFizigi(n: n, adim: adim, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(ScrollMetrics p, double hiz) {
    if ((hiz <= 0 && p.pixels <= p.minScrollExtent) ||
        (hiz >= 0 && p.pixels >= p.maxScrollExtent)) {
      return super.createBallisticSimulation(p, hiz);
    }
    final t = toleranceFor(p);
    final oge = p.viewportDimension / n;
    var no = (p.pixels / oge - _taban) / adim;
    if (hiz < -t.velocity) {
      no -= 0.5;
    } else if (hiz > t.velocity) {
      no += 0.5;
    }
    final hedef = (no.roundToDouble() * adim + _taban) * oge;
    if ((hedef - p.pixels).abs() < t.distance) return null;
    return ScrollSpringSimulation(spring, p.pixels, hedef, hiz, tolerance: t);
  }

  @override
  bool get allowImplicitScrolling => false;
}

class SaatIzgarasiDurumu extends ConsumerState<SaatIzgarasi>
    with SingleTickerProviderStateMixin {
  /// 0. öğenin (_taban) günü: haftada pazartesi, diğerlerinde odak günü.
  late final String _capa = _n == 7 ? haftaBasi(widget.odak) : widget.odak;
  late final _yatay = PageController(
    initialPage: _taban,
    viewportFraction: 1 / _n,
  );
  late final _baslik = PageController(
    initialPage: _taban,
    viewportFraction: 1 / _n,
  );
  final _dikey = ScrollController();
  final _dikeyAnahtar = GlobalKey();
  final _yatayAnahtar = GlobalKey();

  /// Ekranın en solundaki günün öğe numarası.
  int _aktif = _taban;
  late double _h = widget.saatYuksekligi;

  /// Uzun basılıp sürüklenirken soluk gösterilen görevin kimliği.
  final _seciliId = ValueNotifier<String?>(null);

  /// Sürüklenen bloğun parmağı izleyen yeri (sürükleme yoksa boş).
  final _canli = ValueNotifier<_Canli?>(null);

  /// Sürüklemenin başladığı gün sütunu: sayfa kaysa da kapanmasın diye.
  final _kaynakGun = ValueNotifier<String?>(null);

  // Bırakınca bloğun 15 dakikalık yerine yumuşakça oturması
  late final _yerlesme = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
  );
  _Canli? _yerlesBas;
  _Canli? _yerlesSon;

  // İki parmakla yakınlaştırma
  final _parmaklar = <int, Offset>{};
  double? _ilkMesafe;
  double _ilkH = 0;

  // Sürükleme
  SurukleTuru? _tur;
  Secim? _surukleIlk;

  /// Taşımada hesabın yapıldığı gün: parmağın tuttuğu parçanın günü.
  String? _surukleTaban;
  double _surukleW = 1;
  double _surukleSayfa = _taban.toDouble();
  Offset _isaretci = Offset.zero;
  double _kaydirmaFarki = 0;
  Timer? _kenarZamanlayici;
  double _kenarHiz = 0;
  Timer? _yanZamanlayici;
  int _yanYon = 0;

  int get _n => widget.gunSayisi;

  /// Bir kaydırmada kaç gün: hafta bütün olarak, diğerleri gün gün.
  int get _adim => _n == 7 ? 7 : 1;

  /// i. öğenin günü (her öğe bir gün).
  String gunu(int i) => gunEkle(_capa, i - _taban);
  double _konum(String gun) => gunFarki(_capa, gun).toDouble();

  /// i. öğeden başlayarak ekranda görünen günler.
  List<String> sayfaGunleri(int i) => [
    for (var k = 0; k < _n; k++) gunu(i + k),
  ];

  /// Günü gösteren ilk öğe: haftada o haftanın pazartesisi.
  int _sayfaNo(String gun) {
    final i = _taban + gunFarki(_capa, gun);
    return _n == 7 ? i - (haftaGunu(gun) - 1) : i;
  }

  /// Yatay kaydırmanın şu anki yeri (öğe cinsinden, ondalıklı).
  double get _sayfa => _yatay.hasClients && _yatay.position.haveDimensions
      ? _yatay.page!
      : _aktif.toDouble();

  @override
  void initState() {
    super.initState();
    _yatay.addListener(_yatayKaydi);
    widget.secim.addListener(_secimDegisti);
    _yerlesme
      ..addListener(_yerlesmeAdimi)
      ..addStatusListener((d) {
        if (d == AnimationStatus.completed) {
          _yerlesBas = null;
          _yerlesSon = null;
          if (_tur == null) _canli.value = null;
        }
      });
    WidgetsBinding.instance.addPostFrameCallback((_) => _ilkKaydirma());
  }

  /// Seçim dışarıdan kalkınca (görünüm değişti, panel kapandı) soluk görev
  /// eski hâline döner.
  void _secimDegisti() {
    final s = widget.secim.value;
    if (s == null || s.taslak) _seciliId.value = null;
    if (s == null && _tur == null) {
      _yerlesme.stop();
      _canli.value = null;
    }
  }

  void _yatayKaydi() {
    _basligiEsitle();
    // Sürüklerken sayfa kenarda kaydıysa blok parmağın altında kalsın.
    if (_tur == SurukleTuru.tasi) _hesapla();
  }

  void _basligiEsitle() {
    if (!_yatay.hasClients || !_baslik.hasClients) return;
    final p = _baslik.position;
    if (p.pixels != _yatay.offset) p.jumpTo(_yatay.offset);
  }

  void _ilkKaydirma() {
    if (!_dikey.hasClients) return;
    final gunler = sayfaGunleri(_aktif);
    final saat = gunler.contains(widget.bugun)
        ? gununDakikasi(DateTime.now()) / 60 - 1.5
        : 7.0;
    final p = _dikey.position;
    p.jumpTo((saat * _h).clamp(p.minScrollExtent, p.maxScrollExtent));
  }

  /// "Bugün" düğmesi: şimdiki saate kaydır.
  void simdiyeGit() {
    if (!_dikey.hasClients) return;
    final p = _dikey.position;
    final y = (gununDakikasi(DateTime.now()) / 60 - 1.5) * _h;
    p.animateTo(
      y.clamp(p.minScrollExtent, p.maxScrollExtent),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void didUpdateWidget(SaatIzgarasi oldWidget) {
    super.didUpdateWidget(oldWidget);
    final eski = oldWidget;
    if (eski.saatYuksekligi != widget.saatYuksekligi && _ilkMesafe == null) {
      _h = widget.saatYuksekligi;
    }
    if (eski.odak != widget.odak &&
        !sayfaGunleri(_aktif).contains(widget.odak) &&
        _yatay.hasClients) {
      final hedef = _sayfaNo(widget.odak);
      if ((hedef - _aktif).abs() <= _n) {
        _yatay.animateToPage(
          hedef,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      } else {
        _yatay.jumpToPage(hedef);
      }
    }
  }

  @override
  void dispose() {
    _kenarZamanlayici?.cancel();
    _yanZamanlayici?.cancel();
    widget.secim.removeListener(_secimDegisti);
    _yerlesme.dispose();
    _yatay.dispose();
    _baslik.dispose();
    _dikey.dispose();
    _seciliId.dispose();
    _canli.dispose();
    _kaynakGun.dispose();
    super.dispose();
  }

  void _sayfaDegisti(int i) {
    // Haftada sadece pazartesiye oturunca sayılır, aradaki günler değil.
    if (_n == 7 && (i - _taban) % 7 != 0) return;
    if (i == _aktif) return;
    _aktif = i;
    final gunler = sayfaGunleri(i);
    final s = widget.secim.value;
    if (_tur == null && s != null && !s.taslak && !gunler.contains(s.gun)) {
      _secimiBirak();
    }
    if (!gunler.contains(widget.odak)) {
      // Haftada aynı gün seçili kalsın (Pazartesi → Pazartesi).
      final odak = _n == 7
          ? gunEkle(gunler.first, haftaGunu(widget.odak) - 1)
          : gunler.first;
      widget.odakDegisti(odak);
    }
    setState(() {});
  }

  void _secimiBirak() {
    widget.secim.value = null;
    _seciliId.value = null;
  }

  // ------------------------------------------------------------ Dokunma

  /// Boş bir saate dokunuldu: taslak oluştur ya da taslağı oraya taşı.
  void bosDokun(String gun, double y) {
    final s = widget.secim.value;
    // Panoda görev varsa dokunulan yere (15 dakikaya yuvarlanır) yapıştır.
    if (s == null && ref.read(panoProvider) != null) {
      final dk = ((y / _h * 60).floor() ~/ 15 * 15).clamp(0, 1440 - 15);
      ref.read(panoProvider.notifier).yapistir(gun: gun, saatDk: dk);
      return;
    }
    if (s != null && !s.taslak) {
      _secimiBirak();
      return;
    }
    final dk = (y / _h * 60).floor();
    final bas = (dk ~/ 60 * 60).clamp(0, 23 * 60);
    final yeni = s == null
        ? Secim(gun: gun, bas: bas, sure: 60)
        : s.kopya(gun: gun, bas: bas.clamp(0, 1440 - s.sure));
    HapticFeedback.selectionClick();
    if (s != null) {
      // Taslak yeni yerine kayarak gider.
      _yerlesBas =
          _canli.value ??
          _Canli(_konum(s.gun), s.bas.toDouble(), s.sure.toDouble());
      _yerlesSon = _Canli(
        _konum(yeni.gun),
        yeni.bas.toDouble(),
        yeni.sure.toDouble(),
      );
      _canli.value = _yerlesBas;
      widget.secim.value = yeni;
      _yerlesme.forward(from: 0);
    } else {
      widget.secim.value = yeni;
    }
    _gorunurYap(yeni);
  }

  /// Taslak panelin arkasında kalmasın diye kaydırır.
  void _gorunurYap(Secim s) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_dikey.hasClients) return;
      final p = _dikey.position;
      final ust = _ust + s.bas / 60 * _h;
      final alt = _ust + (s.bas + s.sure) / 60 * _h;
      final gorunurAlt = p.pixels + p.viewportDimension - panelYuksekligi;
      double? hedef;
      if (alt > gorunurAlt) {
        hedef = alt - p.viewportDimension + panelYuksekligi + 16;
      }
      if (ust < p.pixels) hedef = ust - 16;
      if (hedef != null) {
        p.animateTo(
          hedef.clamp(p.minScrollExtent, p.maxScrollExtent),
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void gorevDokun(Gorev g) {
    final s = widget.secim.value;
    if (s != null && s.taslak) {
      widget.secim.value = null;
    }
    gorevAyrintisi(context, g);
  }

  // ----------------------------------------------------------- Sürükleme

  /// Sürükleme başlar. [kaynak]: hareket bir gün sütununun içinden
  /// başladıysa o gün (sayfa kayarken sütun kapanmasın).
  void surukleBasla(
    Secim s,
    SurukleTuru tur,
    double w, {
    bool titres = false,
    String? kaynak,
  }) {
    if (titres) HapticFeedback.mediumImpact();
    _yerlesme.stop();
    _yerlesBas = null;
    _yerlesSon = null;
    _tur = tur;
    _surukleIlk = s;
    // Ertesi güne taşan görev, kendi günü ekranda değilken (gün görünümü)
    // ertesi gündeki parçasından tutulur.
    final ilkGun = _konum(s.gun);
    final gorunur =
        ilkGun >= _sayfa - _taban - 0.01 &&
        ilkGun <= _sayfa - _taban + _n - 1 + 0.01;
    _surukleTaban =
        kaynak ??
        (gorunur || s.bas + s.sure <= 1440 ? s.gun : gunEkle(s.gun, 1));
    _surukleW = w;
    _surukleSayfa = _sayfa;
    _isaretci = Offset.zero;
    _kaydirmaFarki = 0;
    _kaynakGun.value = kaynak;
    widget.secim.value = s;
    _canli.value = _Canli(_konum(s.gun), s.bas.toDouble(), s.sure.toDouble());
    if (!s.taslak) _seciliId.value = s.gorev!.id;
  }

  /// Uzun basma: başlangıçtan bu yana toplam kayma.
  void surukleGuncelle(Offset toplam, Offset global) {
    if (_tur == null) return;
    _isaretci = toplam;
    _kenarKontrol(global);
    _hesapla();
  }

  /// Sürükleme (pan): son olaydan bu yana kayma.
  void surukleEkle(Offset fark, Offset global) =>
      surukleGuncelle(_isaretci + fark, global);

  /// Parmağın yerinden bloğun canlı yerini ve 15 dakikaya yuvarlanmış
  /// yerini hesaplar. Yuvarlanan yer değişince hafif titreşim.
  void _hesapla() {
    final ilk = _surukleIlk;
    final tur = _tur;
    if (ilk == null || tur == null) return;
    final dyDk = (_isaretci.dy + _kaydirmaFarki) / _h * 60;
    final ilkGun = _konum(ilk.gun);
    final Secim yeni;
    final _Canli canli;
    switch (tur) {
      case SurukleTuru.tasi:
        // Başlangıç, tutulan günün (taban) gece yarısına göre dakika.
        // Eksi değer: görev bir önceki gün başlar ve bu güne taşar (önceki
        // günden taşan parçadan tutulunca). Bitiş ertesi güne geçebilir.
        final taban = _surukleTaban ?? ilk.gun;
        final ilkGoreli = ilk.bas + gunFarki(taban, ilk.gun) * 1440;
        final enErken = ilkGoreli < 0 ? math.min(0, 15 - ilk.sure) : 0;
        final hamGoreli = (ilkGoreli + dyDk).clamp(
          enErken.toDouble(),
          1440.0 - 15,
        );
        final goreli = (((ilkGoreli + dyDk) / 15).round() * 15).clamp(
          enErken,
          1440 - 15,
        );
        // Görünen günlerin dışına çıkmaz; kenarda bekleyince sayfa kayar.
        final sayfa = _sayfa;
        final enAz = sayfa - _taban;
        final enCok = enAz + _n - 1;
        final hamGun =
            (_konum(taban) + _isaretci.dx / _surukleW + sayfa - _surukleSayfa)
                .clamp(enAz, enCok);
        // Sayfa kayarken (kenarda bekleyince) sayfa numarası küsuratlıdır:
        // sınırlar aşağı/yukarı yuvarlanır ki alt sınır üst sınırı geçmesin.
        final gun = hamGun.round().clamp(enAz.floor(), enCok.ceil());
        final dun = goreli < 0 ? 1 : 0;
        yeni = ilk.kopya(
          gun: gunEkle(_capa, gun - dun),
          bas: goreli + dun * 1440,
        );
        // Canlı yer, yuvarlanan yerle aynı güne göre yazılır: bırakınca
        // blok kısa yoldan yerine kayar.
        canli = _Canli(
          hamGun - dun,
          hamGoreli + dun * 1440,
          ilk.sure.toDouble(),
        );
      case SurukleTuru.altKenar:
        // Bitiş ertesi güne geçebilir (en çok 24 saatlik görev).
        final enGec = ilk.bas + enCokSureDk;
        final hamSon = (ilk.bas + ilk.sure + dyDk).clamp(
          ilk.bas + 15.0,
          enGec.toDouble(),
        );
        final son = yuvarla(
          ilk.bas + ilk.sure + dyDk,
          enCok: enGec,
        ).clamp(ilk.bas + 15, enGec);
        yeni = ilk.kopya(sure: son - ilk.bas);
        canli = _Canli(ilkGun, ilk.bas.toDouble(), hamSon - ilk.bas);
      case SurukleTuru.ustKenar:
        final son = ilk.bas + ilk.sure;
        // Başlangıç günün içinde kalır, görev en çok 24 saat sürer.
        final enErken = math.max(0, son - enCokSureDk);
        final enGec = math.max(enErken, math.min(son - 15, 1440 - 15));
        final hamBas = (ilk.bas + dyDk).clamp(
          enErken.toDouble(),
          enGec.toDouble(),
        );
        final bas = yuvarla(ilk.bas + dyDk).clamp(enErken, enGec);
        yeni = ilk.kopya(bas: bas, sure: son - bas);
        canli = _Canli(ilkGun, hamBas, son - hamBas);
      case SurukleTuru.olustur:
        final capa = ilk.bas;
        final ham = (capa + dyDk).clamp(0.0, 1440.0);
        final simdi = yuvarla(capa + dyDk);
        yeni = simdi >= capa
            ? ilk.kopya(sure: math.max(15, simdi - capa))
            : ilk.kopya(bas: simdi, sure: capa - simdi);
        if (ham > capa - 7.5) {
          canli = _Canli(ilkGun, capa.toDouble(), math.max(15.0, ham - capa));
        } else {
          final ust = math.min(ham, capa - 15.0);
          canli = _Canli(ilkGun, ust, capa - ust);
        }
    }
    _canli.value = canli;
    final onceki = widget.secim.value;
    if (onceki == null ||
        onceki.bas != yeni.bas ||
        onceki.sure != yeni.sure ||
        onceki.gun != yeni.gun) {
      if (onceki != null) HapticFeedback.selectionClick();
      widget.secim.value = yeni;
    }
  }

  /// Parmak ekranın üst ya da alt kenarına gelince ızgara kendiliğinden
  /// kayar; taşırken sol ya da sağ kenarda bekleyince sayfa değişir.
  void _kenarKontrol(Offset global) {
    _yanKontrol(global);
    final kutu = _dikeyAnahtar.currentContext?.findRenderObject() as RenderBox?;
    if (kutu == null || !_dikey.hasClients) return;
    final ust = kutu.localToGlobal(Offset.zero).dy;
    final alt = ust + kutu.size.height;
    final panel = widget.secim.value?.taslak == true ? panelYuksekligi : 0;
    _kenarHiz = global.dy < ust + 48
        ? -10
        : global.dy > alt - 48 - panel
        ? 10
        : 0;
    if (_kenarHiz == 0) {
      _kenarZamanlayici?.cancel();
      _kenarZamanlayici = null;
      return;
    }
    _kenarZamanlayici ??= Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (!_dikey.hasClients || _tur == null) return;
      final p = _dikey.position;
      final hedef = (p.pixels + _kenarHiz).clamp(
        p.minScrollExtent,
        p.maxScrollExtent,
      );
      final fark = hedef - p.pixels;
      if (fark == 0) return;
      p.jumpTo(hedef);
      _kaydirmaFarki += fark;
      _hesapla();
    });
  }

  void _yanKontrol(Offset global) {
    final kutu = _yatayAnahtar.currentContext?.findRenderObject() as RenderBox?;
    var yon = 0;
    if (_tur == SurukleTuru.tasi && kutu != null) {
      final sol = kutu.localToGlobal(Offset.zero).dx;
      final sag = sol + kutu.size.width;
      yon = global.dx < sol + 24
          ? -1
          : global.dx > sag - 24
          ? 1
          : 0;
    }
    if (yon == _yanYon) return;
    _yanYon = yon;
    _yanZamanlayici?.cancel();
    _yanZamanlayici = yon == 0
        ? null
        : Timer.periodic(const Duration(milliseconds: 700), (_) {
            if (_tur != SurukleTuru.tasi || !_yatay.hasClients) return;
            HapticFeedback.selectionClick();
            _yatay.animateToPage(
              _aktif + _yanYon * _adim,
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
            );
          });
  }

  /// Bırakınca blok, canlı yerinden 15 dakikalık yerine kayar.
  void _yerles() {
    final c = _canli.value;
    final s = widget.secim.value;
    if (c == null || s == null) {
      _canli.value = null;
      return;
    }
    _yerlesBas = c;
    _yerlesSon = _Canli(_konum(s.gun), s.bas.toDouble(), s.sure.toDouble());
    _yerlesme.forward(from: 0);
  }

  void _yerlesmeAdimi() {
    final a = _yerlesBas;
    final b = _yerlesSon;
    if (a == null || b == null || _tur != null) return;
    _canli.value = _Canli.ara(
      a,
      b,
      Curves.easeOutCubic.transform(_yerlesme.value),
    );
  }

  Future<void> surukleBitir() async {
    _kenarZamanlayici?.cancel();
    _kenarZamanlayici = null;
    _yanZamanlayici?.cancel();
    _yanZamanlayici = null;
    _yanYon = 0;
    final tur = _tur;
    final ilk = _surukleIlk;
    _tur = null;
    _surukleIlk = null;
    _surukleTaban = null;
    _kaynakGun.value = null;
    if (tur == null) return;
    _yerles();
    final s = widget.secim.value;
    if (ilk == null || s == null || s.taslak) return;
    final g = s.gorev!;
    if (s.gun == ilk.gun && s.bas == ilk.bas && s.sure == ilk.sure) return;
    final sure = (s.sure == ilk.sure && g.sureDk == null) ? null : s.sure;
    final db = ref.read(veritabaniProvider);
    await db.gorevZamaniniDegistir(
      g,
      tarih: s.gun,
      saatDk: s.bas,
      sureDk: sure,
    );
    final guncel = g.copyWith(
      tarih: s.gun,
      saatDk: Value(s.bas),
      sureDk: Value(sure),
    );
    if (widget.secim.value?.gorev?.id == g.id) {
      widget.secim.value = s.kopya(gorev: guncel);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 3),
          content: Text(
            '${tarihYaz(s.gun, gunAdi: true, yil: false)} · '
            '${saatAraligi(s.bas, s.sure, uzun: true)}',
          ),
          action: SnackBarAction(
            label: 'Geri al',
            onPressed: () {
              db.gorevZamaniniDegistir(
                g,
                tarih: g.tarih,
                saatDk: g.saatDk!,
                sureDk: g.sureDk,
              );
              _secimiBirak();
            },
          ),
        ),
      );
  }

  // ------------------------------------------------------- Yakınlaştırma

  void _parmakIndi(PointerDownEvent e) {
    _parmaklar[e.pointer] = e.position;
    if (_parmaklar.length == 2) {
      _ilkMesafe = _mesafe();
      _ilkH = _h;
      setState(() {});
    }
  }

  double _mesafe() {
    final l = _parmaklar.values.toList();
    return (l[0].dy - l[1].dy).abs().clamp(24, double.infinity).toDouble();
  }

  void _parmakOynadi(PointerMoveEvent e) {
    if (!_parmaklar.containsKey(e.pointer)) return;
    _parmaklar[e.pointer] = e.position;
    if (_parmaklar.length != 2 || _ilkMesafe == null) return;
    final yeniH = (_ilkH * _mesafe() / _ilkMesafe!).clamp(enAzSaat, enCokSaat);
    if ((yeniH - _h).abs() < 0.5 || !_dikey.hasClients) return;
    // Parmakların ortası aynı saatte kalsın.
    final kutu = _dikeyAnahtar.currentContext?.findRenderObject() as RenderBox?;
    final l = _parmaklar.values.toList();
    final orta =
        (l[0].dy + l[1].dy) / 2 - (kutu?.localToGlobal(Offset.zero).dy ?? 0);
    final p = _dikey.position;
    final icerik = (p.pixels + orta - _ust) / _h;
    setState(() => _h = yeniH);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_dikey.hasClients) return;
      final p = _dikey.position;
      p.jumpTo(
        (icerik * _h + _ust - orta).clamp(p.minScrollExtent, p.maxScrollExtent),
      );
    });
  }

  void _parmakKalkti(PointerEvent e) {
    _parmaklar.remove(e.pointer);
    if (_ilkMesafe != null && _parmaklar.length < 2) {
      _ilkMesafe = null;
      widget.yukseklikDegisti(_h);
      setState(() {});
    }
  }

  // --------------------------------------------------------------- Çizim

  @override
  Widget build(BuildContext context) {
    final aktifGunler = sayfaGunleri(_aktif);
    var enCokTumGun = 0;
    for (final g in aktifGunler) {
      final n = gununGorevleri(ref, g).where((x) => x.saatDk == null).length;
      if (n > enCokTumGun) enCokTumGun = n;
    }
    // Yan haftaların görevleri önceden okunsun: kaydırınca boş görünmesin.
    for (final g in [
      gunEkle(aktifGunler.first, -_adim),
      gunEkle(aktifGunler.last, _adim),
    ]) {
      ref.listen(aralikGorevleriProvider(haftaAraligi(g)), (_, _) {});
    }
    final tumGunSatir = math.min(enCokTumGun, 2);
    final gunEtiketi = _n == 1 ? 0.0 : 56.0;
    final baslikH =
        gunEtiketi + (tumGunSatir == 0 ? 0 : tumGunSatir * 24.0 + 6);
    final cizgi = context.renk.outline;
    if (baslikH > 0) {
      // Başlık sonradan oluşursa ızgaranın sayfasına eşitlenir.
      WidgetsBinding.instance.addPostFrameCallback((_) => _basligiEsitle());
    }

    return Column(
      children: [
        if (_n == 1)
          HaftaSeridi(
            secili: widget.odak,
            bugun: widget.bugun,
            secildi: widget.odakDegisti,
          ),
        // Yükseklik değişirken içerik taşmasın: kırpılır, sonra yerine oturur.
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          height: baslikH,
          clipBehavior: Clip.hardEdge,
          decoration: const BoxDecoration(),
          child: baslikH == 0
              ? null
              : OverflowBox(
                  alignment: Alignment.topCenter,
                  minHeight: baslikH,
                  maxHeight: baslikH,
                  child: Row(
                    children: [
                      const SizedBox(width: _sol),
                      Expanded(
                        child: PageView.builder(
                          controller: _baslik,
                          padEnds: false,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (_, i) => _BaslikOgesi(
                            gun: gunu(i),
                            bugun: widget.bugun,
                            gunEtiketi: gunEtiketi > 0,
                            gunAc: widget.gunAc,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
        if (baslikH > 0) Divider(height: 1, thickness: 1, color: cizgi),
        Expanded(
          child: Listener(
            onPointerDown: _parmakIndi,
            onPointerMove: _parmakOynadi,
            onPointerUp: _parmakKalkti,
            onPointerCancel: _parmakKalkti,
            child: SingleChildScrollView(
              key: _dikeyAnahtar,
              controller: _dikey,
              physics: _ilkMesafe != null
                  ? const NeverScrollableScrollPhysics()
                  : null,
              child: SizedBox(
                height: _h * 24 + _ust * 2,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: _sol,
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: _SaatEtiketleri(
                            h: _h,
                            stil: context.yazi.labelSmall!.copyWith(
                              color: context.renk.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Stack(
                        key: _yatayAnahtar,
                        children: [
                          PageView.builder(
                            controller: _yatay,
                            padEnds: false,
                            pageSnapping: false,
                            physics: _ilkMesafe != null
                                ? const NeverScrollableScrollPhysics()
                                : _GunFizigi(n: _n, adim: _adim),
                            onPageChanged: _sayfaDegisti,
                            itemBuilder: (_, i) =>
                                _GunSutunu(ana: this, gun: gunu(i), h: _h),
                          ),
                          // Seçili blok sayfaların üstünde durur: günler
                          // arasında taşınırken bir sütuna takılmaz.
                          Positioned.fill(child: _SecimKatmani(ana: this)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Üst kısımda bir gün: gün adı ve tüm gün (saatsiz) görevler.
class _BaslikOgesi extends ConsumerWidget {
  const _BaslikOgesi({
    required this.gun,
    required this.bugun,
    required this.gunEtiketi,
    required this.gunAc,
  });
  final String gun;
  final String bugun;
  final bool gunEtiketi;
  final ValueChanged<String> gunAc;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _BaslikGunu(
    gun: gun,
    bugun: gun == bugun,
    gunEtiketi: gunEtiketi,
    gorevler: gununGorevleri(ref, gun),
    gunAc: gunAc,
  );
}

class _BaslikGunu extends StatelessWidget {
  const _BaslikGunu({
    required this.gun,
    required this.bugun,
    required this.gunEtiketi,
    required this.gorevler,
    required this.gunAc,
  });
  final String gun;
  final bool bugun;
  final bool gunEtiketi;
  final List<Gorev> gorevler;
  final ValueChanged<String> gunAc;

  @override
  Widget build(BuildContext context) {
    final tumGun = [
      for (final g in gorevler)
        if (g.saatDk == null) g,
    ];
    // Etkinlikler (uyku, okul gibi) gün durumuna girmez.
    final isaretli = gorevler.where((g) => !g.etkinlik).toList();
    final yapilan = isaretli.where((g) => g.yapildi).length;
    final nokta = durumRengi(
      isaretli.isEmpty ? null : (isaretli.length, yapilan),
    );
    final r = context.renk;
    final cipler = tumGun.length > 2
        ? [tumGun.first, null]
        : tumGun.cast<Gorev?>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (gunEtiketi)
          Semantics(
            container: true,
            button: true,
            label: '${tarihYaz(gun, gunAdi: true)} gününü aç',
            excludeSemantics: true,
            child: InkWell(
              onTap: () => gunAc(gun),
              child: SizedBox(
                height: 56,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      kisaGunler[haftaGunu(gun) - 1],
                      style: context.yazi.labelSmall?.copyWith(
                        color: bugun ? r.primary : r.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: bugun
                          ? BoxDecoration(
                              color: r.primary,
                              shape: BoxShape.circle,
                            )
                          : null,
                      child: Text(
                        '${gunTarihi(gun).day}',
                        style: context.yazi.titleSmall?.copyWith(
                          color: bugun ? r.onPrimary : r.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: nokta ?? Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        for (final g in cipler)
          Padding(
            padding: const EdgeInsets.fromLTRB(1, 2, 1, 2),
            child: g == null
                ? InkWell(
                    onTap: () => gunAc(gun),
                    child: SizedBox(
                      height: 20,
                      child: Text(
                        '+${tumGun.length - 1}',
                        style: context.yazi.labelSmall,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : _TumGunCipi(gorev: g),
          ),
      ],
    );
  }
}

class _TumGunCipi extends StatelessWidget {
  const _TumGunCipi({required this.gorev});
  final Gorev gorev;

  @override
  Widget build(BuildContext context) {
    final renk = gorevRengi(renk: gorev.renk, ders: gorev.ders);
    return Semantics(
      container: true,
      button: true,
      label: '${gorev.baslik}, tüm gün${gorev.yapildi ? ', tamamlandı' : ''}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () => gorevAyrintisi(context, gorev),
        child: Container(
          height: 20,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          alignment: Alignment.centerLeft,
          decoration: BoxDecoration(
            color: gorev.yapildi
                ? Color.alphaBlend(
                    renk.withValues(alpha: 0.45),
                    context.renk.surface,
                  )
                : renk,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            gorev.baslik,
            maxLines: 1,
            overflow: TextOverflow.clip,
            softWrap: false,
            style: TextStyle(
              color: gorev.yapildi ? context.renk.onSurface : Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              decoration: gorev.yapildi ? TextDecoration.lineThrough : null,
            ),
          ),
        ),
      ),
    );
  }
}

/// Izgarada bir gün sütunu: saat çizgileri, görevler, şimdiki zaman.
class _GunSutunu extends ConsumerStatefulWidget {
  const _GunSutunu({required this.ana, required this.gun, required this.h});
  final SaatIzgarasiDurumu ana;
  final String gun;
  final double h;

  @override
  ConsumerState<_GunSutunu> createState() => _GunSutunuState();
}

class _GunSutunuState extends ConsumerState<_GunSutunu>
    with AutomaticKeepAliveClientMixin {
  SaatIzgarasiDurumu get ana => widget.ana;

  // Sürükleme bu sütundan başladıysa sayfa kayınca da açık kalır; yoksa
  // parmağı izleyen hareket yarıda kesilirdi.
  @override
  bool get wantKeepAlive => ana._kaynakGun.value == widget.gun;

  @override
  void initState() {
    super.initState();
    ana._kaynakGun.addListener(updateKeepAlive);
  }

  @override
  void dispose() {
    ana._kaynakGun.removeListener(updateKeepAlive);
    super.dispose();
  }

  int _dakika(double y) =>
      (((y - _ust) / widget.h * 60) ~/ 15 * 15).clamp(0, 1440 - 15);

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final gun = widget.gun;
    final h = widget.h;
    final gorevler = gununGorevleri(ref, gun);
    final bugun = gun == ana.widget.bugun;
    return LayoutBuilder(
      builder: (context, k) {
        final w = k.maxWidth;
        // Bu günün görevleri ve önceki günden gece yarısını geçip taşanlar.
        final parcalar = [
          for (final g in gununDevamlari(ref, gun))
            _Parca(
              g,
              0,
              gorunenSon(g.saatDk!, g.sureDk) - 24 * 60,
              devam: true,
            ),
          for (final g in gorevler)
            if (g.saatDk != null)
              _Parca(
                g,
                g.saatDk!,
                math.min(gorunenSon(g.saatDk!, g.sureDk), 24 * 60),
              ),
        ];
        final yer = bloklariYerlestir(
          [
            for (final p in parcalar)
              Blok(p.anahtar, p.bas, math.max(p.son, p.bas + 15)),
          ],
          esikDk: icIceEsigi(h),
          // Dar sütunda (hafta) girinti en az 8 piksel, geniş sütunda %12.
          girinti: w <= 0 ? 0.12 : math.max(0.12, math.min(0.25, 8 / w)),
        );
        // Çizim sırası: içteki görev üstte kalsın.
        final sirali = [...parcalar]
          ..sort(
            (a, b) => yer[a.anahtar]!.katman.compareTo(yer[b.anahtar]!.katman),
          );
        final bloklar = <(_Parca, Rect, bool)>[
          for (final p in sirali)
            () {
              final y = yer[p.anahtar]!;
              final ust = _ust + p.bas / 60 * h;
              final yuk = (p.son - p.bas) / 60 * h;
              return (
                p,
                Rect.fromLTWH(
                  y.sol * w,
                  ust,
                  math.max(y.genislik * w - 2, 4),
                  math.max(yuk - 2, 14),
                ),
                y.ic,
              );
            }(),
        ];
        return Stack(
          children: [
            Positioned.fill(
              child: RawGestureDetector(
                behavior: HitTestBehavior.opaque,
                // Ekran okuyucu dokunuşu konum taşımaz; görev "Görev ekle"
                // düğmesiyle eklenir. Böylece web'de dokunuş yeri doğru kalır.
                excludeFromSemantics: true,
                gestures: {
                  TapGestureRecognizer:
                      GestureRecognizerFactoryWithHandlers<
                        TapGestureRecognizer
                      >(
                        TapGestureRecognizer.new,
                        (r) =>
                            r.onTapUp = (d) =>
                                ana.bosDokun(gun, d.localPosition.dy - _ust),
                      ),
                  LongPressGestureRecognizer:
                      GestureRecognizerFactoryWithHandlers<
                        LongPressGestureRecognizer
                      >(
                        () => LongPressGestureRecognizer(duration: _uzunBasma),
                        (r) => r
                          ..onLongPressStart = (d) {
                            ana.surukleBasla(
                              Secim(
                                gun: gun,
                                bas: _dakika(d.localPosition.dy),
                                sure: 15,
                              ),
                              SurukleTuru.olustur,
                              w,
                              titres: true,
                              kaynak: gun,
                            );
                          }
                          ..onLongPressMoveUpdate = (d) {
                            ana.surukleGuncelle(
                              d.offsetFromOrigin,
                              d.globalPosition,
                            );
                          }
                          ..onLongPressEnd = (_) {
                            ana.surukleBitir();
                            final s = ana.widget.secim.value;
                            if (s != null) ana._gorunurYap(s);
                          },
                      ),
                },
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _IzgaraBoyasi(
                      h: h,
                      cizgi: context.renk.outline,
                      bugun: bugun && ana._n > 1,
                      bugunZemin: context.renk.primary.withValues(alpha: 0.04),
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: ValueListenableBuilder<String?>(
                valueListenable: ana._seciliId,
                builder: (_, seciliId, _) => Stack(
                  children: [
                    for (final (p, r, ic) in bloklar)
                      Positioned.fromRect(
                        key: ValueKey(p.anahtar),
                        rect: r,
                        child: _GorevBlogu(
                          gorev: p.gorev,
                          ana: ana,
                          w: w,
                          gun: gun,
                          soluk: seciliId == p.gorev.id,
                          ic: ic,
                          devam: p.devam,
                          tasar: p.tasar,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (bugun)
              Positioned.fill(
                child: IgnorePointer(
                  child: _SimdiCizgisi(h: h, sutun: 0, w: w),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Izgaradaki görev bloğu: dokununca ayrıntı, basılı tutunca taşınır.
class _GorevBlogu extends StatelessWidget {
  const _GorevBlogu({
    required this.gorev,
    required this.ana,
    required this.w,
    required this.gun,
    required this.soluk,
    this.ic = false,
    this.devam = false,
    this.tasar = false,
  });
  final Gorev gorev;
  final SaatIzgarasiDurumu ana;
  final double w;

  /// Bloğun çizildiği sütunun günü.
  final String gun;
  final bool soluk;

  /// Başka bir görevin içinde çizilir: zemin renginde ince bir kenarla ayrılır.
  final bool ic;

  /// Önceki günden taşan parça (üst köşeleri düz).
  final bool devam;

  /// Ertesi güne taşan görevin ilk parçası (alt köşeleri düz).
  final bool tasar;

  @override
  Widget build(BuildContext context) {
    final g = gorev;
    final renk = gorevRengi(renk: g.renk, ders: g.ders);
    return Semantics(
      container: true,
      button: true,
      label:
          '${g.baslik}, ${saatAraligi(g.saatDk!, g.sureDk, uzun: true)}'
          '${devam ? ', önceki günden devam ediyor' : ''}'
          '${g.yapildi ? ', tamamlandı' : ''}',
      hint: 'Taşımak için basılı tut',
      excludeSemantics: true,
      onTap: () => ana.gorevDokun(g),
      child: RawGestureDetector(
        gestures: {
          TapGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                TapGestureRecognizer.new,
                (r) => r.onTap = () => ana.gorevDokun(g),
              ),
          LongPressGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
                () => LongPressGestureRecognizer(duration: _uzunBasma),
                (r) => r
                  ..onLongPressStart = (_) {
                    ana.surukleBasla(
                      Secim.gorevden(g),
                      SurukleTuru.tasi,
                      w,
                      titres: true,
                      kaynak: gun,
                    );
                  }
                  ..onLongPressMoveUpdate = (d) {
                    ana.surukleGuncelle(d.offsetFromOrigin, d.globalPosition);
                  }
                  ..onLongPressEnd = (_) {
                    ana.surukleBitir();
                  },
              ),
        },
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 120),
          opacity: soluk ? 0.3 : 1,
          child: _BlokGorunumu(
            baslik: g.baslik,
            saat: saatAraligi(g.saatDk!, g.sureDk),
            renk: renk,
            yapildi: g.yapildi,
            ayrac: ic,
            ustDuz: devam,
            altDuz: tasar,
          ),
        ),
      ),
    );
  }
}

class _BlokGorunumu extends StatelessWidget {
  const _BlokGorunumu({
    required this.baslik,
    required this.saat,
    required this.renk,
    this.yapildi = false,
    this.kenar,
    this.ayrac = false,
    this.ustDuz = false,
    this.altDuz = false,
  });
  final String baslik;
  final String saat;
  final Color renk;
  final bool yapildi;
  final Color? kenar;

  /// Gece yarısında bölünen görevde bölünen kenarın köşeleri düz.
  final bool ustDuz;
  final bool altDuz;

  /// İç içe görevde altındaki görevden ayıran ince zemin renkli kenar.
  final bool ayrac;

  @override
  Widget build(BuildContext context) {
    final zemin = context.renk.surface;
    return Container(
      decoration: BoxDecoration(
        color: yapildi
            ? Color.alphaBlend(renk.withValues(alpha: 0.45), zemin)
            : renk,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(ustDuz ? 0 : 6),
          bottom: Radius.circular(altDuz ? 0 : 6),
        ),
        border: kenar != null
            ? Border.all(color: kenar!, width: 2)
            : ayrac
            ? Border.all(color: zemin, width: 1.5)
            : null,
      ),
      padding: const EdgeInsets.fromLTRB(5, 2, 3, 2),
      child: LayoutBuilder(
        builder: (_, k) {
          final dar = k.maxWidth < 56;
          final stil = TextStyle(
            color: yapildi ? context.renk.onSurface : Colors.white,
            fontSize: dar ? 10.5 : 12,
            height: 1.2,
            fontWeight: FontWeight.w600,
            decoration: yapildi ? TextDecoration.lineThrough : null,
          );
          final satir = ((k.maxHeight) / 14.5).floor();
          if (k.maxWidth < 40) {
            // Çok dar blok (haftada çakışan ya da iç içe görevler): başlık tek
            // satır; kelime harf harf alt satıra bölünmesin.
            return Text(
              baslik,
              maxLines: 1,
              overflow: TextOverflow.clip,
              softWrap: false,
              style: stil,
            );
          }
          if (satir <= 1) {
            return Text(
              dar ? baslik : '$baslik, $saat',
              maxLines: 1,
              overflow: TextOverflow.clip,
              softWrap: false,
              style: stil,
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                child: Text(
                  baslik,
                  maxLines: math.max(1, satir - 1),
                  overflow: TextOverflow.ellipsis,
                  style: stil,
                ),
              ),
              Text(
                saat,
                maxLines: 1,
                overflow: TextOverflow.clip,
                softWrap: false,
                style: stil.copyWith(
                  fontWeight: FontWeight.w400,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Seçili bloğun katmanı: sayfaların üstünde, yatay kaydırmayla birlikte
/// kayar. Sürüklerken blok parmağı izler, bırakınca yerine oturur.
class _SecimKatmani extends StatelessWidget {
  const _SecimKatmani({required this.ana});
  final SaatIzgarasiDurumu ana;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, k) {
      final w = k.maxWidth / ana._n;
      return ListenableBuilder(
        listenable: Listenable.merge([
          ana._yatay,
          ana.widget.secim,
          ana._canli,
        ]),
        builder: (context, _) {
          final s = ana.widget.secim.value;
          if (s == null) return const SizedBox.shrink();
          final c =
              ana._canli.value ??
              _Canli(ana._konum(s.gun), s.bas.toDouble(), s.sure.toDouble());
          final x = (_taban + c.gun - ana._sayfa) * w;
          final son = c.bas + c.sure;
          // Gece yarısını geçen seçim: ikinci parça ertesi günün başında.
          final parcalar = [
            (
              x,
              _ust + c.bas / 60 * ana._h,
              math.max((math.min(son, 1440) - c.bas) / 60 * ana._h - 2, 14.0),
            ),
            if (son > 1440)
              (x + w, _ust, math.max((son - 1440) / 60 * ana._h - 2, 14.0)),
          ];
          if (!parcalar.any((p) => p.$1 > -w && p.$1 < k.maxWidth)) {
            return const SizedBox.shrink();
          }
          return _SeciliBlok(secim: s, ana: ana, parcalar: parcalar, w: w);
        },
      );
    },
  );
}

/// Seçili blok (taslak ya da taşınan görev): gövdesi sürüklenir, üst ve alt
/// tutamaçlarla süre değişir.
class _SeciliBlok extends StatelessWidget {
  const _SeciliBlok({
    required this.secim,
    required this.ana,
    required this.parcalar,
    required this.w,
  });
  final Secim secim;
  final SaatIzgarasiDurumu ana;

  /// Bloğun parçaları: (sol, üst, yükseklik). Gece yarısını geçen görevde
  /// ikinci parça ertesi günün sütununda.
  final List<(double, double, double)> parcalar;
  final double w;

  @override
  Widget build(BuildContext context) {
    final s = secim;
    final zemin = context.renk.surface;

    final (x, ust, _) = parcalar.first;
    final (sx, sUst, sYuk) = parcalar.last;
    Widget tutamac(SurukleTuru tur, {required bool ustte}) => Positioned(
      key: ValueKey(tur),
      left: (ustte ? x : sx) + w / 2 - 22,
      top: ustte ? ust - 22 : sUst + sYuk - 22,
      width: 44,
      height: 44,
      child: Semantics(
        container: true,
        label: ustte ? 'Başlangıcı değiştir' : 'Bitişi değiştir',
        child: RawGestureDetector(
          behavior: HitTestBehavior.opaque,
          gestures: {
            VerticalDragGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<
                  VerticalDragGestureRecognizer
                >(
                  VerticalDragGestureRecognizer.new,
                  (r) => r
                    ..gestureSettings = _kisaKayma
                    ..dragStartBehavior = DragStartBehavior.down
                    ..onStart = (_) {
                      ana.surukleBasla(s, tur, w);
                    }
                    ..onUpdate = (d) {
                      ana.surukleEkle(d.delta, d.globalPosition);
                    }
                    ..onEnd = (_) {
                      ana.surukleBitir();
                    }
                    ..onCancel = ana.surukleBitir,
                ),
          },
          child: Center(
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: zemin,
                shape: BoxShape.circle,
                border: Border.all(color: s.rengi, width: 3),
              ),
            ),
          ),
        ),
      ),
    );

    final bolunmus = parcalar.length > 1;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Gövde: bütün parçalar tek bir dokunma katmanında. Görev sürüklenirken
        // gece yarısını geçip geçmemesine göre parça sayısı değişse de
        // parmağın tuttuğu hareket kopmaz.
        Positioned.fill(
          child: RawGestureDetector(
            behavior: HitTestBehavior.deferToChild,
            gestures: {
              TapGestureRecognizer:
                  GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                    TapGestureRecognizer.new,
                    (r) => r.onTap = s.taslak
                        ? null
                        : () => ana.gorevDokun(s.gorev!),
                  ),
              PanGestureRecognizer:
                  GestureRecognizerFactoryWithHandlers<PanGestureRecognizer>(
                    PanGestureRecognizer.new,
                    (r) => r
                      ..gestureSettings = _kisaKayma
                      ..dragStartBehavior = DragStartBehavior.down
                      ..onStart = (_) {
                        ana.surukleBasla(s, SurukleTuru.tasi, w);
                      }
                      ..onUpdate = (d) {
                        ana.surukleEkle(d.delta, d.globalPosition);
                      }
                      ..onEnd = (_) {
                        ana.surukleBitir();
                      }
                      ..onCancel = ana.surukleBitir,
                  ),
            },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                for (final (i, (px, pUst, pYuk)) in parcalar.indexed)
                  Positioned(
                    left: px,
                    top: pUst,
                    width: w - 2,
                    height: pYuk,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(bolunmus && i == 1 ? 0 : 6),
                          bottom: Radius.circular(bolunmus && i == 0 ? 0 : 6),
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x40000000),
                            blurRadius: 8,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: _BlokGorunumu(
                        baslik: s.yazi,
                        saat: saatAraligi(s.bas, s.sure),
                        renk: s.rengi,
                        kenar: zemin,
                        altDuz: bolunmus && i == 0,
                        ustDuz: bolunmus && i == 1,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        tutamac(SurukleTuru.ustKenar, ustte: true),
        tutamac(SurukleTuru.altKenar, ustte: false),
      ],
    );
  }
}

/// Şimdiki zaman: bugünün sütununda kırmızı çizgi. Dakikada bir yenilenir.
class _SimdiCizgisi extends StatefulWidget {
  const _SimdiCizgisi({required this.h, required this.sutun, required this.w});
  final double h;
  final int sutun;
  final double w;

  @override
  State<_SimdiCizgisi> createState() => _SimdiCizgisiState();
}

class _SimdiCizgisiState extends State<_SimdiCizgisi> {
  Timer? _z;
  int _dk = gununDakikasi(DateTime.now());

  @override
  void initState() {
    super.initState();
    _z = Timer.periodic(const Duration(seconds: 30), (_) {
      final dk = gununDakikasi(DateTime.now());
      if (dk != _dk) setState(() => _dk = dk);
    });
  }

  @override
  void dispose() {
    _z?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _SimdiBoyasi(
        y: _ust + _dk / 60 * widget.h,
        x: widget.sutun * widget.w,
        w: widget.w,
        renk: const Color(0xFFE5383B),
      ),
    ),
  );
}

class _SimdiBoyasi extends CustomPainter {
  _SimdiBoyasi({
    required this.y,
    required this.x,
    required this.w,
    required this.renk,
  });
  final double y;
  final double x;
  final double w;
  final Color renk;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = renk
      ..strokeWidth = 2;
    canvas.drawLine(Offset(x, y), Offset(x + w, y), p);
    canvas.drawCircle(Offset(x + 1, y), 5, p);
  }

  @override
  bool shouldRepaint(_SimdiBoyasi e) =>
      e.y != y || e.x != x || e.w != w || e.renk != renk;
}

/// Bir gün sütununun saat çizgileri; 3 gün ve haftada bugün hafif boyanır.
class _IzgaraBoyasi extends CustomPainter {
  _IzgaraBoyasi({
    required this.h,
    required this.cizgi,
    required this.bugun,
    required this.bugunZemin,
  });
  final double h;
  final Color cizgi;
  final bool bugun;
  final Color bugunZemin;

  @override
  void paint(Canvas canvas, Size size) {
    if (bugun) {
      canvas.drawRect(Offset.zero & size, Paint()..color = bugunZemin);
    }
    final p = Paint()
      ..color = cizgi
      ..strokeWidth = 1;
    for (var s = 0; s <= 24; s++) {
      final y = _ust + s * h;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
    canvas.drawLine(const Offset(0, _ust), Offset(0, size.height - _ust), p);
  }

  @override
  bool shouldRepaint(_IzgaraBoyasi e) =>
      e.h != h ||
      e.cizgi != cizgi ||
      e.bugun != bugun ||
      e.bugunZemin != bugunZemin;
}

class _SaatEtiketleri extends CustomPainter {
  _SaatEtiketleri({required this.h, required this.stil});
  final double h;
  final TextStyle stil;

  @override
  void paint(Canvas canvas, Size size) {
    for (var s = 1; s < 24; s++) {
      final tp = TextPainter(
        text: TextSpan(text: '${s.toString().padLeft(2, '0')}:00', style: stil),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(size.width - tp.width - 8, _ust + s * h - tp.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(_SaatEtiketleri e) => e.h != h || e.stil != stil;
}
