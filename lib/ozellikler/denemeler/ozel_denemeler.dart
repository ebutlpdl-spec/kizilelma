import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bicim.dart';
import '../../core/kurallar/deneme.dart';
import '../../core/tema.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/veritabani.dart';
import '../ortak/bilesenler.dart';
import '../ortak/grafikler.dart';
import 'deneme_islemleri.dart';

/// Özel denemenin başlığı: adı, yoksa konuları, yoksa tarihi.
String ozelDenemeAdi(Deneme d) {
  if (d.ad != null) return d.ad!;
  final konular = {for (final s in sonuclariCoz(d.sonuclar)) s.konu ?? s.ders}
      .take(3)
      .join(', ');
  return konular.isEmpty ? tarihYaz(d.gun) : konular;
}

/// Denemeler ekranının "Özel" bölümü: okuldaki konu denemeleri gibi soru
/// sayısı kullanıcıya göre değişen denemeler. Soru sayıları farklı olduğu için
/// gelişim net yerine doğru oranıyla gösterilir.
class OzelDenemeler extends ConsumerStatefulWidget {
  const OzelDenemeler({super.key, required this.tum});

  /// Bütün özel denemeler (eskiden yeniye).
  final List<Deneme> tum;

  @override
  ConsumerState<OzelDenemeler> createState() => _OzelDenemelerState();
}

class _OzelDenemelerState extends ConsumerState<OzelDenemeler> {
  /// Ders süzgeci; null = hepsi.
  String? _ders;

  /// Bir denemenin süzgece uyan satırları.
  List<DersSonucu> _satirlar(Deneme d) => [
    for (final s in sonuclariCoz(d.sonuclar))
      if (_ders == null || s.ders == _ders) s,
  ];

