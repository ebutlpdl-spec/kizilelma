import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bicim.dart';
import '../../core/kurallar/istatistik.dart';
import '../../core/tema.dart';
import '../../core/zaman.dart';

/// İstatistik grafiklerinin renkleri. Seri renkleri renk körlüğü
/// denetiminden geçti (açık ve koyu zeminde, yan yana seriler ayırt edilir).
/// Yazılar hiçbir zaman seri renginde değil, yazı renklerinde.
class GrafikRenkleri {
  const GrafikRenkleri._(this.ana, this.yanlis, this.bos, this.iz, this.yazi);
  factory GrafikRenkleri.of(BuildContext context) {
    final koyu = context.koyuMu;
    return GrafikRenkleri._(
      context.renk.primary,
      koyu ? const Color(0xFFE76624) : const Color(0xFFF47230),
      koyu ? const Color(0xFF00A888) : const Color(0xFF00B894),
      koyu ? const Color(0xFF343A55) : const Color(0xFFD9DDE7),
      context.renk.onSurfaceVariant,
    );
  }

  /// Tek serili grafikler ve "doğru".
  final Color ana;
  final Color yanlis;
  final Color bos;

  /// Hedef izi ve boş çubuk zemini.
  final Color iz;
  final Color yazi;
}

/// Grafik anahtarı: renkli kare + ad (+ değer).
class GrafikAnahtari extends StatelessWidget {
  const GrafikAnahtari({super.key, required this.ogeler});
  final List<(Color, String)> ogeler;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 16,
    runSpacing: 6,
    children: [
      for (final (renk, ad) in ogeler)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: renk,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 6),
            Text(ad, style: context.yazi.bodySmall),
          ],
        ),
    ],
  );
}

/// Özet kutusu: etiket, büyük değer, altta kısa açıklama.
class OzetKutusu extends StatelessWidget {
  const OzetKutusu({
    super.key,
    required this.etiket,
    required this.deger,
    this.alt,
  });
  final String etiket;
  final String deger;
  final String? alt;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: '$etiket: $deger${alt == null ? '' : ', $alt'}',
    excludeSemantics: true,
    child: Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      decoration: BoxDecoration(
        color: context.renk.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.renk.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            etiket,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.yazi.labelSmall?.copyWith(
              color: context.renk.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              deger,
              maxLines: 1,
              style: context.yazi.titleLarge?.copyWith(
                fontFamily: 'SpaceGrotesk',
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (alt != null)
            Text(
              alt!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.yazi.labelSmall?.copyWith(
                color: context.renk.onSurfaceVariant,
              ),
            ),
        ],
      ),
    ),
  );
}

/// Eksen için yuvarlak bir adım: en çok [cizgi] aralıkla [enCok]'u kapsar.
double _adim(double enCok, List<double> adaylar, {int cizgi = 4}) {
  for (final a in adaylar) {
    if (enCok / a <= cizgi) return a;
  }
  return (enCok / cizgi / adaylar.last).ceil() * adaylar.last;
}

/// Gün etiketi: 7 günde gün adı, uzun aralıkta ayın günü (bugünden geriye
/// 5'er gün aralıkla, çakışmasın diye).
String? _gunEtiketi(List<String> gunler, int i) {
  final g = gunler[i];
  if (gunler.length <= 7) return kisaGunler[haftaGunu(g) - 1];
  if ((gunler.length - 1 - i) % 5 != 0) return null;
  return '${gunTarihi(g).day}';
}

String _saatEtiketi(double dk) {
  if (dk == 0) return '0';
  if (dk % 60 == 0) return '${dk ~/ 60}s';
  return '${ondalikYaz(dk / 60, basamak: 1)}s';
}

/// Günlük çalışma: her gün bir sütun; arkadaki gri iz o günün hedefi.
class CalismaGrafigi extends StatelessWidget {
  const CalismaGrafigi({super.key, required this.gunler, this.yukseklik = 190});
  final List<GunlukCalisma> gunler;
  final double yukseklik;

