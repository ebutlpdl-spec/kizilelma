import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bicim.dart';
import '../../core/kurallar/gunluk_hedef.dart';
import '../../core/kurallar/rapor.dart';
import '../../core/renkler.dart';
import '../../core/tema.dart';
import '../../core/zaman.dart';
import '../../servisler/platform_servisi.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/sorgular.dart';
import '../ortak/bilesenler.dart';
import '../soru_kaydi/soru_islemleri.dart';
import 'grafik_bolumu.dart';

/// İstatistik: grafikler (7/30 gün), aylık ısı haritası, haftalık rapor,
/// (Android) ekran süresi.
/// Tahmini puan kartı bilerek yok: kesin katsayılar elimizde değil.
class IstatistikEkrani extends ConsumerStatefulWidget {
  const IstatistikEkrani({super.key});

  @override
  ConsumerState<IstatistikEkrani> createState() => _IstatistikEkraniState();
}

class _IstatistikEkraniState extends ConsumerState<IstatistikEkrani> {
  String? _ay;
  String? _secilenGun;

  @override
  Widget build(BuildContext context) {
    final bugun = ref.watch(bugunProvider);
    final a = ref.watch(ayarProvider);
    final sureler = ref.watch(gunlukSurelerProvider).value ?? const {};
    final sorular = ref.watch(tumSorularProvider).value ?? const [];
    final ay = _ay ?? ayAnahtari(bugun);
    final ozetler = [
      for (final s in sorular)
        SoruOzeti(
          gun: s.gun,
          ders: s.ders,
          konu: s.konu,
          dogru: s.dogru,
          yanlis: s.yanlis,
          bos: s.bos,
          hatalar: {
            'Bilgi eksiği': s.bilgiEksigi,
            'İşlem hatası': s.islemHatasi,
            'Dikkat': s.dikkat,
            'Süre yetmedi': s.sureYetmedi,
          },
        ),
    ];
    final rapor = haftalikRapor(
      bugun: bugun,
      sureler: sureler.map((g, s) => MapEntry(g, s.toplamDk)),
      sorular: ozetler,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('İstatistik')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          GrafikBolumu(sorular: ozetler),
          const Baslik('Aylık görünüm'),
          Kutu(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Önceki ay',
                      onPressed: () => setState(() {
                        _ay = _ayKaydir(ay, -1);
                        _secilenGun = null;
                      }),
                      icon: const Icon(Symbols.chevron_left),
                    ),
                    Expanded(
                      child: Text(
                        ayYaz(ay),
                        textAlign: TextAlign.center,
                        style: context.yazi.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Sonraki ay',
                      onPressed: ay.compareTo(ayAnahtari(bugun)) >= 0
                          ? null
                          : () => setState(() {
                              _ay = _ayKaydir(ay, 1);
                              _secilenGun = null;
                            }),
                      icon: const Icon(Symbols.chevron_right),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                IsiHaritasi(
                  ay: ay,
                  bugun: bugun,
                  sureler: sureler,
                  minimumDk: a.gunlukMinimumDk,
                  enAzGecmisi: a.enAzHedefGecmisi,
                  hedefler: ref.watch(gunlukHedeflerProvider).value ?? const {},
                  secili: _secilenGun,
                  secildi: (g) => setState(() => _secilenGun = g),
                ),
                const SizedBox(height: 10),
                if (_secilenGun != null)
                  Text(
                    '${tarihYaz(_secilenGun!, gunAdi: true)}: ${_gunMetni(sureler[_secilenGun!])}',
                    textAlign: TextAlign.center,
                    style: context.yazi.bodyMedium,
                  )
                else
                  Text(
                    'Bu ay toplam ${sureYaz(sureler.entries.where((e) => e.key.startsWith(ay)).fold(0, (t, e) => t + e.value.toplamDk))}',
                    textAlign: TextAlign.center,
                    style: context.yazi.bodyMedium,
                  ),
                const SizedBox(height: 8),
                const _IsiLejanti(),
              ],
            ),
          ),
          const Baslik('Son 7 gün', sag: Text('önceki 7 güne göre')),
          Kutu(
            child: Column(
              children: [
                _RaporSatiri(
                  ad: 'Çalışma süresi',
                  deger: sureYaz(rapor.bu.sureDk),
                  fark: _sureFarki(rapor.bu.sureDk - rapor.onceki.sureDk),
                  artiIyi: rapor.bu.sureDk >= rapor.onceki.sureDk,
                ),
                const Divider(height: 20),
                _RaporSatiri(
                  ad: 'Çözülen soru',
                  deger: '${rapor.bu.soru}',
                  fark: _isaretli(rapor.bu.soru - rapor.onceki.soru),
                  artiIyi: rapor.bu.soru >= rapor.onceki.soru,
                ),
                const Divider(height: 20),
                _RaporSatiri(
                  ad: 'Doğru oranı',
                  deger: rapor.bu.dogruOrani == null
                      ? '–'
                      : yuzdeYaz(rapor.bu.dogruOrani!),
                  fark:
                      rapor.bu.dogruOrani == null ||
                          rapor.onceki.dogruOrani == null
                      ? null
                      : '${_isaretli(((rapor.bu.dogruOrani! - rapor.onceki.dogruOrani!) * 100).round())} puan',
                  artiIyi:
                      (rapor.bu.dogruOrani ?? 0) >=
                      (rapor.onceki.dogruOrani ?? 0),
                ),
                const Divider(height: 20),
                _BilgiSatiri(
                  ikon: Symbols.trending_down,
                  ad: 'En zayıf konu',
                  deger: rapor.enZayifKonu == null
                      ? 'Yeterli veri yok (bir konuda en az $enZayifKonuEnAzSoru soru)'
                      : '${rapor.enZayifKonu} · doğru ${yuzdeYaz(rapor.enZayifOran!)}',
                ),
                const SizedBox(height: 12),
                _BilgiSatiri(
                  ikon: Symbols.error,
                  ad: 'En sık hata türü',
                  deger: rapor.enSikHata == null
                      ? 'Soru kaydında yanlış sebebi girilmemiş'
                      : '${rapor.enSikHata} · ${rapor.enSikHataSayisi} kez',
                ),
              ],
            ),
          ),
          if (PlatformServisi.ornek.android && a.ekranSuresiGoster) ...[
            const Baslik('Ekran süren'),
            _EkranSuresiKarti(bugun: bugun),
          ],
          const SizedBox(height: 12),
          if (sorular.isEmpty && sureler.isEmpty)
            Text(
              'Henüz kayıt yok. Odak seansı başlattıkça ve soru kaydı girdikçe burası dolar.',
              textAlign: TextAlign.center,
              style: context.yazi.bodyMedium?.copyWith(
                color: context.renk.onSurfaceVariant,
              ),
            ),
          TextButton.icon(
            onPressed: () => context.push('/denemeler'),
            icon: const Icon(Symbols.assignment),
            label: const Text('Deneme netlerin Denemeler ekranında'),
          ),
        ],
      ),
    );
  }

  String _gunMetni(GunSuresi? s) {
    if (s == null || s.toplamDk == 0) return 'çalışma yok';
    final elle = s.elleDk;
    return elle > 0
        ? '${sureYaz(s.toplamDk)} (${sureYaz(elle)} elle)'
        : sureYaz(s.toplamDk);
  }

  String _ayKaydir(String ay, int fark) {
    var y = int.parse(ay.substring(0, 4)),
        m = int.parse(ay.substring(5, 7)) + fark;
    if (m < 1) {
      m = 12;
      y--;
    } else if (m > 12) {
      m = 1;
      y++;
    }
    return '$y-${m.toString().padLeft(2, '0')}';
  }

  String _isaretli(int n) => n > 0 ? '+$n' : (n < 0 ? '−${-n}' : '0');
  String _sureFarki(int dk) =>
      dk == 0 ? '0' : (dk > 0 ? '+${sureYaz(dk)}' : '−${sureYaz(-dk)}');
}