  @override
  Widget build(BuildContext context) {
    final ikincil = context.yazi.bodyMedium?.copyWith(
      color: context.renk.onSurfaceVariant,
    );
    final dersler = {
      for (final d in widget.tum)
        for (final s in sonuclariCoz(d.sonuclar)) s.ders,
    }.toList()..sort();
    if (_ders != null && !dersler.contains(_ders)) _ders = null;
    final liste = [
      for (final d in widget.tum)
        if (_satirlar(d).isNotEmpty) d,
    ];
    if (widget.tum.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Kutu(
          child: BosDurum(
            ikon: Symbols.assignment,
            aciklama:
                'Henüz özel deneme yok. Okulda konu bazlı bir deneme ya da '
                'kendi hazırladığın bir test çözdüysen "Deneme ekle" ile '
                'konuları, soru sayılarını, doğru ve yanlışlarını gir.',
          ),
        ),
      );
    }
    final konular = konuBasarilari([for (final d in liste) _satirlar(d)]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (dersler.length > 1) ...[
          const SizedBox(height: 4),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final d in [null, ...dersler])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(d ?? 'Hepsi'),
                      selected: _ders == d,
                      onSelected: (_) => setState(() => _ders = d),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const Baslik('Doğru oranı gelişimi'),
        Kutu(
          padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
          child: liste.length < 2
              ? Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    'Grafik için en az iki deneme gerekli.',
                    style: ikincil,
                  ),
                )
              : NetGrafigi(
                  yuzde: true,
                  noktalar: [
                    for (final d in liste)
                      (d.gun, DenemeToplami.hesapla(_satirlar(d)).oran * 100),
                  ],
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
          child: Text(
            'Soru sayıları denemeden denemeye değiştiği için gelişim, net '
            'yerine doğru oranıyla (doğru ÷ soru) gösterilir.',
            style: context.yazi.bodySmall?.copyWith(
              color: context.renk.onSurfaceVariant,
            ),
          ),
        ),
        const Baslik('Son özel deneme'),
        OzelDenemeKarti(deneme: liste.last),
        Baslik(
          'Konulara göre',
          sag: Text('zayıftan güçlüye', style: context.yazi.bodySmall),
        ),
        Kutu(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              for (final k in konular.take(12)) _KonuSatiri(k: k),
              if (konular.length > 12)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    've ${konular.length - 12} konu daha',
                    style: ikincil,
                  ),
                ),
            ],
          ),
        ),
        const Baslik('Tüm özel denemeler'),
        for (final d in liste.reversed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Kutu(
              padding: const EdgeInsets.only(
                left: 16,
                right: 4,
                top: 4,
                bottom: 4,
              ),
              onTap: () => context.push(
                '/deneme-ekle?id=${d.id}&tur=${d.tur}&alan=${d.alan}',
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ozelDenemeAdi(d),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.yazi.titleSmall,
                        ),
                        Text(
                          () {
                            final t = DenemeToplami.hesapla(
                              sonuclariCoz(d.sonuclar),
                            );
                            return [
                              tarihYaz(d.gun),
                              '${t.soru} soru',
                              '${yuzdeYaz(t.oran)} doğru',
                            ].join(' · ');
                          }(),
                          style: context.yazi.bodySmall?.copyWith(
                            color: context.renk.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    netYaz(toplamNet(sonuclariCoz(d.sonuclar))),
                    style: context.yazi.titleMedium?.copyWith(
                      fontFamily: 'SpaceGrotesk',
                    ),
                  ),
                  IconButton(
                    tooltip: 'Sil',
                    icon: const Icon(Symbols.delete),
                    onPressed: () async {
                      if (!await onayIste(
                        context,
                        'Denemeyi sil',
                        '"${ozelDenemeAdi(d)}" silinsin mi?',
                      )) {
                        return;
                      }
                      await ref.read(veritabaniProvider).denemeSil(d.id);
                      if (context.mounted) bilgiVer(context, 'Deneme silindi.');
                    },
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Konu satırı: ad, soru sayısı, doğru oranı çubuğu.
class _KonuSatiri extends StatelessWidget {
  const _KonuSatiri({required this.k});
  final KonuBasarisi k;

  @override
  Widget build(BuildContext context) {
    final ad = k.konu.isEmpty ? k.ders : '${k.ders} · ${k.konu}';
    final t = k.toplam;
    return Semantics(
      container: true,
      label:
          '$ad: ${t.soru} sorudan ${t.d} doğru, ${yuzdeYaz(t.oran)}, ${k.deneme} deneme',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    ad,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.yazi.bodyMedium,
                  ),
                ),
                Text(
                  yuzdeYaz(t.oran),
                  style: context.yazi.labelLarge?.copyWith(
                    fontFamily: 'SpaceGrotesk',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: t.oran.clamp(0, 1).toDouble(),
                minHeight: 6,
                backgroundColor: context.renk.outline,
                color: context.renk.primary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${t.soru} soru · ${t.d} D · ${t.y} Y · ${t.b} B · ${k.deneme} deneme',
              style: context.yazi.bodySmall?.copyWith(
                color: context.renk.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bir özel denemenin dökümü: konu, soru, doğru, yanlış, boş, net.
class OzelDenemeKarti extends StatelessWidget {
  const OzelDenemeKarti({super.key, required this.deneme});
  final Deneme deneme;

  @override
  Widget build(BuildContext context) {
    final d = deneme;
    final sonuclar = sonuclariCoz(d.sonuclar);
    final t = DenemeToplami.hesapla(sonuclar);
    final ikincil = context.yazi.bodySmall?.copyWith(
      color: context.renk.onSurfaceVariant,
    );
    Widget hucre(
      String s, {
      bool kalin = false,
      TextAlign hiza = TextAlign.right,
    }) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(
        s,
        textAlign: hiza,
        style: kalin ? context.yazi.labelLarge : context.yazi.bodyMedium,
      ),
    );
    return Kutu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ozelDenemeAdi(d), style: context.yazi.titleMedium),
                    Text(
                      [
                        tarihYaz(d.gun),
                        '${t.soru} soru',
                        if (d.toplamSureDk != null) sureYaz(d.toplamSureDk!),
                      ].join(' · '),
                      style: ikincil,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    netYaz(t.net),
                    style: context.yazi.headlineSmall?.copyWith(
                      fontFamily: 'SpaceGrotesk',
                    ),
                  ),
                  Text('${yuzdeYaz(t.oran)} doğru', style: ikincil),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Table(
            columnWidths: const {
              0: FlexColumnWidth(4),
              1: FlexColumnWidth(1.2),
              2: FlexColumnWidth(1),
              3: FlexColumnWidth(1),
              4: FlexColumnWidth(1),
              5: FlexColumnWidth(1.8),
            },
            children: [
              TableRow(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: context.renk.outline),
                  ),
                ),
                children: [
                  hucre('Konu', kalin: true, hiza: TextAlign.left),
                  hucre('S', kalin: true),
                  hucre('D', kalin: true),
                  hucre('Y', kalin: true),
                  hucre('B', kalin: true),
                  hucre('Net', kalin: true),
                ],
              ),
              for (final s in sonuclar)
                TableRow(
                  children: [
                    hucre(
                      s.konu == null ? s.ders : '${s.ders} · ${s.konu}',
                      hiza: TextAlign.left,
                    ),
                    hucre('${s.soruSayisi}'),
                    hucre('${s.d}'),
                    hucre('${s.y}'),
                    hucre('${s.b}'),
                    hucre(ondalikYaz(s.net)),
                  ],
                ),
            ],
          ),
          if (d.notMetni != null) ...[
            const SizedBox(height: 8),
            Text('Not: ${d.notMetni}', style: ikincil),
          ],
        ],
      ),
    );
  }
}