  @override
  Widget build(BuildContext context) {
    final r = GrafikRenkleri.of(context);
    final kucuk = context.yazi.labelSmall?.copyWith(color: r.yazi);
    final enCok = gunler.fold<double>(
      60,
      (m, g) => math.max(m, math.max(g.dk, g.hedefDk).toDouble()),
    );
    final adim = _adim(enCok, const [30, 60, 120, 180, 240, 360]);
    final ust = (enCok / adim).ceil() * adim;
    final etiketler = [
      for (var i = 0; i < gunler.length; i++)
        _gunEtiketi(gunler.map((g) => g.gun).toList(), i),
    ];
    return Semantics(
      container: true,
      label:
          'Günlük çalışma grafiği. ${[for (final g in gunler) '${tarihYaz(g.gun, yil: false)}: ${sureYaz(g.dk)}, hedef ${sureYaz(g.hedefDk)}'].join('; ')}',
      excludeSemantics: true,
      child: SizedBox(
        height: yukseklik,
        child: LayoutBuilder(
          builder: (context, k) {
            final yuva = (k.maxWidth - 40) / gunler.length;
            final kalinlik = math.min(24.0, math.max(3.0, yuva * 0.62));
            final kose = Radius.circular(math.min(4, kalinlik / 2));
            return BarChart(
              BarChartData(
                maxY: ust,
                minY: 0,
                alignment: BarChartAlignment.spaceAround,
                gridData: FlGridData(
                  drawVerticalLine: false,
                  horizontalInterval: adim,
                  getDrawingHorizontalLine: (_) =>
                      FlLine(color: context.renk.outline, strokeWidth: 1),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border(bottom: BorderSide(color: r.iz, width: 1)),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36,
                      interval: adim,
                      getTitlesWidget: (v, m) => SideTitleWidget(
                        meta: m,
                        child: Text(_saatEtiketi(v), style: kucuk),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 22,
                      getTitlesWidget: (v, m) {
                        final e = etiketler[v.toInt()];
                        if (e == null) return const SizedBox.shrink();
                        return SideTitleWidget(
                          meta: m,
                          child: Text(e, style: kucuk),
                        );
                      },
                    ),
                  ),
                ),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => context.renk.inverseSurface,
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    getTooltipItem: (grup, _, _, _) {
                      final g = gunler[grup.x];
                      return BarTooltipItem(
                        '${tarihYaz(g.gun, yil: false)}\n${sureYaz(g.dk)} · hedef ${sureYaz(g.hedefDk)}',
                        TextStyle(
                          color: context.renk.onInverseSurface,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    },
                  ),
                ),
                barGroups: [
                  for (final (i, g) in gunler.indexed)
                    BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: g.dk.toDouble(),
                          color: r.ana,
                          width: kalinlik,
                          borderRadius: BorderRadius.vertical(top: kose),
                          backDrawRodData: BackgroundBarChartRodData(
                            show: g.hedefDk > 0,
                            toY: g.hedefDk.toDouble(),
                            color: r.iz,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Günlük sorular: doğru, yanlış, boş üst üste; aralarında 2 piksel boşluk.
class SoruGrafigi extends StatelessWidget {
  const SoruGrafigi({super.key, required this.gunler, this.yukseklik = 190});
  final List<GunlukSoru> gunler;
  final double yukseklik;

  @override
  Widget build(BuildContext context) {
    final r = GrafikRenkleri.of(context);
    final kucuk = context.yazi.labelSmall?.copyWith(color: r.yazi);
    final enCok = gunler.fold<double>(
      10,
      (m, g) => math.max(m, g.toplam.toDouble()),
    );
    final adim = _adim(enCok, const [5, 10, 20, 25, 50, 100, 200, 250, 500]);
    final ust = (enCok / adim).ceil() * adim;
    final etiketler = [
      for (var i = 0; i < gunler.length; i++)
        _gunEtiketi(gunler.map((g) => g.gun).toList(), i),
    ];
    return Semantics(
      container: true,
      label:
          'Günlük soru grafiği. ${[for (final g in gunler)
            if (g.toplam > 0) '${tarihYaz(g.gun, yil: false)}: ${g.d} doğru, ${g.y} yanlış, ${g.b} boş'].join('; ')}',
      excludeSemantics: true,
      child: SizedBox(
        height: yukseklik,
        child: LayoutBuilder(
          builder: (context, k) {
            final yuva = (k.maxWidth - 40) / gunler.length;
            final kalinlik = math.min(24.0, math.max(3.0, yuva * 0.62));
            final kose = Radius.circular(math.min(4, kalinlik / 2));
            // 2 piksellik boşluğun veri birimindeki karşılığı.
            final bosluk = ust * 2 / (k.maxHeight - 22);
            List<BarChartRodStackItem> parcalar(GunlukSoru g) {
              final l = <BarChartRodStackItem>[];
              var alt = 0.0;
              for (final (deger, renk) in [
                (g.d, r.ana),
                (g.y, r.yanlis),
                (g.b, r.bos),
              ]) {
                if (deger == 0) continue;
                final ustu = alt + deger;
                l.add(
                  BarChartRodStackItem(
                    alt,
                    // Üstte başka parça varsa araya boşluk.
                    math.max(alt, ustu - bosluk),
                    renk,
                  ),
                );
                alt = ustu;
              }
              // En üstteki parçada boşluk gerekmez.
              if (l.isNotEmpty) {
                final son = l.removeLast();
                l.add(BarChartRodStackItem(son.fromY, alt, son.color));
              }
              return l;
            }

            return BarChart(
              BarChartData(
                maxY: ust,
                minY: 0,
                alignment: BarChartAlignment.spaceAround,
                gridData: FlGridData(
                  drawVerticalLine: false,
                  horizontalInterval: adim,
                  getDrawingHorizontalLine: (_) =>
                      FlLine(color: context.renk.outline, strokeWidth: 1),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border(bottom: BorderSide(color: r.iz, width: 1)),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36,
                      interval: adim,
                      getTitlesWidget: (v, m) => SideTitleWidget(
                        meta: m,
                        child: Text('${v.round()}', style: kucuk),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 22,
                      getTitlesWidget: (v, m) {
                        final e = etiketler[v.toInt()];
                        if (e == null) return const SizedBox.shrink();
                        return SideTitleWidget(
                          meta: m,
                          child: Text(e, style: kucuk),
                        );
                      },
                    ),
                  ),
                ),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => context.renk.inverseSurface,
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    getTooltipItem: (grup, _, _, _) {
                      final g = gunler[grup.x];
                      return BarTooltipItem(
                        '${tarihYaz(g.gun, yil: false)}\n${g.d} doğru · ${g.y} yanlış · ${g.b} boş',
                        TextStyle(
                          color: context.renk.onInverseSurface,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    },
                  ),
                ),
                barGroups: [
                  for (final (i, g) in gunler.indexed)
                    BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: g.toplam.toDouble(),
                          color: Colors.transparent,
                          width: kalinlik,
                          borderRadius: BorderRadius.vertical(top: kose),
                          rodStackItems: parcalar(g),
                        ),
                      ],
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Yatay çubuk listesi: ad, sağda değer, altında oransal çubuk (tek renk).
class YatayCubuklar extends StatelessWidget {
  const YatayCubuklar({
    super.key,
    required this.satirlar,
    required this.yaz,
    this.soluk = const {},
  });
  final List<(String, int)> satirlar;
  final String Function(int) yaz;

  /// Gri gösterilecek satırlar (ör. "Ders seçilmedi").
  final Set<String> soluk;

  @override
  Widget build(BuildContext context) {
    final r = GrafikRenkleri.of(context);
    final enCok = satirlar.fold<int>(1, (m, s) => math.max(m, s.$2));
    final toplam = satirlar.fold<int>(0, (t, s) => t + s.$2);
    return Column(
      children: [
        for (final (ad, deger) in satirlar)
          Semantics(
            container: true,
            label:
                '$ad: ${yaz(deger)}, ${yuzdeYaz(toplam == 0 ? 0 : deger / toplam)}',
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
                        yaz(deger),
                        style: context.yazi.labelLarge?.copyWith(
                          fontFamily: 'SpaceGrotesk',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  LayoutBuilder(
                    builder: (context, k) => Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        height: 8,
                        width: math.max(4, k.maxWidth * deger / enCok),
                        decoration: BoxDecoration(
                          color: soluk.contains(ad) ? r.iz : r.ana,
                          borderRadius: const BorderRadius.horizontal(
                            right: Radius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
