import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../core/bicim.dart';
import '../../core/dersler.dart' show Mufredat, maarifIlkYksYili;
import '../../core/kurallar/aktarma.dart';
import '../../core/renkler.dart';
import '../../core/slogan.dart';
import '../../core/tema.dart';
import '../../core/yks_sayaci.dart';
import '../../servisler/odak_servisi.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/sorgular.dart';
import 'dondurma.dart';
import 'gunluk_hedef.dart';
import '../../veri/veritabani.dart';
import '../ortak/bilesenler.dart';
import '../takvim/gorev_islemleri.dart';

class AnaSayfa extends ConsumerWidget {
  const AnaSayfa({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bugun = ref.watch(bugunProvider);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tarihYaz(bugun, gunAdi: true),
                        style: context.yazi.bodyMedium?.copyWith(
                          color: context.renk.onSurfaceVariant,
                        ),
                      ),
                      Text('Bugün', style: context.yazi.headlineLarge),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Ayarlar',
                  onPressed: () => context.push('/ayarlar'),
                  icon: const Icon(Symbols.settings),
                ),
              ],
            ),
            const SizedBox(height: 12),
            YksKarti(
              bugun: bugun,
              maarif: ref.watch(
                ayarProvider.select((a) => a.mufredat == Mufredat.maarif),
              ),
            ),
            const SizedBox(height: 10),
            const SloganSeridi(),
            const SizedBox(height: 12),
            const _MinimumVeSeriler(),
            const SeriKurtarmaKarti(),
            const Baslik('Bugünün görevleri'),
            _BugununGorevleri(bugun: bugun),
            const Baslik('Kısayollar'),
            const _Kisayollar(),
            const SizedBox(height: 20),
            const _OdakButonu(),
          ],
        ),
      ),
    );
  }
}

/// Koyu renkli YKS sayacı kartı.
class YksKarti extends StatelessWidget {
  const YksKarti({super.key, required this.bugun, this.maarif = false});
  final String bugun;

  /// Maarif müfredatı seçildiyse sayaç 2028 YKS'den önceki sınavları atlar.
  final bool maarif;

  @override
  Widget build(BuildContext context) {
    final d = yksDurumu(bugun, enErkenYil: maarif ? maarifIlkYksYili : 0);
    const beyaz = Colors.white;
    final soluk = Colors.white.withValues(alpha: 0.75);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Renkler.lacivert,
        borderRadius: BorderRadius.circular(16),
      ),
      child: d.tarihBelli
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        d.tahmini
                            ? "${d.yil} YKS'ye kalan · tahmini"
                            : "${d.yil} YKS'ye kalan",
                        style: context.yazi.bodyMedium?.copyWith(color: soluk),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        d.kalanGun == 0 ? 'Bugün' : '${d.kalanGun} gün',
                        style: context.yazi.displaySmall?.copyWith(
                          color: beyaz,
                        ),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: Text(
                    d.tahmini
                        ? 'TYT · ${tarihYaz(d.sinav!.tyt)}\n${d.kalanHafta} hafta'
                              '\nÖSYM henüz açıklamadı'
                        : 'TYT · ${tarihYaz(d.sinav!.tyt)}\n${d.kalanHafta} hafta',
                    textAlign: TextAlign.right,
                    style: context.yazi.bodyMedium?.copyWith(
                      color: soluk,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            )
          : Row(
              children: [
                const Icon(Symbols.event, color: beyaz),
                const SizedBox(width: 12),
                Text(
                  '${d.yil} YKS · Tarih bekleniyor',
                  style: context.yazi.titleMedium?.copyWith(color: beyaz),
                ),
              ],
            ),
    );
  }
}

class _MinimumVeSeriler extends ConsumerStatefulWidget {
  const _MinimumVeSeriler();

  @override
  ConsumerState<_MinimumVeSeriler> createState() => _MinimumVeSerilerState();
}

class _MinimumVeSerilerState extends ConsumerState<_MinimumVeSeriler> {
  Timer? _t;

