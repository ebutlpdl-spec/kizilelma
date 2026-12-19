import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../core/bicim.dart';
import '../../core/tema.dart';
import '../../core/zaman.dart';
import 'ay_gorunumu.dart' show ayKaydir;
import 'gorev_islemleri.dart';
import 'hafta_seridi.dart';

/// Başlıktaki ay adına dokununca açılan küçük ay takvimi (hızlı tarih seçimi).
class MiniAy extends ConsumerStatefulWidget {
  const MiniAy({
    super.key,
    required this.secili,
    required this.bugun,
    required this.secildi,
  });
  final String secili;
  final String bugun;
  final ValueChanged<String> secildi;

  @override
  ConsumerState<MiniAy> createState() => _MiniAyState();
}

class _MiniAyState extends ConsumerState<MiniAy> {
  late String _ay = ayAnahtari(widget.secili);

  @override
  Widget build(BuildContext context) {
    final ilkGun = '$_ay-01';
    final ilk = haftaBasi(ilkGun);
    final ayinGunu = gunFarki(ilkGun, '${ayKaydir(_ay, 1)}-01');
    final haftalar = ((gunFarki(ilk, ilkGun) + ayinGunu) / 7).ceil();
    final son = gunEkle(ilk, haftalar * 7 - 1);
    final durum = ref.watch(aralikDurumuProvider((ilk, son))).value ?? const {};
    final r = context.renk;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Önceki ay',
                onPressed: () => setState(() => _ay = ayKaydir(_ay, -1)),
                icon: const Icon(Symbols.chevron_left),
              ),
              Expanded(
                child: Text(
                  buyukHarf(ayYaz(_ay)),
                  textAlign: TextAlign.center,
                  style: context.yazi.titleSmall,
                ),
              ),
              IconButton(
                tooltip: 'Sonraki ay',
                onPressed: () => setState(() => _ay = ayKaydir(_ay, 1)),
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
                    style: context.yazi.labelSmall?.copyWith(
                      color: r.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
          for (var h = 0; h < haftalar; h++)
            Row(
              children: [
                for (var d = 0; d < 7; d++)
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        final g = gunEkle(ilk, h * 7 + d);
                        final sec = g == widget.secili;
                        final bugun = g == widget.bugun;
                        final nokta = durumRengi(durum[g]);
                        return Semantics(
                          button: true,
                          selected: sec,
                          label: tarihYaz(g, gunAdi: true),
                          excludeSemantics: true,
                          child: InkResponse(
                            radius: 22,
                            onTap: () => widget.secildi(g),
                            child: SizedBox(
                              height: 44,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 30,
                                    height: 30,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: sec ? r.primary : null,
                                      shape: BoxShape.circle,
                                      border: bugun && !sec
                                          ? Border.all(color: r.primary)
                                          : null,
                                    ),
                                    child: Text(
                                      '${gunTarihi(g).day}',
                                      style: context.yazi.bodyMedium?.copyWith(
                                        color: sec
                                            ? r.onPrimary
                                            : ayAnahtari(g) == _ay
                                            ? r.onSurface
                                            : r.onSurfaceVariant.withValues(
                                                alpha: 0.6,
                                              ),
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: 4,
                                    height: 4,
                                    margin: const EdgeInsets.only(top: 2),
                                    decoration: BoxDecoration(
                                      color: nokta ?? Colors.transparent,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
