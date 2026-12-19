import 'dart:async';
import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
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
const panelYuksekligi = 270.0; // hızlı ekleme paneli (tahmini)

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

class SaatIzgarasiDurumu extends ConsumerState<SaatIzgarasi> {
  late final String _capa = _sayfaCapasi(widget.odak);
  late final _yatay = PageController(initialPage: _taban);
  late final _baslik = PageController(initialPage: _taban);
  final _dikey = ScrollController();
  final _dikeyAnahtar = GlobalKey();
  int _aktif = _taban;
  late double _h = widget.saatYuksekligi;

  /// Uzun basılıp sürüklenirken soluk gösterilen görevin kimliği.
  final _seciliId = ValueNotifier<String?>(null);

  // İki parmakla yakınlaştırma
  final _parmaklar = <int, Offset>{};
  double? _ilkMesafe;
  double _ilkH = 0;

  // Sürükleme
  SurukleTuru? _tur;
  Secim? _surukleIlk;
  List<String> _surukleGunler = const [];
  double _surukleW = 1;
  Offset _isaretci = Offset.zero;
  double _kaydirmaFarki = 0;
  Timer? _kenarZamanlayici;
  double _kenarHiz = 0;

  int get _n => widget.gunSayisi;

  String _sayfaCapasi(String gun) => _n == 7 ? haftaBasi(gun) : gun;
  String sayfaBasi(int i) => gunEkle(_capa, (i - _taban) * _n);
  List<String> sayfaGunleri(int i) {
    final b = sayfaBasi(i);
    return [for (var k = 0; k < _n; k++) gunEkle(b, k)];
  }

  int _sayfaNo(String gun) {
    final f = gunFarki(_capa, gun);
    return _taban + (f >= 0 ? f ~/ _n : -((-f + _n - 1) ~/ _n));
  }

  @override
  void initState() {
    super.initState();
    _yatay.addListener(_basligiEsitle);
    widget.secim.addListener(_secimDegisti);
    WidgetsBinding.instance.addPostFrameCallback((_) => _ilkKaydirma());
  }

