import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bicim.dart';
import '../../core/kurallar/deneme.dart';
import '../../core/renkler.dart';
import '../../core/tema.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/veritabani.dart';
import '../ortak/bilesenler.dart';
import '../ortak/grafikler.dart';
import 'deneme_islemleri.dart';
import 'ozel_denemeler.dart';

/// Denemeler: genel / branş, TYT / AYT.
class DenemelerEkrani extends ConsumerStatefulWidget {
  const DenemelerEkrani({super.key});

  @override
  ConsumerState<DenemelerEkrani> createState() => _DenemelerEkraniState();
}

class _DenemelerEkraniState extends ConsumerState<DenemelerEkrani> {
  String _tur = 'genel';
  String _alan = 'TYT';
  String? _ders;

  @override
  Widget build(BuildContext context) {
    final tum = ref.watch(denemelerProvider).value;
    final genel = _tur == 'genel';
    final ozel = _tur == 'ozel';
    final dersler = bransDersleri(_alan);
    if (_tur == 'brans' && (_ders == null || !dersler.contains(_ders))) {
      // Varsayılan: en son branş denemesi yapılan ders, yoksa ilk ders.
      final son = tum
          ?.lastWhere(
            (d) => d.tur == 'brans' && d.alan == _alan,
            orElse: () => _bos,
          )
          .ders;
      _ders = son ?? dersler.first;
    }
    final liste = (tum ?? const <Deneme>[])
        .where(
          (d) => d.tur == _tur && d.alan == _alan && (genel || d.ders == _ders),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Denemeler')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(
          Uri(
            path: '/deneme-ekle',
            queryParameters: {
              'tur': _tur,
              'alan': _alan,
              if (_tur == 'brans' && _ders != null) 'ders': _ders!,
            },
          ).toString(),
        ),
        icon: const Icon(Symbols.add),
        label: const Text('Deneme ekle'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'genel', label: Text('Genel')),
              ButtonSegment(value: 'brans', label: Text('Branş')),
              ButtonSegment(value: 'ozel', label: Text('Özel')),
            ],
            selected: {_tur},
            onSelectionChanged: (s) => setState(() => _tur = s.first),
          ),
          if (ozel)
            OzelDenemeler(
              tum: [
                for (final d in tum ?? const <Deneme>[])
                  if (d.tur == 'ozel') d,
              ],
            )
          else ...[
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'TYT', label: Text('TYT')),
                ButtonSegment(value: 'AYT', label: Text('AYT')),
              ],
              selected: {_alan},
              onSelectionChanged: (s) => setState(() => _alan = s.first),
            ),
            if (!genel) ...[
              const SizedBox(height: 4),
              SecimCipleri<String>(
                secenekler: dersler,
                secili: _ders,
                secildi: (d) => setState(() => _ders = d),
                yazi: (d) => d,
              ),
            ],
            if (tum != null && liste.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Kutu(
                  child: BosDurum(
                    ikon: Symbols.assignment,
                    aciklama: genel
                        ? 'Henüz $_alan genel denemesi yok. "Deneme ekle" ile ders ders doğru, yanlış ve boşlarını gir; çözüm sırasını da kaydedersen hangi sırayla daha iyi yaptığını görürsün.'
                        : 'Henüz $_ders branş denemesi yok. "Deneme ekle" ile sonucunu, süreni ve çözüş stratejini kaydet.',
                  ),
                ),
              ),
            if (liste.isNotEmpty) ...[
              const Baslik('Net gelişimi'),
              Kutu(
                padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
                child: liste.length < 2
                    ? Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          'Grafik için en az iki deneme gerekli.',
                          style: context.yazi.bodyMedium?.copyWith(
                            color: context.renk.onSurfaceVariant,
                          ),
                        ),
                      )
                    : NetGrafigi(
                        noktalar: [
                          for (final d in liste)
                            (d.gun, toplamNet(sonuclariCoz(d.sonuclar))),
                        ],
                      ),
              ),
              Baslik(genel ? 'Son deneme' : 'Son branş denemesi'),
              _SonDeneme(deneme: liste.last),
              ..._karsilastirma(liste, genel),
              const Baslik('Tüm denemeler'),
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
                                d.ad ?? tarihYaz(d.gun),
                                style: context.yazi.titleSmall,
                              ),
                              if (d.ad != null ||
                                  d.toplamSureDk != null ||
                                  d.strateji != null)
                                Text(
                                  [
                                    if (d.ad != null) tarihYaz(d.gun),
                                    if (d.toplamSureDk != null)
                                      sureYaz(d.toplamSureDk!),
                                    if (d.strateji != null) d.strateji!,
                                  ].join(' · '),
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
                              '"${d.ad ?? tarihYaz(d.gun)}" silinsin mi?',
                            )) {
                              return;
                            }
                            await ref.read(veritabaniProvider).denemeSil(d.id);
                            if (context.mounted) {
                              bilgiVer(context, 'Deneme silindi.');
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ],
        ],
      ),
    );
  }

  List<Widget> _karsilastirma(List<Deneme> liste, bool genel) {
    final gruplar = gruplaVeKarsilastir([
      for (final d in liste)
        if (genel && d.cozumSirasi != null)
          (
            siraMetni((jsonDecode(d.cozumSirasi!) as List).cast<String>()),
            toplamNet(sonuclariCoz(d.sonuclar)),
          )
        else if (!genel && d.strateji != null)
          (d.strateji!, toplamNet(sonuclariCoz(d.sonuclar))),
    ]);
    return [
      Baslik(genel ? 'Çözüş kombinasyonları' : 'Çözüş stratejileri'),
      if (gruplar.isEmpty)
        Text(
          genel
              ? 'Deneme eklerken çözüm sırasını kaydedersen burada kombinasyonların ortalama netleri karşılaştırılır.'
              : 'Deneme eklerken stratejini seçersen burada stratejilerin ortalama netleri karşılaştırılır.',
          style: context.yazi.bodyMedium?.copyWith(
            color: context.renk.onSurfaceVariant,
          ),
        )
      else
        Kutu(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              for (final (i, g) in gruplar.indexed)
                ListTile(
                  title: Text(g.ad),
                  subtitle: Text('${g.sayi} deneme'),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'ort. ${netYaz(g.ortalama)}',
                        style: context.yazi.titleSmall,
                      ),
                      if (i == 0 &&
                          gruplar.length > 1 &&
                          g.ortalama > gruplar[1].ortalama)
                        const Etiket('En iyi', renk: Renkler.yesil),
                    ],
                  ),
                ),
            ],
          ),
        ),
    ];
  }
}

