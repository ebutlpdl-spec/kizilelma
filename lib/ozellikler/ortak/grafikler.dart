import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bicim.dart';
import '../../core/tema.dart';
import '../../core/zaman.dart';

/// Net gelişim grafiği: tek seri, 2 px çizgi, dokununca tarih ve net.
/// [yuzde]: değerler 0..100 doğru oranıdır (özel denemelerde soru sayıları
/// farklı olduğu için net yerine).
class NetGrafigi extends StatelessWidget {
  const NetGrafigi({
    super.key,
    required this.noktalar,
    this.yukseklik = 200,
    this.yuzde = false,
  });

  /// (gün, net) — eskiden yeniye.
  final List<(String, double)> noktalar;
  final double yukseklik;
  final bool yuzde;

  @override
  Widget build(BuildContext context) {
    final renk = context.renk.primary;
    final ikincil = context.renk.onSurfaceVariant;
    final cizgi = context.renk.outline;
    final enCok = noktalar.map((e) => e.$2).fold<double>(0, math.max);
    final enAz = noktalar.map((e) => e.$2).fold<double>(enCok, math.min);
    // Eksen 0'dan değil, netlerin çevresinden başlar: küçük değişimler görünsün.
    final pay = math.max(2.0, (enCok - enAz) * 0.25);
    var aralik = math.max(1.0, ((enCok - enAz + 2 * pay) / 4).ceilToDouble());
    var alt = ((enAz - pay) / aralik).floorToDouble() * aralik;
    var ust = ((enCok + pay) / aralik).ceilToDouble() * aralik;
    if (yuzde) {
      // Oran ekseni hep 0–100: farklı denemeler aynı ölçekte görünsün.
      aralik = 25;
      alt = 0;
      ust = 100;
    }
    final adim = math.max(1, (noktalar.length / 5).ceil());
    final kucuk = context.yazi.labelSmall?.copyWith(color: ikincil);
    return SizedBox(
      height: yukseklik,
      child: LineChart(
        LineChartData(
          minY: alt,
          maxY: ust,
          minX: 0,
          maxX: math.max(1, noktalar.length - 1).toDouble(),
          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: aralik,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: cizgi, strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: yuzde ? 44 : 36,
                interval: aralik,
                getTitlesWidget: (v, m) => SideTitleWidget(
                  meta: m,
                  child: Text(
                    yuzde ? '%${v.round()}' : ondalikYaz(v, basamak: 0),
                    style: kucuk,
                  ),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                interval: 1,
                getTitlesWidget: (v, m) {
                  final i = v.round();
                  if (v != i || i < 0 || i >= noktalar.length) {
                    return const SizedBox.shrink();
                  }
                  final son = i == noktalar.length - 1;
                  if (!son &&
                      (i % adim != 0 || noktalar.length - 1 - i < adim)) {
                    return const SizedBox.shrink();
                  }
                  final t = gunTarihi(noktalar[i].$1);
                  return SideTitleWidget(
                    meta: m,
                    fitInside: SideTitleFitInsideData.fromTitleMeta(m),
                    child: Text(
                      '${t.day} ${aylar[t.month - 1].substring(0, 3)}',
                      style: kucuk,
                    ),
                  );
                },
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => context.renk.inverseSurface,
              getTooltipItems: (l) => [
                for (final s in l)
                  LineTooltipItem(
                    '${tarihYaz(noktalar[s.x.round()].$1, yil: false)}\n${yuzde ? '%${s.y.round()} doğru' : netYaz(s.y)}',
                    TextStyle(
                      color: context.renk.onInverseSurface,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: [
                for (final (i, n) in noktalar.indexed)
                  FlSpot(i.toDouble(), n.$2),
              ],
              color: renk,
              barWidth: 2,
              isCurved: false,
              dotData: FlDotData(
                getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                  radius: 4,
                  color: renk,
                  strokeWidth: 2,
                  strokeColor: context.renk.surface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
