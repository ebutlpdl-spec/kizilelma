import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../core/bicim.dart';
import '../../core/tema.dart';
import '../../core/zaman.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/veritabani.dart';
import 'ay_gorunumu.dart';
import 'gorev_ayrinti.dart';
import 'gorev_duzenle.dart';
import 'gorev_islemleri.dart';
import 'hizli_ekle.dart';
import 'mini_ay.dart';
import 'pano.dart';
import 'plan_gorunumu.dart';
import 'saat_izgarasi.dart';
import 'takvim_modeli.dart';

/// Takvimin görünümleri (Google Takvim'deki gibi).
enum Gorunum {
  plan('Plan', Symbols.view_agenda),
  gun('Gün', Symbols.view_day),
  ucGun('3 gün', Symbols.view_column),
  hafta('Hafta', Symbols.view_week),
  ay('Ay', Symbols.calendar_view_month);

  const Gorunum(this.ad, this.ikon);
  final String ad;
  final IconData ikon;

  static Gorunum adindan(String? s) =>
      values.firstWhere((g) => g.name == s, orElse: () => Gorunum.gun);
}

class TakvimEkrani extends ConsumerStatefulWidget {
  const TakvimEkrani({super.key});

  @override
  ConsumerState<TakvimEkrani> createState() => _TakvimEkraniState();
}

class _TakvimEkraniState extends ConsumerState<TakvimEkrani> {
  late Gorunum _gorunum = Gorunum.adindan(
    ref.read(ayarProvider).metin(AyarAnahtari.takvimGorunumu),
  );
  late double _saatH = ref
      .read(ayarProvider)
      .sayi(AyarAnahtari.takvimSaatYuksekligi, 56)
      .toDouble()
      .clamp(enAzSaat, enCokSaat);
  String? _odak;
  bool _miniAy = false;
  final _secim = ValueNotifier<Secim?>(null);
  // Her ızgara türünün kendi durumu var (gün sayısı değişince baştan kurulur).
  final _izgaralar = {
    for (final n in [1, 3, 7]) n: GlobalKey<SaatIzgarasiDurumu>(),
  };
  int _izgaraN = 1;

  @override
  void dispose() {
    _secim.dispose();
    super.dispose();
  }

  void _gorunumSec(Gorunum g) {
    _secim.value = null;
    setState(() => _gorunum = g);
    ref.read(veritabaniProvider).ayarYaz(AyarAnahtari.takvimGorunumu, g.name);
  }

  void _odakDegisti(String g) {
    if (g != _odak) setState(() => _odak = g);
  }

  void _gunAc(String g) {
    _secim.value = null;
    setState(() {
      _odak = g;
      _gorunum = Gorunum.gun;
      _miniAy = false;
    });
  }

