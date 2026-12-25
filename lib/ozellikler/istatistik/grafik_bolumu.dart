import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bicim.dart';
import '../../core/kurallar/gunluk_hedef.dart';
import '../../core/kurallar/istatistik.dart';
import '../../core/kurallar/rapor.dart';
import '../../core/tema.dart';
import '../../core/zaman.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/sorgular.dart';
import '../ortak/bilesenler.dart';
import '../ortak/grafikler.dart';
import 'istatistik_grafikleri.dart';

/// İstatistik ekranının üst kısmı: aralık seçimi, özet kutuları ve grafikler.
class GrafikBolumu extends ConsumerStatefulWidget {
  const GrafikBolumu({super.key, required this.sorular});

  /// Bütün soru kayıtlarının özeti (ekran bir kez hesaplar).
  final List<SoruOzeti> sorular;

  @override
  ConsumerState<GrafikBolumu> createState() => _GrafikBolumuState();
}

class _GrafikBolumuState extends ConsumerState<GrafikBolumu> {
  int _gun = 7;

  @override
  Widget build(BuildContext context) {
    final bugun = ref.watch(bugunProvider);
    final enAz = ref.watch(ayarProvider.select((a) => a.gunlukMinimumDk));
    final enAzGecmisi = enAzGecmisiCoz(
      ref.watch(
        ayarProvider.select((a) => a.metin(AyarAnahtari.enAzHedefGecmisi)),
      ),
    );
    final sureler = ref.watch(gunlukSurelerProvider).value ?? const {};
    final hedefler = ref.watch(gunlukHedeflerProvider).value ?? const {};
    final dakikalar = sureler.map((g, s) => MapEntry(g, s.toplamDk));
    final gunler = sonGunler(bugun, _gun);
    // Uygulama kullanılmaya başlanmadan önceki günlerde hedef izi çizilmez.
    final baslangic = ilkKayitGunu(
      dakikalar.keys.where((g) => dakikalar[g]! > 0),
      hedefler.keys,
    );
    final calisma = gunlukCalisma(
      gunler: gunler,
      sureler: dakikalar,
      hedefler: hedefler,
      enAzDk: enAz,
      enAzGecmisi: enAzGecmisi,
      baslangic: baslangic ?? bugun,
    );
    final ozet = AralikOzeti.hesapla(calisma);
    final onceki = AralikOzeti.hesapla(
      gunlukCalisma(
        gunler: sonGunler(gunEkle(bugun, -_gun), _gun),
        sureler: dakikalar,
        hedefler: hedefler,
        enAzDk: enAz,
        enAzGecmisi: enAzGecmisi,
        baslangic: baslangic ?? bugun,
      ),
    );
    final dersler = dersSureleri(
      ref.watch(dersSureleriProvider((gunler.first, bugun))).value ?? const {},
    );
    final sorular = gunlukSorular(widget.sorular, gunler);
    final d = sorular.fold(0, (t, g) => t + g.d);
    final y = sorular.fold(0, (t, g) => t + g.y);
    final b = sorular.fold(0, (t, g) => t + g.b);
    final soru = d + y + b;
    final hatalar = hataDagilimi(widget.sorular, gunler);
    final oranlar = haftalikDogruOrani(widget.sorular, bugun);
    final r = GrafikRenkleri.of(context);
    final soluk = context.yazi.bodyMedium?.copyWith(
      color: context.renk.onSurfaceVariant,
    );
    final fark = ozet.toplamDk - onceki.toplamDk;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 4),
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 7, label: Text('Son 7 gün')),
            ButtonSegment(value: 30, label: Text('Son 30 gün')),
          ],
          selected: {_gun},
          showSelectedIcon: false,
          onSelectionChanged: (s) => setState(() => _gun = s.first),
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: OzetKutusu(
                  etiket: 'Toplam',
                  deger: sureYaz(ozet.toplamDk),
                  alt: fark == 0
                      ? 'öncekiyle aynı'
                      : '${fark > 0 ? '+' : '−'}${sureYaz(fark.abs())} öncekine göre',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OzetKutusu(
                  etiket: 'Ortalama',
                  deger: sureYaz(ozet.ortalamaDk),
                  alt: 'günde; önceki ${sureYaz(onceki.ortalamaDk)}',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OzetKutusu(
                  etiket: 'Hedef tutan',
                  deger: ozet.gunSayisi == 0
                      ? '–'
                      : '${ozet.tamamGun} / ${ozet.gunSayisi} gün',
                  alt: onceki.gunSayisi == 0
                      ? 'önceki aralıkta kayıt yok'
                      : 'önceki ${onceki.tamamGun} / ${onceki.gunSayisi}',
                ),
              ),
            ],
          ),
        ),
        const Baslik('Günlük çalışma'),
        Kutu(
          padding: const EdgeInsets.fromLTRB(8, 16, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CalismaGrafigi(gunler: calisma),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: GrafikAnahtari(
                  ogeler: [(r.ana, 'Çalışma'), (r.iz, 'O günün hedefi')],
                ),
              ),
            ],
          ),
        ),
        const Baslik('Derslere göre süre'),
        Kutu(
          child: dersler.isEmpty
              ? Text('Bu aralıkta odak seansı yok.', style: soluk)
              : YatayCubuklar(
                  satirlar: dersler,
                  yaz: sureYaz,
                  soluk: const {dersizDers},
                ),
        ),
        Baslik(
          'Sorular',
          sag: soru == 0
              ? null
              : Text(
                  '$soru soru · ${yuzdeYaz(d / soru)} doğru',
                  style: context.yazi.bodySmall?.copyWith(
                    color: context.renk.onSurfaceVariant,
                  ),
                ),
        ),
        Kutu(
          padding: soru == 0
              ? const EdgeInsets.all(16)
              : const EdgeInsets.fromLTRB(8, 16, 16, 12),
          child: soru == 0
              ? Text('Bu aralıkta soru kaydı yok.', style: soluk)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SoruGrafigi(gunler: sorular),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: GrafikAnahtari(
                        ogeler: [
                          (r.ana, 'Doğru $d'),
                          (r.yanlis, 'Yanlış $y'),
                          (r.bos, 'Boş $b'),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
        const Baslik('Yanlış sebepleri'),
        Kutu(
          child: hatalar.isEmpty
              ? Text(
                  y == 0
                      ? 'Bu aralıkta yanlış yok.'
                      : 'Soru kaydında yanlış sebebi girilmemiş.',
                  style: soluk,
                )
              : YatayCubuklar(satirlar: hatalar, yaz: (n) => '$n'),
        ),
        Baslik(
          'Haftalık doğru oranı',
          sag: Text(
            'son 8 hafta',
            style: context.yazi.bodySmall?.copyWith(
              color: context.renk.onSurfaceVariant,
            ),
          ),
        ),
        Kutu(
          padding: oranlar.length < 2
              ? const EdgeInsets.all(16)
              : const EdgeInsets.fromLTRB(8, 16, 16, 8),
          child: oranlar.length < 2
              ? Text(
                  'En az iki haftada soru kaydı olunca çizgi burada görünür.',
                  style: soluk,
                )
              : NetGrafigi(noktalar: oranlar, yuzde: true, yukseklik: 180),
        ),
      ],
    );
  }
}
