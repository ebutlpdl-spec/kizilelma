import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bicim.dart';
import '../../core/tema.dart';
import '../../core/zaman.dart';
import '../../veri/veritabani.dart';
import 'gorev_islemleri.dart';
import 'hafta_seridi.dart';
import 'takvim_modeli.dart';

const _taban = 1200;

/// "2026-12" + n ay
String ayKaydir(String ay, int n) {
  final p = ay.split('-');
  final toplam = int.parse(p[0]) * 12 + int.parse(p[1]) - 1 + n;
  return '${toplam ~/ 12}-${(toplam % 12 + 1).toString().padLeft(2, '0')}';
}

int ayFarki(String a, String b) {
  final x = a.split('-').map(int.parse).toList();
  final y = b.split('-').map(int.parse).toList();
  return (y[0] - x[0]) * 12 + (y[1] - x[1]);
}

/// Ay görünümü: her gün hücresinde görevlerin renkli başlıkları.
/// Sağa-sola kaydırınca ay değişir.
class AyGorunumu extends StatefulWidget {
  const AyGorunumu({
    super.key,
    required this.odak,
    required this.bugun,
    required this.odakDegisti,
    required this.gunAc,
  });
  final String odak;
  final String bugun;
  final ValueChanged<String> odakDegisti;
  final ValueChanged<String> gunAc;

  @override
  State<AyGorunumu> createState() => _AyGorunumuState();
}

class _AyGorunumuState extends State<AyGorunumu> {
  late final String _capa = ayAnahtari(widget.odak);
  late final _sayfa = PageController(initialPage: _taban);
  int _aktif = _taban;

  String _ay(int i) => ayKaydir(_capa, i - _taban);

  @override
  void didUpdateWidget(AyGorunumu oldWidget) {
    super.didUpdateWidget(oldWidget);
    final hedef = _taban + ayFarki(_capa, ayAnahtari(widget.odak));
    if (hedef != _aktif && _sayfa.hasClients) {
      _aktif = hedef;
      _sayfa.jumpToPage(hedef);
    }
  }

