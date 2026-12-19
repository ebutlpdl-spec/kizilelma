import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../core/bicim.dart';
import '../../core/renkler.dart';
import '../../core/tema.dart';
import '../../core/zaman.dart';
import 'gorev_islemleri.dart';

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
