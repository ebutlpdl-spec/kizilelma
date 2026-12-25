import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bicim.dart';
import '../../core/dersler.dart';
import '../../core/renkler.dart';
import '../../core/tema.dart';
import '../../core/zaman.dart';
import '../../veri/saglayicilar.dart';
import '../konular/konular_ekrani.dart' show konuAnahtari;
import '../ortak/bilesenler.dart';
import 'plan_sayfalari.dart';
import 'tekrar_islemleri.dart';

/// Konu tekrarı: Konular gibi TYT/AYT ve ders seçimi; her konunun tekrar
/// durumu ve sıradaki tekrarın günü.
class KonuTekrariEkrani extends ConsumerStatefulWidget {
  const KonuTekrariEkrani({super.key});

  @override
  ConsumerState<KonuTekrariEkrani> createState() => _KonuTekrariEkraniState();
}

class _KonuTekrariEkraniState extends ConsumerState<KonuTekrariEkrani> {
  String _alan = 'TYT';
  late String _ders = dersler('TYT').first;

  /// İçi açık üniteler.
  final _acik = <String>{};

  @override
  Widget build(BuildContext context) {
    final ozetler = ref.watch(tekrarOzetleriProvider);
    final bugun = ref.watch(bugunProvider);
    final mufredat = ref.watch(ayarProvider.select((a) => a.mufredat));
    final haftaSonu = gunEkle(bugun, 6);

    // Bugünkü tekrarlar (bütün dersler).
    var bugunToplam = 0;
    for (final o in ozetler.values) {
      final g = o.durum.siradakiGun;
      if (g != null && g.compareTo(bugun) <= 0) bugunToplam++;
    }

    // Bu dersin konuları: listedekiler ve listede olmayıp tekrarda olanlar.
    final liste = uniteler(_alan, _ders, mufredat: mufredat);
    final listedekiler = {
      for (final u in liste) ...[u.ad, ...u.altlar],
    };
    final onEk = '$_alan|$_ders|';
    final ekstra = [
      for (final e in ozetler.entries)
        if (e.key.startsWith(onEk) &&
            !listedekiler.contains(e.value.tekrar.konu))
          e.value.tekrar.konu,
    ];
    final tekrarda = <(String, TekrarOzeti)>[];
    final biten = <(String, TekrarOzeti)>[];
    for (final k in [...listedekiler, ...ekstra]) {
      final o = ozetler[konuAnahtari(_alan, _ders, k)];
      if (o == null) continue;
      (o.durum.bitti ? biten : tekrarda).add((k, o));
    }
    // Tekrarda olmayanlar: ünite başlığı (konu boş) ve açıksa içindekiler.
    bool planYok(String k) =>
        !ozetler.containsKey(konuAnahtari(_alan, _ders, k));
    final plansiz = <({Unite unite, String? konu})>[];
    for (final u in liste) {
      if (u.altlar.isEmpty) {
        if (planYok(u.ad)) plansiz.add((unite: u, konu: u.ad));
        continue;
      }
      final kalan = [u.ad, ...u.altlar].where(planYok);
      if (kalan.isEmpty) continue;
      plansiz.add((unite: u, konu: null));
      if (_acik.contains(u.ad)) {
        plansiz.addAll([for (final k in kalan) (unite: u, konu: k)]);
      }
    }
    tekrarda.sort(
      (a, b) => a.$2.durum.siradakiGun!.compareTo(b.$2.durum.siradakiGun!),
    );
    final sirali = [...tekrarda, ...biten];
    final bugunSayi = tekrarda
        .where((e) => e.$2.durum.siradakiGun!.compareTo(bugun) <= 0)
        .length;
    final haftaSayi = tekrarda
        .where((e) => e.$2.durum.siradakiGun!.compareTo(haftaSonu) <= 0)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Konu tekrarı'),
        actions: [
          IconButton(
            tooltip: 'Tekrar aralıkları',
            icon: const Icon(Symbols.tune),
            onPressed: () => varsayilanPlanDuzenle(context),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
            sliver: SliverList.list(
              children: [
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'TYT', label: Text('TYT')),
                    ButtonSegment(value: 'AYT', label: Text('AYT')),
                  ],
                  selected: {_alan},
                  onSelectionChanged: (s) => setState(() {
                    _alan = s.first;
                    _ders = dersler(_alan).first;
                    _acik.clear();
                  }),
                ),
                const SizedBox(height: 4),
                SecimCipleri<String>(
                  secenekler: dersler(_alan),
                  secili: _ders,
                  secildi: (d) => setState(() {
                    _ders = d;
                    _acik.clear();
                  }),
                  yazi: (d) => d,
                ),
                const SizedBox(height: 8),
                Kutu(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(_ders, style: context.yazi.titleMedium),
                          ),
                          Text(
                            '${sirali.length} konu tekrarda',
                            style: context.yazi.bodyMedium?.copyWith(
                              color: context.renk.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: _Sayi('$bugunSayi', 'bugün')),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _Sayi('$haftaSayi', '7 gün içinde'),
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: _Sayi('${biten.length}', 'bitti')),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (bugunToplam > 0) ...[
                  const SizedBox(height: 4),
                  _BilgiSeridi(
                    'Bugünkü $bugunToplam tekrar Ana sayfadaki Bugünün '
                    'görevlerine eklendi.',
                  ),
                ],
                if (ozetler.isEmpty) ...[
                  const SizedBox(height: 4),
                  const _BilgiSeridi(
                    'Çalıştığın bir konuyu Ekle ile tekrara al. Tekrar günü '
                    'gelince görev o günün görevlerine kendiliğinden yazılır.',
                  ),
                ],
                const SizedBox(height: 8),
              ],
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList.builder(
              itemCount: sirali.length + plansiz.length,
              itemBuilder: (_, i) {
                if (i < sirali.length) {
                  final (konu, o) = sirali[i];
                  return _KonuKarti(
                    key: ValueKey('t$konu'),
                    konu: konu,
                    ozet: o,
                    bugun: bugun,
                  );
                }
                final (:unite, :konu) = plansiz[i - sirali.length];
                if (konu == null) {
                  final acik = _acik.contains(unite.ad);
                  return Kutu(
                    key: ValueKey('u${unite.ad}'),
                    onTap: () => setState(() {
                      acik ? _acik.remove(unite.ad) : _acik.add(unite.ad);
                    }),
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(unite.ad, style: context.yazi.titleMedium),
                              Text(
                                '${unite.altlar.length} konu',
                                style: context.yazi.bodyMedium?.copyWith(
                                  color: context.renk.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(acik ? Symbols.expand_less : Symbols.expand_more),
                      ],
                    ),
                  );
                }
                final tumu = unite.altlar.isNotEmpty && konu == unite.ad;
                return _PlansizKart(
                  key: ValueKey('p${unite.ad}|$konu'),
                  konu: tumu ? 'Tümü' : konu,
                  aciklama: tumu
                      ? 'Ünitenin tamamı tek tekrar olur'
                      : 'Tekrar planı yok',
                  icerde: unite.altlar.isNotEmpty,
                  ekle: () async {
                    await ref
                        .read(veritabaniProvider)
                        .konuTekrarEkle(
                          alan: _alan,
                          ders: _ders,
                          konu: konu,
                          bugun: bugun,
                        );
                    if (context.mounted) {
                      bilgiVer(context, '$konu tekrara eklendi.');
                    }
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Sayi extends StatelessWidget {
  const _Sayi(this.deger, this.etiket);
  final String deger;
  final String etiket;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
    decoration: BoxDecoration(
      border: Border.all(color: context.renk.outlineVariant),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          deger,
          style: context.yazi.titleLarge?.copyWith(fontFamily: 'SpaceGrotesk'),
        ),
        Text(
          etiket,
          maxLines: 2,
          style: context.yazi.bodySmall?.copyWith(
            color: context.renk.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}

class _BilgiSeridi extends StatelessWidget {
  const _BilgiSeridi(this.metin);
  final String metin;

  @override
  Widget build(BuildContext context) => Kutu(
    renk: Renkler.mavi.withValues(alpha: context.koyuMu ? 0.18 : 0.08),
    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Symbols.event_available, color: context.renk.primary, size: 22),
        const SizedBox(width: 10),
        Expanded(child: Text(metin, style: context.yazi.bodyMedium)),
      ],
    ),
  );
}

/// Tekrardaki bir konu: kaçıncı tekrar, ne yapılacak / ne zaman, ilerleme.
class _KonuKarti extends StatelessWidget {
  const _KonuKarti({
    super.key,
    required this.konu,
    required this.ozet,
    required this.bugun,
  });
  final String konu;
  final TekrarOzeti ozet;
  final String bugun;

  @override
  Widget build(BuildContext context) {
    final d = ozet.durum;
    final ikincil = context.yazi.bodyMedium?.copyWith(
      color: context.renk.onSurfaceVariant,
    );
    final String alt;
    final Widget etiket;
    if (d.bitti) {
      alt = '${ozet.plan.length} tekrarın hepsi bitti';
      etiket = const Etiket('Tamam', renk: Renkler.yesil);
    } else {
      final k = d.siradaki!;
      final gun = d.siradakiGun!;
      final fark = gunFarki(bugun, gun);
      final is_ = ozet.plan[k].is_;
      if (fark <= 0) {
        alt = '${k + 1}. tekrar${is_.isEmpty ? '' : ' · $is_'}';
        etiket = Etiket(fark == 0 ? 'Bugün' : 'Gecikti', renk: Renkler.turuncu);
      } else {
        alt = '${k + 1}. tekrar · ${tarihYaz(gun, yil: false)}';
        etiket = Etiket(
          fark == 1 ? 'Yarın' : '$fark gün sonra',
          renk: Renkler.mavi,
        );
      }
    }
    return Kutu(
      onTap: () => context.push('/konu-tekrari/${ozet.tekrar.id}'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(konu, style: context.yazi.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      alt,
                      style: ikincil,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              etiket,
            ],
          ),
          const SizedBox(height: 10),
          _Ilerleme(
            toplam: ozet.plan.length,
            yapilan: d.yapilan,
            siradaki: d.siradaki,
          ),
        ],
      ),
    );
  }
}

/// Adım çizgileri: yapılanlar yeşil, sıradaki turuncu, kalanlar gri.
class _Ilerleme extends StatelessWidget {
  const _Ilerleme({
    required this.toplam,
    required this.yapilan,
    required this.siradaki,
  });
  final int toplam;
  final int yapilan;
  final int? siradaki;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$toplam tekrardan $yapilan tanesi yapıldı',
    child: Row(
      children: [
        for (var i = 0; i < toplam; i++)
          Container(
            width: 24,
            height: 6,
            margin: const EdgeInsets.only(right: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              color: i < yapilan
                  ? Renkler.yesil
                  : i == siradaki
                  ? Renkler.turuncu
                  : context.renk.surfaceContainerHighest,
            ),
          ),
      ],
    ),
  );
}

/// Tekrar planı olmayan konu.
class _PlansizKart extends StatelessWidget {
  const _PlansizKart({
    super.key,
    required this.konu,
    required this.aciklama,
    required this.icerde,
    required this.ekle,
  });
  final String konu;
  final String aciklama;

  /// Bir ünitenin içindeyse biraz içeriden başlar.
  final bool icerde;
  final VoidCallback ekle;

  @override
  Widget build(BuildContext context) => Kutu(
    padding: EdgeInsets.fromLTRB(icerde ? 32 : 16, 10, 12, 10),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(konu, style: context.yazi.titleMedium),
              Text(
                aciklama,
                style: context.yazi.bodyMedium?.copyWith(
                  color: context.renk.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton.icon(
          onPressed: ekle,
          icon: const Icon(Symbols.add),
          label: const Text('Ekle'),
        ),
      ],
    ),
  );
}