  @override
  void initState() {
    super.initState();
    // Odak sürerken halka canlı ilerlesin (dakikada bir).
    _t = Timer.periodic(const Duration(seconds: 30), (_) {
      if (ref.read(odakProvider).hesap != null && mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sure = ref.watch(bugunSuresiProvider);
    final odak = ref.watch(odakProvider);
    final seri = ref.watch(serilerProvider);
    final canli = (odak.hesap != null && !odak.kaydedildi)
        ? odak.hesap!.olculenSn(DateTime.now()) ~/ 60
        : 0;
    final olculen = sure.toplamDk + canli;
    final hedef = ref.watch(bugunHedefProvider);
    final oran = hedef == 0 ? 0.0 : olculen / hedef;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Kutu(
              padding: EdgeInsets.zero,
              child: Semantics(
                button: true,
                hint: 'Bugünkü hedefi değiştir',
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => hedefSor(context, ref),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                'Günlük hedef',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.yazi.labelMedium,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Symbols.edit,
                              size: 14,
                              color: context.renk.onSurfaceVariant,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Halka(
                          oran: oran,
                          boyut: 92,
                          child: Text(
                            yuzdeYaz(oran > 9.99 ? 9.99 : oran),
                            style: context.yazi.titleLarge,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '${sureYaz(olculen)} / ${sureYaz(hedef)}',
                          textAlign: TextAlign.center,
                          style: context.yazi.bodySmall?.copyWith(
                            color: context.renk.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Kutu(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _SeriSatiri(
                    ikon: Symbols.local_fire_department,
                    renk: Renkler.turuncu,
                    deger: '${seri.calisma} gün',
                    ad: 'Çalışma serisi',
                  ),
                  _SeriSatiri(
                    ikon: Symbols.bedtime,
                    renk: context.koyuMu
                        ? const Color(0xFF91A7FF)
                        : Renkler.lacivert,
                    deger: '${seri.uyku} gün',
                    ad: 'Uyku serisi',
                    onTap: () => context.push('/uyku'),
                  ),
                  _SeriSatiri(
                    ikon: Symbols.ac_unit,
                    renk: Renkler.mavi,
                    deger: '${seri.kalanHak}',
                    ad: 'Dondurma hakkı',
                    onTap: () => dondurmaPenceresi(context),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SeriSatiri extends StatelessWidget {
  const _SeriSatiri({
    required this.ikon,
    required this.renk,
    required this.deger,
    required this.ad,
    this.onTap,
  });
  final IconData ikon;
  final Color renk;
  final String deger;
  final String ad;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Row(
        children: [
          Icon(ikon, color: renk, fill: 1, size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  deger,
                  style: context.yazi.titleMedium?.copyWith(
                    fontFamily: 'SpaceGrotesk',
                  ),
                ),
                Text(
                  ad,
                  style: context.yazi.labelSmall?.copyWith(
                    color: context.renk.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (onTap != null)
            Icon(
              Symbols.chevron_right,
              size: 18,
              color: context.renk.onSurfaceVariant,
            ),
        ],
      ),
    ),
  );
}

class _BugununGorevleri extends ConsumerWidget {
  const _BugununGorevleri({required this.bugun});
  final String bugun;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Etkinlikler (uyku, okul gibi) yapılacaklar listesinde gösterilmez.
    final gorevler = ref
        .watch(gunGorevleriProvider(bugun))
        .value
        ?.where((g) => !g.etkinlik)
        .toList();
    if (gorevler == null) return const SizedBox(height: 60);
    final kayan = ref.watch(kayanGorevlerProvider).value?.length ?? 0;
    if (gorevler.isEmpty) {
      return Kutu(
        child: BosDurum(
          ikon: Symbols.checklist,
          baslik: 'Bugün için görev yok',
          aciklama: 'Takvim sekmesinden görev ya da program ekleyebilirsin.',
          buton: OutlinedButton(
            onPressed: () => context.go('/takvim'),
            child: const Text('Takvime git'),
          ),
        ),
      );
    }
    return Kutu(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          if (kayan > 0)
            ListTile(
              leading: const Icon(Symbols.history, color: Renkler.turuncu),
              title: Text('Önceki günlerden kayan $kayan görev'),
              subtitle: const Text('Eski gününe koy ya da sil'),
              trailing: const Icon(Symbols.chevron_right),
              onTap: () => context.push('/kayan-gorevler'),
            ),
          for (final g in gorevler) GorevSatiri(gorev: g),
        ],
      ),
    );
  }
}

/// Görev satırı: onay kutusu, başlık, saat/ders, aktarma etiketi.
class GorevSatiri extends ConsumerWidget {
  const GorevSatiri({super.key, required this.gorev, this.onTap});
  final Gorev gorev;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = gorev;
    final etiket = aktarmaEtiketi(g.tarih, g.ilkTarih);
    // Konu tekrarı görevinde ders yerine o tekrarda yapılacak iş yazılır.
    final tekrar = g.konuTekrarId != null;
    final alt = [
      if (g.saatDk != null) dakikaSaatYaz(g.saatDk!),
      if (tekrar && g.notMetni != null)
        g.notMetni!
      else if (g.ders != null)
        g.ders!,
      if (g.sureDk != null) sureYaz(g.sureDk!),
    ].join(' · ');
    return CheckboxListTile(
      value: g.yapildi,
      onChanged: (v) =>
          ref.read(veritabaniProvider).gorevYapildi(g, v ?? false),
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: const EdgeInsets.only(left: 8, right: 12),
      title: Text(
        g.baslik,
        style: TextStyle(
          decoration: g.yapildi ? TextDecoration.lineThrough : null,
          color: g.yapildi ? context.renk.onSurfaceVariant : null,
        ),
      ),
      subtitle: (alt.isEmpty && etiket == null && !tekrar)
          ? null
          : Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (alt.isNotEmpty) Text(alt),
                if (tekrar) const Etiket('Konu tekrarı', renk: Renkler.mavi),
                if (etiket != null) Etiket(etiket, renk: Renkler.turuncu),
              ],
            ),
      secondary: onTap == null
          ? (g.alarm
                ? const Icon(Symbols.alarm, size: 20)
                : g.hatirlatici
                ? const Icon(Symbols.notifications, size: 20)
                : null)
          : IconButton(
              tooltip: 'Düzenle',
              onPressed: onTap,
              icon: const Icon(Symbols.edit, size: 20),
            ),
    );
  }
}

class _Kisayollar extends StatelessWidget {
  const _Kisayollar();

  static const _liste = [
    (Symbols.quiz, 'Denemeler', '/denemeler'),
    (Symbols.checklist, 'Konular', '/konular'),
    (Symbols.event_repeat, 'Tekrar', '/konu-tekrari'),
    (Symbols.book_2, 'Kaynaklar', '/kaynaklar'),
    (Symbols.bar_chart, 'İstatistik', '/istatistik'),
    (Symbols.bedtime, 'Uyku', '/uyku'),
  ];

  @override
  Widget build(BuildContext context) {
    // 3 sütun, 2 satır. Geniş ekranda ikon yazının solunda, darda üstünde.
    return LayoutBuilder(
      builder: (context, k) {
        final genislik = (k.maxWidth - 8 * 2) / 3;
        final yanYana = genislik >= 150;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final e in _liste)
              SizedBox(
                width: genislik,
                child: Kutu(
                  padding: yanYana
                      ? const EdgeInsets.symmetric(horizontal: 12, vertical: 14)
                      : const EdgeInsets.symmetric(vertical: 12),
                  onTap: () => context.push(e.$3),
                  child: Flex(
                    direction: yanYana ? Axis.horizontal : Axis.vertical,
                    mainAxisSize: yanYana ? MainAxisSize.max : MainAxisSize.min,
                    mainAxisAlignment: yanYana
                        ? MainAxisAlignment.start
                        : MainAxisAlignment.center,
                    children: [
                      Icon(e.$1, color: context.renk.secondary),
                      SizedBox(width: yanYana ? 8 : 0, height: yanYana ? 0 : 6),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            e.$2,
                            style: yanYana
                                ? context.yazi.labelLarge
                                : context.yazi.labelMedium,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _OdakButonu extends ConsumerWidget {
  const _OdakButonu();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final odak = ref.watch(odakProvider);
    final aktif = odak.hesap != null;
    return SizedBox(
      height: 60,
      child: FilledButton.icon(
        onPressed: () => context.push('/odak'),
        icon: Icon(aktif ? Symbols.timer : Symbols.play_arrow, fill: 1),
        label: Text(
          aktif
              ? (odak.kaydedildi ? 'Mola sürüyor' : 'Odak sürüyor · devam et')
              : 'Odak seansı başlat',
        ),
        style: FilledButton.styleFrom(
          backgroundColor: Renkler.mavi,
          foregroundColor: Colors.white,
          textStyle: context.yazi.titleMedium,
        ),
      ),
    );
  }
}