  /// Seçim dışarıdan kalkınca (görünüm değişti, panel kapandı) soluk görev
  /// eski hâline döner.
  void _secimDegisti() {
    final s = widget.secim.value;
    if (s == null || s.taslak) _seciliId.value = null;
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
      if ((hedef - _aktif).abs() == 1) {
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
    widget.secim.removeListener(_secimDegisti);
    _yatay.dispose();
    _baslik.dispose();
    _dikey.dispose();
    _seciliId.dispose();
    super.dispose();
  }

  void _sayfaDegisti(int i) {
    _aktif = i;
    final gunler = sayfaGunleri(i);
    final s = widget.secim.value;
    if (s != null && !s.taslak) _secimiBirak();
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
    widget.secim.value = yeni;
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

  void surukleBasla(
    Secim s,
    SurukleTuru tur,
    List<String> gunler,
    double w, {
    bool titres = false,
  }) {
    if (titres) HapticFeedback.mediumImpact();
    _tur = tur;
    _surukleIlk = s;
    _surukleGunler = gunler;
    _surukleW = w;
    _isaretci = Offset.zero;
    _kaydirmaFarki = 0;
    widget.secim.value = s;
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

  void _hesapla() {
    final ilk = _surukleIlk!;
    final dyDk = (_isaretci.dy + _kaydirmaFarki) / _h * 60;
    final onceki = widget.secim.value;
    Secim yeni;
    switch (_tur!) {
      case SurukleTuru.tasi:
        final bas = yuvarla(ilk.bas + dyDk).clamp(0, 1440 - ilk.sure);
        final i0 = _surukleGunler.indexOf(ilk.gun);
        final i = (i0 + (_isaretci.dx / _surukleW).round()).clamp(
          0,
          _surukleGunler.length - 1,
        );
        yeni = ilk.kopya(bas: bas, gun: _surukleGunler[i]);
      case SurukleTuru.altKenar:
        final son = yuvarla(ilk.bas + ilk.sure + dyDk)
            .clamp(ilk.bas + 15, 1440);
        yeni = ilk.kopya(sure: son - ilk.bas);
      case SurukleTuru.ustKenar:
        final son = ilk.bas + ilk.sure;
        final bas = yuvarla(ilk.bas + dyDk).clamp(0, son - 15);
        yeni = ilk.kopya(bas: bas, sure: son - bas);
      case SurukleTuru.olustur:
        final capa = ilk.bas;
        final simdi = yuvarla(capa + dyDk);
        yeni = simdi >= capa
            ? ilk.kopya(sure: math.max(15, simdi - capa))
            : ilk.kopya(bas: simdi, sure: capa - simdi);
    }
    if (onceki != null &&
        (onceki.bas != yeni.bas ||
            onceki.sure != yeni.sure ||
            onceki.gun != yeni.gun)) {
      HapticFeedback.selectionClick();
    }
    widget.secim.value = yeni;
  }

  /// Parmak ekranın üst ya da alt kenarına gelince ızgara kendiliğinden kayar.
  void _kenarKontrol(Offset global) {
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

  Future<void> surukleBitir() async {
    _kenarZamanlayici?.cancel();
    _kenarZamanlayici = null;
    final tur = _tur;
    final ilk = _surukleIlk;
    _tur = null;
    _surukleIlk = null;
    final s = widget.secim.value;
    if (tur == null || ilk == null || s == null || s.taslak) return;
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
            '${saatAraligi(s.bas, s.sure)}',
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
    final aktifGorevler =
        ref
            .watch(
              aralikGorevleriProvider((aktifGunler.first, aktifGunler.last)),
            )
            .value ??
        const <Gorev>[];
    var enCokTumGun = 0;
    for (final g in aktifGunler) {
      final n = aktifGorevler
          .where((x) => x.tarih == g && x.saatDk == null)
          .length;
      if (n > enCokTumGun) enCokTumGun = n;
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
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (_, i) => _BaslikSayfasi(
                            gunler: sayfaGunleri(i),
                            bugun: widget.bugun,
                            odak: widget.odak,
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
                      child: PageView.builder(
                        controller: _yatay,
                        physics: _ilkMesafe != null
                            ? const NeverScrollableScrollPhysics()
                            : null,
                        onPageChanged: _sayfaDegisti,
                        itemBuilder: (_, i) => _IzgaraSayfasi(
                          ana: this,
                          gunler: sayfaGunleri(i),
                          h: _h,
                        ),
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

/// Üst kısım: gün adları ve tüm gün (saatsiz) görevler.
class _BaslikSayfasi extends ConsumerWidget {
  const _BaslikSayfasi({
    required this.gunler,
    required this.bugun,
    required this.odak,
    required this.gunEtiketi,
    required this.gunAc,
  });
  final List<String> gunler;
  final String bugun;
  final String odak;
  final bool gunEtiketi;
  final ValueChanged<String> gunAc;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gorevler =
        ref.watch(aralikGorevleriProvider((gunler.first, gunler.last))).value ??
        const <Gorev>[];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final g in gunler)
          Expanded(
            child: _BaslikGunu(
              gun: g,
              bugun: g == bugun,
              gunEtiketi: gunEtiketi,
              gorevler: [
                for (final x in gorevler)
                  if (x.tarih == g) x,
              ],
              gunAc: gunAc,
            ),
          ),
      ],
    );
  }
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

/// Izgaranın bir sayfası (1, 3 ya da 7 gün).
class _IzgaraSayfasi extends ConsumerWidget {
  const _IzgaraSayfasi({
    required this.ana,
    required this.gunler,
    required this.h,
  });
  final SaatIzgarasiDurumu ana;
  final List<String> gunler;
  final double h;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gorevler =
        ref.watch(aralikGorevleriProvider((gunler.first, gunler.last))).value ??
        const <Gorev>[];
    final bugunIndeks = gunler.indexOf(ana.widget.bugun);
    return LayoutBuilder(
      builder: (context, k) {
        final w = k.maxWidth / gunler.length;
        final bloklar = <(Gorev, Rect)>[];
        for (var i = 0; i < gunler.length; i++) {
          final gununkiler = [
            for (final g in gorevler)
              if (g.tarih == gunler[i] && g.saatDk != null) g,
          ];
          final yer = bloklariYerlestir([
            for (final g in gununkiler)
              Blok(g.id, g.saatDk!, gorunenSon(g.saatDk!, g.sureDk)),
          ]);
          for (final g in gununkiler) {
            final y = yer[g.id]!;
            final sutunW = w / y.sutunSayisi;
            final ust = _ust + g.saatDk! / 60 * h;
            final yuk = (gorunenSon(g.saatDk!, g.sureDk) - g.saatDk!) / 60 * h;
            bloklar.add((
              g,
              Rect.fromLTWH(
                i * w + y.sutun * sutunW,
                ust,
                sutunW - 2,
                math.max(yuk - 2, 14),
              ),
            ));
          }
        }
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                // Ekran okuyucu dokunuşu konum taşımaz; görev "Görev ekle"
                // düğmesiyle eklenir. Böylece web'de dokunuş yeri doğru kalır.
                excludeFromSemantics: true,
                onTapUp: (d) => ana.bosDokun(
                  gunler[(d.localPosition.dx / w).floor().clamp(
                    0,
                    gunler.length - 1,
                  )],
                  d.localPosition.dy - _ust,
                ),
                onLongPressStart: (d) {
                  final gun =
                      gunler[(d.localPosition.dx / w).floor().clamp(
                        0,
                        gunler.length - 1,
                      )];
                  final dk = (((d.localPosition.dy - _ust) / h * 60) ~/ 15 * 15)
                      .clamp(0, 1440 - 15);
                  ana.surukleBasla(
                    Secim(gun: gun, bas: dk, sure: 15),
                    SurukleTuru.olustur,
                    gunler,
                    w,
                    titres: true,
                  );
                },
                onLongPressMoveUpdate: (d) =>
                    ana.surukleGuncelle(d.offsetFromOrigin, d.globalPosition),
                onLongPressEnd: (_) {
                  ana.surukleBitir();
                  final s = ana.widget.secim.value;
                  if (s != null) ana._gorunurYap(s);
                },
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _IzgaraBoyasi(
                      h: h,
                      gunSayisi: gunler.length,
                      cizgi: context.renk.outline,
                      bugunSutunu: bugunIndeks,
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
                    for (final (g, r) in bloklar)
                      Positioned.fromRect(
                        key: ValueKey(g.id),
                        rect: r,
                        child: _GorevBlogu(
                          gorev: g,
                          ana: ana,
                          gunler: gunler,
                          w: w,
                          soluk: seciliId == g.id,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (bugunIndeks >= 0)
              Positioned.fill(
                child: IgnorePointer(
                  child: _SimdiCizgisi(h: h, sutun: bugunIndeks, w: w),
                ),
              ),
            Positioned.fill(
              child: ValueListenableBuilder<Secim?>(
                valueListenable: ana.widget.secim,
                builder: (_, s, _) {
                  if (s == null || !gunler.contains(s.gun)) {
                    return const SizedBox.shrink();
                  }
                  return Stack(
                    children: [
                      _SeciliBlok(
                        secim: s,
                        ana: ana,
                        gunler: gunler,
                        w: w,
                        h: h,
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Izgaradaki görev bloğu.
class _GorevBlogu extends StatelessWidget {
  const _GorevBlogu({
    required this.gorev,
    required this.ana,
    required this.gunler,
    required this.w,
    required this.soluk,
  });
  final Gorev gorev;
  final SaatIzgarasiDurumu ana;
  final List<String> gunler;
  final double w;
  final bool soluk;

  @override
  Widget build(BuildContext context) {
    final g = gorev;
    final renk = gorevRengi(renk: g.renk, ders: g.ders);
    return Semantics(
      button: true,
      label:
          '${g.baslik}, ${saatAraligi(g.saatDk!, g.sureDk)}'
          '${g.yapildi ? ', tamamlandı' : ''}',
      hint: 'Taşımak için basılı tut',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () => ana.gorevDokun(g),
        onLongPressStart: (_) => ana.surukleBasla(
          Secim.gorevden(g),
          SurukleTuru.tasi,
          gunler,
          w,
          titres: true,
        ),
        onLongPressMoveUpdate: (d) =>
            ana.surukleGuncelle(d.offsetFromOrigin, d.globalPosition),
        onLongPressEnd: (_) => ana.surukleBitir(),
        child: Opacity(
          opacity: soluk ? 0.3 : 1,
          child: _BlokGorunumu(
            baslik: g.baslik,
            saat: saatAraligi(g.saatDk!, g.sureDk),
            renk: renk,
            yapildi: g.yapildi,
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
  });
  final String baslik;
  final String saat;
  final Color renk;
  final bool yapildi;
  final Color? kenar;

  @override
  Widget build(BuildContext context) {
    final zemin = context.renk.surface;
    return Container(
      decoration: BoxDecoration(
        color: yapildi
            ? Color.alphaBlend(renk.withValues(alpha: 0.45), zemin)
            : renk,
        borderRadius: BorderRadius.circular(6),
        border: kenar == null ? null : Border.all(color: kenar!, width: 2),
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
          if (k.maxWidth < 40 && satir > 1) {
            // Çok dar sütun (haftada çakışan görevler): sadece başlık.
            return Text(
              baslik,
              maxLines: satir,
              overflow: TextOverflow.clip,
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

/// Seçili blok (taslak ya da taşınan görev): gövdesi sürüklenir, üst ve alt
/// tutamaçlarla süre değişir.
class _SeciliBlok extends StatelessWidget {
  const _SeciliBlok({
    required this.secim,
    required this.ana,
    required this.gunler,
    required this.w,
    required this.h,
  });
  final Secim secim;
  final SaatIzgarasiDurumu ana;
  final List<String> gunler;
  final double w;
  final double h;

  @override
  Widget build(BuildContext context) {
    final s = secim;
    final i = gunler.indexOf(s.gun);
    final ust = _ust + s.bas / 60 * h;
    final yuk = math.max(s.sure / 60 * h - 2, 14.0);
    final zemin = context.renk.surface;

    Widget tutamac(SurukleTuru tur, {required bool ustte}) => Positioned(
      left: i * w + w / 2 - 22,
      top: ustte ? ust - 22 : ust + yuk - 22,
      width: 44,
      height: 44,
      child: Semantics(
        label: ustte ? 'Başlangıcı değiştir' : 'Bitişi değiştir',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onVerticalDragStart: (_) => ana.surukleBasla(s, tur, gunler, w),
          onVerticalDragUpdate: (d) =>
              ana.surukleEkle(d.delta, d.globalPosition),
          onVerticalDragEnd: (_) => ana.surukleBitir(),
          onVerticalDragCancel: ana.surukleBitir,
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

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: i * w,
          top: ust,
          width: w - 2,
          height: yuk,
          child: GestureDetector(
            onTap: s.taslak ? null : () => ana.gorevDokun(s.gorev!),
            onPanStart: (_) => ana.surukleBasla(s, SurukleTuru.tasi, gunler, w),
            onPanUpdate: (d) => ana.surukleEkle(d.delta, d.globalPosition),
            onPanEnd: (_) => ana.surukleBitir(),
            onPanCancel: ana.surukleBitir,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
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
              ),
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

class _IzgaraBoyasi extends CustomPainter {
  _IzgaraBoyasi({
    required this.h,
    required this.gunSayisi,
    required this.cizgi,
    required this.bugunSutunu,
    required this.bugunZemin,
  });
  final double h;
  final int gunSayisi;
  final Color cizgi;
  final int bugunSutunu;
  final Color bugunZemin;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width / gunSayisi;
    if (bugunSutunu >= 0 && gunSayisi > 1) {
      canvas.drawRect(
        Rect.fromLTWH(bugunSutunu * w, 0, w, size.height),
        Paint()..color = bugunZemin,
      );
    }
    final p = Paint()
      ..color = cizgi
      ..strokeWidth = 1;
    for (var s = 0; s <= 24; s++) {
      final y = _ust + s * h;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
    for (var i = 0; i <= gunSayisi - 1; i++) {
      final x = i * w;
      canvas.drawLine(Offset(x, _ust), Offset(x, size.height - _ust), p);
    }
  }

  @override
  bool shouldRepaint(_IzgaraBoyasi e) =>
      e.h != h ||
      e.gunSayisi != gunSayisi ||
      e.cizgi != cizgi ||
      e.bugunSutunu != bugunSutunu ||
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