  @override
  void dispose() {
    _sayfa.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            for (final g in kisaGunler)
              Expanded(
                child: Text(
                  g,
                  textAlign: TextAlign.center,
                  style: context.yazi.labelSmall?.copyWith(
                    color: context.renk.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ),
      Expanded(
        child: PageView.builder(
          controller: _sayfa,
          onPageChanged: (i) {
            _aktif = i;
            final ay = _ay(i);
            if (ayAnahtari(widget.odak) != ay) {
              widget.odakDegisti(
                ay == ayAnahtari(widget.bugun) ? widget.bugun : '$ay-01',
              );
            }
          },
          itemBuilder: (_, i) =>
              _AySayfasi(ay: _ay(i), bugun: widget.bugun, gunAc: widget.gunAc),
        ),
      ),
    ],
  );
}

class _AySayfasi extends ConsumerWidget {
  const _AySayfasi({
    required this.ay,
    required this.bugun,
    required this.gunAc,
  });
  final String ay;
  final String bugun;
  final ValueChanged<String> gunAc;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ilkGun = '$ay-01';
    final ilk = haftaBasi(ilkGun);
    final ayinGunu = gunFarki(ilkGun, '${ayKaydir(ay, 1)}-01');
    final haftalar = ((gunFarki(ilk, ilkGun) + ayinGunu) / 7).ceil();
    final son = gunEkle(ilk, haftalar * 7 - 1);
    // Bir gün önceden başlanır: gece yarısını geçen görev ertesi günde de
    // görünür (Google Takvim gibi).
    final gorevler =
        ref.watch(aralikGorevleriProvider((gunEkle(ilk, -1), son))).value ??
        const <Gorev>[];
    final gunlere = <String, List<Gorev>>{};
    for (final g in gorevler) {
      (gunlere[g.tarih] ??= []).add(g);
    }
    for (final g in gorevler) {
      if (g.saatDk == null || !geceyiGecer(g.saatDk!, g.sureDk)) continue;
      final l = gunlere[gunEkle(g.tarih, 1)] ??= [];
      // Tüm gün görevlerinden sonra, günün ilk saatli görevi olarak.
      l.insert(l.where((x) => x.saatDk == null).length, g);
    }
    final cizgi = context.renk.outline;
    return Column(
      children: [
        for (var h = 0; h < haftalar; h++)
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var d = 0; d < 7; d++)
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        final g = gunEkle(ilk, h * 7 + d);
                        return DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(color: cizgi),
                              left: d == 0
                                  ? BorderSide.none
                                  : BorderSide(color: cizgi),
                            ),
                          ),
                          child: _AyHucresi(
                            gun: g,
                            buAy: ayAnahtari(g) == ay,
                            bugun: g == bugun,
                            gorevler: gunlere[g] ?? const [],
                            onTap: () => gunAc(g),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _AyHucresi extends StatelessWidget {
  const _AyHucresi({
    required this.gun,
    required this.buAy,
    required this.bugun,
    required this.gorevler,
    required this.onTap,
  });
  final String gun;
  final bool buAy;
  final bool bugun;
  final List<Gorev> gorevler;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = context.renk;
    // Etkinlikler (uyku, okul gibi) ve önceki günden taşan görevler gün
    // durumuna girmez.
    final isaretli = gorevler
        .where((g) => !g.etkinlik && g.tarih == gun)
        .toList();
    final yapilan = isaretli.where((g) => g.yapildi).length;
    final nokta = durumRengi(
      isaretli.isEmpty ? null : (isaretli.length, yapilan),
    );
    return Semantics(
      button: true,
      label:
          '${tarihYaz(gun, gunAdi: true)}, '
          '${gorevler.isEmpty ? 'görev yok' : '${gorevler.length} görev'}',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Opacity(
          opacity: buAy ? 1 : 0.45,
          child: LayoutBuilder(
            builder: (_, k) {
              final sigan = math.max(0, ((k.maxHeight - 26) / 16).floor());
              final fazla = gorevler.length > sigan;
              final gosterilen = fazla
                  ? math.max(0, sigan - 1)
                  : gorevler.length;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 26,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          alignment: Alignment.center,
                          decoration: bugun
                              ? BoxDecoration(
                                  color: r.primary,
                                  shape: BoxShape.circle,
                                )
                              : null,
                          child: Text(
                            '${gunTarihi(gun).day}',
                            style: context.yazi.labelMedium?.copyWith(
                              color: bugun ? r.onPrimary : r.onSurface,
                            ),
                          ),
                        ),
                        if (nokta != null) ...[
                          const SizedBox(width: 2),
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: nokta,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  for (final g in gorevler.take(gosterilen)) _AyCipi(gorev: g),
                  if (fazla && sigan > 0)
                    SizedBox(
                      height: 16,
                      child: Text(
                        '+${gorevler.length - gosterilen}',
                        textAlign: TextAlign.center,
                        style: context.yazi.labelSmall,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _AyCipi extends StatelessWidget {
  const _AyCipi({required this.gorev});
  final Gorev gorev;

  @override
  Widget build(BuildContext context) {
    final renk = gorevRengi(renk: gorev.renk, ders: gorev.ders);
    return Container(
      height: 14,
      margin: const EdgeInsets.fromLTRB(2, 0, 2, 2),
      padding: const EdgeInsets.symmetric(horizontal: 3),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: gorev.yapildi
            ? Color.alphaBlend(
                renk.withValues(alpha: 0.45),
                context.renk.surface,
              )
            : renk,
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(
        gorev.baslik,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.clip,
        style: TextStyle(
          color: gorev.yapildi ? context.renk.onSurface : Colors.white,
          fontSize: 10,
          height: 1.2,
          fontWeight: FontWeight.w600,
          decoration: gorev.yapildi ? TextDecoration.lineThrough : null,
        ),
      ),
    );
  }
}
