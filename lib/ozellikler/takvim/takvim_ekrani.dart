import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../core/bicim.dart';
import '../../core/renkler.dart';
import '../../core/tema.dart';
import '../../core/zaman.dart';
import '../../veri/saglayicilar.dart';
import '../ana_sayfa/ana_sayfa.dart' show GorevSatiri;
import '../ortak/bilesenler.dart';
import 'gorev_duzenle.dart';
import 'gorev_islemleri.dart';

enum Gorunum { gun, hafta, ay }

class TakvimEkrani extends ConsumerStatefulWidget {
  const TakvimEkrani({super.key});

  @override
  ConsumerState<TakvimEkrani> createState() => _TakvimEkraniState();
}

class _TakvimEkraniState extends ConsumerState<TakvimEkrani> {
  Gorunum _gorunum = Gorunum.gun;
  String? _secili;

  @override
  Widget build(BuildContext context) {
    final bugun = ref.watch(bugunProvider);
    final secili = _secili ?? bugun;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Takvim'),
        actions: [
          TextButton.icon(
            onPressed: () => context.push('/programlar'),
            icon: const Icon(Symbols.event_repeat),
            label: const Text('Programlarım'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'gorev_ekle',
        onPressed: () => gorevDuzenle(context, gun: secili),
        icon: const Icon(Symbols.add),
        label: const Text('Görev ekle'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<Gorunum>(
              segments: const [
                ButtonSegment(value: Gorunum.gun, label: Text('Gün')),
                ButtonSegment(value: Gorunum.hafta, label: Text('Hafta')),
                ButtonSegment(value: Gorunum.ay, label: Text('Ay')),
              ],
              selected: {_gorunum},
              onSelectionChanged: (s) => setState(() => _gorunum = s.first),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: switch (_gorunum) {
              Gorunum.gun => _GunGorunumu(
                secili: secili,
                bugun: bugun,
                secildi: (g) => setState(() => _secili = g),
              ),
              Gorunum.hafta => _HaftaGorunumu(
                secili: secili,
                bugun: bugun,
                secildi: (g) => setState(() => _secili = g),
              ),
              Gorunum.ay => _AyGorunumu(
                secili: secili,
                bugun: bugun,
                secildi: (g) => setState(() {
                  _secili = g;
                  _gorunum = Gorunum.gun;
                }),
              ),
            },
          ),
        ],
      ),
    );
  }
}

/// Durum noktası rengi: yeşil hepsi yapıldı, turuncu yapılmayan var.
Color? durumRengi((int, int)? d) {
  if (d == null || d.$1 == 0) return null;
  return d.$2 >= d.$1 ? Renkler.yesil : Renkler.turuncu;
}

/// Hafta şeridi: her günün altında durum noktası.
class HaftaSeridi extends ConsumerWidget {
  const HaftaSeridi({
    super.key,
    required this.secili,
    required this.bugun,
    required this.secildi,
  });
  final String secili;
  final String bugun;
  final ValueChanged<String> secildi;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bas = haftaBasi(secili);
    final son = gunEkle(bas, 6);
    final durum = ref.watch(aralikDurumuProvider((bas, son))).value ?? const {};
    return Row(
      children: [
        IconButton(
          tooltip: 'Önceki hafta',
          onPressed: () => secildi(gunEkle(secili, -7)),
          icon: const Icon(Symbols.chevron_left),
        ),
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Builder(
              builder: (context) {
                final g = gunEkle(bas, i);
                final sec = g == secili;
                final nokta = durumRengi(durum[g]);
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => secildi(g),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: sec
                          ? context.renk.primary.withValues(alpha: 0.12)
                          : null,
                      borderRadius: BorderRadius.circular(12),
                      border: g == bugun
                          ? Border.all(color: context.renk.primary)
                          : null,
                    ),
                    child: Column(
                      children: [
                        Text(kisaGunler[i], style: context.yazi.labelSmall),
                        Text(
                          '${gunTarihi(g).day}',
                          style: context.yazi.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: nokta ?? Colors.transparent,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        IconButton(
          tooltip: 'Sonraki hafta',
          onPressed: () => secildi(gunEkle(secili, 7)),
          icon: const Icon(Symbols.chevron_right),
        ),
      ],
    );
  }
}

class _GunGorunumu extends ConsumerWidget {
  const _GunGorunumu({
    required this.secili,
    required this.bugun,
    required this.secildi,
  });
  final String secili;
  final String bugun;
  final ValueChanged<String> secildi;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gorevler = ref.watch(gunGorevleriProvider(secili)).value;
    return ListView(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 96),
      children: [
        HaftaSeridi(secili: secili, bugun: bugun, secildi: secildi),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
          child: Text(
            tarihYaz(secili, gunAdi: true),
            style: context.yazi.titleMedium,
          ),
        ),
        if (gorevler != null && gorevler.isEmpty)
          const BosDurum(
            ikon: Symbols.event_available,
            baslik: 'Bu gün için görev yok',
            aciklama: '"Görev ekle" ile görev ekleyebilir ya da Programlarım\'dan şablon uygulayabilirsin.',
          ),
        if (gorevler != null && gorevler.isNotEmpty)
          Kutu(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                for (final g in gorevler)
                  GorevSatiri(
                    gorev: g,
                    onTap: () => gorevDuzenle(context, gorev: g, gun: secili),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _HaftaGorunumu extends ConsumerWidget {
  const _HaftaGorunumu({
    required this.secili,
    required this.bugun,
    required this.secildi,
  });
  final String secili;
  final String bugun;
  final ValueChanged<String> secildi;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bas = haftaBasi(secili);
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 96),
      itemCount: 8,
      itemBuilder: (context, i) {
        if (i == 0) {
          return HaftaSeridi(secili: secili, bugun: bugun, secildi: secildi);
        }
        final g = gunEkle(bas, i - 1);
        final gorevler = ref.watch(gunGorevleriProvider(g)).value ?? const [];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 14, 8, 6),
              child: Text(
                tarihYaz(g, gunAdi: true, yil: false) +
                    (g == bugun ? ' · Bugün' : ''),
                style: context.yazi.titleSmall,
              ),
            ),
            if (gorevler.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'Görev yok',
                  style: context.yazi.bodySmall?.copyWith(
                    color: context.renk.onSurfaceVariant,
                  ),
                ),
              )
            else
              Kutu(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Column(
                  children: [
                    for (final gr in gorevler)
                      GorevSatiri(
                        gorev: gr,
                        onTap: () => gorevDuzenle(context, gorev: gr, gun: g),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _AyGorunumu extends ConsumerStatefulWidget {
  const _AyGorunumu({
    required this.secili,
    required this.bugun,
    required this.secildi,
  });
  final String secili;
  final String bugun;
  final ValueChanged<String> secildi;

  @override
  ConsumerState<_AyGorunumu> createState() => _AyGorunumuState();
}

class _AyGorunumuState extends ConsumerState<_AyGorunumu> {
  late String _ay = ayAnahtari(widget.secili);

  String _ayKaydir(int n) {
    final p = _ay.split('-');
    var y = int.parse(p[0]);
    var m = int.parse(p[1]) + n;
    while (m > 12) {
      m -= 12;
      y++;
    }
    while (m < 1) {
      m += 12;
      y--;
    }
    return '$y-${m.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final ilk = '$_ay-01';
    final gunSayisi = gunFarki(ilk, '${_ayKaydir(1)}-01');
    final son = gunEkle(ilk, gunSayisi - 1);
    final durum = ref.watch(aralikDurumuProvider((ilk, son))).value ?? const {};
    final bosluk = haftaGunu(ilk) - 1;
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 96),
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Önceki ay',
              onPressed: () => setState(() => _ay = _ayKaydir(-1)),
              icon: const Icon(Symbols.chevron_left),
            ),
            Expanded(
              child: Text(
                ayYaz(_ay),
                textAlign: TextAlign.center,
                style: context.yazi.titleMedium,
              ),
            ),
            IconButton(
              tooltip: 'Sonraki ay',
              onPressed: () => setState(() => _ay = _ayKaydir(1)),
              icon: const Icon(Symbols.chevron_right),
            ),
          ],
        ),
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
        const SizedBox(height: 6),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
          ),
          itemCount: bosluk + gunSayisi,
          itemBuilder: (context, i) {
            if (i < bosluk) return const SizedBox();
            final g = gunEkle(ilk, i - bosluk);
            final nokta = durumRengi(durum[g]);
            return InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => widget.secildi(g),
              child: Container(
                decoration: BoxDecoration(
                  color: context.renk.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: g == widget.bugun
                        ? context.renk.primary
                        : context.renk.outline,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('${i - bosluk + 1}', style: context.yazi.bodyMedium),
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
            );
          },
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _Aciklama(renk: Renkler.yesil, metin: 'Hepsi yapıldı'),
            const SizedBox(width: 16),
            _Aciklama(renk: Renkler.turuncu, metin: 'Yapılmayan var'),
          ],
        ),
      ],
    );
  }
}

class _Aciklama extends StatelessWidget {
  const _Aciklama({required this.renk, required this.metin});
  final Color renk;
  final String metin;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: renk, shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Text(metin, style: context.yazi.bodySmall),
    ],
  );
}
