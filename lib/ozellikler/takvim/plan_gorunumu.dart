import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../core/bicim.dart';
import '../../core/kurallar/aktarma.dart';
import '../../core/tema.dart';
import '../../core/zaman.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/veritabani.dart';
import 'gorev_ayrinti.dart';
import 'gorev_islemleri.dart';
import 'takvim_modeli.dart';

const _geri = 30;
const _ileri = 180;

/// Plan görünümü: görevi olan günlerin listesi (Google Takvim'deki "Plan").
/// Açılınca bugünden başlar; yukarı kaydırınca geçmiş günler gelir.
class PlanGorunumu extends ConsumerStatefulWidget {
  const PlanGorunumu({super.key, required this.bugun, required this.yeniGorev});
  final String bugun;
  final ValueChanged<String> yeniGorev;

  @override
  ConsumerState<PlanGorunumu> createState() => _PlanGorunumuState();
}

class _PlanGorunumuState extends ConsumerState<PlanGorunumu> {
  final _merkez = UniqueKey();

  @override
  Widget build(BuildContext context) {
    final bas = gunEkle(widget.bugun, -_geri);
    final son = gunEkle(widget.bugun, _ileri);
    final gorevler =
        ref.watch(aralikGorevleriProvider((bas, son))).value ?? const <Gorev>[];
    final gunlere = <String, List<Gorev>>{};
    for (final g in gorevler) {
      (gunlere[g.tarih] ??= []).add(g);
    }
    final gecmis = [
      for (final g in gunlere.keys)
        if (g.compareTo(widget.bugun) < 0) g,
    ]..sort((a, b) => b.compareTo(a));
    final gelecek = [
      widget.bugun,
      for (final g in gunlere.keys)
        if (g.compareTo(widget.bugun) > 0) g,
    ]..sort();

    Widget gun(String g, String? onceki) {
      final ayDegisti = onceki == null || ayAnahtari(onceki) != ayAnahtari(g);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (ayDegisti)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(
                buyukHarf(ayYaz(ayAnahtari(g))),
                style: context.yazi.titleMedium,
              ),
            ),
          _PlanGunu(
            gun: g,
            bugun: g == widget.bugun,
            gorevler: gunlere[g] ?? const [],
            yeniGorev: widget.yeniGorev,
          ),
        ],
      );
    }

    return CustomScrollView(
      center: _merkez,
      slivers: [
        // Geçmiş günler (bugünden geriye, yukarı doğru).
        SliverList.builder(
          itemCount: gecmis.length,
          itemBuilder: (_, i) =>
              gun(gecmis[i], i + 1 < gecmis.length ? gecmis[i + 1] : null),
        ),
        SliverList.builder(
          key: _merkez,
          itemCount: gelecek.length + 1,
          itemBuilder: (_, i) {
            if (i == gelecek.length) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 120),
                child: Text(
                  'Önümüzdeki $_ileri gün gösteriliyor.',
                  textAlign: TextAlign.center,
                  style: context.yazi.bodySmall,
                ),
              );
            }
            return gun(
              gelecek[i],
              i == 0 ? (gecmis.isEmpty ? null : gecmis.first) : gelecek[i - 1],
            );
          },
        ),
      ],
    );
  }
}

class _PlanGunu extends StatelessWidget {
  const _PlanGunu({
    required this.gun,
    required this.bugun,
    required this.gorevler,
    required this.yeniGorev,
  });
  final String gun;
  final bool bugun;
  final List<Gorev> gorevler;
  final ValueChanged<String> yeniGorev;

  @override
  Widget build(BuildContext context) {
    final r = context.renk;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 12, 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 56,
            child: Column(
              children: [
                Text(
                  kisaGunler[haftaGunu(gun) - 1],
                  style: context.yazi.labelSmall?.copyWith(
                    color: bugun ? r.primary : r.onSurfaceVariant,
                  ),
                ),
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: bugun
                      ? BoxDecoration(color: r.primary, shape: BoxShape.circle)
                      : null,
                  child: Text(
                    '${gunTarihi(gun).day}',
                    style: context.yazi.titleMedium?.copyWith(
                      color: bugun ? r.onPrimary : r.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: gorevler.isEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        alignment: Alignment.centerLeft,
                        minimumSize: const Size.fromHeight(44),
                      ),
                      onPressed: () => yeniGorev(gun),
                      icon: const Icon(Symbols.add),
                      label: const Text('Bugün görev yok · Ekle'),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final g in gorevler)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: _PlanKarti(gorev: g),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _PlanKarti extends ConsumerWidget {
  const _PlanKarti({required this.gorev});
  final Gorev gorev;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = gorev;
    final renk = gorevRengi(renk: g.renk, ders: g.ders);
    final zemin = g.yapildi
        ? Color.alphaBlend(renk.withValues(alpha: 0.45), context.renk.surface)
        : renk;
    final yazi = g.yapildi ? context.renk.onSurface : Colors.white;
    final aktarma = aktarmaEtiketi(g.tarih, g.ilkTarih);
    final alt = [
      g.saatDk == null
          ? 'Tüm gün'
          : saatAraligi(g.saatDk!, g.sureDk, uzun: true),
      ?g.ders,
      ?aktarma,
      if (g.seriId != null) 'tekrarlıyor',
    ].join(' · ');
    return Material(
      color: zemin,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => gorevAyrintisi(context, g),
        child: Row(
          children: [
            if (g.etkinlik)
              SizedBox(
                width: 44,
                height: 48,
                child: Icon(Symbols.event, color: yazi, size: 20),
              )
            else
              Semantics(
                checked: g.yapildi,
                label: g.yapildi ? 'Tamamlandı' : 'Tamamlanmadı',
                child: InkResponse(
                  radius: 22,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    ref.read(veritabaniProvider).gorevYapildi(g, !g.yapildi);
                  },
                  child: SizedBox(
                    width: 44,
                    height: 48,
                    child: Icon(
                      g.yapildi ? Symbols.check_circle : Symbols.circle,
                      color: yazi,
                      size: 22,
                    ),
                  ),
                ),
              ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 8, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      g.baslik,
                      style: context.yazi.titleSmall?.copyWith(
                        color: yazi,
                        decoration: g.yapildi
                            ? TextDecoration.lineThrough
                            : null,
                        decorationColor: yazi,
                      ),
                    ),
                    Text(
                      alt,
                      style: context.yazi.bodySmall?.copyWith(color: yazi),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
