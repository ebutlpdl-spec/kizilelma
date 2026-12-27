import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bicim.dart';
import '../../core/kurallar/seri.dart';
import '../../core/renkler.dart';
import '../../core/tema.dart';
import '../../core/zaman.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/sorgular.dart';
import '../../veri/veritabani.dart';
import '../ortak/bilesenler.dart';

/// Dondurma hakkı seçimini günceller (ayar olarak saklanır, senkronlanır).
Future<void> dondurmaDegistir(
  Veritabani db,
  DondurmaSecimi Function(DondurmaSecimi) degistir,
) => db.transaction(() async {
  final s = DondurmaSecimi.coz(await db.ayarOku(AyarAnahtari.dondurma));
  await db.ayarYaz(AyarAnahtari.dondurma, degistir(s).metin());
});

String _gunler(List<String> l) => l.length == 1
    ? tarihYaz(l.first, gunAdi: true, yil: false)
    : '${tarihYaz(l.first, yil: false)} – ${tarihYaz(l.last, yil: false)}';

/// Ana sayfa: seri son günlerde bozulduysa ve hak varsa sorar. Kullanıcı
/// seçmeden hak kullanılmaz; "Kullanma" denince o gün için bir daha sormaz.
class SeriKurtarmaKarti extends ConsumerWidget {
  const SeriKurtarmaKarti({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Veriler yüklenmeden seri yanlış görünür; o sırada sorulmaz.
    if (!ref.watch(ayarlarProvider).hasValue ||
        !ref.watch(gunlukSurelerProvider).hasValue ||
        !ref.watch(gunlukHedeflerProvider).hasValue ||
        !ref.watch(uykuKayitlariProvider).hasValue) {
      return const SizedBox();
    }
    final sinir = gunEkle(ref.watch(bugunProvider), -3);
    final gec = ref.watch(ayarProvider).dondurma.gec;
    final adaylar =
        ref
            .watch(serilerProvider)
            .kopmalar
            .where(
              (k) =>
                  k.hakYeter &&
                  k.onceki > 1 &&
                  k.gunler.last.compareTo(sinir) >= 0 &&
                  !gec.contains(k.anahtarlar.first),
            )
            .toList()
          ..sort((a, b) => b.onceki.compareTo(a.onceki));
    if (adaylar.isEmpty) return const SizedBox();
    final k = adaylar.first;
    final db = ref.read(veritabaniProvider);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Kutu(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Symbols.ac_unit, color: Renkler.mavi),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${k.onceki} günlük ${k.tur.ad.toLowerCase()} bozuldu',
                        style: context.yazi.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${_gunler(k.gunler)} hedef tutmadı. Dondurma hakkı '
                        'kullanırsan seri sürer.',
                        style: context.yazi.bodySmall?.copyWith(
                          color: context.renk.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => dondurmaDegistir(
                      db,
                      (s) => s.sorma(k.anahtarlar.first),
                    ),
                    child: const Text('Kullanma'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () =>
                        dondurmaDegistir(db, (s) => s.hakKullan(k.anahtarlar)),
                    child: Text('${k.gunler.length} hak kullan'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Kalan hak, kurtarılabilecek seriler ve kullanılan haklar.
Future<void> dondurmaPenceresi(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const _DondurmaPenceresi(),
    );

class _DondurmaPenceresi extends ConsumerWidget {
  const _DondurmaPenceresi();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seri = ref.watch(serilerProvider);
    final db = ref.read(veritabaniProvider);
    final ikincil = context.yazi.bodyMedium?.copyWith(
      color: context.renk.onSurfaceVariant,
    );
    final kopmalar = seri.kopmalar.where((k) => k.hakYeter).toList();
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Dondurma hakkı', style: context.yazi.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Bu ay ${seri.kalanHak} / $aylikDondurmaHakki hakkın var. Haklar '
              'kendiliğinden kullanılmaz; ayın 1\'inde yenilenir.',
              style: ikincil,
            ),
            const Baslik('Kurtarılabilecek seriler'),
            if (kopmalar.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  seri.kopmalar.isEmpty
                      ? 'Yakın zamanda bozulan seri yok.'
                      : 'Bozulan seriyi kurtarmaya yetecek hak yok.',
                  style: ikincil,
                ),
              ),
            for (final k in kopmalar)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                title: Text('${k.tur.ad} · ${k.onceki} gün'),
                subtitle: Text('${_gunler(k.gunler)} tutmadı'),
                trailing: FilledButton(
                  onPressed: () =>
                      dondurmaDegistir(db, (s) => s.hakKullan(k.anahtarlar)),
                  child: Text('${k.gunler.length} hak kullan'),
                ),
              ),
            if (seri.kullanilanlar.isNotEmpty)
              const Baslik('Kullanılan haklar'),
            for (final (t, g) in seri.kullanilanlar)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                title: Text(tarihYaz(g, gunAdi: true, yil: false)),
                subtitle: Text(t.ad),
                trailing: TextButton(
                  onPressed: () =>
                      dondurmaDegistir(db, (s) => s.hakGeriAl(t.anahtar(g))),
                  child: const Text('Geri al'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