  void _bugun() {
    final b = ref.read(bugunProvider);
    setState(() {
      _odak = b;
      _miniAy = false;
    });
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _izgaralar[_izgaraN]?.currentState?.simdiyeGit(),
    );
  }

  void _yeniGorev(String gun) {
    _secim.value = null;
    gorevDuzenle(context, gun: gun);
  }

  Future<void> _ara() async {
    final g = await showSearch<Gorev?>(
      context: context,
      delegate: _GorevArama(ref.read(veritabaniProvider)),
    );
    if (g == null || !mounted) return;
    setState(() {
      _odak = g.tarih;
      if (_gorunum == Gorunum.plan || _gorunum == Gorunum.ay) {
        _gorunum = Gorunum.gun;
      }
    });
    gorevAyrintisi(context, g);
  }

  @override
  Widget build(BuildContext context) {
    final bugun = ref.watch(bugunProvider);
    final odak = _odak ?? bugun;
    final pano = ref.watch(panoProvider);
    // Kopyalayınca seçili görev bırakılır; ilk dokunuş doğrudan yapıştırır.
    ref.listen(panoProvider, (once, simdi) {
      if (once == null && simdi != null) _secim.value = null;
    });
    final izgara = switch (_gorunum) {
      Gorunum.gun => 1,
      Gorunum.ucGun => 3,
      Gorunum.hafta => 7,
      _ => 0,
    };
    if (izgara > 0) _izgaraN = izgara;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 8,
        title: Semantics(
          container: true,
          button: true,
          label: 'Ay takvimini ${_miniAy ? 'kapat' : 'aç'}',
          excludeSemantics: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => setState(() => _miniAy = !_miniAy),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      buyukHarf(ayYaz(ayAnahtari(odak))),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  AnimatedRotation(
                    turns: _miniAy ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(Symbols.arrow_drop_down),
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Görev ara',
            onPressed: _ara,
            icon: const Icon(Symbols.search),
          ),
          IconButton(
            tooltip: 'Bugün',
            onPressed: _bugun,
            icon: _BugunSimgesi(gun: gunTarihi(bugun).day),
          ),
          PopupMenuButton<Object>(
            tooltip: 'Görünüm',
            icon: Icon(_gorunum.ikon),
            onSelected: (s) {
              if (s is Gorunum) {
                _gorunumSec(s);
              } else if (s == 'programlar') {
                context.push('/programlar');
              }
            },
            itemBuilder: (_) => [
              for (final g in Gorunum.values)
                CheckedPopupMenuItem(
                  value: g,
                  checked: g == _gorunum,
                  child: Text(g.ad),
                ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'programlar',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Symbols.event_repeat),
                  title: Text('Programlarım'),
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: ValueListenableBuilder<Secim?>(
        valueListenable: _secim,
        builder: (_, s, _) => s != null || pano != null
            ? const SizedBox.shrink()
            : FloatingActionButton.extended(
                heroTag: 'gorev_ekle',
                onPressed: () => _yeniGorev(odak),
                icon: const Icon(Symbols.edit_calendar),
                label: const Text('Görev ekle'),
              ),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: _miniAy
                    ? MiniAy(
                        secili: odak,
                        bugun: bugun,
                        secildi: (g) => setState(() {
                          _odak = g;
                          _miniAy = false;
                          if (_gorunum == Gorunum.plan) {
                            _gorunum = Gorunum.gun;
                          }
                        }),
                      )
                    : const SizedBox(width: double.infinity),
              ),
              Expanded(
                child: switch (_gorunum) {
                  Gorunum.plan => PlanGorunumu(
                    bugun: bugun,
                    yeniGorev: _yeniGorev,
                  ),
                  Gorunum.ay => AyGorunumu(
                    odak: odak,
                    bugun: bugun,
                    odakDegisti: _odakDegisti,
                    // Panoda görev varsa güne dokunmak oraya yapıştırır.
                    gunAc: (g) => ref.read(panoProvider) != null
                        ? ref.read(panoProvider.notifier).yapistir(gun: g)
                        : _gunAc(g),
                  ),
                  _ => SaatIzgarasi(
                    key: _izgaralar[izgara],
                    gunSayisi: izgara,
                    odak: odak,
                    bugun: bugun,
                    odakDegisti: _odakDegisti,
                    gunAc: _gunAc,
                    secim: _secim,
                    saatYuksekligi: _saatH,
                    yukseklikDegisti: (h) {
                      _saatH = h;
                      ref
                          .read(veritabaniProvider)
                          .ayarYaz(
                            AyarAnahtari.takvimSaatYuksekligi,
                            h.round().toString(),
                          );
                    },
                  ),
                },
              ),
            ],
          ),
          ValueListenableBuilder<Secim?>(
            valueListenable: _secim,
            builder: (_, s, _) => Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOutCubic,
                transitionBuilder: (c, a) => SlideTransition(
                  position: Tween(
                    begin: const Offset(0, 1),
                    end: Offset.zero,
                  ).animate(a),
                  child: c,
                ),
                child: s?.taslak == true
                    ? HizliEkle(key: const ValueKey('hizli'), secim: _secim)
                    : pano != null
                    ? PanoCubugu(
                        key: const ValueKey('pano'),
                        ipucu: switch (_gorunum) {
                          Gorunum.plan => 'Yapıştırmak için Gün, Hafta ya da Ay görünümüne geç.',
                          Gorunum.ay => 'Yapıştırmak için bir güne dokun.',
                          _ => 'Yapıştırmak için boş bir saate dokun.',
                        },
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Takvim simgesi içinde bugünün günü (Google Takvim'deki "Bugün" düğmesi).
class _BugunSimgesi extends StatelessWidget {
  const _BugunSimgesi({required this.gun});
  final int gun;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 24,
    height: 24,
    child: Stack(
      alignment: Alignment.center,
      children: [
        const Icon(Symbols.calendar_today),
        Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(
            '$gun',
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              height: 1,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Görev başlıklarında arama.
class _GorevArama extends SearchDelegate<Gorev?> {
  _GorevArama(this.db) : super(searchFieldLabel: 'Görev ara');
  final Veritabani db;

  @override
  List<Widget> buildActions(BuildContext context) => [
    if (query.isNotEmpty)
      IconButton(
        tooltip: 'Temizle',
        onPressed: () => query = '',
        icon: const Icon(Symbols.close),
      ),
  ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
    tooltip: 'Geri',
    onPressed: () => close(context, null),
    icon: const Icon(Symbols.arrow_back),
  );

  @override
  Widget buildResults(BuildContext context) => _sonuclar(context);

  @override
  Widget buildSuggestions(BuildContext context) => _sonuclar(context);

  Widget _sonuclar(BuildContext context) {
    if (query.trim().isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'Görev başlığından bir kelime yaz.',
          style: context.yazi.bodyMedium,
        ),
      );
    }
    return FutureBuilder<List<Gorev>>(
      future: gorevAra(db, query),
      builder: (context, s) {
        final l = s.data;
        if (l == null) return const SizedBox.shrink();
        if (l.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Sonuç yok.', style: context.yazi.bodyMedium),
          );
        }
        return ListView.builder(
          itemCount: l.length,
          itemBuilder: (_, i) {
            final g = l[i];
            return ListTile(
              leading: RenkNoktasi(gorevRengi(renk: g.renk, ders: g.ders)),
              title: Text(
                g.baslik,
                style: TextStyle(
                  decoration: g.yapildi ? TextDecoration.lineThrough : null,
                ),
              ),
              subtitle: Text(
                [
                  tarihYaz(g.tarih, gunAdi: true),
                  if (g.saatDk != null)
                    saatAraligi(g.saatDk!, g.sureDk, uzun: true),
                ].join(' · '),
              ),
              onTap: () => close(context, g),
            );
          },
        );
      },
    );
  }
}