/// Aylık ısı haritası: ayın her günü bir kare, 5 ton.
class IsiHaritasi extends StatelessWidget {
  const IsiHaritasi({
    super.key,
    required this.ay,
    required this.bugun,
    required this.sureler,
    required this.minimumDk,
    this.enAzGecmisi = const {},
    this.hedefler = const {},
    this.secili,
    this.secildi,
  });
  final String ay;
  final String bugun;
  final Map<String, GunSuresi> sureler;
  final int minimumDk;

  /// En az hedefin eski değerleri (geçmiş günler onlarla sayılır).
  final Map<String, int> enAzGecmisi;

  /// Günlerin kendi hedefleri; yazılmamış günde [minimumDk] geçerli.
  final Map<String, int> hedefler;
  final String? secili;
  final ValueChanged<String>? secildi;

  @override
  Widget build(BuildContext context) {
    final ilk = '$ay-01';
    final bosluk = haftaGunu(ilk) - 1;
    final t = gunTarihi(ilk);
    final gunSayisi = DateTime.utc(t.year, t.month + 1, 0).day;
    final tonlar = isiTonlari(context);
    return Column(
      children: [
        Row(
          children: [
            for (final g in kisaGunler)
              Expanded(
                child: Text(
                  g,
                  textAlign: TextAlign.center,
                  style: context.yazi.labelSmall,
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
          ),
          itemCount: bosluk + gunSayisi,
          itemBuilder: (_, i) {
            if (i < bosluk) return const SizedBox.shrink();
            final gunNo = i - bosluk + 1;
            final gun = '$ay-${gunNo.toString().padLeft(2, '0')}';
            final gelecek = gun.compareTo(bugun) > 0;
            final dk = sureler[gun]?.toplamDk ?? 0;
            final ton = isiTonu(
              dk,
              gununHedefi(gun, hedefler, minimumDk, enAzGecmisi),
            );
            final bugunMu = gun == bugun;
            final secilen = gun == secili;
            return Semantics(
              label:
                  '${tarihYaz(gun)}: ${dk == 0 ? 'çalışma yok' : sureYaz(dk)}',
              button: !gelecek,
              child: GestureDetector(
                onTap: gelecek || secildi == null ? null : () => secildi!(gun),
                child: Container(
                  decoration: BoxDecoration(
                    color: gelecek ? Colors.transparent : tonlar[ton],
                    borderRadius: BorderRadius.circular(6),
                    border: bugunMu || secilen
                        ? Border.all(color: context.renk.onSurface, width: 2)
                        : gelecek
                        ? Border.all(color: context.renk.outline)
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$gunNo',
                    style: context.yazi.labelSmall?.copyWith(
                      color: ton >= 3 && !gelecek
                          ? Colors.white
                          : context.renk.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Tek renk (mavi), açıktan koyuya 5 ton. Koyu modda kendi tonları.
List<Color> isiTonlari(BuildContext context) => context.koyuMu
    ? [
        const Color(0xFF22273B),
        const Color(0xFF2B3A78),
        const Color(0xFF3B52B5),
        const Color(0xFF5C7CFA),
        const Color(0xFF91A7FF),
      ]
    : [
        const Color(0xFFEEF0F5),
        const Color(0xFFD0DBFF),
        const Color(0xFF91A7FF),
        const Color(0xFF4C6EF5),
        const Color(0xFF2B44B0),
      ];

class _IsiLejanti extends StatelessWidget {
  const _IsiLejanti();

  @override
  Widget build(BuildContext context) {
    final tonlar = isiTonlari(context);
    final kucuk = context.yazi.labelSmall?.copyWith(
      color: context.renk.onSurfaceVariant,
    );
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Az', style: kucuk),
            const SizedBox(width: 6),
            for (final r in tonlar)
              Container(
                width: 14,
                height: 14,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: r,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            const SizedBox(width: 6),
            Text('Çok', style: kucuk),
          ],
        ),
        const SizedBox(height: 2),
        Text('Renkler o günün hedefine göre', style: kucuk),
      ],
    );
  }
}

class _RaporSatiri extends StatelessWidget {
  const _RaporSatiri({
    required this.ad,
    required this.deger,
    this.fark,
    required this.artiIyi,
  });
  final String ad;
  final String deger;
  final String? fark;
  final bool artiIyi;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(ad, style: context.yazi.bodyLarge)),
      Text(
        deger,
        style: context.yazi.titleMedium?.copyWith(fontFamily: 'SpaceGrotesk'),
      ),
      if (fark != null) ...[
        const SizedBox(width: 8),
        SizedBox(
          width: 88,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (!fark!.startsWith('0'))
                Icon(
                  artiIyi ? Symbols.arrow_upward : Symbols.arrow_downward,
                  size: 16,
                  color: artiIyi ? Renkler.yesil : Renkler.turuncu,
                ),
              Flexible(
                child: Text(
                  fark!,
                  style: context.yazi.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ],
    ],
  );
}

class _BilgiSatiri extends StatelessWidget {
  const _BilgiSatiri({
    required this.ikon,
    required this.ad,
    required this.deger,
  });
  final IconData ikon;
  final String ad;
  final String deger;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(ikon, size: 20, color: context.renk.onSurfaceVariant),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(ad, style: context.yazi.labelLarge),
            Text(deger, style: context.yazi.bodyMedium),
          ],
        ),
      ),
    ],
  );
}

/// Android: kişinin kendi bugünkü ekran süresi. Sadece bu cihazda gösterilir.
class _EkranSuresiKarti extends StatefulWidget {
  const _EkranSuresiKarti({required this.bugun});
  final String bugun;

  @override
  State<_EkranSuresiKarti> createState() => _EkranSuresiKartiState();
}

class _EkranSuresiKartiState extends State<_EkranSuresiKarti>
    with WidgetsBindingObserver {
  bool? _izin;
  int? _dk;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _yukle();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    // Ayarlardan izin verip dönünce yenile.
    if (s == AppLifecycleState.resumed) _yukle();
  }

  Future<void> _yukle() async {
    final p = PlatformServisi.ornek;
    final izin = await p.ekranSuresiIzniVar();
    final dk = izin
        ? await p.bugunEkranSuresiDk(gunBaslangici(widget.bugun))
        : null;
    if (!mounted) return;
    setState(() {
      _izin = izin;
      _dk = dk;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_izin == null) return const SizedBox.shrink();
    return Kutu(
      child: _izin!
          ? Row(
              children: [
                const Icon(Symbols.smartphone),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Bugün telefonda geçen süre',
                    style: context.yazi.bodyLarge,
                  ),
                ),
                Text(
                  _dk == null ? '–' : sureYaz(_dk!),
                  style: context.yazi.titleMedium?.copyWith(
                    fontFamily: 'SpaceGrotesk',
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Ekran süreni görmek için "Kullanım erişimi" izni gerekiyor. Bu bilgi sadece sana görünür, hiçbir yere gönderilmez.',
                  style: context.yazi.bodyMedium,
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: PlatformServisi.ornek.ekranSuresiAyariniAc,
                  child: const Text('İzin ver'),
                ),
              ],
            ),
    );
  }
}