final _bos = Deneme(
  id: '',
  guncellendi: DateTime(2000),
  silindi: false,
  kirli: false,
  tur: '',
  alan: '',
  gun: '',
  sonuclar: '[]',
);

class _SonDeneme extends StatelessWidget {
  const _SonDeneme({required this.deneme});
  final Deneme deneme;

  @override
  Widget build(BuildContext context) {
    final d = deneme;
    final sonuclar = sonuclariCoz(d.sonuclar);
    final ikincil = context.yazi.bodySmall?.copyWith(
      color: context.renk.onSurfaceVariant,
    );
    final sira = d.cozumSirasi == null
        ? null
        : (jsonDecode(d.cozumSirasi!) as List).cast<String>();
    final sureler = d.sureler == null
        ? const <String, dynamic>{}
        : Map<String, dynamic>.from(jsonDecode(d.sureler!) as Map);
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
                    Text(
                      d.ad ?? tarihYaz(d.gun),
                      style: context.yazi.titleMedium,
                    ),
                    if (d.ad != null) Text(tarihYaz(d.gun), style: ikincil),
                  ],
                ),
              ),
              Text(
                netYaz(toplamNet(sonuclar)),
                style: context.yazi.headlineSmall?.copyWith(
                  fontFamily: 'SpaceGrotesk',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Table(
            columnWidths: const {
              0: FlexColumnWidth(3),
              1: FlexColumnWidth(1),
              2: FlexColumnWidth(1),
              3: FlexColumnWidth(1),
              4: FlexColumnWidth(2),
            },
            children: [
              TableRow(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: context.renk.outline),
                  ),
                ),
                children: [
                  hucre('Ders', kalin: true, hiza: TextAlign.left),
                  hucre('D', kalin: true),
                  hucre('Y', kalin: true),
                  hucre('B', kalin: true),
                  hucre('Net', kalin: true),
                ],
              ),
              for (final s in sonuclar)
                TableRow(
                  children: [
                    hucre(s.ders, hiza: TextAlign.left),
                    hucre('${s.d}'),
                    hucre('${s.y}'),
                    hucre('${s.b}'),
                    hucre(ondalikYaz(s.net)),
                  ],
                ),
            ],
          ),
          if (d.toplamSureDk != null || d.strateji != null) ...[
            const SizedBox(height: 8),
            Text(
              [
                if (d.toplamSureDk != null) 'Süre: ${sureYaz(d.toplamSureDk!)}',
                if (d.strateji != null) 'Strateji: ${d.strateji}',
              ].join(' · '),
              style: ikincil,
            ),
          ],
          if (sira != null) ...[
            const SizedBox(height: 8),
            Text('Çözüm sırası', style: context.yazi.labelLarge),
            Text(
              [
                for (final b in sira)
                  (sureler[b] as num? ?? 0) > 0 ? '$b (${sureler[b]} dk)' : b,
              ].join(' → '),
              style: ikincil,
            ),
          ],
        ],
      ),
    );
  }
}
